#include "Runtime.h"
#include "Config.h"
#include "Request.h"
#include "Peer.h"

#include <cstdio>
#include <cantProceed.h>
#include <epicsExit.h>
#include <algorithm>
#include <climits>
#include <poll.h>
#include <set>
#include <time.h>

namespace snmp3 {
namespace {
epicsThreadOnceId once = EPICS_THREAD_ONCE_INIT;
Runtime* owner = NULL;
}

Runtime::Runtime()
    : thread(NULL), current{State::Cold, false, 0, 0, 0, 0}
{}

void Runtime::initialize(void*)
{
    // Process storage survives Base isolated-database cleanup and hook reuse.
    try { owner = new Runtime; }
    catch(const std::exception&) { cantProceed("snmp3: cannot create runtime\n"); }
    if (epicsAtExit(&Runtime::fallback, owner) != 0)
        cantProceed("snmp3: cannot register process fallback\n");
}

Runtime& Runtime::instance()
{
    epicsThreadOnce(&once, &Runtime::initialize, NULL);
    return *owner;
}

const char* Runtime::stateName(State state)
{
    switch (state) {
    case State::Cold: return "Cold";
    case State::Starting: return "Starting";
    case State::Running: return "Running";
    case State::Stopping: return "Stopping";
    case State::Stopped: return "Stopped";
    case State::IncompleteStopped: return "IncompleteStopped";
    case State::Failed: return "Failed";
    }
    return "Unknown";
}

void Runtime::trace(const char* event)
{
    // Caller holds the state lock; each line describes one observed transition, which the records that show
    // the runtime state process on.
    std::printf("snmp3 lifecycle: %s activation=%lu\n", event, current.activation);
    stateChanged();
}

bool Runtime::start()
{
    epicsGuard<epicsMutex> lifecycle(lifecycleMutex);
    epicsGuard<epicsMutex> operation(operationMutex);
    Config::instance().freeze();
    {
        epicsGuard<epicsMutex> state(stateMutex);
        if(current.state==State::Running)return true;
        if(current.state==State::Failed)return false;
    }
    if(Requests::instance().snapshot().drainFailed)return false;
    if(supervisor && !thread && !supervisor->reconcile()) {
        epicsGuard<epicsMutex> state(stateMutex); current.state=State::IncompleteStopped; stateChanged(); return false;
    }
    try {
        const auto config=Config::instance().snapshot();
        prepare(config);
        supervisor.reset();
        if(!config.configuration->endpoints.empty())supervisor.reset(new Supervisor(scheduler,config.workerPath,qualification));
        Requests::instance().start(schedulerOwner());
    } catch(const std::exception&) {
        if(scheduler)scheduler->stop();
        epicsGuard<epicsMutex> state(stateMutex); current.state=State::Failed; current.admission=false; trace("preflight-failed"); return false;
    }
    {
        epicsGuard<epicsMutex> state(stateMutex);
        if (current.state == State::Running)
            return true;
        if (current.state == State::Failed)
            return false;
        ready.tryWait();
        wake.clear();
        current.state = State::Starting;
        current.admission = false;
        if(current.activation==ULONG_MAX) { current.state=State::Failed; return false; }
        ++current.activation;
        trace("starting");
        epicsThreadOpts options = EPICS_THREAD_OPTS_INIT;
        options.joinable = 1;
        thread = epicsThreadCreateOpt("snmp3Runtime", &Runtime::run, this, &options);
        if (!thread) {
            if(scheduler)scheduler->stop();
            current.state = State::Failed;
            trace("create-failed");
            return false;
        }
        ++current.created;
        trace("created");
    }
    ready.wait();
    return snapshot().state == State::Running;
}

void Runtime::run(void* argument)
{
    Runtime& self = *static_cast<Runtime*>(argument);
    {
        epicsGuard<epicsMutex> state(self.stateMutex);
        self.current.state = State::Running;
        self.current.admission = true;
        self.trace("ready");
        self.ready.trigger();
    }
    if(self.supervisor) {
        const auto sizingOwner=self.schedulerOwner();
        uint64_t sizingSeen=sizingOwner->sizingChanges();
        try {
            for(;;) {
                self.wake.clear(); ++self.passes;
                const auto now=monotonicUs(); self.supervisor->step(now);
                // The records that show the request size of an address process when a limit has changed.
                const auto sizing=sizingOwner->sizingChanges();
                if(sizing!=sizingSeen) { sizingSeen=sizing; stateChanged(); }
                ServiceOutcome outcome;
                do { outcome=Requests::instance().service(); } while(outcome.more);
                const auto after=monotonicUs();
                if(self.supervisor->finished(after))break;
                self.pause(std::min(self.supervisor->nextWake(after),outcome.timerUs),outcome.retry,UINT64_MAX);
            }
        } catch(...) {
            {
                epicsGuard<epicsMutex> state(self.stateMutex);
                self.current.admission=false;
                self.current.state=State::Failed;
                self.trace("service-failed");
            }
            self.supervisor->requestStop();
            const auto end=ipc::add(monotonicUs(),2000000);
            while(monotonicUs()<end) {
                try {
                    self.wake.clear(); ++self.passes;
                    self.supervisor->step(monotonicUs());
                    while(Requests::instance().service().more) {}
                    if(self.supervisor->finished(monotonicUs()))break;
                } catch(...) {}
                // The bounded wait is its own handler: a failure to build the wait set must not end the thread.
                try { self.pause(UINT64_MAX,false,10000); } catch(...) {}
            }
        }
    } else {
        // Without an address the loop has nothing to serve and waits for the stop. Another wake, such as the
        // one that announces that Base scans, does not end it.
        for(;;) {
            self.wake.clear();
            { epicsGuard<epicsMutex> state(self.stateMutex); if(self.current.state!=State::Running)break; }
            try { self.pause(UINT64_MAX,false,UINT64_MAX); } catch(...) { break; }
        }
    }
    {
        epicsGuard<epicsMutex> state(self.stateMutex);
        ++self.current.exited;
        self.trace("worker-exit");
    }
}

void Runtime::notify(void* runtime) { static_cast<Runtime*>(runtime)->wake.signal(); }

void Runtime::pause(uint64_t timer,bool retry,uint64_t limit)
{
    // The loop sleeps until the wake descriptor or a worker channel is ready or the earliest timer
    // is due; without a timer the wait has no timeout.
    const auto now=monotonicUs(); uint64_t wait=UINT64_MAX;
    if(timer!=UINT64_MAX)wait=timer<=now ? 0:timer-now;
    if(retry)wait=std::min<uint64_t>(wait,ServiceRetryUs);
    wait=std::min(wait,limit);
    std::vector<pollfd> set; pollfd entry{};
    entry.fd=wake.descriptor(); entry.events=POLLIN; set.push_back(entry);
    if(supervisor)for(const auto& channel:supervisor->descriptors()) {
        entry.fd=channel.fd; entry.events=POLLIN|(channel.write ? POLLOUT:0); set.push_back(entry);
    }
    timespec span{}; timespec* bound=nullptr;
    if(wait!=UINT64_MAX) { span.tv_sec=time_t(wait/1000000); span.tv_nsec=long(wait%1000000)*1000; bound=&span; }
    // EINTR and a descriptor error are re-evaluated by the next pass, which rebuilds the set.
    ppoll(set.data(),nfds_t(set.size()),bound,nullptr);
}

void Runtime::stop()
{
    // Completion callbacks need no lifecycle lock; waits hold neither operation nor record locks.
    epicsGuard<epicsMutex> lifecycle(lifecycleMutex);
    Config::instance().freeze();
    epicsThreadId target;
    const bool recordDrainFailed=Requests::instance().snapshot().drainFailed;
    {
        epicsGuard<epicsMutex> state(stateMutex);
        current.admission = false;
        target = thread;
        if(target) {
            current.state = State::Stopping;
            trace("stop-requested");
        }
    }
    if(!target) {
        const bool drained=Requests::instance().drain();
        bool reconciled=true;
        if(supervisor) { supervisor->requestStop(); reconciled=supervisor->reconcile(); }
        epicsGuard<epicsMutex> state(stateMutex);
        if(reconciled && drained && !recordDrainFailed && current.state==State::IncompleteStopped) {
            current.state=State::Stopped; stateChanged();
        }
        return;
    }
    if(supervisor)supervisor->requestStop();
    else if(scheduler)scheduler->stop();
    wake.signal();
    epicsThreadMustJoin(target);
    const bool drained=Requests::instance().drain();
    {
        epicsGuard<epicsMutex> state(stateMutex);
        thread = NULL;
        ++current.joined;
        current.state = drained && (!supervisor || supervisor->reconcile()) ? State::Stopped:State::IncompleteStopped;
        trace("joined");
    }
}

Snapshot Runtime::snapshot()
{
    epicsGuard<epicsMutex> state(stateMutex);
    return current;
}

void Runtime::report()
{
    epicsGuard<epicsMutex> operation(operationMutex);
    const Snapshot value = snapshot();
    std::printf("snmp3 runtime: state=%s admission=%u activation=%lu created=%lu exited=%lu joined=%lu\n",
                stateName(value.state), value.admission ? 1u : 0u,
                value.activation, value.created, value.exited, value.joined);
    const auto records=Requests::instance().snapshot();
    std::printf("snmp3 records: contexts=%llu active=%llu pending=%llu queued=%llu running=%llu inert=%llu entered=%llu enqueueFailures=%llu completions=%llu entryOpen=%u drainFailed=%u detachAllowed=%u\n",
                (unsigned long long)records.contexts,(unsigned long long)records.active,
                (unsigned long long)records.pending,(unsigned long long)records.queued,
                (unsigned long long)records.running,(unsigned long long)records.inert,
                (unsigned long long)records.entered,(unsigned long long)records.enqueueFailures,
                (unsigned long long)records.completions,records.entryOpen?1u:0u,
                records.drainFailed?1u:0u,records.detachAllowed?1u:0u);
    auto owner=schedulerOwner();
    if(owner)for(const auto id:owner->addresses()) {
        const auto queue=owner->snapshot(id);
        std::printf("snmp3 queue: address=%llu count=%llu bytes=%llu countLimit=%llu byteLimit=%llu queued=%llu active=%llu undelivered=%llu retirementPending=%llu "
                    "behindRetirement=%llu behindAdmitted=%llu behindNeverSent=%llu\n",
                    (unsigned long long)id,(unsigned long long)queue.count,(unsigned long long)queue.bytes,
                    (unsigned long long)queue.countLimit,(unsigned long long)queue.byteLimit,
                    (unsigned long long)queue.queued,(unsigned long long)queue.active,
                    (unsigned long long)queue.undelivered,(unsigned long long)queue.retirementPending,
                    (unsigned long long)queue.behindRetirement,(unsigned long long)queue.behindAdmitted,
                    (unsigned long long)queue.behindNeverSent);
        std::printf("snmp3 batch: address=%llu limit=%llu splits=%llu\n",
                    (unsigned long long)id,(unsigned long long)queue.batchLimit,(unsigned long long)queue.splits);
        std::printf("snmp3 bulk: address=%llu bulks=%llu\n",(unsigned long long)id,(unsigned long long)queue.bulks);
        std::printf("snmp3 peer: address=%llu state=%s\n",(unsigned long long)id,
                    Peers::name(Peers::instance().shown(owner->addressKey(id))));
        std::printf("snmp3 admit: address=%llu admissions=%llu bursts=%llu burstSpanMaxUs=%llu burstGapMaxUs=%llu\n",
                    (unsigned long long)id,(unsigned long long)queue.admissions,(unsigned long long)queue.bursts,
                    (unsigned long long)queue.burstSpanMaxUs,(unsigned long long)queue.burstGapMaxUs);
    }
    if(supervisor)for(const auto& worker:supervisor->snapshots())
        std::printf("snmp3 worker: address=%llu epoch=%llu pid=%lld ready=%u closing=%u batch=%llu launches=%llu reaps=%llu forced=%llu\n",
                    (unsigned long long)worker.address,(unsigned long long)worker.epoch,(long long)worker.pid,
                    worker.ready ? 1u:0u,worker.closing ? 1u:0u,(unsigned long long)worker.batch,
                    (unsigned long long)worker.spawnAttempts,(unsigned long long)worker.reaps,(unsigned long long)worker.forced);
    // One line per endpoint of the configuration: the number its address has in the lines above, its state, and
    // for a settled Changed or Unverified endpoint the time of the log line of that change.
    if(owner) {
        std::map<std::string,uint64_t> numbers;
        for(const auto id:owner->addresses())numbers[owner->addressKey(id)]=id;
        for(const auto& endpoint:owner->configuration()->endpoints) {
            const auto view=Peers::instance().view(endpoint.first);
            const auto number=numbers.find(ipc::addressKey(endpoint.second.address));
            std::printf("snmp3 endpoint: id=%s address=%llu state=%s%s%s\n",endpoint.first.c_str(),
                        (unsigned long long)(number==numbers.end() ? 0:number->second),Peers::name(view.state),
                        view.since.empty() ? "":" since=",view.since.c_str());
            // The maximum message size the unit reported to the session: a number, unread (the unit did not report it),
            // or unknown (no session has answered a request of the endpoint yet).
            char size[24] = "unknown";
            if(view.messageSize == 0)std::snprintf(size,sizeof(size),"unread");
            else if(view.messageSize > 0)std::snprintf(size,sizeof(size),"%ld",view.messageSize);
            std::printf("snmp3 size: id=%s unit=%s\n",endpoint.first.c_str(),size);
        }
    }
    std::printf("snmp3 loop: passes=%llu\n",(unsigned long long)passes.load());
}

void Runtime::prepare(const ConfigState& config)
{
    epicsGuard<epicsMutex> state(stateMutex);
    if(config.configuration->endpoints.empty()) { scheduler.reset(); return; }
    if(current.activation==ULONG_MAX)throw std::runtime_error("activation exhausted");
    const auto activation=current.state==State::Running ? current.activation:current.activation+1;
    if(scheduler && scheduler->activationId()==activation && scheduler->configurationRevision()==config.revision)return;
    auto owner=std::make_shared<Scheduler>(config.configuration,config.revision,activation);
    for(const auto& endpoint:config.configuration->endpoints) {
        const auto limits=prestartLimits.find(ipc::addressKey(endpoint.second.address));
        if(limits!=prestartLimits.end())owner->limits(endpoint.second.address,limits->second.first,limits->second.second);
    }
    owner->setNotifier(&Runtime::notify,this);
    scheduler=std::move(owner);
}
uint64_t Runtime::bind(const std::string& definition)
{
    return bind(Config::instance().bind(definition),0,0);
}
uint64_t Runtime::bind(std::shared_ptr<const Binding> binding,uint64_t retainedBytes,uint64_t generationBytes)
{
    epicsGuard<epicsMutex> operation(operationMutex);
    const auto state=snapshot().state;
    if(state==State::IncompleteStopped || state==State::Failed || state==State::Stopping)throw std::runtime_error("binding lifecycle rejected");
    prepare(Config::instance().snapshot());
    return schedulerOwner()->registerBinding(std::move(binding),retainedBytes,generationBytes);
}
std::shared_ptr<Scheduler> Runtime::schedulerOwner()
{ epicsGuard<epicsMutex> state(stateMutex); return scheduler; }
std::vector<ipc::Identity> Runtime::admit(const std::vector<uint64_t>& handles,const std::vector<Value>& payload,unsigned budgetMs,uint64_t subscription,size_t marked)
{
    std::shared_ptr<Scheduler> owner;
    { epicsGuard<epicsMutex> state(stateMutex); if(current.state!=State::Running || !current.admission)throw std::runtime_error("runtime admission closed"); owner=scheduler; }
    if(!owner)throw std::runtime_error("runtime has no configured address");
    auto admitted=owner->admit(handles,payload,budgetMs,monotonicUs(),subscription,marked); wake.signal(); return admitted;
}
void Runtime::queueLimit(const std::string& address,uint64_t count,uint64_t bytes)
{
    if(count<1 || count>ipc::MaxCount || bytes<1 || bytes>ipc::MaxBytes)throw std::runtime_error("queue limits rejected");
    const auto key=ipc::addressKey(address); epicsGuard<epicsMutex> operation(operationMutex);
    const auto config=Config::instance().snapshot(); std::set<std::string> configured;
    for(const auto& endpoint:config.configuration->endpoints)configured.insert(ipc::addressKey(endpoint.second.address));
    if(!configured.count(key) || configured.size()>64)throw std::runtime_error("queue address rejected");
    auto next=prestartLimits;
    for(auto it=next.begin();it!=next.end();) { if(!configured.count(it->first))it=next.erase(it); else ++it; }
    next[key]={count,bytes}; auto owner=schedulerOwner(); if(owner)owner->limits(address,count,bytes);
    prestartLimits.swap(next); wake.signal();
}
void Runtime::setQualification(const Qualification& mode)
{
    epicsGuard<epicsMutex> operation(operationMutex);
    if(mode.transportAddress || mode.transportParent!=-1 || mode.transportChild!=-1)
        throw std::runtime_error("runtime transport selector rejected");
    if(mode.stderrPath==qualification.stderrPath && mode.sanitizers==qualification.sanitizers)return;
    const auto state=snapshot().state;
    if((state!=State::Cold && state!=State::Stopped) || Config::instance().snapshot().frozen)
        throw std::runtime_error("qualification selector frozen");
    qualification=mode;
}
std::vector<SupervisionEvent> Runtime::takeSupervisionEvents()
{
    epicsGuard<epicsMutex> operation(operationMutex);
    return supervisor ? supervisor->takeEvents():std::vector<SupervisionEvent>();
}

void Runtime::fallback(void* argument)
{
    std::printf("snmp3 lifecycle: fallback\n");
    Runtime& self = *static_cast<Runtime*>(argument);
    self.stop();
    self.report();
}
}
