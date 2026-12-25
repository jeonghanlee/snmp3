#include "Scheduler.h"
#include <cstdio>
#include <algorithm>
#include <functional>
#include <thread>
#include <utility>
#include <vector>
#include <string>

using namespace snmp3;
namespace {
unsigned checks=0;
void check(bool value) { ++checks; if(!value)throw std::runtime_error("scheduler assertion failed"); }
void rejects(const std::function<void()>& f) { bool failed=false; try { f(); } catch(const std::exception&) { failed=true; } check(failed); }
std::shared_ptr<const Configuration> configuration(unsigned reads=3)
{
    auto c=std::make_shared<Configuration>(); Profile p; p.id="Default"; p.community={'f'}; p.maxVarbinds=1024; c->profiles[p.id]=p;
    Endpoint e; e.id="Main"; e.profile=p.id; e.address="127.0.0.1"; c->endpoints[e.id]=e;
    e.id="Peer"; e.address="127.0.0.2"; c->endpoints[e.id]=e;
    for(unsigned i=0;i<reads;++i) {
        BindingDefinition b; b.id="Read"+std::to_string(i); b.endpoint=i==2 ? "Peer":"Main"; b.oid={1,3,6,1,4,1,53864,1,0}; c->bindings[b.id]=b;
    }
    return c;
}
uint64_t handle(Scheduler& s, const std::string& id)
{ auto c=s.configuration(); return s.registerBinding(std::make_shared<const Binding>(c,c->bindings.at(id))); }
std::vector<ipc::Identity> identities(const Dispatch& d)
{ std::vector<ipc::Identity> ids; for(const auto& c:d.commands)ids.push_back(c.id); return ids; }
std::vector<ipc::Result> results(const Dispatch& d)
{
    std::vector<ipc::Result> v;
    for(const auto& c:d.commands) {
        ipc::Result r; r.id=c.id; r.outcome=ipc::Outcome::Complete; r.nativeOutcome=1;
        ipc::Writer w(ipc::DataBytes); w.oid({1,3,6,1,4,1,53864,1,0}); auto value=ipc::encodeValue(Value::integer(123)); w.raw(value.data(),value.size()); r.value=w.finish(); v.push_back(std::move(r));
    }
    return v;
}
void consume(Scheduler& s, const ipc::Identity& id, ipc::Outcome expected)
{ auto terminal=s.take(id); check(terminal.result && terminal.result->outcome==expected); s.release(terminal.id); rejects([&]{s.release(terminal.id);}); }
void jointRelease()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0"); s.limits("127.0.0.1",1,4608);
    const auto first=s.admit({a},{},1,1000).front(); auto d=s.dispatch(1,1000); check(d.commands.size()==1); s.transmitted(1,d.batch);
    // A transmitted request past its deadline is selected at once and contained one grace later.
    check(!s.expire(1,2000) && !s.expire(1,1001999) && s.expire(1,1002000)); consume(s,first,ipc::Outcome::Deadline);
    auto held=s.snapshot(1); check(held.count==1 && held.bytes==4608 && held.retirementPending==1);
    rejects([&]{s.admit({a},{},100,2001);});
    s.limits("::ffff:127.0.0.1",1,1); check(s.snapshot(1).bytes==4608);
    check(s.complete(1,d.batch,results(d),2001)); auto ids=identities(d); auto bad=ids; ++bad[0].generation;
    check(!s.retired(1,d.batch,bad)); check(s.snapshot(1).count==1);
    check(s.retired(1,d.batch,ids)); check(s.settled());
    check(!s.retired(1,d.batch,ids)); s.limits("127.0.0.1",1,4608);
    const auto second=s.admit({a},{},100,3000).front(); d=s.dispatch(1,3000); check(s.complete(1,d.batch,results(d),3001));
    check(s.retired(1,d.batch,identities(d))); check(s.snapshot(1).count==1 && s.snapshot(1).undelivered==1);
    consume(s,second,ipc::Outcome::Complete); check(s.settled());
}
void fifo()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0"),b=handle(s,"Read1"),peer=handle(s,"Read2");
    auto ab=s.admit({a,b},{},100,1000); auto d=s.dispatch(1,1000); check(d.commands.size()==2 && d.commands[0].id.binding==a && d.commands[1].id.binding==b);
    check(s.dispatch(1,1000).commands.empty()); s.transmitted(1,d.batch);
    auto response=results(d); auto bad=response; ++bad[1].id.generation; check(!s.complete(1,d.batch,std::move(bad),1001)); check(s.snapshot(1).undelivered==0);
    auto malformed=response; malformed[1].value.push_back(0); rejects([&]{s.complete(1,d.batch,std::move(malformed),1001);}); check(s.snapshot(1).undelivered==0);
    check(s.complete(1,d.batch,std::move(response),1001)); check(s.retired(1,d.batch,identities(d))); consume(s,ab[0],ipc::Outcome::Complete); consume(s,ab[1],ipc::Outcome::Complete);
    const auto a2=s.admit({a},{},100,2000).front(),b2=s.admit({b},{},100,2001).front(),p2=s.admit({peer},{},100,2000).front();
    d=s.dispatch(1,2001); check(d.commands.size()==1 && d.commands[0].id.binding==a); check(s.dispatch(2,2001).commands.size()==1);
    s.stop(); s.reaped(1); s.reaped(2); consume(s,a2,ipc::Outcome::Stopping); consume(s,b2,ipc::Outcome::Stopping); consume(s,p2,ipc::Outcome::Stopping); check(s.settled());
}
void bounds()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0"),b=handle(s,"Read1"),peer=handle(s,"Read2");
    rejects([&]{s.admit({a,peer},{},100,1);}); rejects([&]{s.admit({a,a},{},100,1);}); check(s.snapshot(1).count==0);
    s.limits("127.0.0.1",2,9215); rejects([&]{s.admit({a,b},{},100,1);}); check(s.snapshot(1).count==0 && s.snapshot(1).bytes==0);
    s.limits("127.0.0.1",2,9216); auto ids=s.admit({a,b},{},100,1); check(ids.size()==2 && s.snapshot(1).bytes==9216);
    rejects([&]{s.admit({a},{},1,1);}); rejects([&]{s.limits("127.0.0.1",0,1);}); rejects([&]{s.limits("127.0.0.1",16385,1);});
    rejects([&]{s.limits("127.0.0.1",1,67108865);}); rejects([&]{s.limits("127.0.0.99",1,1);});
    check(s.snapshot(1).countLimit==2 && s.snapshot(1).byteLimit==9216);
    s.limits("127.0.0.1",1,1); check(s.snapshot(1).count==2);
    check(!s.expire(1,100001)); consume(s,ids[0],ipc::Outcome::Deadline); consume(s,ids[1],ipc::Outcome::Deadline); check(s.settled());
    rejects([&]{s.admit({a},{},0,1);}); rejects([&]{s.admit({a},{},600001,1);}); rejects([&]{s.admit({a},{},1,UINT64_MAX);});
}
void recovery()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0"),b=handle(s,"Read1"); const auto ids=s.admit({a,b},{},100,1000);
    auto first=s.dispatch(1,1000); s.workerLost(1,ipc::Outcome::WorkerFailure); check(s.snapshot(1).undelivered==0);
    s.reaped(1); auto recovered=s.dispatch(1,1001); check(identities(first)==identities(recovered) && recovered.commands[0].deadline==101000);
    s.transmitted(1,recovered.batch); s.workerLost(1,ipc::Outcome::ChannelFailure);
    consume(s,ids[0],ipc::Outcome::ChannelFailure); check(s.snapshot(1).count==2); s.reaped(1); check(s.snapshot(1).count==1);
    consume(s,ids[1],ipc::Outcome::ChannelFailure); check(s.settled() && s.dispatch(1,1002).commands.empty());
}
void frameBounds()
{
    auto config=std::make_shared<Configuration>(*configuration());
    auto& definition=config->bindings.at("Read0"); definition.operation=Operation::Set;
    definition.valueType=ValueType::Octets; definition.capacity=1048576;
    Scheduler s(config,1,1); const auto a=handle(s,"Read0"),b=handle(s,"Read0");
    s.limits("127.0.0.1",2,ipc::MaxBytes);
    rejects([&]{s.admit({a},{Value::octets(std::vector<uint8_t>(1048577,255))},100,1000);});
    check(s.snapshot(1).count==0 && s.snapshot(1).bytes==0);
    auto payload=Value::octets(std::vector<uint8_t>(1048576,255));
    const auto ids=s.admit({a,b},{payload,payload},100,1000);
    auto first=s.dispatch(1,1000); check(first.commands.size()==1);
    check(ipc::encodeCommands(first.commands).size()==1048640 && s.snapshot(1).count==2);
    s.workerLost(1,ipc::Outcome::ChannelFailure); s.reaped(1);
    s.stop(); consume(s,ids[0],ipc::Outcome::Stopping); consume(s,ids[1],ipc::Outcome::Stopping); check(s.settled());
}
void aliasesAndRace()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0"),b=handle(s,"Read0"); check(a!=b);
    s.limits("127.0.0.1",2,9216); const auto ids=s.admit({a,b},{},100,1000); auto d=s.dispatch(1,1000); check(d.commands.size()==2 && d.commands[0].definition==d.commands[1].definition);
    check(s.complete(1,d.batch,results(d),1001)); check(s.retired(1,d.batch,identities(d))); consume(s,ids[0],ipc::Outcome::Complete); consume(s,ids[1],ipc::Outcome::Complete);
    std::thread setter([&]{for(unsigned i=0;i<100;++i)s.limits("127.0.0.1",2,9216);});
    std::thread admission([&]{for(unsigned i=0;i<100;++i) {const auto id=s.admit({a},{},1,1000).front(); s.expire(1,2000); auto v=s.take(id); if(!v.result)throw std::runtime_error("missing terminal"); s.release(v.id);}});
    setter.join(); admission.join(); check(s.settled());
}
// Count and byte limits leave headroom so only the per-handle rule decides admission: a handle whose
// previous generation is consumed and awaits only retirement admits one new generation, which queues
// behind that retirement; an unconsumed or borrowed predecessor and a third generation are rejected.
void admissionBehindRetirement()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0"),b=handle(s,"Read1"); s.limits("127.0.0.1",8,65536);
    const auto initial=s.admit({a},{},100,1000).front(); auto d=s.dispatch(1,1000); s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),1001));
    consume(s,initial,ipc::Outcome::Complete);
    const auto first=s.snapshot(1); check(first.count==1 && first.retirementPending==1);
    bool admitted=true; ipc::Identity next; try { next=s.admit({a},{},100,1002).front(); } catch(const std::exception&) { admitted=false; }
    std::printf("{\"event\":\"admission_behind_retirement\",\"admitted\":%s}\n",admitted?"true":"false");
    check(admitted);
    const auto both=s.snapshot(1);
    check(both.count==2 && both.bytes==2*first.bytes && both.retirementPending==1 && both.queued==1 &&
          both.behindRetirement==1 && both.behindAdmitted==1);
    check(s.take(initial).result==nullptr && s.take(next).result==nullptr);
    check(s.dispatch(1,1002).commands.empty());
    rejects([&]{s.admit({a},{},100,1003);});
    check(s.retired(1,d.batch,identities(d)));
    d=s.dispatch(1,1004); check(d.commands.size()==1 && d.commands[0].id.binding==a && d.commands[0].id.generation==2);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),1005)); check(s.retired(1,d.batch,identities(d)));
    consume(s,next,ipc::Outcome::Complete); check(s.settled());
    const auto other=s.admit({b},{},100,2000).front(); d=s.dispatch(1,2000); s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),2001));
    rejects([&]{s.admit({b},{},100,2002);});
    auto borrowed=s.take(other); check(borrowed.result!=nullptr && borrowed.sent); rejects([&]{s.admit({b},{},100,2003);});
    s.release(borrowed.id); check(s.retired(1,d.batch,identities(d))); check(s.settled());
}
// A member answered before its deadline is not contained until its Retired frame is still missing
// one grace interval after the deadline; a transmitted member unanswered at the deadline is selected
// Deadline at once and gets the same grace; a member no byte of which left is contained at the deadline.
void containmentGrace()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0");
    const auto id=s.admit({a},{},100,1000).front(); auto d=s.dispatch(1,1000); s.transmitted(1,d.batch);
    check(s.complete(1,d.batch,results(d),100999));
    check(!s.expire(1,101000) && !s.expire(1,1100999) && s.expire(1,1101000));
    check(s.retired(1,d.batch,identities(d))); consume(s,id,ipc::Outcome::Complete); check(s.settled());
    const auto late=s.admit({a},{},100,2000000).front(); d=s.dispatch(1,2000000); s.transmitted(1,d.batch);
    check(!s.expire(1,2100000)); consume(s,late,ipc::Outcome::Deadline);
    check(s.complete(1,d.batch,results(d),2100001));
    check(!s.expire(1,3099999) && s.expire(1,3100000));
    check(s.retired(1,d.batch,identities(d))); check(s.settled());
    const auto retiredInTime=s.admit({a},{},100,4000000).front(); d=s.dispatch(1,4000000); s.transmitted(1,d.batch);
    check(!s.expire(1,4100000)); check(s.retired(1,d.batch,identities(d))); check(!s.expire(1,5100000));
    consume(s,retiredInTime,ipc::Outcome::Deadline); check(s.settled());
    const auto unsent=s.admit({a},{},100,6000000).front(); d=s.dispatch(1,6000000);
    check(s.expire(1,6100000)); s.reaped(1); consume(s,unsent,ipc::Outcome::Deadline); check(s.settled());
}
// With a consumed, retirement-pending predecessor and a queued successor on one handle, expire, stop
// and reaped must each act on the right generation: the successor expires or stops as never-sent work
// while the predecessor still waits for retirement, and a reap retires only the predecessor.
struct TwoGenerations {
    Scheduler s{configuration(),1,1}; uint64_t a=0; ipc::Identity first,second; Dispatch d;
    TwoGenerations(unsigned successorBudgetMs) {
        a=handle(s,"Read0"); s.limits("127.0.0.1",8,65536);
        first=s.admit({a},{},100,1000).front(); d=s.dispatch(1,1000); s.transmitted(1,d.batch);
        check(s.complete(1,d.batch,results(d),1001)); consume(s,first,ipc::Outcome::Complete);
        second=s.admit({a},{},successorBudgetMs,1002).front();
        const auto q=s.snapshot(1); check(q.count==2 && q.retirementPending==1 && q.queued==1);
    }
};
void twoGenerationLifecycle()
{
    {
        TwoGenerations t(1);
        check(!t.s.expire(1,2002));
        auto q=t.s.snapshot(1); check(q.retirementPending==1 && q.undelivered==1 && q.queued==0 && q.behindNeverSent==1);
        auto view=t.s.take(t.second); check(view.result && view.result->outcome==ipc::Outcome::Deadline && !view.sent);
        t.s.release(view.id); check(t.s.snapshot(1).count==1 && t.s.dispatch(1,2003).commands.empty());
        check(t.s.retired(1,t.d.batch,identities(t.d))); check(t.s.settled());
    }
    {
        TwoGenerations t(5000);
        t.s.stop();
        auto view=t.s.take(t.second); check(view.result && view.result->outcome==ipc::Outcome::Stopping && !view.sent);
        t.s.release(view.id); check(t.s.snapshot(1).count==1 && t.s.snapshot(1).retirementPending==1);
        t.s.reaped(1); check(t.s.settled());
    }
    {
        TwoGenerations t(5000);
        t.s.reaped(1);
        auto q=t.s.snapshot(1); check(q.count==1 && q.queued==1 && q.retirementPending==0);
        auto d=t.s.dispatch(1,1003); check(d.commands.size()==1 && d.commands[0].id==t.second);
        t.s.transmitted(1,d.batch); check(t.s.complete(1,d.batch,results(d),1004)); check(t.s.retired(1,d.batch,identities(d)));
        consume(t.s,t.second,ipc::Outcome::Complete); check(t.s.settled());
    }
}
// A Retired frame carrying the queued successor's identity, presented while the predecessor's batch
// is still active, must be rejected: validation is membership in the active batch, not presence in
// generation storage. The real frame then retires only the predecessor.
void forgedRetirement()
{
    TwoGenerations t(5000);
    check(!t.s.retired(1,t.d.batch,{t.second}));
    auto q=t.s.snapshot(1); check(q.count==2 && q.retirementPending==1 && q.queued==1 && t.s.dispatch(1,1003).commands.empty());
    check(t.s.retired(1,t.d.batch,identities(t.d)));
    auto d=t.s.dispatch(1,1004); check(d.commands.size()==1 && d.commands[0].id==t.second);
    t.s.transmitted(1,d.batch); check(t.s.complete(1,d.batch,results(d),1005)); check(t.s.retired(1,d.batch,identities(d)));
    consume(t.s,t.second,ipc::Outcome::Complete); check(t.s.settled());
}
// Containment grace applies to a member answered Complete or NativeFailure before its deadline; a result that
// arrives after the deadline is selected Deadline and its worker is contained without any grace.
void graceOutcomes()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0");
    const auto answered=s.admit({a},{},100,1000).front(); auto d=s.dispatch(1,1000); s.transmitted(1,d.batch);
    auto failure=results(d); failure[0].outcome=ipc::Outcome::NativeFailure; failure[0].nativeOutcome=2; failure[0].value.clear();
    check(s.complete(1,d.batch,failure,100999));
    check(!s.expire(1,101000) && !s.expire(1,1100999) && s.expire(1,1101000));
    check(s.retired(1,d.batch,identities(d))); consume(s,answered,ipc::Outcome::NativeFailure); check(s.settled());
    const auto late=s.admit({a},{},100,2000000).front(); d=s.dispatch(1,2000000); s.transmitted(1,d.batch);
    check(s.complete(1,d.batch,results(d),2100000) && !s.expire(1,2100000) && !s.expire(1,3099999) && s.expire(1,3100000));
    check(s.retired(1,d.batch,identities(d))); consume(s,late,ipc::Outcome::Deadline); check(s.settled());
}
// Only members answered Complete or NativeFailure, or selected Deadline after transmission, receive the grace; a member selected ChannelFailure,
// WorkerFailure or Stopping is contained as soon as its deadline is reached.
void graceExclusion()
{
    const ipc::Outcome reasons[]={ipc::Outcome::ChannelFailure,ipc::Outcome::WorkerFailure,ipc::Outcome::Stopping};
    for(const auto reason:reasons) {
        Scheduler s(configuration(),1,1); auto a=handle(s,"Read0");
        const auto id=s.admit({a},{},100,1000).front(); auto d=s.dispatch(1,1000); s.transmitted(1,d.batch);
        if(reason==ipc::Outcome::Stopping)s.stop(); else s.workerLost(1,reason);
        check(!s.expire(1,100999) && s.expire(1,101000));
        check(s.retired(1,d.batch,identities(d))); consume(s,id,reason); check(s.settled());
    }
}
// The never-sent counters follow only generations admitted behind a retirement: a first-generation request
// that expires in the queue is not counted, and the same expiry behind a predecessor is.
void behindClassification()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0"),b=handle(s,"Read1"); s.limits("127.0.0.1",8,65536);
    const auto plain=s.admit({b},{},1,1000).front();
    auto q=s.snapshot(1); check(q.behindAdmitted==0 && q.behindRetirement==0 && q.behindNeverSent==0);
    check(!s.expire(1,2000));
    q=s.snapshot(1); check(q.behindAdmitted==0 && q.behindRetirement==0 && q.behindNeverSent==0);
    consume(s,plain,ipc::Outcome::Deadline);
    const auto first=s.admit({a},{},100,3000).front(); auto d=s.dispatch(1,3000); s.transmitted(1,d.batch);
    check(s.complete(1,d.batch,results(d),3001)); consume(s,first,ipc::Outcome::Complete);
    const auto second=s.admit({a},{},1,3002).front();
    q=s.snapshot(1); check(q.behindAdmitted==1 && q.behindRetirement==1 && q.behindNeverSent==0);
    check(!s.expire(1,4002));
    q=s.snapshot(1); check(q.behindAdmitted==1 && q.behindNeverSent==1);
    check(s.retired(1,d.batch,identities(d))); consume(s,second,ipc::Outcome::Deadline); check(s.settled());
}
// A terminal is borrowed only by the exact identity that was issued, including its admission number.
void takeIdentity()
{
    Scheduler s(configuration(),1,1); auto a=handle(s,"Read0");
    const auto id=s.admit({a},{},100,1000).front(); auto d=s.dispatch(1,1000); s.transmitted(1,d.batch);
    check(s.complete(1,d.batch,results(d),1001));
    auto foreign=id; foreign.admission+=100; check(s.take(foreign).result==nullptr);
    auto next=id; next.generation+=1; check(s.take(next).result==nullptr);
    consume(s,id,ipc::Outcome::Complete); check(s.retired(1,d.batch,identities(d))); check(s.settled());
}
// Admission statistics: a burst is a run of admission calls less than 5 ms apart; a refused call and the
// other address do not disturb the counters of an address.
void admissionBursts()
{
    Scheduler s(configuration(8),1,1); std::vector<uint64_t> h;
    for(unsigned i=0;i<8;++i)h.push_back(handle(s,"Read"+std::to_string(i)));
    auto before=s.snapshot(1); check(before.admissions==0 && before.bursts==0 && before.burstSpanMaxUs==0 && before.burstGapMaxUs==0);
    s.admit({h[0]},{},100,1000); s.admit({h[1]},{},100,2000);
    auto r=s.snapshot(1); check(r.admissions==2 && r.bursts==1 && r.burstSpanMaxUs==1000 && r.burstGapMaxUs==1000);
    // A call exactly 5000 us after the previous one starts a new burst.
    s.admit({h[3]},{},100,7000);
    r=s.snapshot(1); check(r.admissions==3 && r.bursts==2 && r.burstSpanMaxUs==1000 && r.burstGapMaxUs==1000);
    // The span runs from the first call of the burst and the gap is the largest one, not the last.
    s.admit({h[4]},{},100,7300); s.admit({h[5]},{},100,9800); s.admit({h[6]},{},100,9900);
    r=s.snapshot(1); check(r.admissions==6 && r.bursts==2 && r.burstSpanMaxUs==2900 && r.burstGapMaxUs==2500);
    s.admit({h[7]},{},100,20000);
    r=s.snapshot(1); check(r.admissions==7 && r.bursts==3 && r.burstSpanMaxUs==2900 && r.burstGapMaxUs==2500);
    rejects([&]{s.admit({h[0]},{},100,20100);});
    r=s.snapshot(1); check(r.admissions==7 && r.bursts==3);
    s.admit({h[2]},{},100,1000);
    const auto peer=s.snapshot(2); check(peer.admissions==1 && peer.bursts==1 && peer.burstSpanMaxUs==0 && peer.burstGapMaxUs==0);
    r=s.snapshot(1); check(r.admissions==7);
}
}
std::shared_ptr<const Configuration> groupConfiguration(unsigned maxVarbinds=1024)
{
    auto c=std::make_shared<Configuration>(); Profile p; p.id="Default"; p.community={'f'}; p.maxVarbinds=maxVarbinds; c->profiles[p.id]=p;
    Endpoint e; e.id="Main"; e.profile=p.id; e.address="127.0.0.1"; c->endpoints[e.id]=e;
    const auto add=[&](const std::string& id, const std::string& group, ValueType type=ValueType::Integer, size_t capacity=1) {
        BindingDefinition b; b.id=id; b.endpoint="Main"; b.group=group; b.valueType=type; b.capacity=capacity;
        b.oid={1,3,6,1,4,1,53864,1,0}; c->bindings[id]=b;
    };
    for(unsigned i=0;i<3;++i)add("Ga"+std::to_string(i),"Ga");
    for(unsigned i=0;i<2;++i)add("Hb"+std::to_string(i),"Hb");
    for(unsigned i=0;i<6;++i)add("Gc"+std::to_string(i),"Gc");
    for(unsigned i=0;i<3;++i)add("Big"+std::to_string(i),"Big",ValueType::Octets,800000);
    add("Solo","Solo"); add("U0",""); add("U1","");
    return c;
}
uint64_t groupHandle(Scheduler& s, const std::string& id)
{ auto c=s.configuration(); return s.registerBinding(std::make_shared<const Binding>(c,c->bindings.at(id))); }
// Member of a declared group: the earliest deadline is the one of the request, other groups and ungrouped
// bindings do not join, and ungrouped bindings with equal deadlines still do.
void groupBatches()
{
    Scheduler s(groupConfiguration(),1,1);
    const auto g0=groupHandle(s,"Ga0"),g1=groupHandle(s,"Ga1"),g2=groupHandle(s,"Ga2"),h0=groupHandle(s,"Hb0"),h1=groupHandle(s,"Hb1");
    const auto u0=groupHandle(s,"U0"),u1=groupHandle(s,"U1");
    s.admit({g0},{},100,1000); s.admit({g1},{},200,1100); s.admit({g2},{},300,1200);
    auto d=s.dispatch(1,1200); check(d.commands.size()==3);
    for(const auto& c:d.commands)check(c.deadline==101000);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),1300)); check(s.retired(1,d.batch,identities(d)));
    for(const auto& c:d.commands)consume(s,c.id,ipc::Outcome::Complete);
    // Another group ends the batch, and does not join even with an equal deadline.
    s.admit({g0},{},100,2000); s.admit({g1},{},100,2000); s.admit({g2},{},100,2000); s.admit({h0},{},100,2000); s.admit({h1},{},100,2000);
    d=s.dispatch(1,2000); check(d.commands.size()==3 && d.commands[0].id.binding==g0 && d.commands[2].id.binding==g2);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),2100)); check(s.retired(1,d.batch,identities(d)));
    for(const auto& c:d.commands)consume(s,c.id,ipc::Outcome::Complete);
    d=s.dispatch(1,2100); check(d.commands.size()==2 && d.commands[0].id.binding==h0 && d.commands[1].id.binding==h1);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),2200)); check(s.retired(1,d.batch,identities(d)));
    for(const auto& c:d.commands)consume(s,c.id,ipc::Outcome::Complete);
    // Ungrouped bindings with equal deadlines coalesce; unequal ones and a group member do not.
    s.admit({u0},{},100,3000); s.admit({u1},{},100,3000);
    d=s.dispatch(1,3000); check(d.commands.size()==2);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),3100)); check(s.retired(1,d.batch,identities(d)));
    for(const auto& c:d.commands)consume(s,c.id,ipc::Outcome::Complete);
    s.admit({u0},{},100,4000); s.admit({u1},{},200,4000);
    d=s.dispatch(1,4000); check(d.commands.size()==1 && d.commands[0].deadline==104000);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),4100)); check(s.retired(1,d.batch,identities(d)));
    consume(s,d.commands[0].id,ipc::Outcome::Complete);
    s.admit({g0},{},100,5000); // ungrouped u1 (deadline 204000) is first and a group member never joins it
    d=s.dispatch(1,5000); check(d.commands.size()==1 && d.commands[0].id.binding==u1);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),5100)); check(s.retired(1,d.batch,identities(d)));
    consume(s,d.commands[0].id,ipc::Outcome::Complete);
    // A group of one counts as ungrouped: it coalesces with an ungrouped binding of an equal deadline.
    d=s.dispatch(1,6000); check(d.commands.size()==1 && d.commands[0].id.binding==g0);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),6100)); check(s.retired(1,d.batch,identities(d)));
    consume(s,d.commands[0].id,ipc::Outcome::Complete);
    const auto solo=groupHandle(s,"Solo");
    s.admit({solo},{},100,7000); s.admit({u0},{},100,7000);
    d=s.dispatch(1,7000); check(d.commands.size()==2 && d.commands[0].id.binding==solo && d.commands[1].id.binding==u0);
}
// The hold: whole group, quiet gap, hold bound, group of one, put back after a worker loss, other groups.
void groupHold()
{
    Scheduler s(groupConfiguration(),1,1);
    const auto g0=groupHandle(s,"Ga0"),g1=groupHandle(s,"Ga1"),g2=groupHandle(s,"Ga2"),h0=groupHandle(s,"Hb0"),solo=groupHandle(s,"Solo");
    check(s.holdRelease(1)==0);
    s.admit({solo},{},100,1000); check(s.holdRelease(1)==0); auto d=s.dispatch(1,1000); check(d.commands.size()==1);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),1001)); check(s.retired(1,d.batch,identities(d))); consume(s,d.commands[0].id,ipc::Outcome::Complete);
    // Quiet gap: nothing arrives after the first member.
    s.admit({g0},{},100,10000); check(s.holdRelease(1)==10500);
    check(s.dispatch(1,10499).commands.empty()); d=s.dispatch(1,10500); check(d.commands.size()==1);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),10600)); check(s.retired(1,d.batch,identities(d))); consume(s,d.commands[0].id,ipc::Outcome::Complete);
    // An arrival moves the release; the whole group leaves at once.
    s.admit({g0},{},100,20000); s.admit({g1},{},100,20400); check(s.holdRelease(1)==20900);
    check(s.dispatch(1,20800).commands.empty());
    s.admit({g2},{},100,20800); check(s.holdRelease(1)==0); d=s.dispatch(1,20800); check(d.commands.size()==3);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),20900)); check(s.retired(1,d.batch,identities(d)));
    for(const auto& c:d.commands)consume(s,c.id,ipc::Outcome::Complete);
    // Another group's request ends the run and does not extend the hold of the front.
    s.admit({g0},{},100,30000); s.admit({h0},{},100,30300);
    check(s.holdRelease(1)==30500); d=s.dispatch(1,30500); check(d.commands.size()==1 && d.commands[0].id.binding==g0);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),30600)); check(s.retired(1,d.batch,identities(d))); consume(s,d.commands[0].id,ipc::Outcome::Complete);
    // The member h0 alone is a partial group of two: held from its own admission.
    check(s.holdRelease(1)==30800); d=s.dispatch(1,30800); check(d.commands.size()==1 && d.commands[0].id.binding==h0);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),30900)); check(s.retired(1,d.batch,identities(d))); consume(s,d.commands[0].id,ipc::Outcome::Complete);
    // Put back after a worker loss: no new hold.
    s.admit({g0},{},100,40000); d=s.dispatch(1,40500); check(d.commands.size()==1);
    s.workerLost(1,ipc::Outcome::WorkerFailure); s.reaped(1);
    check(s.holdRelease(1)==0); d=s.dispatch(1,40501); check(d.commands.size()==1 && d.commands[0].id.binding==g0);
}
// The bound: a group that keeps receiving members leaves at the hold bound after its first admission.
void groupHoldBound()
{
    Scheduler s(groupConfiguration(),1,1); std::vector<uint64_t> c;
    for(unsigned i=0;i<6;++i)c.push_back(groupHandle(s,"Gc"+std::to_string(i)));
    for(unsigned i=0;i<5;++i)s.admit({c[i]},{},100,1000+400*i);
    // The newest arrival at 2600 would release at 3100; the bound of the first (1000+2000) is earlier.
    check(s.holdRelease(1)==3000); check(s.dispatch(1,2999).commands.empty());
    auto d=s.dispatch(1,3000); check(d.commands.size()==5);
}
// Caps: maxVarbinds, the response frame and several records of one binding.
void groupCaps()
{
    Scheduler s(groupConfiguration(2),1,1);
    const auto g0=groupHandle(s,"Ga0"),g1=groupHandle(s,"Ga1"),g2=groupHandle(s,"Ga2");
    s.admit({g0},{},100,1000); s.admit({g1},{},100,1000); s.admit({g2},{},100,1000);
    auto d=s.dispatch(1,1000); check(d.commands.size()==2);
    s.transmitted(1,d.batch); check(s.complete(1,d.batch,results(d),1100)); check(s.retired(1,d.batch,identities(d)));
    for(const auto& c:d.commands)consume(s,c.id,ipc::Outcome::Complete);
    // The remainder is a partial group whose bound has passed: it leaves without a new wait.
    d=s.dispatch(1,4000); check(d.commands.size()==1 && d.commands[0].id.binding==g2);
    Scheduler frame(groupConfiguration(),1,1); frame.limits("127.0.0.1",16,ipc::MaxBytes);
    const auto b0=groupHandle(frame,"Big0"),b1=groupHandle(frame,"Big1"),b2=groupHandle(frame,"Big2");
    frame.admit({b0},{},100,1000); frame.admit({b1},{},100,1000); frame.admit({b2},{},100,1000);
    d=frame.dispatch(1,1000); check(d.commands.size()==2);
    // Two records of one binding do not make a whole group of three.
    Scheduler twice(groupConfiguration(),1,1);
    const auto r0=groupHandle(twice,"Ga0"),r0b=groupHandle(twice,"Ga0"),r1=groupHandle(twice,"Ga1");
    twice.admit({r0},{},100,1000); twice.admit({r0b},{},100,1000); twice.admit({r1},{},100,1000);
    check(twice.holdRelease(1)==1500); check(twice.dispatch(1,1000).commands.empty());
    check(twice.dispatch(1,1500).commands.size()==3);
}
// A member past its deadline is expired alone before dispatch and the others leave together; a result after
// the earliest deadline gives every member the same outcome.
void groupExpiry()
{
    Scheduler s(groupConfiguration(),1,1);
    const auto g0=groupHandle(s,"Ga0"),g1=groupHandle(s,"Ga1"),g2=groupHandle(s,"Ga2");
    const auto first=s.admit({g0},{},1,1000).front(); s.admit({g1},{},100,1000); s.admit({g2},{},100,1000);
    check(!s.expire(1,2500)); consume(s,first,ipc::Outcome::Deadline);
    auto d=s.dispatch(1,2500); check(d.commands.size()==2 && d.commands[0].deadline==101000 && d.commands[1].deadline==101000);
    s.transmitted(1,d.batch);
    // A result between the earliest and a later member deadline: one deadline for the request.
    Scheduler t(groupConfiguration(),1,1);
    const auto a=groupHandle(t,"Ga0"),b=groupHandle(t,"Ga1"),c=groupHandle(t,"Ga2");
    const auto ia=t.admit({a},{},10,1000).front(),ib=t.admit({b},{},500,1000).front(),ic=t.admit({c},{},500,1000).front();
    auto e=t.dispatch(1,1000); check(e.commands.size()==3 && e.commands[1].deadline==11000);
    t.transmitted(1,e.batch); check(t.complete(1,e.batch,results(e),20000));
    consume(t,ia,ipc::Outcome::Deadline); consume(t,ib,ipc::Outcome::Deadline); consume(t,ic,ipc::Outcome::Deadline);
    check(t.retired(1,e.batch,identities(e)));
}
// A member behind the retirement of its own handle waits for it and counts in the whole-group test.
void groupBehindRetirement()
{
    Scheduler s(groupConfiguration(),1,1);
    const auto g0=groupHandle(s,"Ga0"),g1=groupHandle(s,"Ga1"),g2=groupHandle(s,"Ga2");
    s.admit({g0},{},100,1000); s.admit({g1},{},100,1000); s.admit({g2},{},100,1000);
    auto d=s.dispatch(1,1000); check(d.commands.size()==3); s.transmitted(1,d.batch);
    check(s.complete(1,d.batch,results(d),1100));
    for(const auto& c:d.commands)consume(s,c.id,ipc::Outcome::Complete);
    s.admit({g0},{},100,2000); s.admit({g1},{},100,2000); s.admit({g2},{},100,2000);
    check(s.snapshot(1).behindRetirement==3 && s.dispatch(1,2000).commands.empty());
    check(s.retired(1,d.batch,identities(d)));
    check(s.holdRelease(1)==0); auto next=s.dispatch(1,2000); check(next.commands.size()==3);
}

