#define USE_TYPED_DSET
#include "Request.h"
#include "Config.h"
#include "Peer.h"
#include <alarm.h>
#include <dbCommon.h>
#include <devSup.h>
#include <recGbl.h>
#include <aiRecord.h>
#include <aoRecord.h>
#include <longinRecord.h>
#include <longoutRecord.h>
#include <int64inRecord.h>
#include <int64outRecord.h>
#include <stringinRecord.h>
#include <stringoutRecord.h>
#include <lsiRecord.h>
#include <lsoRecord.h>
#include <waveformRecord.h>
#include <menuConvert.h>
#include <menuFtype.h>
#include <menuScan.h>
#include <epicsTime.h>
#include <epicsExport.h>
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <ctime>

using namespace snmp3;
namespace {
// Native result codes are fixed by the worker IPC contract.
const uint16_t NativeComplete=1,NativeTimeout=2,NativeOpenFailure=3,NativeSendFailure=4,NativeResponseRejected=9,NativeCancelled=10;
bool input(RecordKind kind) { return kind<=RecordKind::Waveform; }
void require(bool valid)
{ if(!valid)throw std::runtime_error("record configuration rejected"); }
template<typename Record> Record& as(dbCommon* record)
{ return *reinterpret_cast<Record*>(record); }
ScalarType scalar(unsigned ftvl)
{
    switch(ftvl) {
    case menuFtypeLONG: return ScalarType::Signed32;
    case menuFtypeULONG: return ScalarType::Unsigned32;
    case menuFtypeINT64: return ScalarType::Signed64;
    case menuFtypeUINT64: return ScalarType::Unsigned64;
    case menuFtypeFLOAT: return ScalarType::Float32;
    case menuFtypeDOUBLE: return ScalarType::Float64;
    default: throw std::runtime_error("waveform type rejected");
    }
}
bool validate(RecordContext& context)
{
    auto* record=context.record;
    if(!record)return false;
    auto* link=dbGetDevLink(record);
    if(!record || record->dpvt!=&context || record->dtyp!=context.dtype ||
       record->dset!=context.dset || record->rset!=context.rset || !link ||
       link->type!=INST_IO || !link->value.instio.string ||
       context.link!=link->value.instio.string)return false;
    switch(context.definition.kind) {
    case RecordKind::Ai: return as<aiRecord>(record).linr==menuConvertNO_CONVERSION;
    case RecordKind::Ao: return as<aoRecord>(record).linr==menuConvertNO_CONVERSION;
    case RecordKind::Longout: return as<longoutRecord>(record).oopt==longoutOOPT_Every_Time;
    case RecordKind::Lsi: {
        const auto& value=as<lsiRecord>(record);
        return value.sizv==context.definition.storageCapacity && value.val==context.storage;
    }
    case RecordKind::Lso: {
        const auto& value=as<lsoRecord>(record);
        return value.sizv==context.definition.storageCapacity && value.val==context.storage;
    }
    case RecordKind::Waveform: {
        const auto& value=as<waveformRecord>(record);
        return value.nelm==context.definition.storageCapacity && value.ftvl==context.storageType &&
               value.bptr==context.storage;
    }
    default: return true;
    }
}
// Name of an SNMP error status as RFC 3416 lists them; null for a value outside the list.
const char* statusName(int64_t status)
{
    static const char* const names[]={nullptr,"tooBig","noSuchName","badValue","readOnly","genErr","noAccess",
        "wrongType","wrongLength","wrongEncoding","wrongValue","noCreation","inconsistentValue",
        "resourceUnavailable","commitFailed","undoFailed","authorizationError","notWritable","inconsistentName"};
    return status>=1 && status<int64_t(sizeof(names)/sizeof(names[0])) ? names[status]:nullptr;
}
void prepare(RecordContext& context,const ipc::Result& result)
{
    const auto& definition=context.definition;
    const auto& binding=definition.binding->definition();
    context.received=result.received;
    if(definition.kind==RecordKind::Waveform)as<waveformRecord>(context.record).busy=FALSE;
    // The unit at the address shows another engine ID than the endpoint used before. The state is kept until the
    // IOC ends: no value read from the unit reaches a record, except system information once the responder has
    // answered an authenticated request, and that is shown with the alarm of the state.
    const auto& endpoint=definition.binding->endpoint();
    auto& peers=Peers::instance();
    if(result.unitMessageSize!=ipc::NoSessionSize)peers.sizeRead(endpoint.id,result.unitMessageSize);
    if(result.outcome==ipc::Outcome::NativeFailure && result.nativeOutcome==ipc::NativeEngineChanged) {
        std::vector<uint8_t> previous,current; const auto& note=result.value;
        if(!note.empty() && size_t(note[0])+2<=note.size() && size_t(note[0])+2+note[note[0]+1]==note.size()) {
            previous.assign(note.begin()+1,note.begin()+1+note[0]);
            current.assign(note.begin()+note[0]+2,note.end());
        }
        peers.engineChanged(endpoint.id,ipc::addressKey(endpoint.address),previous,current,definition.binding->verifiable());
    }
    // The unit is silent from a native timeout until a result it answered; a request of a silent unit that ends
    // without an answer names the silence and not the queue it waited in.
    const bool finished=result.outcome==ipc::Outcome::Complete || result.outcome==ipc::Outcome::NativeFailure;
    const auto native=result.nativeOutcome;
    const bool answered=finished && (native==NativeComplete || native==ipc::NativeSecurityFailure ||
        native==ipc::NativeProtocolFailure || native==NativeResponseRejected || native==ipc::NativeEngineChanged);
    const bool timedOut=result.outcome==ipc::Outcome::NativeFailure && native==NativeTimeout;
    const bool silent=peers.silent(endpoint.id,timedOut,answered);
    auto state=peers.state(endpoint.id);
    if(state==PeerState::Pending && binding.systemInfo) {
        const bool answered=result.outcome==ipc::Outcome::Complete ||
            (result.outcome==ipc::Outcome::NativeFailure && result.nativeOutcome==ipc::NativeProtocolFailure);
        if(answered)peers.verified(endpoint.id,true);
        else if(result.outcome==ipc::Outcome::NativeFailure && result.nativeOutcome==ipc::NativeSecurityFailure)
            peers.verified(endpoint.id,false);
        state=peers.state(endpoint.id);
    }
    if(state!=PeerState::Normal) {
        context.alarm=COMM_ALARM; context.message=Peers::message(state);
        if(!(state==PeerState::Changed && binding.systemInfo && result.outcome==ipc::Outcome::Complete))return;
        context.valueWithAlarm=true;
    }
    if(result.outcome!=ipc::Outcome::Complete) {
        const bool transport=result.nativeOutcome==NativeTimeout || result.nativeOutcome==NativeOpenFailure ||
                             result.nativeOutcome==NativeSendFailure || result.nativeOutcome==NativeCancelled;
        context.alarm=result.outcome==ipc::Outcome::NativeFailure && !transport ?
                      (input(definition.kind)?READ_ALARM:WRITE_ALARM):COMM_ALARM;
        if(result.outcome==ipc::Outcome::Deadline && !context.terminal.sent)context.message="deadline before send";
        // The cause of a failed request that the unit or its silence decided.
        if(result.outcome==ipc::Outcome::NativeFailure) {
            if(result.nativeOutcome==ipc::NativeProtocolFailure && result.errorStatus==ipc::ErrorStatusTooBig)context.message="tooBig";
            // Any other error status of the unit: its name and the index of the value it names.
            else if(result.nativeOutcome==ipc::NativeProtocolFailure && statusName(result.errorStatus)) {
                context.failure=std::string(statusName(result.errorStatus))+" index "+std::to_string(result.errorIndex);
                context.message=context.failure.c_str();
            }
            else if(result.nativeOutcome==ipc::NativeUnreadable)context.message="unreadable rejection";
            else if(result.nativeOutcome==ipc::NativeTimeout)context.message="no reply";
        }
        if(silent && (timedOut || result.outcome==ipc::Outcome::Deadline))context.message="no reply";
        return;
    }
    if(result.nativeOutcome!=NativeComplete) { context.alarm=input(definition.kind)?READ_ALARM:WRITE_ALARM; return; }
    if(!input(definition.kind))return;
    ipc::Reader reader(result.value);
    require(reader.oid()==binding.oid);
    auto value=ipc::decodeValue(reader,binding,false); reader.end();
    switch(definition.kind) {
    case RecordKind::Ai:
    case RecordKind::Longin:
    case RecordKind::Int64in:
        value=convertScalar(value,definition.scalarType); break;
    case RecordKind::Stringin:
    case RecordKind::Lsi:
        context.text=convertText(value,definition.storageCapacity-1); break;
    case RecordKind::Waveform:
        if(numericType(binding.valueType))value=convertScalar(value,definition.scalarType);
        else {
            const size_t count=value.type()==ValueType::Octets ? value.octets().size():
                               value.type()==ValueType::ObjectId ? value.objectId().size():4;
            require(count<=definition.storageCapacity);
        }
        break;
    default: require(false);
    }
    context.staged.reset(new Value(std::move(value)));
}
template<typename Number> void publishScalar(waveformRecord& record,Number value)
{ std::memcpy(record.bptr,&value,sizeof(value)); record.nord=1; }
void publish(RecordContext& context)
{
    auto* record=context.record;
    const auto& value=*context.staged;
    switch(context.definition.kind) {
    case RecordKind::Ai: as<aiRecord>(record).val=value.opaqueDouble(); break;
    case RecordKind::Longin: as<longinRecord>(record).val=epicsInt32(value.integer()); break;
    case RecordKind::Int64in: as<int64inRecord>(record).val=value.integer(); break;
    case RecordKind::Stringin:
        std::memcpy(as<stringinRecord>(record).val,context.text.c_str(),context.text.size()+1); break;
    case RecordKind::Lsi: {
        auto& target=as<lsiRecord>(record);
        std::memcpy(target.val,context.text.c_str(),context.text.size()+1);
        target.len=epicsUInt32(context.text.size()+1); break;
    }
    case RecordKind::Waveform: {
        auto& target=as<waveformRecord>(record);
        if(value.type()==ValueType::Octets) {
            const auto& bytes=value.octets();
            if(!bytes.empty())std::memcpy(target.bptr,bytes.data(),bytes.size());
            target.nord=epicsUInt32(bytes.size());
        } else if(value.type()==ValueType::ObjectId) {
            const auto& arcs=value.objectId();
            if(!arcs.empty())std::memcpy(target.bptr,arcs.data(),arcs.size()*sizeof(uint32_t));
            target.nord=epicsUInt32(arcs.size());
        } else if(value.type()==ValueType::IpAddress) {
            const auto ip=value.ipAddress(); std::memcpy(target.bptr,ip.data(),ip.size()); target.nord=4;
        } else switch(context.definition.scalarType) {
            case ScalarType::Signed32: publishScalar(target,epicsInt32(value.integer())); break;
            case ScalarType::Unsigned32: publishScalar(target,epicsUInt32(value.unsigned32())); break;
            case ScalarType::Signed64: publishScalar(target,epicsInt64(value.integer())); break;
            case ScalarType::Unsigned64: publishScalar(target,epicsUInt64(value.counter64())); break;
            case ScalarType::Float32: publishScalar(target,value.opaqueFloat()); break;
            case ScalarType::Float64: publishScalar(target,value.opaqueDouble()); break;
        }
        break;
    }
    default: require(false);
    }
    if(context.definition.kind!=RecordKind::Waveform)record->udf=FALSE;
    context.published=true; context.nativeSuccess=true;
}
Value capture(RecordContext& context)
{
    auto* record=context.record;
    const auto& binding=context.definition.binding->definition();
    switch(context.definition.kind) {
    case RecordKind::Ao: return convertNumeric(Value::opaqueDouble(as<aoRecord>(record).oval),binding.valueType,true);
    case RecordKind::Longout: return convertNumeric(Value::integer(as<longoutRecord>(record).val),binding.valueType);
    case RecordKind::Int64out: return convertNumeric(Value::integer(as<int64outRecord>(record).val),binding.valueType);
    case RecordKind::Stringout: return captureText(as<stringoutRecord>(record).val,40,binding.capacity);
    case RecordKind::Lso: {
        auto& value=as<lsoRecord>(record);
        require(value.len>=1 && value.len<=context.definition.storageCapacity);
        return captureText(value.val,context.definition.storageCapacity,binding.capacity,value.len);
    }
    default: throw std::runtime_error("record capture rejected");
    }
}
// The deadline of a record whose link gives none: twice the longest time one request of its session can take,
// for a request that waits behind another one, and one second for the way through the IOC.
unsigned defaultBudgetMs(const Profile& profile)
{
    const uint64_t budget=2ull*profile.timeoutMs*(profile.retries+1ull)+1000ull;
    return unsigned(std::min<uint64_t>(budget,600000));
}
template<RecordKind Kind> long initialize(dbCommon* record)
{
    std::string defined;
    try {
        require(Requests::instance().attachmentAllowed());
        auto* link=dbGetDevLink(record);
        require(link && link->type==INST_IO && link->value.instio.string);
        const auto parsed=parseRecordLink(std::string("@")+link->value.instio.string);
        // A link that names its object defines the binding here: the direction comes from the record type and
        // the size of the value from the record.
        size_t linkCapacity=1;
        if(parsed.named) {
            switch(Kind) {
            case RecordKind::Stringin: case RecordKind::Stringout: linkCapacity=40; break;
            case RecordKind::Lsi: linkCapacity=as<lsiRecord>(record).sizv; break;
            case RecordKind::Lso: linkCapacity=as<lsoRecord>(record).sizv; break;
            case RecordKind::Waveform: linkCapacity=as<waveformRecord>(record).nelm; break;
            default: break;
            }
            // An object given by number needs its type in the link; one given by name takes it from its MIB.
            require(!parsed.type.empty() || parsed.object.find("::")!=std::string::npos);
        }
        // The first word of a link names a session or a subscription of one. A record with SCAN I/O Intr reads
        // through a subscription and no other record does; a subscription holds read objects only.
        std::string target=parsed.session,subscription; unsigned periodMs=0;
        if(parsed.named && Config::instance().subscriptionOf(parsed.session,target,periodMs))subscription=parsed.session;
        require((record->scan==menuScanI_O_Intr)==!subscription.empty());
        require(subscription.empty() || input(Kind));
        // The records of a subscription leave in one request by themselves; a group label would tie them to
        // records outside it.
        require(subscription.empty() || parsed.group.empty());
        // The word first orders the round of a subscription; a record that sends its own request has none.
        require(!parsed.first || !subscription.empty());
        const auto binding=parsed.named ?
            Config::instance().define(target,parsed.object,parsed.type,input(Kind)?Operation::Get:Operation::Set,
                                      linkCapacity,parsed.group,parsed.systemInfo,subscription) :
            Config::instance().bind(parsed.definition);
        if(parsed.named)defined=binding->definition().id;
        const unsigned budgetMs=parsed.budgetMs ? parsed.budgetMs:defaultBudgetMs(binding->profile());
        const auto& spec=binding->definition();
        require(spec.operation==(input(Kind)?Operation::Get:Operation::Set));
        size_t capacity=1;
        ScalarType type=ScalarType::Signed32;
        void* storage=nullptr; unsigned storageType=0;
        switch(Kind) {
        case RecordKind::Ai: require(numericType(spec.valueType) && as<aiRecord>(record).linr==menuConvertNO_CONVERSION); type=ScalarType::Float64; break;
        case RecordKind::Ao: require(numericType(spec.valueType) && as<aoRecord>(record).linr==menuConvertNO_CONVERSION); type=ScalarType::Float64; break;
        case RecordKind::Longin: require(integerType(spec.valueType)); break;
        case RecordKind::Longout: require(integerType(spec.valueType) && as<longoutRecord>(record).oopt==longoutOOPT_Every_Time); break;
        case RecordKind::Int64in:
        case RecordKind::Int64out: require(integerType(spec.valueType)); type=ScalarType::Signed64; break;
        case RecordKind::Stringin: require(textualType(spec.valueType)); capacity=40; break;
        case RecordKind::Stringout: require(spec.valueType==ValueType::Octets); capacity=40; break;
        case RecordKind::Lsi: {
            require(textualType(spec.valueType)); auto& value=as<lsiRecord>(record);
            capacity=value.sizv; storage=value.val; require(storage && capacity>=16 && capacity<=32767); break;
        }
        case RecordKind::Lso: {
            require(spec.valueType==ValueType::Octets); auto& value=as<lsoRecord>(record);
            capacity=value.sizv; storage=value.val; require(storage && capacity>=16 && capacity<=32767); break;
        }
        case RecordKind::Waveform: {
            auto& value=as<waveformRecord>(record); capacity=value.nelm; storage=value.bptr; storageType=value.ftvl;
            require(storage && capacity);
            if(spec.valueType==ValueType::Octets || spec.valueType==ValueType::IpAddress)require(value.ftvl==menuFtypeUCHAR);
            else if(spec.valueType==ValueType::ObjectId)require(value.ftvl==menuFtypeULONG);
            else { require(numericType(spec.valueType)); type=scalar(value.ftvl); }
            value.busy=FALSE; break;
        }
        }
        auto& context=Requests::instance().attach(RecordBinding(binding,Kind,budgetMs,capacity,type),
                                                 record,link->value.instio.string,&validate,&prepare,
                                                 subscription,periodMs,parsed.first);
        context.storage=storage; context.storageType=storageType;
        return Kind==RecordKind::Ao?2:0;
    } catch(const std::exception&) {
        // A record that is rejected after its link defined a binding leaves none behind.
        if(!defined.empty())Config::instance().discard(defined);
        recGblSetSevr(record,LINK_ALARM,INVALID_ALARM);
        std::fprintf(stderr,"snmp3: record initialization rejected: %s\n",record->name);
        return S_dev_badInpType;
    }
}
void raise(dbCommon* record,unsigned alarm,const char* message)
{
    if(message && *message)recGblSetSevrMsg(record,alarm,INVALID_ALARM,"%s",message);
    else recGblSetSevr(record,alarm,INVALID_ALARM);
}
// One processing of a record of a subscription takes one outcome of a request the module sent: the value, the
// alarm and the message are the ones a request of the record itself gives. A processing without an outcome, by
// a put to PROC or a link, changes nothing: the value stays and the alarm of the last outcome is raised again.
long processOutcome(dbCommon* record,RecordContext& context,RecordKind kind)
{
    if(kind==RecordKind::Waveform)as<waveformRecord>(record).busy=FALSE;
    if(!Requests::instance().takeOutcome(context)) {
        if(context.heldAlarm)raise(record,context.heldAlarm,context.heldMessage.c_str());
        return -1;
    }
    context.alarm=0; context.message=nullptr; context.valueWithAlarm=false; context.published=false;
    if(context.syntheticAlarm) { context.alarm=context.syntheticAlarm; context.message=context.syntheticMessage; }
    else {
        try { require(context.terminal.result!=nullptr); prepare(context,*context.terminal.result); }
        catch(const std::exception&) { context.alarm=READ_ALARM; }
    }
    long status=-1;
    if(!context.alarm || context.valueWithAlarm) {
        try { require(bool(context.staged)); publish(context); status=kind==RecordKind::Ai?2:0; }
        catch(const std::exception&) { context.alarm=READ_ALARM; context.message=nullptr; }
    }
    if(!context.message)record->namsg[0]='\0';
    if(context.alarm)raise(record,context.alarm,context.message);
    context.heldAlarm=context.alarm; context.heldMessage=context.message ? context.message:"";
    context.syntheticAlarm=0; context.syntheticMessage=nullptr;
    Requests::instance().outcomeTaken(context);
    return status;
}
long process(dbCommon* record,RecordKind kind)
{
    auto* context=static_cast<RecordContext*>(record->dpvt);
    const unsigned error=input(kind)?READ_ALARM:WRITE_ALARM;
    if(!context || context->definition.kind!=kind || !validate(*context)) {
        recGblSetSevr(record,LINK_ALARM,INVALID_ALARM); return -1;
    }
    if(context->subscription)return processOutcome(record,*context,kind);
    try {
        if(record->pact) {
            require(Requests::instance().completing(*context));
            if(context->alarm && !context->valueWithAlarm)return -1;
            if(input(kind)) { require(bool(context->staged)); publish(*context); }
            return kind==RecordKind::Ai?2:0;
        }
        if(kind==RecordKind::Waveform)as<waveformRecord>(record).busy=FALSE;
        // An endpoint whose unit shows another engine ID sends nothing but the reading of system information,
        // and that only while the responder may still authenticate or has done so.
        const auto state=Peers::instance().state(context->definition.binding->endpoint().id);
        if(state!=PeerState::Normal &&
           !(context->definition.binding->definition().systemInfo && input(kind) && state!=PeerState::Unverified)) {
            recGblSetSevrMsg(record,COMM_ALARM,INVALID_ALARM,"%s",Peers::message(state)); return -1;
        }
        std::vector<Value> payload;
        if(!input(kind))payload.push_back(capture(*context));
        Requests::instance().admit(*context,payload);
        return 0;
    } catch(const NotAdmitted&) { recGblSetSevrMsg(record,error,INVALID_ALARM,"%s",NotAdmittedMessage); return -1; }
    catch(const std::exception&) { recGblSetSevr(record,error,INVALID_ALARM); return -1; }
}
long add(dbCommon* record)
{ return Requests::instance().attachmentAllowed() && !record->dpvt ? 0:S_dev_badInpType; }
long detach(dbCommon* record)
{
    if(!record->dpvt)return Requests::instance().attachmentAllowed()?0:S_dev_badInpType;
    return Requests::instance().detach(*static_cast<RecordContext*>(record->dpvt))?0:S_dev_badInpType;
}
dsxt extensions={&add,&detach};
long deviceInit(int after) { if(!after)devExtend(&extensions); return 0; }
long noInterrupt(int,dbCommon*,IOSCANPVT*) { return S_dev_badInpType; }
// The I/O Intr list of an input record is the one of its subscription; a record without one has none.
long interrupt(int command,dbCommon* record,IOSCANPVT* scan)
{
    auto* context=static_cast<RecordContext*>(record->dpvt);
    return context && Requests::instance().interrupt(*context,command==0,scan) ? 0:S_dev_badInpType;
}
// The time stamp of a record with TSE=-2, which Base leaves to the device support. A processing that ends with an
// outcome of a reply takes the time at which the worker received that reply; any other processing that ends takes
// the current time. A processing that only sends the request of the record ends later and takes none.
// Base reads TSEL and stamps an input record and a long string output record only after the device support, so TSE can
// still become -2 there: such a record always takes the time, and Base replaces it unless TSE is -2. Every other output
// record has its TSE before the device support.
void stamp(dbCommon* record,RecordContext* context,bool active,bool baseStampsAfter)
{
    if(!active && record->pact)return;
    ReceiveTime received;
    if(context) { received=context->received; context->received=ReceiveTime(); }
    if(!baseStampsAfter && record->tse!=epicsTimeEventDeviceTime)return;
    timespec time{};
    time.tv_sec=time_t(received.seconds); time.tv_nsec=long(received.nanoseconds);
    if(!received.present || epicsTimeFromTimespec(&record->time,&time)!=epicsTimeOK)epicsTimeGetCurrent(&record->time);
}
template<typename Record,RecordKind Kind> long processTyped(Record* record)
{
    auto* common=reinterpret_cast<dbCommon*>(record);
    const bool active=common->pact;
    // Base completes a record that was switched to simulation without the device support, so the time of that request
    // can still be there when the record starts the next one.
    auto* context=static_cast<RecordContext*>(common->dpvt);
    if(!active && context && !context->subscription)context->received=ReceiveTime();
    const long status=process(common,Kind);
    stamp(common,static_cast<RecordContext*>(common->dpvt),active,input(Kind) || Kind==RecordKind::Lso);
    return status;
}
}

