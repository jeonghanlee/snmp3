#include "Worker.h"
#include "Capabilities.h"
#include "Ipc.h"
#include <cstdio>
#include <climits>
#include <poll.h>
#include <system_error>
#include <time.h>
#include <unistd.h>

namespace {
using namespace snmp3;
uint64_t nowUs()
{
    timespec ts{}; if(clock_gettime(CLOCK_MONOTONIC,&ts)!=0 || ts.tv_sec<0)throw std::runtime_error("clock failed");
    return ipc::add(ipc::multiply(uint64_t(ts.tv_sec),1000000),uint64_t(ts.tv_nsec)/1000);
}
void require(bool value) { if(!value)throw std::runtime_error("worker frame rejected"); }
uint16_t nativeCode(NativeOutcome outcome)
{
    switch(outcome) {
    case NativeOutcome::Complete:return 1; case NativeOutcome::Timeout:return 2;
    case NativeOutcome::OpenFailure:return 3; case NativeOutcome::SendFailure:return 4;
    case NativeOutcome::SecurityFailure:return 5; case NativeOutcome::ProtocolFailure:return 6;
    case NativeOutcome::SecurityConflict:return 7; case NativeOutcome::CapabilityMismatch:return 8;
    case NativeOutcome::ResponseRejected:return 9; case NativeOutcome::Cancelled:return 10;
    case NativeOutcome::InvalidRequest:return 11; case NativeOutcome::Unreadable:return 12;
    }
    throw std::runtime_error("unknown native outcome");
}
class AddressWorker {
public:
    explicit AddressWorker(int descriptor) : channel(descriptor) {}
    int run();
private:
    void input(uint64_t now);
    void batch();
    void completion(NativeResult result);
    void local(ipc::Outcome outcome,uint16_t native=0,int64_t status=0,int64_t index=0,
               const ReceiveTime& received=ReceiveTime());
    bool output();
    uint64_t nextTimer() const;
    // The time left to the deadline of the active batch, which bounds a wait of the library for its unit.
    uint64_t waitBound() const { const auto now=nowUs(); return now<deadline ? deadline-now:0; }
    void closeNative();
    void endAtDeadline();
    void events();
    void count(const char* reason);
    void queue(ipc::Kind kind,uint64_t batch,std::vector<uint8_t> body={});
    ipc::Channel channel;
    ipc::Header identity, incoming;
    uint64_t received=0, sent=0, lastBatch=0;
    ipc::Admissions admissions;
    uint64_t activeBatch=0, deadline=0, startedAt=0, iterations=0, idleReportAt=UINT64_MAX;
    uint32_t faultCategory=2;
    bool initialized=false, reading=false, keep=false, streaming=false;
    bool closing=false, resultReady=false, resultSent=false, retiredSent=false, closedSent=false, readyCounted=false;
    std::shared_ptr<const Configuration> config;
    ipc::BatchReader::Definitions definitions;
    std::unique_ptr<ipc::BatchReader> decoder;
    std::unique_ptr<Worker> native;
    std::map<std::string,std::shared_ptr<Native>> sessions;
    // Consecutive requests of an SNMPv3 endpoint that ended without a reply, and the earliest time of the next
    // new start of its session. The least interval follows the beacon of the Channel Access server: it starts
    // at 0.02 s, doubles with every new start and stays at 15 s; a reply sets it back.
    struct Peer { unsigned failures=0; uint64_t nextAt=0, intervalUs=FirstRestartUs; };
    static constexpr unsigned RestartFailures=2;
    static constexpr uint64_t FirstRestartUs=20000, LastRestartUs=15000000;
    std::map<std::string,Peer> peers;
    std::string activeEndpoint;
    // Messages of the unit that had reached the session of the active batch before the batch.
    uint64_t repliesBefore=0;
    // The engine ID each SNMPv3 endpoint used first in this process, and for an endpoint whose unit shows
    // another one since, the earlier and the new engine ID. A request of such an endpoint is sent only when it
    // reads system information and the profile derives keys for the engine ID it discovers; every other
    // request, and so every SET, is answered unsent.
    std::map<std::string,std::vector<uint8_t>> engines;
    std::map<std::string,std::pair<std::vector<uint8_t>,std::vector<uint8_t>>> replaced;
    void engineChanged();
    std::vector<ipc::Command> commands;
    std::vector<uint8_t> resultFrame;
    std::vector<ipc::Identity> retired;
};
void AddressWorker::queue(ipc::Kind kind,uint64_t batch,std::vector<uint8_t> body)
{
    auto header=identity; header.kind=kind; header.batch=batch; sent=ipc::add(sent,1); header.sequence=sent;
    channel.queue(header,std::move(body));
}
void AddressWorker::events()
{
    // Production redirects stderr to /dev/null; qualification retains these owned numeric events.
    for(const auto& event:native->takeEvents())
        std::fprintf(stderr,"native_event %s %llu %llu %d %ld %lld %llu %llu %lld\n",event.event.c_str(),
                     (unsigned long long)event.session,(unsigned long long)event.token,
                     event.operation,event.detail,(long long)event.monotonicUs,
                     (unsigned long long)identity.address,(unsigned long long)identity.epoch,(long long)getpid());
    if(native->droppedEvents())std::fprintf(stderr,"native_dropped %llu\n",(unsigned long long)native->droppedEvents());
}
// Cumulative loop iterations at Ready, once for every 10 s of idleness and at exit. Production redirects
// stderr to /dev/null; qualification retains the line to bound the idle iteration count.
void AddressWorker::count(const char* reason)
{
    std::fprintf(stderr,"worker_loop %s %llu %lld %llu %llu %lld\n",reason,(unsigned long long)iterations,(long long)nowUs(),
                 (unsigned long long)identity.address,(unsigned long long)identity.epoch,(long long)getpid());
}
void AddressWorker::closeNative()
{
    for(auto& session:sessions)session.second->close();
    sessions.clear(); events();
}
// Ends the active batch at its deadline. A GET whose unit has answered since the batch began, such as an open that
// took most of the time of the batch, leaves its session to the next batch. Every other session is closed: the
// library could send a SET again after its record has ended, and a silent unit is asked by a new open.
void AddressWorker::endAtDeadline()
{
    const auto found=sessions.find(activeEndpoint);
    if(found!=sessions.end() && definitions.at(commands.front().definition)->definition().operation==Operation::Get &&
       found->second->replies()>repliesBefore) { found->second->abandon(); events(); }
    // A closed session rejects every later submit, so the next batch must open a new one.
    else closeNative();
}
// Answers the active batch without values. received is the time of the message of the unit that ended it; a
// batch that no message ended has none.
void AddressWorker::local(ipc::Outcome outcome,uint16_t code,int64_t status,int64_t index,const ReceiveTime& received)
{
    require(activeBatch && !resultReady);
    std::vector<ipc::Result> results; results.reserve(commands.size());
    for(auto& command:commands) {
        std::vector<uint8_t>().swap(command.value);
        ipc::Result result; result.id=command.id; result.outcome=outcome; result.nativeOutcome=code;
        result.errorStatus=status; result.errorIndex=index;
        results.push_back(std::move(result));
    }
    resultFrame=ipc::encodeResults(results,received); resultReady=true;
}
// Answers the active batch unsent with the engine IDs of the endpoint in the first result.
void AddressWorker::engineChanged()
{
    require(activeBatch && !resultReady);
    const auto& ids=replaced.at(activeEndpoint);
    std::vector<ipc::Result> results; results.reserve(commands.size());
    for(auto& command:commands) {
        std::vector<uint8_t>().swap(command.value);
        ipc::Result result; result.id=command.id; result.outcome=ipc::Outcome::NativeFailure;
        result.nativeOutcome=ipc::NativeEngineChanged;
        if(results.empty() && ids.first.size()<=32 && ids.second.size()<=32) {
            result.value.push_back(uint8_t(ids.first.size()));
            result.value.insert(result.value.end(),ids.first.begin(),ids.first.end());
            result.value.push_back(uint8_t(ids.second.size()));
            result.value.insert(result.value.end(),ids.second.begin(),ids.second.end());
        }
        results.push_back(std::move(result));
    }
    resultFrame=ipc::encodeResults(results); resultReady=true;
}
void AddressWorker::completion(NativeResult result)
{
    require(activeBatch && !resultReady);
    const auto code=nativeCode(result.outcome);
    auto& peer=peers[activeEndpoint];
    if(result.outcome==NativeOutcome::Timeout)++peer.failures;
    else if(result.outcome==NativeOutcome::Complete || result.outcome==NativeOutcome::ProtocolFailure)peer=Peer();
    if(result.outcome!=NativeOutcome::Complete || closing || nowUs()>=deadline) {
        // A batch that the stop of the worker ends takes no time of a message.
        local(closing ? ipc::Outcome::Stopping:nowUs()>=deadline ? ipc::Outcome::Deadline:ipc::Outcome::NativeFailure,code,result.errorStatus,result.errorIndex,
              closing ? ReceiveTime():result.received);
        return;
    }
    require(result.variables.size()==commands.size());
    std::vector<ipc::Result> results; results.reserve(commands.size());
    for(size_t i=0;i<commands.size();++i) {
        const auto& spec=definitions.at(commands[i].definition)->definition();
        ipc::Result value; value.id=commands[i].id; value.outcome=ipc::Outcome::Complete; value.nativeOutcome=code;
        value.errorStatus=result.errorStatus; value.errorIndex=result.errorIndex;
        value.unitMessageSize=sessions.at(activeEndpoint)->identity().unitMessageSize;
        auto bytes=ipc::encodeValue(result.variables[i].value);
        ipc::Writer encoded(ipc::size(ipc::responseBytes(spec)),ipc::size(ipc::add(4,ipc::add(ipc::multiply(result.variables[i].oid.size(),4),bytes.size()))));
        encoded.oid(result.variables[i].oid); encoded.raw(bytes.data(),bytes.size());
        value.value=encoded.finish(); results.push_back(std::move(value));
    }
    resultFrame=ipc::encodeResults(results,result.received); resultReady=true;
}
void AddressWorker::batch()
{
    require(activeBatch && !commands.empty()); deadline=commands.front().deadline;
    if(closing || nowUs()>=deadline) { local(closing ? ipc::Outcome::Stopping:ipc::Outcome::Deadline); return; }
    const auto binding=definitions.at(commands.front().definition);
    std::shared_ptr<Native> session;
    activeEndpoint=binding->endpoint().id;
    try {
        auto found=sessions.find(binding->endpoint().id);
        repliesBefore=found==sessions.end() ? 0:found->second->replies();
        // An SNMPv3 session whose requests keep ending without a reply starts again from nothing: the session is
        // closed and the remembered engine time dropped, so the next request asks the unit for its engine ID
        // and its time again.
        auto& peer=peers[activeEndpoint];
        if(found!=sessions.end() && binding->profile().version==Version::V3 && peer.failures>=RestartFailures &&
           nowUs()>=peer.nextAt) {
            const auto engine=found->second->identity().securityEngineId;
            found->second->close(); sessions.erase(found); found=sessions.end();
            native->forgetEngineTime(engine);
            peer.nextAt=ipc::add(nowUs(),peer.intervalUs);
            // std::min takes its arguments by reference, and a static constexpr member bound to a reference
            // needs a definition outside the class in C++14 (the default of gcc 8); a copy of the value needs none.
            peer.intervalUs=std::min<uint64_t>(peer.intervalUs*2,uint64_t(LastRestartUs));
            // A profile that names its engine ID never discovers another one by opening a session, so the unit
            // is asked here.
            if(!binding->profile().securityEngineId.empty() && !replaced.count(activeEndpoint)) {
                try {
                    const auto asked=native->discoverEngine(binding->profile(),binding->endpoint(),waitBound());
                    if(asked!=binding->profile().securityEngineId)
                        replaced[activeEndpoint]=std::make_pair(binding->profile().securityEngineId,asked);
                } catch(const NativeError&) {}
                events();
            }
        }
        if(found==sessions.end()) {
            // Localized keys hold for one engine ID, and opening a session sends a request, so the unit is asked
            // for its engine ID first and no session is opened under keys made for another one.
            const auto& keyEngine=binding->profile().keyEngineId;
            if(!keyEngine.empty() && !replaced.count(activeEndpoint)) {
                const auto asked=native->discoverEngine(binding->profile(),binding->endpoint(),waitBound());
                events();
                if(asked!=keyEngine)replaced[activeEndpoint]=std::make_pair(keyEngine,asked);
            }
            if(replaced.count(activeEndpoint) && (!binding->profile().securityEngineId.empty() || !keyEngine.empty())) { engineChanged(); return; }
            session=native->open(binding->profile(),binding->endpoint(),config->capabilities,waitBound());
            sessions.emplace(binding->endpoint().id,session); repliesBefore=0;
            if(binding->profile().version==Version::V3) {
                const auto& engine=session->identity().securityEngineId;
                const auto first=engines.find(activeEndpoint);
                if(first==engines.end())engines[activeEndpoint]=engine;
                else if(first->second!=engine && !replaced.count(activeEndpoint))
                    replaced[activeEndpoint]=std::make_pair(first->second,engine);
            }
        } else session=found->second;
        if(replaced.count(activeEndpoint)) {
            bool allowed=binding->verifiable();
            for(const auto& command:commands) {
                const auto& spec=definitions.at(command.definition)->definition();
                allowed=allowed && spec.systemInfo && command.operation==Operation::Get;
            }
            if(!allowed) { engineChanged(); return; }
        }
        events();
        // Open may block in discovery. Service actual queued Close before any submit.
        input(nowUs());
        if(closing || nowUs()>=deadline) { if(!resultReady)local(closing ? ipc::Outcome::Stopping:ipc::Outcome::Deadline); return; }
        std::vector<std::shared_ptr<const Binding>> bindings; bindings.reserve(commands.size());
        std::vector<Value> payload; if(binding->definition().operation==Operation::Set)payload.reserve(commands.size());
        for(auto& command:commands) {
            const auto current=definitions.at(command.definition); bindings.push_back(current);
            if(command.operation==Operation::Set) { ipc::Reader reader(command.value); payload.push_back(ipc::decodeValue(reader,current->definition(),true)); reader.end(); }
            std::vector<uint8_t>().swap(command.value);
        }
        session->submit(bindings,payload,[this](NativeResult result){completion(std::move(result));});
        events();
    } catch(const NativeError& error) {
        if(error.outcome()==NativeOutcome::Timeout)++peers[activeEndpoint].failures;
        if(!resultReady)local(ipc::Outcome::NativeFailure,nativeCode(error.outcome()));
    }
}
void AddressWorker::input(uint64_t now)
{
    size_t quota=ipc::IoBytes; unsigned frames=0;
    while(quota && frames<ipc::IoFrames) {
        if(!reading) {
            if(!channel.readHeader(quota,now,incoming))return;
            if(incoming.sequence>received)require(incoming.sequence==ipc::add(received,1));
            keep=incoming.sequence>received;
            if(keep)received=incoming.sequence;
            if(initialized)keep=keep && incoming.activation==identity.activation && incoming.epoch==identity.epoch &&
                                      incoming.address==identity.address && incoming.revision==identity.revision;
            else require(keep && incoming.kind==ipc::Kind::Bootstrap);
            if(initialized && incoming.kind==ipc::Kind::Batch && incoming.batch<=lastBatch)keep=false;
            streaming=keep && incoming.kind==ipc::Kind::Batch;
            if(keep) {
                if(!initialized)require(incoming.kind==ipc::Kind::Bootstrap);
                else require(incoming.kind==ipc::Kind::Batch || incoming.kind==ipc::Kind::Close);
            }
            if(streaming) { require(!activeBatch && !closing && incoming.batch>lastBatch); decoder->begin(channel,incoming.length,&admissions); }
            else channel.acceptBody(keep);
            reading=true;
        }
        if(streaming) {
            try { if(!decoder->read(channel,quota,commands))return; }
            catch(const ipc::StaleIdentity&) { decoder->discard(); streaming=false; keep=false; continue; }
            for(const auto& command:commands)admissions.take(command.id.admission);
            activeBatch=lastBatch=incoming.batch;
            retired.clear(); retired.reserve(commands.size()); for(const auto& command:commands)retired.push_back(command.id);
            reading=false; ++frames; batch();
        } else {
            std::vector<uint8_t> body; if(!channel.readBody(quota,body))return;
            reading=false; ++frames; if(!keep)continue;
            if(incoming.kind==ipc::Kind::Bootstrap) {
                faultCategory=1;
                identity=incoming; std::map<uint64_t,std::string> ids; config=ipc::decodeBootstrap(body,&ids);
                std::vector<uint8_t>().swap(body); require(!config->endpoints.empty());
                const auto key=ipc::addressKey(config->endpoints.begin()->second.address);
                for(const auto& e:config->endpoints)require(ipc::addressKey(e.second.address)==key);
                const auto capabilities=nativeCapabilities(); require(ipc::sameCapabilities(config->capabilities,capabilities));
                for(const auto& id:ids)definitions.emplace(id.first,std::make_shared<Binding>(config,config->bindings.at(id.second)));
                decoder.reset(new ipc::BatchReader(definitions)); faultCategory=3; native.reset(new Worker(true)); events();
                faultCategory=5;
                ipc::Ready ready; ready.capabilities=capabilities; ready.executable=ipc::digest("/proc/self/exe"); ready.libraries=ipc::loadedLibraries();
                queue(ipc::Kind::Ready,0,ipc::encodeReady(ready)); initialized=true; faultCategory=2;
            } else {
                closing=true; closeNative();
            }
        }
    }
}
// True when a frame was queued, bytes were written or the batch state was released, so the caller
// enters again: Result, Retired and Closed follow one another without waiting for another event.
bool AddressWorker::output()
{
    bool progress=false; const auto before=channel.bytesSent();
    if(!channel.writing()) {
        if(resultReady && !resultSent) { queue(ipc::Kind::Result,activeBatch,std::move(resultFrame)); resultSent=true; progress=true; }
        else if(resultSent && !retiredSent) {
            std::vector<ipc::Command>().swap(commands);
            queue(ipc::Kind::Retired,activeBatch,ipc::encodeRetired(retired)); retiredSent=true; progress=true;
        }
        if(closing && !activeBatch && !channel.writing() && !closedSent) { queue(ipc::Kind::Closed,0); closedSent=true; progress=true; }
    }
    size_t quota=ipc::IoBytes; channel.write(quota);
    if(retiredSent && !channel.writing()) {
        std::vector<ipc::Identity>().swap(retired); activeBatch=deadline=0;
        resultReady=resultSent=retiredSent=false; progress=true;
    }
    return progress || channel.bytesSent()!=before;
}
// Absolute time of the earliest duty that has no readiness source; UINT64_MAX when none.
uint64_t AddressWorker::nextTimer() const
{
    uint64_t timer=UINT64_MAX;
    if(!initialized)timer=ipc::add(startedAt,5000000);
    if(channel.partial())timer=std::min(timer,ipc::add(channel.partialOrigin(),initialized ? 1000000u:5000000u));
    if(activeBatch && !resultReady)timer=std::min(timer,deadline);
    if(idleReportAt!=UINT64_MAX)timer=std::min(timer,idleReportAt);
    return timer;
}
int AddressWorker::run()
{
    const auto origin=nowUs(); startedAt=origin;
    try {
        for(;;) {
            const auto now=nowUs();
            require(initialized || now-origin<5000000);
            if(channel.partial())require(now-channel.partialOrigin()<(initialized ? 1000000u:5000000u));
            input(now);
            if(native) {
                if(activeBatch && !resultReady && (closing || nowUs()>=deadline)) {
                    if(closing)closeNative();
                    else endAtDeadline();
                    if(!resultReady)local(closing ? ipc::Outcome::Stopping:ipc::Outcome::Deadline);
                }
                events();
            }
            while(output()) {}
            ++iterations;
            if(initialized && !readyCounted) { readyCounted=true; count("ready"); }
            if(initialized && !closing && !activeBatch) {
                const auto idleNow=nowUs();
                if(idleReportAt==UINT64_MAX)idleReportAt=ipc::add(idleNow,10000000);
                else if(idleNow>=idleReportAt) { count("idle"); idleReportAt=ipc::add(idleNow,10000000); }
            } else idleReportAt=UINT64_MAX;
            if(closedSent && !channel.writing()) { count("exit"); return 0; }
            // Sleep until the channel or a library socket is ready, a library timer is due, or the worker's
            // own earliest duty (bootstrap, partial-frame limit, batch deadline, idle count line) is due.
            const auto timer=nextTimer(),after=nowUs();
            if(native) {
                native->service(timer==UINT64_MAX ? UINT64_MAX:timer>after ? timer-after:0,
                                channel.descriptor(),channel.writing());
                events();
            } else {
                pollfd fd{channel.descriptor(),short(POLLIN|(channel.writing() ? POLLOUT:0)),0};
                poll(&fd,1,timer==UINT64_MAX ? -1:timer>after ? int((timer-after+999)/1000):0);
            }
        }
    } catch(...) {
        uint32_t detail=0;
        try { throw; }
        catch(const std::bad_alloc&) { faultCategory=4; }
        catch(const std::system_error& error) { if(error.code().value()>0)detail=uint32_t(error.code().value()); }
        catch(...) {}
        if(native) { closing=true; closeNative(); }
        count("exit");
        if(identity.activation && !channel.writing()) {
            ipc::Writer fault(8,8); fault.u32(faultCategory); fault.u32(detail);
            try { queue(ipc::Kind::Fault,0,fault.finish()); size_t quota=ipc::IoBytes; channel.write(quota); } catch(...) {}
        }
        return 1;
    }
}
}
int main(int argc,char** argv)
{
    if(argc!=2 || std::string(argv[1])!="--ipc-fd=3")return 2;
    try { return AddressWorker(3).run(); } catch(...) { return 1; }
}