// Batch limit of an address after a tooBig reply. The expected sizes follow the halving rule of the plan
// (rounded down, minimum one) and are written here as literals, not read from the scheduler.
constexpr int64_t TooBigStatus=1, GenErrStatus=5;
constexpr uint16_t AnsweredCode=0, TimeoutCode=2, ProtocolFailureCode=6, UnreadableCode=12;
std::shared_ptr<const Configuration> sizedConfiguration(unsigned mainReads, unsigned peerReads, unsigned maxVarbinds)
{
    auto c=std::make_shared<Configuration>(); Profile p; p.id="Default"; p.community={'f'}; p.maxVarbinds=maxVarbinds; c->profiles[p.id]=p;
    Endpoint e; e.id="Main"; e.profile=p.id; e.address="127.0.0.1"; c->endpoints[e.id]=e;
    e.id="Peer"; e.address="127.0.0.2"; c->endpoints[e.id]=e;
    for(unsigned i=0;i<mainReads+peerReads;++i) {
        BindingDefinition b; b.id="Read"+std::to_string(i); b.endpoint=i<mainReads ? "Main":"Peer"; b.oid={1,3,6,1,4,1,53864,1,0}; c->bindings[b.id]=b;
    }
    return c;
}
std::vector<uint64_t> handles(Scheduler& s, unsigned first, unsigned count)
{ std::vector<uint64_t> v; for(unsigned i=0;i<count;++i)v.push_back(handle(s,"Read"+std::to_string(first+i))); return v; }
std::vector<ipc::Result> failures(const Dispatch& d, uint16_t code, int64_t status)
{
    std::vector<ipc::Result> v;
    for(const auto& c:d.commands) {
        ipc::Result r; r.id=c.id; r.outcome=ipc::Outcome::NativeFailure; r.nativeOutcome=code; r.errorStatus=status;
        v.push_back(std::move(r));
    }
    return v;
}
void expectSize(const char* label, size_t got, size_t want)
{
    ++checks;
    if(got!=want)
        throw std::runtime_error(std::string(label)+": the first request of the round holds "+std::to_string(got)+" values, expected "+std::to_string(want));
}
// One round admits every handle once, ends the first request with the given native outcome code and error status
// (AnsweredCode answers it normally) and answers every later request normally, and returns the number of values in
// the first request.
size_t runRound(Scheduler& s, uint64_t address, const std::vector<uint64_t>& all, uint16_t code, int64_t status, uint64_t& now)
{
    s.admit(all,{},100,now);
    size_t first=0; bool initial=true;
    for(auto d=s.dispatch(address,now); !d.commands.empty(); d=s.dispatch(address,now)) {
        const bool failing=initial && code!=AnsweredCode;
        if(initial)first=d.commands.size();
        s.transmitted(address,d.batch);
        check(s.complete(address,d.batch,failing ? failures(d,code,status) : results(d),now+1));
        check(s.retired(address,d.batch,identities(d)));
        for(const auto& c:d.commands)consume(s,c.id,failing ? ipc::Outcome::NativeFailure : ipc::Outcome::Complete);
        initial=false;
    }
    check(s.settled()); now+=1000;
    return first;
}
void tooBigHalving()
{
    Scheduler s(sizedConfiguration(61,0,61),1,1); const auto all=handles(s,0,61); uint64_t now=1000;
    const size_t expected[]={61,30,15,7,3,1,1};
    for(const size_t want:expected)expectSize("tooBig halving",runRound(s,1,all,ProtocolFailureCode,TooBigStatus,now),want);
}
void tooBigPerAddress()
{
    Scheduler s(sizedConfiguration(8,8,8),1,1); const auto main=handles(s,0,8), peer=handles(s,8,8); uint64_t now=1000;
    expectSize("main before",runRound(s,1,main,ProtocolFailureCode,TooBigStatus,now),8);
    expectSize("peer unchanged",runRound(s,2,peer,AnsweredCode,0,now),8);
    expectSize("main halved",runRound(s,1,main,AnsweredCode,0,now),4);
}
void tooBigReset()
{
    Scheduler s(sizedConfiguration(8,0,8),1,1); const auto all=handles(s,0,8); uint64_t now=1000;
    expectSize("before",runRound(s,1,all,ProtocolFailureCode,TooBigStatus,now),8);
    expectSize("halved",runRound(s,1,all,AnsweredCode,0,now),4);
    s.workerLost(1,ipc::Outcome::WorkerFailure); s.reaped(1);
    expectSize("after the worker restart",runRound(s,1,all,AnsweredCode,0,now),8);
}
void tooBigOtherStatus()
{
    Scheduler s(sizedConfiguration(8,0,8),1,1); const auto all=handles(s,0,8); uint64_t now=1000;
    expectSize("general error status",runRound(s,1,all,ProtocolFailureCode,GenErrStatus,now),8);
    expectSize("after the general error status",runRound(s,1,all,AnsweredCode,0,now),8);
}
void unreadableHalves()
{
    Scheduler s(sizedConfiguration(8,0,8),1,1); const auto all=handles(s,0,8); uint64_t now=1000;
    expectSize("before",runRound(s,1,all,UnreadableCode,0,now),8);
    expectSize("after an unreadable rejection",runRound(s,1,all,AnsweredCode,0,now),4);
}
void noReplyKeeps()
{
    Scheduler s(sizedConfiguration(8,0,8),1,1); const auto all=handles(s,0,8); uint64_t now=1000;
    expectSize("before",runRound(s,1,all,TimeoutCode,0,now),8);
    expectSize("after a timeout with no reply",runRound(s,1,all,AnsweredCode,0,now),8);
}
void splitCount()
{
    Scheduler s(sizedConfiguration(8,0,8),1,1); const auto all=handles(s,0,8); uint64_t now=1000;
    check(s.snapshot(1).batchLimit==0 && s.snapshot(1).splits==0);
    runRound(s,1,all,ProtocolFailureCode,TooBigStatus,now); check(s.snapshot(1).batchLimit==4 && s.snapshot(1).splits==1);
    runRound(s,1,all,UnreadableCode,0,now); check(s.snapshot(1).batchLimit==2 && s.snapshot(1).splits==2);
    runRound(s,1,all,TimeoutCode,0,now); check(s.snapshot(1).batchLimit==2 && s.snapshot(1).splits==2);
    s.workerLost(1,ipc::Outcome::WorkerFailure); s.reaped(1);
    check(s.snapshot(1).batchLimit==0 && s.snapshot(1).splits==2);
}

