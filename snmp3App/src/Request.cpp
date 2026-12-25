#include "Request.h"
#include "Runtime.h"
#include <algorithm>
#include <alarm.h>
#include <chrono>
#include <iterator>
#include <dbCommon.h>
#include <dbAccess.h>
#include <dbLock.h>
#include <dbScan.h>
#include <recGbl.h>
#include <recSup.h>
#include <epicsThread.h>
#include "Peer.h"

namespace snmp3 {
namespace {
const unsigned ServiceVisits=128;
const uint64_t DrainBudgetUs=2000000;
const uint64_t DrainWaitUs=50000;
const uint64_t ContextStorageLimit=8192;
void require(bool condition)
{ if(!condition)throw std::runtime_error("record request rejected"); }
}
// The requests of one subscription. A cycle is one round of requests for all its records: it is admitted when the
// period has passed and the cycle before it has ended, the results of each request are given to their records when
// that request has ended, and it ends when every record has been processed with its result.
struct Cycle {
    // The records of one priority, which one callback of that priority processes. busy: the callback is queued or runs.
    struct Lane { epicsCallback callback{}; Cycle* cycle=nullptr; int priority=0; bool busy=false; };
    const uint64_t number;
    unsigned periodMs=0;
    // The I/O Intr list that Base keeps for the records; the module reads from it only which records are on it.
    IOSCANPVT scan=nullptr;
    std::vector<RecordContext*> members;
    Lane lanes[NUM_CALLBACK_PRIORITIES];
    bool running=false;
    // listed: records on the I/O Intr list; a subscription without one sends no request.
    size_t listed=0;
    uint64_t dueUs=0;
    explicit Cycle(uint64_t value) : number(value) {}
};
RecordContext::RecordContext(RecordBinding spec,dbCommon* rec,std::string address,
                            bool (*valid)(RecordContext&),
                            void (*stage)(RecordContext&,const ipc::Result&))
    : definition(std::move(spec)),link(std::move(address)),dtype(rec->dtyp),
      dset(rec->dset),rset(rec->rset),record(rec),validate(valid),prepare(stage)
{}
Requests::Requests() : cursor(contexts.end()) {}
Requests& Requests::instance() { static Requests* value=new Requests; return *value; }
bool Requests::attachmentAllowed()
{ std::lock_guard<std::mutex> guard(mutex); return initializing && !drainFailed; }
RecordContext& Requests::attach(RecordBinding binding,dbCommon* record,const std::string& link,
                               bool (*validate)(RecordContext&),
                               void (*prepare)(RecordContext&,const ipc::Result&),
                               const std::string& subscription,unsigned periodMs,bool first)
{
    require(record && !record->dpvt && validate && prepare && (!first || !subscription.empty()));
    auto context=std::unique_ptr<RecordContext>(new RecordContext(std::move(binding),record,link,validate,prepare));
    const auto& spec=context->definition.binding->definition();
    if(first) {
        // The marked records of a subscription fill one first request after a silence and no more.
        std::lock_guard<std::mutex> guard(mutex);
        const auto found=cycles.find(subscription);
        const auto limit=std::min<size_t>(FirstRequestLimit,context->definition.binding->profile().maxVarbinds);
        require(found==cycles.end() || size_t(std::count_if(found->second->members.begin(),found->second->members.end(),
            [](const RecordContext* member) { return member->first; }))<limit);
    }
    const auto fixed=ipc::add(sizeof(RecordContext)+128,context->link.capacity()+1);
    require(fixed<=ContextStorageLimit);
    const auto captureBytes=spec.operation==Operation::Set ?
        ipc::add(256,ipc::multiply(2,std::min<size_t>(spec.capacity,context->definition.storageCapacity))):0;
    const auto retained=ipc::add(fixed,captureBytes);
    // Charge simultaneous decode, checked conversion and text/capture staging at admission.
    const auto content=spec.valueType==ValueType::ObjectId ? ipc::multiply(spec.capacity,4):spec.capacity;
    const auto textBytes=spec.valueType==ValueType::ObjectId ? ipc::multiply(spec.capacity,11):
                         spec.valueType==ValueType::IpAddress ? 16:content;
    const auto scratch=ipc::add(512,ipc::multiply(4,ipc::add(content,textBytes)));
    require(attachmentAllowed());
    std::list<std::unique_ptr<RecordContext>> pending;
    pending.push_back(std::move(context));
    auto& result=*pending.back();
    result.handle=Runtime::instance().bind(result.definition.binding,retained,scratch);
    result.owner=Runtime::instance().schedulerOwner();
    callbackSetCallback(&Requests::callback,&result.callback);
    callbackSetPriority(record->prio,&result.callback);
    callbackSetUser(&result,&result.callback);
    std::lock_guard<std::mutex> guard(mutex);
    require(initializing && !drainFailed);
    if(!subscription.empty()) {
        auto& cycle=cycles[subscription];
        if(!cycle) {
            cycle.reset(new Cycle(cycles.size())); scanIoInit(&cycle->scan);
            for(int priority=0;priority<NUM_CALLBACK_PRIORITIES;++priority) {
                auto& lane=cycle->lanes[priority]; lane.cycle=cycle.get(); lane.priority=priority;
                callbackSetCallback(&Requests::processReady,&lane.callback);
                callbackSetPriority(priority,&lane.callback); callbackSetUser(&lane,&lane.callback);
            }
        }
        // The marked records stand at the front of a round, in the order of loading.
        auto place=std::find_if(cycle->members.begin(),cycle->members.end(),[](const RecordContext* member) { return !member->first; });
        result.first=first;
        cycle->periodMs=periodMs; cycle->members.insert(first ? place:cycle->members.end(),&result); result.subscription=cycle.get();
    }
    contexts.splice(contexts.end(),pending);
    record->dpvt=&result;
    return result;
}
bool Requests::interrupt(RecordContext& context,bool added,IOSCANPVT* scan)
{
    {
        std::lock_guard<std::mutex> guard(mutex);
        if(!context.subscription)return false;
        *scan=context.subscription->scan;
        // The first request of a subscription leaves at once when a record joins a list that held none; no
        // request leaves while the list holds none.
        auto& cycle=*context.subscription;
        if(added && !context.listed) { if(!cycle.listed++)cycle.dueUs=0; }
        else if(!added && context.listed)--cycle.listed;
        context.listed=added;
    }
    Runtime::instance().poke();
    return true;
}
void Requests::scanning(bool open)
{
    { std::lock_guard<std::mutex> guard(mutex); scanOpen=open; }
    Runtime::instance().poke();
}
bool Requests::takeOutcome(RecordContext& context)
{
    std::lock_guard<std::mutex> guard(mutex);
    if(!context.ready || !entryOpen || context.callbackState==CallbackState::Running)return false;
    context.ready=false; context.callbackState=CallbackState::Running; ++entered;
    return true;
}
void Requests::outcomeTaken(RecordContext& context)
{
    std::lock_guard<std::mutex> guard(mutex);
    finish(context); --entered;
}
// One round of requests for the records of a subscription. A record of an endpoint whose unit shows another engine
// ID is not asked for, except system information while the responder may still authenticate or has done so; it gets
// the alarm of that state as its outcome. A refused admission gives its records a read alarm with a message.
void Requests::startCycle(Cycle& cycle,uint64_t nowUs)
{
    const uint64_t period=ipc::multiply(cycle.periodMs,1000);
    cycle.running=true;
    cycle.dueUs=cycle.dueUs && ipc::add(cycle.dueUs,period)>nowUs ? ipc::add(cycle.dueUs,period):ipc::add(nowUs,period);
    std::vector<uint64_t> handles; std::vector<RecordContext*> asked; unsigned budgetMs=0; size_t marked=0;
    for(auto* member:cycle.members) {
        if(!member->record || member->active || member->ready || member->callbackState!=CallbackState::Idle ||
           member->owner!=activation)continue;
        const auto& binding=*member->definition.binding;
        const auto state=Peers::instance().state(binding.endpoint().id);
        if(state!=PeerState::Normal && !(binding.definition().systemInfo && state!=PeerState::Unverified)) {
            member->syntheticAlarm=COMM_ALARM; member->syntheticMessage=Peers::message(state); member->ready=true;
            continue;
        }
        handles.push_back(member->handle); asked.push_back(member); if(member->first)++marked;
        budgetMs=budgetMs ? std::min(budgetMs,member->definition.budgetMs):member->definition.budgetMs;
    }
    if(!handles.empty()) {
        try {
            const auto identities=Runtime::instance().admit(handles,std::vector<Value>(),budgetMs,cycle.number,marked);
            for(size_t index=0;index<asked.size();++index) {
                asked[index]->identity=identities[index]; asked[index]->active=true; asked[index]->terminal=TerminalView();
            }
        } catch(const std::exception&) {
            // The queue of the address did not take the request, for its count or its bytes.
            for(auto* member:asked) {
                member->syntheticAlarm=READ_ALARM; member->syntheticMessage=NotAdmittedMessage; member->ready=true;
            }
        }
    }
}
// Takes the outcomes of the requests of a cycle that have ended since the last call.
void Requests::collect(Cycle& cycle)
{
    for(auto* member:cycle.members) {
        if(!member->active || member->ready || member->callbackState==CallbackState::Running)continue;
        member->terminal=member->owner->take(member->identity);
        if(!member->terminal.result)continue;
        require(member->terminal.id==member->identity);
        member->ready=true;
    }
}
// Gives the outcomes that have arrived to their records, by one callback for each priority. A record that is not on
// the I/O Intr list takes none, and none is taken while Base does not scan.
void Requests::deliver(Cycle& cycle)
{
    bool waiting[NUM_CALLBACK_PRIORITIES]={};
    for(auto* member:cycle.members) {
        if(!member->ready || member->callbackState==CallbackState::Running)continue;
        if(stopping || !scanOpen || !member->listed || !member->record)drop(*member);
        else waiting[std::min<unsigned>(member->record->prio,NUM_CALLBACK_PRIORITIES-1)]=true;
    }
    for(auto& lane:cycle.lanes) {
        if(!waiting[lane.priority] || lane.busy)continue;
        lane.busy=true;
        if(callbackRequest(&lane.callback)) { lane.busy=false; ++enqueueFailures; refused=true; }
    }
}
// Ends an outcome that no processing took.
void Requests::drop(RecordContext& context)
{
    context.ready=false; context.syntheticAlarm=0; context.syntheticMessage=nullptr;
    finish(context);
}
// Processes the records of one priority that have an outcome, in the order of PHAS, then the marked records, then of
// record type and loading, as Base does for an I/O Intr list without marks. Outcomes that arrive meanwhile are
// processed by the same callback after these.
void Requests::processReady(epicsCallback* callback)
{
    auto& lane=*static_cast<Cycle::Lane*>(callback->user); auto& self=instance();
    {
        std::lock_guard<std::mutex> guard(self.mutex);
        if(!self.entryOpen) { lane.busy=false; ++self.changes; self.changed.notify_all(); return; }
        ++self.entered;
    }
    for(;;) {
        std::vector<RecordContext*> records;
        {
            std::lock_guard<std::mutex> guard(self.mutex);
            if(self.entryOpen && !self.stopping)
                for(auto* member:lane.cycle->members)
                    if(member->ready && member->listed && member->record && member->callbackState==CallbackState::Idle &&
                       std::min<int>(member->record->prio,NUM_CALLBACK_PRIORITIES-1)==lane.priority)records.push_back(member);
            if(records.empty()) {
                lane.busy=false; --self.entered; ++self.changes; self.changed.notify_all();
                break;
            }
        }
        std::stable_sort(records.begin(),records.end(),
                         [](const RecordContext* a,const RecordContext* b) { return a->record->phas<b->record->phas; });
        for(auto* member:records) {
            auto* record=member->record;
            dbScanLock(record);
            bool process=false;
            {
                std::lock_guard<std::mutex> guard(self.mutex);
                process=self.entryOpen && !self.stopping && self.scanOpen && member->ready && member->listed;
            }
            if(process)dbProcess(record);
            {
                // A record that is disabled or simulated does not reach the device support: its outcome ends here.
                std::lock_guard<std::mutex> guard(self.mutex);
                if(member->ready && member->callbackState==CallbackState::Idle)self.drop(*member);
            }
            dbScanUnlock(record);
        }
    }
    Runtime::instance().poke();
}
uint64_t Requests::serviceCycles(uint64_t nowUs)
{
    uint64_t timer=UINT64_MAX;
    for(auto& entry:cycles) {
        auto& cycle=*entry.second;
        if(cycle.members.empty())continue;
        for(;;) {
            if(cycle.running) {
                collect(cycle); deliver(cycle);
                cycle.running=std::any_of(cycle.members.begin(),cycle.members.end(),[](const RecordContext* member) {
                        return member->active || member->ready || member->callbackState!=CallbackState::Idle; }) ||
                    std::any_of(std::begin(cycle.lanes),std::end(cycle.lanes),[](const Cycle::Lane& lane) { return lane.busy; });
            }
            if(cycle.running || !cycle.listed || !scanOpen || stopping)break;
            if(nowUs<cycle.dueUs) { timer=std::min(timer,cycle.dueUs); break; }
            startCycle(cycle,nowUs);
        }
    }
    return timer;
}
bool Requests::detach(RecordContext& context)
{
    std::lock_guard<std::mutex> guard(mutex);
    if(!detachAllowed)return false;
    if(context.record && context.record->dpvt==&context)context.record->dpvt=nullptr;
    context.record=nullptr;
    return true;
}
void Requests::start(std::shared_ptr<Scheduler> owner)
{
    std::lock_guard<std::mutex> guard(mutex);
    require(!drainFailed && !entered);
    for(const auto& context:contexts)require(!context->active && context->owner==owner && context->record);
    activation=std::move(owner);
    initializing=false; detachAllowed=false; entryOpen=true; producers=true; stopping=false;
    for(auto& cycle:cycles) { cycle.second->running=false; cycle.second->dueUs=0; }
    cursor=contexts.begin(); visited=0;
}
void Requests::admit(RecordContext& context,const std::vector<Value>& payload)
{
    std::lock_guard<std::mutex> guard(mutex);
    require(producers && entryOpen && context.owner==activation && !context.active &&
            context.callbackState==CallbackState::Idle && context.record);
    std::vector<ipc::Identity> identities;
    try { identities=Runtime::instance().admit({context.handle},payload,context.definition.budgetMs); }
    catch(const std::exception&) { throw NotAdmitted(); }
    context.identity=identities.front(); context.active=true; context.published=false;
    context.alarm=0; context.message=nullptr; context.valueWithAlarm=false;
    context.record->pact=TRUE;
}
bool Requests::completing(RecordContext& context)
{
    std::lock_guard<std::mutex> guard(mutex);
    return context.active && context.callbackState==CallbackState::Running &&
           context.terminal.result && context.identity==context.terminal.id &&
           context.owner==activation;
}
ServiceOutcome Requests::service()
{
    std::lock_guard<std::mutex> guard(mutex);
    ServiceOutcome outcome;
    if(!producers || contexts.empty()) { visited=0; refused=false; return outcome; }
    // The retry flag covers every call of one cycle: a refusal in an early call is not forgotten when the
    // later calls of the cycle find nothing to refuse.
    if(visited==0)refused=false;
    const size_t count=std::min<size_t>(contexts.size(),ServiceVisits);
    for(size_t visit=0;visit<count;++visit) {
        if(cursor==contexts.end())cursor=contexts.begin();
        auto& context=**cursor++;
        // The records of a subscription are served by their cycle.
        if(context.subscription)continue;
        if(!context.active || context.callbackState==CallbackState::Queued ||
           context.callbackState==CallbackState::Running || context.callbackState==CallbackState::Inert)continue;
        if(!context.terminal.result) {
            context.terminal=context.owner->take(context.identity);
            if(!context.terminal.result)continue;
            require(context.terminal.id==context.identity);
            context.callbackState=CallbackState::Pending;
        }
        // Publish queue ownership before Base can execute the accepted entry.
        context.callbackState=CallbackState::Queued;
        if(callbackRequest(&context.callback)) {
            context.callbackState=CallbackState::Pending;
            ++enqueueFailures; refused=true;
        }
    }
    // A pass over every context completes before the caller waits again.
    visited+=count;
    if(visited>=contexts.size())visited=0;
    else outcome.more=true;
    outcome.timerUs=serviceCycles(monotonicUs());
    outcome.retry=refused;
    return outcome;
}
void Requests::finish(RecordContext& context)
{
    if(context.terminal.result)context.owner->release(context.terminal.id);
    context.terminal=TerminalView();
    context.staged.reset(); std::string().swap(context.text);
    context.active=false; context.callbackState=CallbackState::Idle;
    ++completions; ++changes; changed.notify_all();
}
void Requests::callback(epicsCallback* callback)
{
    auto& context=*static_cast<RecordContext*>(callback->user);
    auto& self=instance(); dbCommon* record=nullptr;
    {
        std::lock_guard<std::mutex> guard(self.mutex);
        if(!self.entryOpen) {
            context.callbackState=CallbackState::Inert;
            ++self.changes; self.changed.notify_all(); return;
        }
        if(context.callbackState!=CallbackState::Queued || !context.active ||
           !context.terminal.result || !(context.identity==context.terminal.id))return;
        ++self.entered; context.callbackState=CallbackState::Running;
        record=context.record;
    }
    if(record) {
        dbScanLock(record);
        if(record->dpvt==&context && record->rset==context.rset && record->pact) {
            if(!context.validate(context))context.alarm=LINK_ALARM;
            else {
                try { context.prepare(context,*context.terminal.result); }
                catch(const std::exception&) {
                    context.alarm=context.definition.binding->definition().operation==Operation::Get ? READ_ALARM:WRITE_ALARM;
                }
            }
            // Base keeps NAMSG when it equals AMSG, so a message raised twice in a row would stay on the record
            // after the request succeeds; a completion without a message starts from an empty NAMSG.
            if(!context.message)record->namsg[0]='\0';
            if(context.alarm) {
                if(context.message)recGblSetSevrMsg(record,context.alarm,INVALID_ALARM,"%s",context.message);
                else recGblSetSevr(record,context.alarm,INVALID_ALARM);
            }
            // Base selects the input source and owns monitors, FLNK, RPRO and PACT clearing.
            record->rset->process(record);
        }
        {
            std::lock_guard<std::mutex> guard(self.mutex);
            self.finish(context);
        }
        dbScanUnlock(record);
    } else {
        std::lock_guard<std::mutex> guard(self.mutex); self.finish(context);
    }
    {
        std::lock_guard<std::mutex> guard(self.mutex);
        --self.entered; ++self.changes; self.changed.notify_all();
    }
}
bool Requests::drain()
{
    const auto deadline=ipc::add(monotonicUs(),DrainBudgetUs);
    bool drained=false;
    { std::lock_guard<std::mutex> guard(mutex); stopping=true; }
    do {
        uint64_t seen=0;
        { std::lock_guard<std::mutex> guard(mutex); seen=changes; }
        ServiceOutcome outcome;
        do { outcome=service(); } while(outcome.more);
        std::unique_lock<std::mutex> wait(mutex);
        drained=!entered && std::none_of(contexts.begin(),contexts.end(),
                                       [](const std::unique_ptr<RecordContext>& c){ return c->active; });
        if(drained)break;
        // finish() and the callback exit notify this condition; the bound covers a failed enqueue.
        // A change that arrived since `seen` (even during the service pass above) ends the wait at once.
        changed.wait_for(wait,std::chrono::microseconds(outcome.retry ? ServiceRetryUs:DrainWaitUs),[&]{ return changes!=seen; });
    } while(monotonicUs()<deadline);
    std::unique_lock<std::mutex> guard(mutex);
    producers=false; entryOpen=false;
    if(!drained)drainFailed=true;
    // The safety wait includes callbacks blocked on dbScanLock or downstream processing.
    changed.wait(guard,[&]{return entered==0;});
    return drained && !drainFailed;
}
void Requests::permitDetach()
{ std::lock_guard<std::mutex> guard(mutex); require(!entryOpen && !entered); detachAllowed=true; }
void Requests::queuesDestroyed()
{
    std::lock_guard<std::mutex> guard(mutex);
    require(!entryOpen && !entered);
    for(const auto& context:contexts) {
        require(!context->record);
        if(context->active)finish(*context);
    }
    // Base frees its I/O Intr lists with the database, so the cycles go with the contexts and a database that
    // is built again gets new ones.
    cycles.clear();
    contexts.clear(); cursor=contexts.end(); visited=0; activation.reset();
    initializing=!drainFailed; detachAllowed=false;
}
RecordSnapshot Requests::snapshot()
{
    std::lock_guard<std::mutex> guard(mutex);
    RecordSnapshot result;
    result.contexts=contexts.size(); result.entered=entered; result.enqueueFailures=enqueueFailures;
    result.completions=completions; result.entryOpen=entryOpen;
    result.drainFailed=drainFailed; result.detachAllowed=detachAllowed;
    for(const auto& context:contexts) {
        if(context->active)++result.active;
        switch(context->callbackState) {
        case CallbackState::Pending: ++result.pending; break;
        case CallbackState::Queued: ++result.queued; break;
        case CallbackState::Running: ++result.running; break;
        case CallbackState::Inert: ++result.inert; break;
        default: break;
        }
    }
    return result;
}
}