extern "C" {
aidset snmp3DevAi={{6,nullptr,&deviceInit,&initialize<RecordKind::Ai>,&interrupt},&processTyped<aiRecord,RecordKind::Ai>,nullptr};
aodset snmp3DevAo={{6,nullptr,&deviceInit,&initialize<RecordKind::Ao>,&noInterrupt},&processTyped<aoRecord,RecordKind::Ao>,nullptr};
longindset snmp3DevLongin={{5,nullptr,&deviceInit,&initialize<RecordKind::Longin>,&interrupt},&processTyped<longinRecord,RecordKind::Longin>};
longoutdset snmp3DevLongout={{5,nullptr,&deviceInit,&initialize<RecordKind::Longout>,&noInterrupt},&processTyped<longoutRecord,RecordKind::Longout>};
int64indset snmp3DevInt64in={{5,nullptr,&deviceInit,&initialize<RecordKind::Int64in>,&interrupt},&processTyped<int64inRecord,RecordKind::Int64in>};
int64outdset snmp3DevInt64out={{5,nullptr,&deviceInit,&initialize<RecordKind::Int64out>,&noInterrupt},&processTyped<int64outRecord,RecordKind::Int64out>};
stringindset snmp3DevStringin={{5,nullptr,&deviceInit,&initialize<RecordKind::Stringin>,&interrupt},&processTyped<stringinRecord,RecordKind::Stringin>};
stringoutdset snmp3DevStringout={{5,nullptr,&deviceInit,&initialize<RecordKind::Stringout>,&noInterrupt},&processTyped<stringoutRecord,RecordKind::Stringout>};
lsidset snmp3DevLsi={{5,nullptr,&deviceInit,&initialize<RecordKind::Lsi>,&interrupt},&processTyped<lsiRecord,RecordKind::Lsi>};
lsodset snmp3DevLso={{5,nullptr,&deviceInit,&initialize<RecordKind::Lso>,&noInterrupt},&processTyped<lsoRecord,RecordKind::Lso>};
wfdset snmp3DevWaveform={{5,nullptr,&deviceInit,&initialize<RecordKind::Waveform>,&interrupt},&processTyped<waveformRecord,RecordKind::Waveform>};
}
epicsExportAddress(dset,snmp3DevAi);
epicsExportAddress(dset,snmp3DevAo);
epicsExportAddress(dset,snmp3DevLongin);
epicsExportAddress(dset,snmp3DevLongout);
epicsExportAddress(dset,snmp3DevInt64in);
epicsExportAddress(dset,snmp3DevInt64out);
epicsExportAddress(dset,snmp3DevStringin);
epicsExportAddress(dset,snmp3DevStringout);
epicsExportAddress(dset,snmp3DevLsi);
epicsExportAddress(dset,snmp3DevLso);
epicsExportAddress(dset,snmp3DevWaveform);