// Requests sent as GETBULK. A batch of consecutive instances of one column is sent as one GETBULK where the profile
// allows it; the number of such requests of an address is counted when the batch is handed to the worker.
std::shared_ptr<const Configuration> columnConfiguration(Version version, const std::vector<unsigned>& rows, unsigned maxVarbinds)
{
    auto c=std::make_shared<Configuration>(); Profile p; p.id="Default"; p.community={'f'}; p.version=version; p.maxVarbinds=maxVarbinds; c->profiles[p.id]=p;
    Endpoint e; e.id="Main"; e.profile=p.id; e.address="127.0.0.1"; c->endpoints[e.id]=e;
    for(const auto row:rows) {
        BindingDefinition b; b.id="Col"+std::to_string(row); b.endpoint="Main"; b.oid={1,3,6,1,4,1,53864,5,row}; c->bindings[b.id]=b;
    }
    return c;
}
std::vector<ipc::Result> columnResults(const Scheduler& s, const Dispatch& d, bool tooBig)
{
    std::vector<ipc::Result> v;
    for(const auto& c:d.commands) {
        ipc::Result r; r.id=c.id;
        if(tooBig) { r.outcome=ipc::Outcome::NativeFailure; r.nativeOutcome=ProtocolFailureCode; r.errorStatus=TooBigStatus; v.push_back(std::move(r)); continue; }
        r.outcome=ipc::Outcome::Complete; r.nativeOutcome=1;
        ipc::Writer w(ipc::DataBytes); w.oid(ipc::definitionOf(*s.configuration(),c.definition)->oid);
        auto value=ipc::encodeValue(Value::integer(123)); w.raw(value.data(),value.size()); r.value=w.finish(); v.push_back(std::move(r));
    }
    return v;
}
// One round admits the rows, hands every request to the worker and answers it (the first one with a tooBig reply
// when asked), and returns the number of requests sent.
size_t columnRound(Scheduler& s, const std::vector<unsigned>& rows, bool firstTooBig, uint64_t& now)
{
    std::vector<uint64_t> all; for(const auto row:rows)all.push_back(handle(s,"Col"+std::to_string(row)));
    s.admit(all,{},100,now); size_t requests=0; bool initial=true;
    for(auto d=s.dispatch(1,now); !d.commands.empty(); d=s.dispatch(1,now)) {
        ++requests; s.transmitted(1,d.batch);
        const bool failing=initial && firstTooBig;
        check(s.complete(1,d.batch,columnResults(s,d,failing),now+1)); check(s.retired(1,d.batch,identities(d)));
        for(const auto& c:d.commands)consume(s,c.id,failing ? ipc::Outcome::NativeFailure : ipc::Outcome::Complete);
        initial=false;
    }
    check(s.settled()); now+=1000; return requests;
}
void expectBulks(const char* label, uint64_t got, uint64_t want)
{
    ++checks;
    if(got!=want)throw std::runtime_error(std::string(label)+": "+std::to_string(got)+" requests counted as GETBULK, expected "+std::to_string(want));
}
void bulkConsecutive()
{
    for(const auto version:{Version::V2c,Version::V3}) {
        Scheduler s(columnConfiguration(version,{1,2,3,4,5,6},32),1,1); uint64_t now=1000;
        check(columnRound(s,{1,2,3,4,5,6},false,now)==1);
        expectBulks("six consecutive rows",s.snapshot(1).bulks,1);
    }
}
void bulkBreak()
{
    const std::vector<std::vector<unsigned>> cases={{1,2,4},{1},{0,1,2},{3,2,1},{1,1}};
    for(const auto& rows:cases) {
        Scheduler s(columnConfiguration(Version::V2c,rows,32),1,1); uint64_t now=1000;
        columnRound(s,rows,false,now);
        expectBulks("rows that are not consecutive from a first row with a predecessor",s.snapshot(1).bulks,0);
    }
}
void bulkVersionOne()
{
    Scheduler s(columnConfiguration(Version::V1,{1,2,3,4,5,6},32),1,1); uint64_t now=1000;
    check(columnRound(s,{1,2,3,4,5,6},false,now)==1);
    expectBulks("SNMPv1",s.snapshot(1).bulks,0);
}
void bulkHalves()
{
    const std::vector<unsigned> rows={1,2,3,4,5,6,7,8};
    Scheduler s(columnConfiguration(Version::V2c,rows,8),1,1); uint64_t now=1000;
    check(columnRound(s,rows,true,now)==1);
    check(s.snapshot(1).batchLimit==4 && s.snapshot(1).splits==1); expectBulks("after the tooBig reply",s.snapshot(1).bulks,1);
    check(columnRound(s,rows,false,now)==2);
    check(s.snapshot(1).batchLimit==4); expectBulks("after the halved round",s.snapshot(1).bulks,3);
}

// Order of the requests of two subscriptions after a silence of their unit. Requests hold at most 4 values, so a round
// of subscription 1 (10 values) is the requests 0-3, 4-7 and 8-9 and a round of subscription 2 (6 values) 10-13 and 14-15.
// A request is named by its first value and its number of values; the expected orders are literals of the rules.
std::shared_ptr<const Configuration> subscribedConfiguration(unsigned maxVarbinds)
{
    auto c=std::make_shared<Configuration>(*sizedConfiguration(17,0,maxVarbinds));
    BindingDefinition b; b.id="Write"; b.endpoint="Main"; b.oid={1,3,6,1,4,1,53864,1,0}; b.operation=Operation::Set; c->bindings[b.id]=b;
    return c;
}
struct Subscriptions {
    explicit Subscriptions(unsigned maxVarbinds=4) : s(subscribedConfiguration(maxVarbinds),1,1) {}
    Scheduler s;
    const std::vector<uint64_t> all=handles(s,0,17);
    const uint64_t write=handle(s,"Write");
    uint64_t now=1000;
    std::vector<ipc::Identity> first, second;
    void admitFirst() { first=s.admit(std::vector<uint64_t>(all.begin(),all.begin()+10),{},100000,now,1); }
    // The round of subscription 1 with its first values marked for the first request after a silence.
    void admitMarked(size_t marked) { first=s.admit(std::vector<uint64_t>(all.begin(),all.begin()+10),{},100000,now,1,marked); }
    // Two rounds have different deadlines, as the clock of the module gives them; equal ones would share a request.
    void admitSecond(size_t marked=0) { second=s.admit(std::vector<uint64_t>(all.begin()+10,all.begin()+16),{},100001,now,2,marked); }
    // Sends the next request, ends it with the outcome code and gives its name.
    std::string send(uint16_t code)
    {
        const auto d=s.dispatch(1,now); if(d.commands.empty())return "none";
        s.transmitted(1,d.batch); check(s.complete(1,d.batch,code==AnsweredCode ? results(d):failures(d,code,0),now+1));
        check(s.retired(1,d.batch,identities(d)));
        for(const auto& c:d.commands)consume(s,c.id,code==AnsweredCode ? ipc::Outcome::Complete:ipc::Outcome::NativeFailure);
        now+=1000; const auto handle=d.commands.front().id.binding;
        const auto place=std::find(all.begin(),all.end(),handle);
        return (place==all.end() ? std::string("write"):std::to_string(place-all.begin()))+"x"+std::to_string(d.commands.size());
    }
    std::string send(uint16_t code, unsigned count)
    { std::string names; for(unsigned i=0;i<count;++i)names+=(i ? " ":"")+send(code); return names; }
    // Takes the values of a round that ended without being sent, and gives their number.
    size_t ended(const std::vector<ipc::Identity>& round)
    {
        size_t count=0;
        for(const auto& id:round) {
            const auto terminal=s.take(id); if(!terminal.result)continue;
            check(terminal.result->outcome==ipc::Outcome::NativeFailure && terminal.result->nativeOutcome==TimeoutCode && !terminal.sent);
            s.release(terminal.id); ++count;
        }
        return count;
    }
};
void expectOrder(const char* label, const std::string& got, const std::string& want)
{
    ++checks;
    if(got!=want)throw std::runtime_error(std::string(label)+": requests "+got+", expected "+want);
}
void silenceOrder()
{
    Subscriptions q; q.admitFirst(); q.admitSecond();
    expectOrder("a unit that answers",q.send(AnsweredCode,5),"0x4 4x4 8x2 10x4 14x2");
    q.admitFirst(); q.admitSecond();
    // One request without a reply is not a silence: the others of its round are sent.
    expectOrder("first request without a reply",q.send(TimeoutCode),"0x4"); check(q.ended(q.first)==0);
    // The second one in a row is: the unsent rest of its round ends, the round of the other subscription stays.
    expectOrder("second request without a reply",q.send(TimeoutCode),"4x4"); check(q.ended(q.first)==2 && q.ended(q.second)==0);
    expectOrder("smallest request of the other subscription",q.send(TimeoutCode),"14x2"); check(q.ended(q.second)==4 && q.s.settled());
    q.admitSecond(); q.admitFirst();
    // The unit answers again: each subscription first gets its smallest request answered, in the order of admission.
    expectOrder("return of the unit",q.send(AnsweredCode,5),"14x2 8x2 10x4 0x4 4x4"); check(q.s.settled());
    q.admitFirst(); q.admitSecond();
    expectOrder("the round after",q.send(AnsweredCode,5),"0x4 4x4 8x2 10x4 14x2");
}
void silenceSmallest()
{
    // The smallest request of all subscriptions that wait for an answer is the first one, also when the larger ones of
    // another subscription were admitted earlier.
    Subscriptions q; const auto large=[&]{ q.first=q.s.admit(std::vector<uint64_t>(q.all.begin(),q.all.begin()+8),{},100000,q.now,3); };
    large(); expectOrder("silence",q.send(TimeoutCode,2),"0x4 4x4"); large(); q.admitSecond();
    expectOrder("return of the unit",q.send(AnsweredCode,4),"14x2 0x4 4x4 10x4");
}
void silenceLimit()
{
    // With 8 values in a request the rounds are the requests 0-7, 8-9 and 10-15. In a silence a request holds at most 4 of
    // them, and the others of the round follow it in the order of the queue when the unit has answered.
    Subscriptions q(8); q.admitSecond(); expectOrder("before the silence",q.send(TimeoutCode),"10x6");
    q.admitSecond(); expectOrder("second request without a reply",q.send(TimeoutCode),"10x6");
    q.admitSecond(); expectOrder("silence",q.send(TimeoutCode),"10x4"); check(q.ended(q.second)==2);
    q.admitSecond(); q.admitFirst(); expectOrder("return of the unit",q.send(AnsweredCode,4),"8x2 10x4 14x2 0x8"); check(q.s.settled());
}
void silenceLateRound()
{
    // The unit answers the subscription that asked last; a round that is admitted after that still begins small.
    Subscriptions q; q.admitSecond(); expectOrder("silence",q.send(TimeoutCode,2),"10x4 14x2");
    q.admitSecond(); expectOrder("the unit answers",q.send(AnsweredCode),"14x2"); q.admitFirst();
    expectOrder("a later round",q.send(AnsweredCode,4),"8x2 10x4 0x4 4x4");
}
void silenceSingle()
{
    // A record that reads by itself keeps its place behind the smallest requests and is not ended with a round.
    Subscriptions q; const auto single=q.s.admit({q.all[16]},{},100002,q.now).front(); q.admitFirst();
    expectOrder("silence",q.send(TimeoutCode,2),"16x1 0x4"); check(q.ended(q.first)==6 && q.s.settled());
    check(q.s.admit({q.all[16]},{},100002,q.now).front().generation==single.generation+1); q.admitFirst();
    expectOrder("return of the unit",q.send(AnsweredCode,4),"8x2 16x1 0x4 4x4");
}
void silenceWrite()
{
    // No request goes before a SET that was admitted earlier; the requests behind it keep the rule after it left.
    Subscriptions q; q.admitFirst(); expectOrder("silence",q.send(TimeoutCode,2),"0x4 4x4"); check(q.ended(q.first)==2);
    q.s.admit({q.write},{Value::integer(1)},100002,q.now); q.admitFirst();
    expectOrder("return of the unit",q.send(AnsweredCode,4),"writex1 8x2 0x4 4x4");
}
void silenceEnds()
{
    // An error status is an answer: it ends the count of requests without a reply.
    Subscriptions q; q.admitFirst(); expectOrder("no reply",q.send(TimeoutCode),"0x4");
    expectOrder("error status",q.send(ProtocolFailureCode),"4x4"); expectOrder("no reply again",q.send(TimeoutCode),"8x2");
    q.admitFirst(); expectOrder("no silence",q.send(AnsweredCode,3),"0x4 4x4 8x2");
}

void silenceMarked()
{
    // The marked values of a round are a request of their own after a silence, before the smallest request of a
    // subscription without a mark, also when that one was admitted earlier; a unit that answers sees the usual requests.
    Subscriptions q; q.admitMarked(1); expectOrder("a unit that answers",q.send(AnsweredCode,3),"0x4 4x4 8x2");
    q.admitMarked(1); expectOrder("silence",q.send(TimeoutCode,2),"0x4 4x4"); check(q.ended(q.first)==2);
    q.admitMarked(1); expectOrder("still silent",q.send(TimeoutCode),"0x1"); check(q.ended(q.first)==9 && q.s.settled());
    q.admitSecond(); q.admitMarked(2);
    expectOrder("return of the unit",q.send(AnsweredCode,5),"0x2 14x2 10x4 2x4 6x4"); check(q.s.settled());
    q.admitMarked(2); expectOrder("the round after",q.send(AnsweredCode,3),"0x4 4x4 8x2");
}
void silenceMarkedLimits()
{
    // A mark needs a subscription and at most 4 values, and no marked request goes before a SET.
    Subscriptions q; rejects([&]{q.admitMarked(5);}); rejects([&]{q.s.admit({q.all[16]},{},100002,q.now,0,1);});
    q.admitMarked(4); expectOrder("silence",q.send(TimeoutCode,2),"0x4 4x4"); check(q.ended(q.first)==2);
    q.s.admit({q.write},{Value::integer(1)},100002,q.now); q.admitMarked(4);
    expectOrder("return of the unit",q.send(AnsweredCode,4),"writex1 0x4 4x4 8x2");
    // Of two requests of marked values the one with fewer values is the first, also when it was admitted later.
    Subscriptions two; two.admitMarked(1); expectOrder("silence",two.send(TimeoutCode,2),"0x4 4x4"); check(two.ended(two.first)==2);
    two.admitSecond(2); two.admitMarked(1);
    expectOrder("two marked subscriptions",two.send(AnsweredCode,6),"0x1 10x2 12x4 1x4 5x4 9x1"); check(two.s.settled());
}

int main(int argc,char** argv)
{
    // One ordered list drives both modes: with no argument every cell runs in order; with exactly one
    // argument only that named cell runs, so a defective-code control can name the cell it must fail.
    const std::vector<std::pair<std::string,void(*)()>> cells={
        {"joint-release",jointRelease},{"fifo",fifo},{"bounds",bounds},{"recovery",recovery},
        {"frame-bounds",frameBounds},{"aliases-and-race",aliasesAndRace},
        {"admission-behind-retirement",admissionBehindRetirement},{"containment-grace",containmentGrace},
        {"two-generation-lifecycle",twoGenerationLifecycle},{"forged-retirement",forgedRetirement},
        {"grace-outcomes",graceOutcomes},{"grace-exclusion",graceExclusion},{"behind-classification",behindClassification},{"take-identity",takeIdentity},{"admission-bursts",admissionBursts},
        {"group-batches",groupBatches},{"group-hold",groupHold},{"group-hold-bound",groupHoldBound},{"group-caps",groupCaps},
        {"group-expiry",groupExpiry},{"group-behind-retirement",groupBehindRetirement},
        {"toobig-halving",tooBigHalving},{"toobig-per-address",tooBigPerAddress},{"toobig-reset",tooBigReset},
        {"toobig-other-status",tooBigOtherStatus},{"unreadable-halves",unreadableHalves},{"no-reply-keeps",noReplyKeeps},
        {"split-count",splitCount},{"bulk-consecutive",bulkConsecutive},{"bulk-break",bulkBreak},
        {"bulk-version-one",bulkVersionOne},{"bulk-halves",bulkHalves},
        {"silence-order",silenceOrder},{"silence-smallest",silenceSmallest},{"silence-limit",silenceLimit},{"silence-late-round",silenceLateRound},{"silence-single",silenceSingle},
        {"silence-write",silenceWrite},{"silence-ends",silenceEnds},{"silence-marked",silenceMarked},
        {"silence-marked-limits",silenceMarkedLimits}};
    if(argc>2) { std::fprintf(stderr,"Usage: snmp3SchedulerTest [cell]\n"); return 2; }
    try {
        if(argc==2) {
            const auto cell=std::find_if(cells.begin(),cells.end(),[&](const std::pair<std::string,void(*)()>& c){return c.first==argv[1];});
            if(cell==cells.end()) { std::fprintf(stderr,"Unknown Scheduler cell: %s\n",argv[1]); return 2; }
            cell->second();
        } else {
            for(const auto& cell:cells)cell.second();
        }
        std::printf("Scheduler checks: %u\n",checks); return 0;
    }
    catch(const std::exception& e) { std::fprintf(stderr,"Scheduler failure after %u checks: %s\n",checks,e.what()); return 1; }
}
