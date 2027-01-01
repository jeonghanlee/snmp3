#include "NativeInternal.h"
#include "Capabilities.h"
#include <net-snmp/library/keytools.h>
#include <net-snmp/library/scapi.h>
#include <net-snmp/library/snmpusm.h>
#include <net-snmp/library/large_fd_set.h>
#include <arpa/inet.h>
#include <algorithm>
#include <cerrno>
#include <cstring>
#include <ctime>
#include <limits>

namespace snmp3 { namespace detail {
namespace {
using Bytes = std::vector<uint8_t>;
using Oids = std::vector<oid>;
struct FreePdu { void operator()(netsnmp_pdu* value) const { snmp_free_pdu(value); } };
using Pdu = std::unique_ptr<netsnmp_pdu, FreePdu>;
// The lowest message size that a session can advertise (SNMP_MIN_MAX_LEN of the library, the range of the profile).
constexpr uint32_t MinimumMessageSize = 484;
template<typename T> std::vector<T> copy(const T* data, size_t size)
{
    if (!size) return {};
    if (!data) throw NativeError(NativeOutcome::ResponseRejected, "native storage absent");
    return std::vector<T>(data, data + size);
}
Oids nativeOid(const std::vector<uint32_t>& value) { return Oids(value.begin(), value.end()); }
void requireOid(const std::vector<uint32_t>& value)
{
    if (value.size() < 2 || value.size() > MAX_OID_LEN || value[0] > 2 ||
        (value[0] < 2 && value[1] > 39) ||
        static_cast<uint64_t>(value[0]) * 40 + value[1] > MAX_SUBID ||
        std::any_of(value.begin(), value.end(), [](uint32_t arc) { return arc > MAX_SUBID; }))
        throw NativeError(NativeOutcome::InvalidRequest, "native OID representation rejected");
}
bool sameAlgorithm(const Algorithm& a, const Algorithm& b)
{
    return a.name == b.name && a.nativeType == b.nativeType && a.oid == b.oid;
}
bool compatible(const SecurityMaterial& a, const SecurityMaterial& b)
{
    return a.level == b.level && (a.level == SecurityLevel::NoAuthNoPriv ||
        (sameAlgorithm(a.authentication, b.authentication) && a.authSecret == b.authSecret)) &&
        (a.level != SecurityLevel::AuthPriv ||
        (sameAlgorithm(a.privacy, b.privacy) && a.privSecret == b.privSecret));
}
bool sameProfile(const Profile& a, const Profile& b)
{
    return a.id == b.id && a.version == b.version && a.securityLevel == b.securityLevel &&
        a.user == b.user && a.contextName == b.contextName && a.securityEngineId == b.securityEngineId &&
        a.contextEngineId == b.contextEngineId && a.timeoutMs == b.timeoutMs && a.retries == b.retries &&
        a.maxVarbinds == b.maxVarbinds && a.maxMessageSize == b.maxMessageSize && a.checkRanges == b.checkRanges && a.community == b.community &&
        a.authSecret == b.authSecret && a.privSecret == b.privSecret &&
        a.authKey == b.authKey && a.privKey == b.privKey && a.keyEngineId == b.keyEngineId &&
        sameAlgorithm(a.authentication, b.authentication) && sameAlgorithm(a.privacy, b.privacy);
}
Oids authProtocol(const Profile& profile)
{
    return profile.securityLevel == SecurityLevel::NoAuthNoPriv ?
        Oids(usmNoAuthProtocol, usmNoAuthProtocol + OID_LENGTH(usmNoAuthProtocol)) :
        nativeOid(profile.authentication.oid);
}
Oids privProtocol(const Profile& profile)
{
    return profile.securityLevel != SecurityLevel::AuthPriv ?
        Oids(usmNoPrivProtocol, usmNoPrivProtocol + OID_LENGTH(usmNoPrivProtocol)) :
        nativeOid(profile.privacy.oid);
}
Bytes localized(const Profile& profile, const Bytes& secret, const Bytes& engine, bool privacy)
{
    auto protocol = authProtocol(profile);
    unsigned char master[USM_LENGTH_KU_HASHBLOCK];
    size_t masterSize = sizeof(master);
    if (generate_Ku(protocol.data(), protocol.size(), secret.data(), secret.size(), master,
                    &masterSize) != SNMPERR_SUCCESS)
        throw NativeError(NativeOutcome::SecurityFailure, "native master key derivation failed");
    unsigned char* storage = static_cast<unsigned char*>(calloc(1, USM_PRIV_KU_LEN));
    if (!storage) throw std::bad_alloc();
    size_t size = USM_PRIV_KU_LEN;
    int status = generate_kul(protocol.data(), protocol.size(), engine.data(), engine.size(),
                              master, masterSize, storage, &size);
    if (status == SNMPERR_SUCCESS && privacy) {
        const auto oidValue = privProtocol(profile);
        const auto* info = sc_get_priv_alg_byoid(oidValue.data(), oidValue.size());
        if (!info) { free(storage); throw NativeError(NativeOutcome::SecurityFailure, "native privacy metadata absent"); }
        status = netsnmp_extend_kul(info->proper_length, protocol.data(), protocol.size(),
            info->type, const_cast<unsigned char*>(engine.data()), engine.size(), &storage, &size, USM_PRIV_KU_LEN);
    }
    if (status != SNMPERR_SUCCESS) {
        free(storage);
        throw NativeError(NativeOutcome::SecurityFailure, "native localized key derivation failed");
    }
    std::unique_ptr<unsigned char, decltype(&free)> owner(storage, free);
    return Bytes(storage, storage + size);
}
bool cachedMaterial(const Profile& profile, const Bytes& engine, const SecurityMaterial& material)
{
    // Net-SNMP 5.8 declares non-const parameters; the lookup does not modify them.
    const auto* user = usm_get_user(const_cast<unsigned char*>(engine.data()), engine.size(),
                                    const_cast<char*>(profile.user.c_str()));
    if (!user) return true;
    return copy(user->authProtocol, user->authProtocolLen) == authProtocol(profile) &&
        copy(user->privProtocol, user->privProtocolLen) == privProtocol(profile) &&
        copy(user->authKey, user->authKeyLen) == material.authKey &&
        copy(user->privKey, user->privKeyLen) == material.privKey;
}
std::string peer(const Endpoint& endpoint)
{
    unsigned char address[sizeof(in6_addr)];
    if (endpoint.port == 0 || endpoint.port > 65535)
        throw NativeError(NativeOutcome::OpenFailure, "native endpoint port invalid");
    if (inet_pton(AF_INET, endpoint.address.c_str(), address) == 1)
        return "udp:" + endpoint.address + ":" + std::to_string(endpoint.port);
    if (inet_pton(AF_INET6, endpoint.address.c_str(), address) == 1)
        return "udp6:[" + endpoint.address + "]:" + std::to_string(endpoint.port);
    throw NativeError(NativeOutcome::OpenFailure, "native endpoint requires a numeric address");
}
// The message size of a session: the lower of the value read and the configured size, and never below 484, the lowest
// size that the library accepts. A value that was not read leaves the configured size.
uint32_t sessionMessageSize(uint32_t unit, uint32_t configured)
{
    return unit ? std::min(std::max(unit, MinimumMessageSize), configured) : configured;
}
// Bounds one wait of the library for the unit, timeout x (retries + 1), by boundUs: the retries go first, then the
// timeout. A bound below MinimumWaitUs leaves no time to ask, which is a unit that does not reply.
constexpr uint64_t MinimumWaitUs = 10000;
void boundWait(long& timeoutUs, int& retries, uint64_t boundUs)
{
    if (boundUs == UINT64_MAX) return;
    if (boundUs < MinimumWaitUs) throw NativeError(NativeOutcome::Timeout, "native wait bound exhausted");
    while (retries > 0 && static_cast<uint64_t>(timeoutUs) * static_cast<uint64_t>(retries + 1) > boundUs) --retries;
    if (static_cast<uint64_t>(timeoutUs) > boundUs) timeoutUs = static_cast<long>(boundUs);
}
Bytes discover(Service& owner, const Profile& profile, std::string& address, uint64_t waitBoundUs)
{
    netsnmp_session probe;
    snmp_sess_init(&probe);
    probe.flags &= ~SNMP_FLAGS_DONT_PROBE;
    probe.peername = &address[0];
    probe.version = SNMP_VERSION_3;
    probe.timeout = static_cast<long>(profile.timeoutMs) * 1000;
    probe.retries = profile.retries;
    boundWait(probe.timeout, probe.retries, waitBoundUs);
    probe.securityModel = SNMP_SEC_MODEL_USM;
    probe.securityLevel = SNMP_SEC_LEVEL_NOAUTH;
    probe.securityName = const_cast<char*>("");
    probe.securityAuthProto = usmNoAuthProtocol;
    probe.securityAuthProtoLen = OID_LENGTH(usmNoAuthProtocol);
    probe.securityPrivProto = usmNoPrivProtocol;
    probe.securityPrivProtoLen = OID_LENGTH(usmNoPrivProtocol);
    void* handle = snmp_sess_open(&probe);
    owner.event("discovery_open", 0, 0, 0, handle ? 1 : 0);
    // A unit that does not answer the question for its engine ID is a unit that does not reply.
    if (!handle) throw NativeError(NativeOutcome::Timeout, "native discovery failed");
    Bytes engine;
    try {
        auto* session = snmp_sess_session(handle);
        if (!session || session->securityEngineIDLen < 5 || session->securityEngineIDLen > 32)
            throw NativeError(NativeOutcome::OpenFailure, "native discovery engine invalid");
        engine = copy(session->securityEngineID, session->securityEngineIDLen);
    } catch (...) {
        snmp_sess_close(handle);
        throw;
    }
    owner.event("discovery_close", 0, 0, 0, snmp_sess_close(handle));
    return engine;
}
void requireAlgorithm(const Algorithm& algorithm, const std::map<std::string, Algorithm>& catalogue)
{
    const auto found = catalogue.find(algorithm.name);
    if (found == catalogue.end() || !sameAlgorithm(algorithm, found->second))
        throw NativeError(NativeOutcome::CapabilityMismatch, "native profile algorithm mismatch");
}
Value responseValue(const netsnmp_variable_list& variable, const BindingDefinition& expected)
{
    const auto type = expected.valueType;
    if (variable.type == SNMP_NOSUCHOBJECT || variable.type == SNMP_NOSUCHINSTANCE ||
        variable.type == SNMP_ENDOFMIBVIEW) {
        if (variable.val_len) throw NativeError(NativeOutcome::ResponseRejected, "native exception length invalid");
        return Value::exception(variable.type == SNMP_NOSUCHOBJECT ? ValueType::NoSuchObject :
            variable.type == SNMP_NOSUCHINSTANCE ? ValueType::NoSuchInstance : ValueType::EndOfMibView);
    }
    switch (variable.type) {
    case ASN_INTEGER:
        if (type == ValueType::Integer && variable.val_len == sizeof(long) && variable.val.integer &&
            *variable.val.integer >= INT32_MIN && *variable.val.integer <= INT32_MAX)
            return Value::integer(*variable.val.integer);
        break;
    case ASN_COUNTER:
    case ASN_GAUGE:
    case ASN_TIMETICKS: {
        unsigned long scalar = 0;
        if (variable.val_len == sizeof(scalar) && variable.val.integer)
            std::memcpy(&scalar, variable.val.integer, sizeof(scalar));
        if (((variable.type == ASN_COUNTER && type == ValueType::Counter32) ||
             (variable.type == ASN_GAUGE && (type == ValueType::Gauge32 || type == ValueType::Unsigned32)) ||
             (variable.type == ASN_TIMETICKS && type == ValueType::TimeTicks)) &&
             variable.val_len == sizeof(scalar) && variable.val.integer && scalar <= UINT32_MAX)
            return Value::unsigned32(type, static_cast<uint32_t>(scalar));
        break;
    }
    case ASN_COUNTER64:
        if (type == ValueType::Counter64 && variable.val_len == sizeof(counter64) && variable.val.counter64 &&
            variable.val.counter64->high <= UINT32_MAX && variable.val.counter64->low <= UINT32_MAX)
            return Value::counter64((static_cast<uint64_t>(variable.val.counter64->high) << 32) |
                                    variable.val.counter64->low);
        break;
    case ASN_OCTET_STR:
        if (type == ValueType::Octets && variable.val_len <= expected.capacity)
            return Value::octets(copy(variable.val.string, variable.val_len));
        break;
    case ASN_OBJECT_ID:
        if (type == ValueType::ObjectId && variable.val_len % sizeof(oid) == 0 &&
            variable.val_len / sizeof(oid) <= expected.capacity && variable.val_len / sizeof(oid) <= MAX_OID_LEN) {
            const auto native = copy(variable.val.objid, variable.val_len / sizeof(oid));
            std::vector<uint32_t> value;
            for (auto arc : native) {
                if (arc > UINT32_MAX) throw NativeError(NativeOutcome::ResponseRejected, "native OID width invalid");
                value.push_back(static_cast<uint32_t>(arc));
            }
            return Value::objectId(std::move(value));
        }
        break;
    case ASN_IPADDRESS:
        if (type == ValueType::IpAddress && variable.val_len == 4 && variable.val.string) {
            std::array<uint8_t, 4> value;
            std::copy(variable.val.string, variable.val.string + 4, value.begin());
            return Value::ipAddress(value);
        }
        break;
    case ASN_OPAQUE_FLOAT:
        if (type == ValueType::OpaqueFloat && variable.val_len == sizeof(float) && variable.val.floatVal)
            return Value::opaqueFloat(*variable.val.floatVal);
        break;
    case ASN_OPAQUE_DOUBLE:
        if (type == ValueType::OpaqueDouble && variable.val_len == sizeof(double) && variable.val.doubleVal)
            return Value::opaqueDouble(*variable.val.doubleVal);
        break;
    }
    throw NativeError(NativeOutcome::ResponseRejected, "native response type or storage invalid");
}
void append(netsnmp_pdu& pdu, const BindingDefinition& binding, const Value& value)
{
    if (value.type() != binding.valueType)
        throw NativeError(NativeOutcome::InvalidRequest, "native SET type mismatch");
    auto object = nativeOid(binding.oid);
    const void* data = nullptr;
    size_t length = 0;
    unsigned char tag = ASN_NULL;
    long integer = 0;
    unsigned long unsignedValue = 0;
    counter64 wide;
    float single;
    double precise;
    std::array<oid,MAX_OID_LEN> oidValue{};
    static_assert(MAX_OID_LEN==128 && sizeof(oid)<=8,"native OID scratch exceeds generation inventory");
    std::array<uint8_t, 4> ip;
    switch (value.type()) {
    case ValueType::Integer:
        if (value.integer() < INT32_MIN || value.integer() > INT32_MAX)
            throw NativeError(NativeOutcome::InvalidRequest, "native SET integer width invalid");
        integer = static_cast<long>(value.integer()); tag = ASN_INTEGER; data = &integer; length = sizeof(integer); break;
    case ValueType::Counter32:
    case ValueType::Gauge32:
    case ValueType::Unsigned32:
    case ValueType::TimeTicks:
        unsignedValue = value.unsigned32(); data = &unsignedValue; length = sizeof(unsignedValue);
        tag = value.type() == ValueType::Counter32 ? ASN_COUNTER :
            value.type() == ValueType::TimeTicks ? ASN_TIMETICKS : ASN_GAUGE; break;
    case ValueType::Counter64:
        wide.high = value.counter64() >> 32; wide.low = value.counter64() & UINT32_MAX;
        tag = ASN_COUNTER64; data = &wide; length = sizeof(wide); break;
    case ValueType::Octets:
        if (value.octets().size() > binding.capacity)
            throw NativeError(NativeOutcome::InvalidRequest, "native SET octet capacity exceeded");
        tag = ASN_OCTET_STR; data = value.octets().data(); length = value.octets().size(); break;
    case ValueType::ObjectId:
        requireOid(value.objectId());
        if (value.objectId().size() > binding.capacity)
            throw NativeError(NativeOutcome::InvalidRequest, "native SET OID invalid");
        std::copy(value.objectId().begin(),value.objectId().end(),oidValue.begin());
        tag = ASN_OBJECT_ID; data = oidValue.data(); length = value.objectId().size() * sizeof(oid); break;
    case ValueType::IpAddress:
        ip = value.ipAddress(); tag = ASN_IPADDRESS; data = ip.data(); length = ip.size(); break;
    case ValueType::OpaqueFloat:
        single = value.opaqueFloat(); tag = ASN_OPAQUE_FLOAT; data = &single; length = sizeof(single); break;
    case ValueType::OpaqueDouble:
        precise = value.opaqueDouble(); tag = ASN_OPAQUE_DOUBLE; data = &precise; length = sizeof(precise); break;
    default: throw NativeError(NativeOutcome::InvalidRequest, "native SET exception invalid");
    }
    if (!snmp_pdu_add_variable(&pdu, object.data(), object.size(), tag,
                              static_cast<const unsigned char*>(data), length)) throw std::bad_alloc();
}
// Some Net-SNMP builds hand a security Report to the callback as a received message, others as a security error.
// The Reports of the time window and the engine discovery belong to the protocol exchange and are not final.
bool securityReport(netsnmp_pdu* pdu)
{
    switch (snmpv3_get_report_type(pdu)) {
    case SNMPERR_UNKNOWN_USER_NAME:
    case SNMPERR_UNSUPPORTED_SEC_LEVEL:
    case SNMPERR_AUTHENTICATION_FAILURE:
    case SNMPERR_DECRYPTION_ERR:
        return true;
    default:
        return false;
    }
}
// The reply to a GETBULK for consecutive instances of one column holds the rows that follow the OID named in the
// request. Each row reaches the binding that has its OID: a row that the agent left out between two rows it
// answers is NoSuchInstance for its binding, and a row past the end of the column (another column or the end of
// the MIB view) ends the rows, so that the bindings left are NoSuchInstance. A reply that ends before the rows
// were all given and with no such mark was cut by the agent to fit its message, which is a tooBig reply.
void mapBulk(const Request& request, netsnmp_pdu* pdu, NativeResult& result)
{
    const auto& first = request.bindings.front()->definition().oid;
    const auto count = request.bindings.size();
    size_t next = 0;
    bool ended = false;
    auto absent = [&](size_t index) {
        const auto& expected = request.bindings[index]->definition();
        result.variables.push_back({expected.oid, Value::exception(ValueType::NoSuchInstance)});
    };
    // The rows of a reply rise. A row that repeats or falls shows that the reply is not the reply to this request, and
    // it is looked for in the whole reply, also among the rows after the last binding was reached.
    oid previous = 0;
    bool seen = false;
    for (auto* variable = pdu->variables; variable; variable = variable->next_variable) {
        const auto name = copy(variable->name, variable->name_length);
        const bool column = name.size() == first.size() && std::equal(name.begin(), name.end() - 1, first.begin());
        if (variable->type == SNMP_ENDOFMIBVIEW || !column) break;
        if (seen && name.back() <= previous)
            throw NativeError(NativeOutcome::ResponseRejected, "native bulk rows not ascending");
        previous = name.back();
        seen = true;
    }
    for (auto* variable = pdu->variables; variable && next < count; variable = variable->next_variable) {
        const auto name = copy(variable->name, variable->name_length);
        const bool column = name.size() == first.size() && std::equal(name.begin(), name.end() - 1, first.begin());
        if (variable->type == SNMP_ENDOFMIBVIEW || !column) { ended = true; break; }
        while (next < count) {
            const auto& expected = request.bindings[next]->definition();
            if (name.back() == expected.oid.back()) {
                result.variables.push_back({expected.oid, responseValue(*variable, expected)});
                ++next;
                break;
            }
            if (name.back() < expected.oid.back())
                throw NativeError(NativeOutcome::ResponseRejected, "native bulk rows not ascending");
            absent(next++);
        }
    }
    if (next < count && !ended) {
        result.variables.clear();
        result.outcome = NativeOutcome::ProtocolFailure;
        result.errorStatus = SNMP_ERR_TOOBIG; result.errorIndex = 0;
        return;
    }
    while (next < count) absent(next++);
}
// Follows what the library still holds, from the operation of a callback, and sets the retries for what expires next.
void track(Attempt& attempt, int operation)
{
    auto& session = *attempt.session;
    if (operation == NETSNMP_CALLBACK_OP_RESEND) {
        // The library holds it for another timeout, so it now expires after every other one.
        attempt.held = true;
        auto& attempts = session.attempts;
        const auto found = std::find_if(attempts.begin(), attempts.end(),
            [&](const std::unique_ptr<Attempt>& value) { return value.get() == &attempt; });
        std::rotate(found, found + 1, attempts.end());
        session.setRetries();
    } else if (operation == NETSNMP_CALLBACK_OP_TIMED_OUT || operation == NETSNMP_CALLBACK_OP_SEND_FAILED) {
        attempt.held = false;
        session.setRetries();
    }
}
// The wall-clock time of a message of the unit, read when its callback begins; absent when the clock fails.
ReceiveTime receiveTime() noexcept
{
    ReceiveTime value;
    timespec now{};
    if (clock_gettime(CLOCK_REALTIME, &now) != 0 || now.tv_sec < 0) return value;
    value.present = true;
    value.seconds = static_cast<uint64_t>(now.tv_sec);
    value.nanoseconds = static_cast<uint32_t>(now.tv_nsec);
    return value;
}
int callback(int operation, netsnmp_session*, int requestId, netsnmp_pdu* pdu, void* data) noexcept
{
    // The library hands a security Report to the callback as a security error too; a security error of a send carries the
    // request instead, which no message of the unit answered.
    const bool message = operation == NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE ||
        (operation == NETSNMP_CALLBACK_OP_SEC_ERROR && pdu && pdu->command == SNMP_MSG_REPORT);
    const ReceiveTime received = message ? receiveTime() : ReceiveTime();
    auto& attempt = *static_cast<Attempt*>(data);
    auto& session = *attempt.session;
    auto& owner = *session.owner;
    try {
        owner.event("native_callback", session.identity.session, attempt.token, operation, requestId);
        if (operation == NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE) ++session.replies;
        track(attempt, operation);
        // The first send of a request measures its time; a second send can only bring its reply.
        if (attempt.second && !session.closing && operation != NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE) return 0;
    } catch (...) { std::terminate(); }
    if (!attempt.request) {
        if (operation == NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE) { attempt.held = false; session.setRetries(); }
        return 1;
    }
    auto& request = *attempt.request;
    try {
        NativeResult result;
        if (session.closing) result.outcome = NativeOutcome::Cancelled;
        else if (operation == NETSNMP_CALLBACK_OP_RESEND || operation == NETSNMP_CALLBACK_OP_CONNECT)
            return 0;
        else if (operation == NETSNMP_CALLBACK_OP_TIMED_OUT)
            result.outcome = snmp_get_statistic(STAT_SNMPINASNPARSEERRS) != request.parseErrors ?
                NativeOutcome::Unreadable : NativeOutcome::Timeout;
        else if (operation == NETSNMP_CALLBACK_OP_SEC_ERROR) result.outcome = NativeOutcome::SecurityFailure;
        else if (operation == NETSNMP_CALLBACK_OP_SEND_FAILED) result.outcome = NativeOutcome::SendFailure;
        else if (operation == NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE && pdu && pdu->command == SNMP_MSG_REPORT) {
            if (!securityReport(pdu)) return 0;
            result.outcome = NativeOutcome::SecurityFailure;
        } else if (operation == NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE) {
            if (!pdu || pdu->command != SNMP_MSG_RESPONSE) return 0;
            if (session.profile.version == Version::V3 &&
                (copy(pdu->securityEngineID, pdu->securityEngineIDLen) != session.identity.securityEngineId ||
                 copy(pdu->contextEngineID, pdu->contextEngineIDLen) != session.identity.contextEngineId ||
                 std::string(pdu->contextName ? pdu->contextName : "", pdu->contextNameLen) != session.identity.contextName))
                throw NativeError(NativeOutcome::ResponseRejected, "native response identity invalid");
            result.errorStatus = pdu->errstat; result.errorIndex = pdu->errindex;
            if (pdu->errstat != SNMP_ERR_NOERROR) {
                result.outcome = NativeOutcome::ProtocolFailure;
                // The error index counts the variables of the request: one for a GETBULK, one for each binding otherwise.
                const size_t variables = request.bulk ? 1 : request.bindings.size();
                if (pdu->errindex < 0 || static_cast<size_t>(pdu->errindex) > variables)
                    result.outcome = NativeOutcome::ResponseRejected;
            } else if (request.bulk) {
                mapBulk(request, pdu, result);
            } else {
                auto* variable = pdu->variables;
                for (auto& binding : request.bindings) {
                    const auto& expected = binding->definition();
                    const auto object = nativeOid(expected.oid);
                    if (!variable || copy(variable->name, variable->name_length) != object)
                        throw NativeError(NativeOutcome::ResponseRejected, "native response positional OID mismatch");
                    result.variables.push_back({expected.oid, responseValue(*variable, expected)});
                    variable = variable->next_variable;
                }
                if (variable) throw NativeError(NativeOutcome::ResponseRejected, "native response extra variable");
            }
        } else return 0;
        if (operation == NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE) attempt.held = false;
        // A request that the close of its session ends takes no time of a message.
        if (!session.closing) result.received = received;
        owner.finish(request, std::move(result));
        return 1;
    } catch (...) {
        if (operation == NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE) attempt.held = false;
        try {
            NativeResult result;
            result.outcome = NativeOutcome::ResponseRejected;
            if (pdu) { result.errorStatus = pdu->errstat; result.errorIndex = pdu->errindex; }
            result.received = received;
            owner.finish(request, std::move(result));
        } catch (...) { std::terminate(); }
        return 1;
    }
}
Pdu requestPdu(const Session& session, const Request& request)
{
    const auto& bindings = request.bindings;
    const auto operation = request.operation;
    Pdu pdu(snmp_pdu_create(request.bulk ? SNMP_MSG_GETBULK : operation == Operation::Get ? SNMP_MSG_GET : SNMP_MSG_SET));
    if (!pdu) throw std::bad_alloc();
    for (size_t index = 0; index < bindings.size(); ++index) {
        const auto& binding = bindings[index];
        if (!binding || binding->definition().operation != operation ||
            binding->endpoint().id != session.identity.endpoint.id || !sameProfile(binding->profile(), session.profile) ||
            binding->endpoint().address != session.identity.endpoint.address ||
            binding->endpoint().port != session.identity.endpoint.port ||
            !sameCapabilities(binding->capabilities(), nativeCapabilities()))
            throw NativeError(NativeOutcome::InvalidRequest, "native binding session mismatch");
        requireOid(binding->definition().oid);
        if (operation == Operation::Set) append(*pdu, binding->definition(), request.payload[index]);
        else if (request.bulk) {
            // GETBULK returns the rows after the OID it names, so it names the instance before the first row.
            if (index == 0) {
                auto object = nativeOid(binding->definition().oid);
                --object.back();
                pdu->non_repeaters = 0; pdu->max_repetitions = static_cast<long>(bindings.size());
                if (!snmp_add_null_var(pdu.get(), object.data(), object.size())) throw std::bad_alloc();
            }
        } else {
            const auto object = nativeOid(binding->definition().oid);
            if (!snmp_add_null_var(pdu.get(), object.data(), object.size())) throw std::bad_alloc();
        }
    }
    return pdu;
}
// Hands one request to the library, which owns the PDU after a send. Returns false when the send failed.
bool send(Session& session, Request& request, Pdu pdu, bool second)
{
    auto& owner = *session.owner;
    session.attempts.emplace_back(new Attempt(session, request, request.token, second));
    auto* attempt = session.attempts.back().get();
    const int sent = snmp_sess_async_send(session.handle, pdu.get(), callback, attempt);
    owner.event(second ? "native_send_again" : "native_send", session.identity.session, request.token, 0, sent);
    if (sent) pdu.release();
    else {
        attempt->held = false;
        pdu.reset();
        owner.event("caller_pdu_freed", session.identity.session, request.token);
    }
    session.setRetries();
    return sent != 0;
}
// The read of snmpEngineMaxMessageSize.0 (SNMP-FRAMEWORK-MIB) at the open of a session.
struct SizeRead : Request { uint32_t value = 0; };
int sizeCallback(int operation, netsnmp_session*, int, netsnmp_pdu* pdu, void* data) noexcept
{
    auto& attempt = *static_cast<Attempt*>(data);
    const bool received = operation == NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE;
    track(attempt, operation);
    if (received) ++attempt.session->replies;
    // The library sends the read again by itself after a REPORT of the time window. Net-SNMP 5.8 does so only when the
    // callback answers 1; the read stays open for the reply of the second send.
    if (received && attempt.request && pdu && pdu->command == SNMP_MSG_REPORT &&
        snmpv3_get_report_type(pdu) == SNMPERR_NOT_IN_TIME_WINDOW) return 1;
    if (received) { attempt.held = false; attempt.session->setRetries(); }
    // The first send measures the time of the read; a second send can only bring its reply.
    if (!attempt.request || (attempt.second && !received)) return 1;
    if (operation == NETSNMP_CALLBACK_OP_RESEND || operation == NETSNMP_CALLBACK_OP_CONNECT) return 0;
    auto& read = static_cast<SizeRead&>(*attempt.request);
    read.terminal = true;
    if (!received || !pdu || pdu->command != SNMP_MSG_RESPONSE || pdu->errstat != SNMP_ERR_NOERROR) return 1;
    const auto* variable = pdu->variables;
    if (!variable || variable->next_variable || variable->type != ASN_INTEGER ||
        variable->val_len != sizeof(long) || !variable->val.integer) return 1;
    const long value = *variable->val.integer;
    if (value > 0 && value <= INT32_MAX) read.value = static_cast<uint32_t>(value);
    return 1;
}
bool sendSizeRead(SizeRead& read, bool second)
{
    static const oid object[] = {1, 3, 6, 1, 6, 3, 10, 2, 1, 4, 0};
    auto& session = *read.session;
    Pdu pdu(snmp_pdu_create(SNMP_MSG_GET));
    if (!pdu || !snmp_add_null_var(pdu.get(), object, OID_LENGTH(object))) throw std::bad_alloc();
    session.attempts.emplace_back(new Attempt(session, read, 0, second));
    auto* attempt = session.attempts.back().get();
    const int sent = snmp_sess_async_send(session.handle, pdu.get(), sizeCallback, attempt);
    if (sent) pdu.release();
    else attempt->held = false;
    session.setRetries();
    return sent != 0;
}
// Reads the size with one GET on a session that has just opened, for every version, with the timeout and the retries of
// the session, and waits for its end. A reply that the library cannot parse sends the GET again at once, once for a read.
// 0 means the value was not read: no reply, an error status, an exception, or a value that is not a positive INTEGER.
// The read never fails the open.
uint32_t readUnitMessageSize(Session& session)
{
    // What the library still holds after the read has no request left, so its end changes nothing.
    struct Detach {
        Session& session;
        ~Detach() { for (auto& attempt : session.attempts) attempt->request = nullptr; session.setRetries(); }
    };
    SizeRead read;
    read.session = &session; read.token = 0; read.operation = Operation::Get;
    const Detach detach{session};
    if (!sendSizeRead(read, false)) return 0;
    netsnmp_large_fd_set readable;
    netsnmp_large_fd_set_init(&readable, FD_SETSIZE);
    const std::unique_ptr<netsnmp_large_fd_set, decltype(&netsnmp_large_fd_set_cleanup)>
        cleanup(&readable, netsnmp_large_fd_set_cleanup);
    while (!read.terminal) {
        int count = 0, block = 1;
        timeval timeout = {0, 0};
        NETSNMP_LARGE_FD_ZERO(&readable);
        snmp_sess_select_info2(session.handle, &count, &readable, &timeout, &block);
        const int ready = block ? -1 : netsnmp_large_fd_set_select(count, &readable, nullptr, nullptr, &timeout);
        if (ready < 0) {
            if (!block && errno == EINTR) continue;
            break;
        }
        if (ready > 0) {
            const unsigned parseErrors = snmp_get_statistic(STAT_SNMPINASNPARSEERRS);
            snmp_sess_read2(session.handle, &readable);
            if (snmp_get_statistic(STAT_SNMPINASNPARSEERRS) != parseErrors && !read.terminal && !read.sentAgain) {
                read.sentAgain = true;
                const bool sent = sendSizeRead(read, true);
                session.owner->event("size_read_again", session.identity.session, 0, 0, sent ? 1 : 0);
            }
        } else snmp_sess_timeout(session.handle);
    }
    return read.value;
}
}
Session::~Session()
{
    if(owner && reservation) { owner->release(reservation); --owner->liveCount; }
}
// The library reads the retries of the session, not of a request, when a request expires. The value therefore follows the
// request that expires next: the retries of the profile for the first send of a pending application request, and none
// for a second send or for a request whose application request has ended, which would only repeat a GET without a use.
void Session::setRetries()
{
    if (closing || !handle) return;
    auto* in_use = snmp_sess_session(handle);
    if (!in_use) return;
    const auto next = std::find_if(attempts.begin(), attempts.end(),
        [](const std::unique_ptr<Attempt>& attempt) { return attempt->held; });
    const bool resend = next == attempts.end() || ((*next)->request && !(*next)->second);
    in_use->retries = resend ? static_cast<int>(profile.retries) : 0;
}
std::vector<uint8_t> discoverEngine(Service& owner, const Profile& profile, const Endpoint& endpoint,
                                   uint64_t waitBoundUs)
{
    std::string address = peer(endpoint);
    return discover(owner, profile, address, waitBoundUs);
}
std::shared_ptr<Session> open(Service& owner, const Profile& profile, const Endpoint& endpoint,
                              const Capabilities& expected, uint64_t waitBoundUs)
{
    constexpr uint64_t SessionCharge=32768, AssociationCharge=32768;
    struct Reservation {
        Service& owner;
        uint64_t bytes;
        explicit Reservation(Service& value,uint64_t count) : owner(value),bytes(count) { owner.reserve(bytes); }
        ~Reservation() { if(bytes)owner.release(bytes); }
    };
    if(owner.bounded) {
        owner.sessions.erase(std::remove_if(owner.sessions.begin(),owner.sessions.end(),[](const std::weak_ptr<Session>& s) { return s.expired(); }),owner.sessions.end());
        if(owner.liveCount>=1024)throw NativeError(NativeOutcome::InvalidRequest,"native session bound reached");
    }
    Reservation sessionReservation(owner,owner.bounded ? SessionCharge:0);
    // A profile of localized keys opens under the engine ID its keys were made for, which the caller has compared
    // with the engine ID the unit returns; opening sends a request, so no discovery takes place here.
    const bool keyed = !profile.keyEngineId.empty();
    const auto& fixedEngine = keyed ? profile.keyEngineId : profile.securityEngineId;
    const bool potentialAssociation=owner.bounded && profile.version==Version::V3 &&
        (fixedEngine.empty() || !owner.security.count(SecurityTuple(fixedEngine,profile.user)));
    if(potentialAssociation && owner.pinnedCount>=1024)throw NativeError(NativeOutcome::InvalidRequest,"native association bound reached");
    Reservation associationReservation(owner,potentialAssociation ? AssociationCharge:0);
    const auto observed = nativeCapabilities();
    if (!sameCapabilities(expected, observed)) {
        owner.event("capability_mismatch");
        throw NativeError(NativeOutcome::CapabilityMismatch, "native capability observation mismatch");
    }
    std::string address = peer(endpoint);
    if (profile.timeoutMs == 0 || profile.timeoutMs > static_cast<unsigned long>(LONG_MAX / 1000) ||
        profile.retries > INT_MAX || profile.maxVarbinds == 0 || endpoint.profile != profile.id)
        throw NativeError(NativeOutcome::OpenFailure, "native profile settings invalid");
    auto result = std::make_shared<Session>();
    result->owner = &owner;
    result->reservation=sessionReservation.bytes; sessionReservation.bytes=0;
    if(result->reservation)++owner.liveCount;
    result->profile = profile;
    auto& identity = result->identity;
    identity.session = owner.nextSession++; identity.endpoint = endpoint;
    identity.profile = profile.id; identity.version = profile.version; identity.securityLevel = profile.securityLevel;
    identity.user = profile.user; identity.contextName = profile.contextName;
    identity.authentication = profile.authentication; identity.privacy = profile.privacy;
    netsnmp_session native;
    snmp_sess_init(&native);
    native.peername = &address[0];
    native.version = profile.version == Version::V1 ? SNMP_VERSION_1 :
        profile.version == Version::V2c ? SNMP_VERSION_2c : SNMP_VERSION_3;
    native.timeout = static_cast<long>(profile.timeoutMs) * 1000; native.retries = profile.retries;
    native.rcvMsgMaxSize = profile.maxMessageSize;
    Oids auth, privacy;
    SecurityMaterial material;
    if (profile.version == Version::V3) {
        if (profile.user.empty() || profile.user.size() > 32 || profile.contextName.size() > 255 ||
            (!profile.securityEngineId.empty() && (profile.securityEngineId.size() < 5 || profile.securityEngineId.size() > 32)) ||
            (!profile.contextEngineId.empty() && (profile.contextEngineId.size() < 5 || profile.contextEngineId.size() > 32)))
            throw NativeError(NativeOutcome::OpenFailure, "native security identity invalid");
        if (profile.securityLevel != SecurityLevel::NoAuthNoPriv)
            requireAlgorithm(profile.authentication, observed.authentication);
        if (profile.securityLevel == SecurityLevel::AuthPriv)
            requireAlgorithm(profile.privacy, observed.privacy);
        identity.securityEngineId = fixedEngine.empty() ? discover(owner, profile, address, waitBoundUs) : fixedEngine;
        if (fixedEngine.empty()) ++result->replies;
        identity.contextEngineId = profile.contextEngineId.empty() ? identity.securityEngineId : profile.contextEngineId;
        const SecurityTuple tuple(identity.securityEngineId, profile.user);
        material.level = profile.securityLevel;
        material.authentication = profile.authentication; material.privacy = profile.privacy;
        material.authSecret = profile.authSecret; material.privSecret = profile.privSecret;
        const auto existing = owner.security.find(tuple);
        if (existing != owner.security.end() && !compatible(existing->second, material)) {
            Profile pinned;
            pinned.user = profile.user; pinned.securityLevel = existing->second.level;
            pinned.authentication = existing->second.authentication; pinned.privacy = existing->second.privacy;
            const bool preserved = cachedMaterial(pinned, identity.securityEngineId, existing->second);
            owner.event("pinned_material_preserved", identity.session, 0, 0, preserved ? 1 : 0);
            owner.event("security_conflict", identity.session);
            throw NativeError(NativeOutcome::SecurityConflict, "native USM security material conflicts");
        }
        if (profile.securityLevel != SecurityLevel::NoAuthNoPriv)
            material.authKey = keyed ? profile.authKey : localized(profile, profile.authSecret, identity.securityEngineId, false);
        if (profile.securityLevel == SecurityLevel::AuthPriv)
            material.privKey = keyed ? profile.privKey : localized(profile, profile.privSecret, identity.securityEngineId, true);
        if ((existing != owner.security.end() &&
            (existing->second.authKey != material.authKey || existing->second.privKey != material.privKey)) ||
            !cachedMaterial(profile, identity.securityEngineId, material)) {
            owner.event("security_conflict", identity.session);
            throw NativeError(NativeOutcome::SecurityConflict, "native USM cached material conflicts");
        }
        const bool inserted=owner.security.emplace(tuple, material).second;
        if(inserted && owner.bounded) { ++owner.pinnedCount; associationReservation.bytes=0; }
        owner.event("security_material_checked", identity.session);
        native.securityModel = SNMP_SEC_MODEL_USM;
        native.securityLevel = profile.securityLevel == SecurityLevel::NoAuthNoPriv ? SNMP_SEC_LEVEL_NOAUTH :
            profile.securityLevel == SecurityLevel::AuthNoPriv ? SNMP_SEC_LEVEL_AUTHNOPRIV : SNMP_SEC_LEVEL_AUTHPRIV;
        native.securityName = const_cast<char*>(profile.user.c_str()); native.securityNameLen = profile.user.size();
        native.contextName = const_cast<char*>(profile.contextName.c_str()); native.contextNameLen = profile.contextName.size();
        native.securityEngineID = identity.securityEngineId.data(); native.securityEngineIDLen = identity.securityEngineId.size();
        native.contextEngineID = identity.contextEngineId.data(); native.contextEngineIDLen = identity.contextEngineId.size();
        auth = authProtocol(profile); privacy = privProtocol(profile);
        native.securityAuthProto = auth.data(); native.securityAuthProtoLen = auth.size();
        native.securityPrivProto = privacy.data(); native.securityPrivProtoLen = privacy.size();
        // Localized keys go to the library as they are; passphrases become master keys that the library localizes.
        if (keyed) {
            native.securityAuthLocalKey = material.authKey.data(); native.securityAuthLocalKeyLen = material.authKey.size();
            if (profile.securityLevel == SecurityLevel::AuthPriv) {
                native.securityPrivLocalKey = material.privKey.data(); native.securityPrivLocalKeyLen = material.privKey.size();
            }
        } else if (profile.securityLevel != SecurityLevel::NoAuthNoPriv) {
            native.securityAuthKeyLen = sizeof(native.securityAuthKey);
            if (generate_Ku(auth.data(), auth.size(), profile.authSecret.data(), profile.authSecret.size(),
                            native.securityAuthKey, &native.securityAuthKeyLen) != SNMPERR_SUCCESS)
                throw NativeError(NativeOutcome::SecurityFailure, "native authentication key derivation failed");
        }
        if (!keyed && profile.securityLevel == SecurityLevel::AuthPriv) {
            native.securityPrivKeyLen = sizeof(native.securityPrivKey);
            if (generate_Ku(auth.data(), auth.size(), profile.privSecret.data(), profile.privSecret.size(),
                            native.securityPrivKey, &native.securityPrivKeyLen) != SNMPERR_SUCCESS)
                throw NativeError(NativeOutcome::SecurityFailure, "native privacy key derivation failed");
        }
    } else {
        if (profile.community.empty()) throw NativeError(NativeOutcome::OpenFailure, "native community absent");
        native.community = const_cast<unsigned char*>(profile.community.data()); native.community_len = profile.community.size();
    }
    void* handle = snmp_sess_open(&native);
    // Closes the handle of an open that failed; the callbacks of the close find the session closing.
    struct CloseHandle {
        Session& session;
        void operator()(void* value) const { session.closing = true; snmp_sess_close(value); }
    };
    std::unique_ptr<void, CloseHandle> handleOwner(handle, CloseHandle{*result});
    owner.event("native_open", identity.session, 0, 0, handle ? 1 : 0);
    if (!handle) throw NativeError(NativeOutcome::OpenFailure, "native session open failed");
    // The library copied the localized keys into its user at open and keeps only the pointers in its own copy of
    // the session, which would outlive the keys of this call.
    if (keyed) {
        auto* in_use = snmp_sess_session(handle);
        if (!in_use) throw NativeError(NativeOutcome::OpenFailure, "native session structure unavailable");
        in_use->securityAuthLocalKey = nullptr; in_use->securityAuthLocalKeyLen = 0;
        in_use->securityPrivLocalKey = nullptr; in_use->securityPrivLocalKeyLen = 0;
    }
    if (profile.version == Version::V3) {
        const bool matches = cachedMaterial(profile, identity.securityEngineId, material);
        owner.event("native_material_matches", identity.session, 0, 0, matches ? 1 : 0);
        if (!matches) throw NativeError(NativeOutcome::SecurityConflict, "native registered material mismatch");
    }
    // The handle belongs to handleOwner until the open has succeeded.
    result->handle = handle;
    identity.unitMessageSize = readUnitMessageSize(*result);
    identity.messageSize = sessionMessageSize(identity.unitMessageSize, profile.maxMessageSize);
    owner.event("unit_message_size", identity.session, 0, 0, static_cast<long>(identity.unitMessageSize));
    if (identity.messageSize != profile.maxMessageSize) {
        auto* in_use = snmp_sess_session(handle);
        if (!in_use) throw NativeError(NativeOutcome::OpenFailure, "native session structure unavailable");
        in_use->rcvMsgMaxSize = identity.messageSize;
    }
    netsnmp_large_fd_set descriptors;
    netsnmp_large_fd_set_init(&descriptors, FD_SETSIZE);
    NETSNMP_LARGE_FD_ZERO(&descriptors);
    int count = 0, block = 1;
    timeval timeout = {0, 0};
    snmp_sess_select_info2(handle, &count, &descriptors, &timeout, &block);
    netsnmp_large_fd_set_cleanup(&descriptors);
    owner.event("socket_interest", identity.session, 0, 0, count);
    const auto* transport = snmp_sess_transport(handle);
    owner.event("socket_descriptor", identity.session, 0, 0, transport ? transport->sock : -1);
    owner.sessions.emplace_back(result);
    handleOwner.release();
    return result;
}
uint64_t submit(Session& session, const std::vector<std::shared_ptr<const Binding>>& bindings,
                const std::vector<Value>& payload, Native::Completion completion)
{
    auto& owner = *session.owner;
    owner.check();
    if (!owner.accepting || session.closing || !session.handle || bindings.empty() ||
        bindings.size() > session.profile.maxVarbinds || !completion || !bindings.front())
        throw NativeError(NativeOutcome::InvalidRequest, "native request not admitted");
    const auto operation = bindings.front()->definition().operation;
    if ((operation == Operation::Set && payload.size() != bindings.size()) ||
        (operation == Operation::Get && !payload.empty()))
        throw NativeError(NativeOutcome::InvalidRequest, "native request payload count mismatch");
    auto request = std::unique_ptr<Request>(new Request);
    request->session = &session; request->token = owner.nextToken++;
    request->operation = operation; request->bindings = bindings;
    request->payload = payload; request->completion = std::move(completion);
    std::vector<const BindingDefinition*> rows;
    for (const auto& binding : bindings) {
        if (!binding) throw NativeError(NativeOutcome::InvalidRequest, "native binding session mismatch");
        rows.push_back(&binding->definition());
    }
    request->bulk = consecutiveColumn(session.profile.version, rows);
    Pdu pdu = requestPdu(session, *request);
    const uint64_t token = request->token;
    auto* context = request.get();
    session.requests.emplace(token, std::move(request));
    owner.enter();
    context->parseErrors = snmp_get_statistic(STAT_SNMPINASNPARSEERRS);
    if (!send(session, *context, std::move(pdu), false)) {
        NativeResult result; result.outcome = NativeOutcome::SendFailure;
        owner.finish(*context, std::move(result));
    }
    owner.leave();
    return token;
}
void sendAgain(Session& session)
{
    for (auto& entry : session.requests) {
        auto& request = *entry.second;
        // The unit may have carried out a SET whose reply was lost, so a SET is never sent again here.
        if (request.terminal || request.sentAgain || request.operation != Operation::Get) continue;
        request.sentAgain = true;
        send(session, request, requestPdu(session, request), true);
    }
}
}}
namespace snmp3 {
Native::~Native()
{
    try { close(); } catch (...) { std::terminate(); }
}
uint64_t Native::submit(const std::vector<std::shared_ptr<const Binding>>& bindings,
                        const std::vector<Value>& payload, Completion completion)
{
    if (!state->owner) throw NativeError(NativeOutcome::InvalidRequest, "native owner closed");
    return detail::submit(*state, bindings, payload, std::move(completion));
}
void Native::close()
{
    if (!state->owner) return;
    auto& owner = *state->owner;
    owner.enter();
    owner.close(*state);
    owner.leave();
}
void Native::abandon()
{
    if (!state->owner || !state->handle || state->closing)
        throw NativeError(NativeOutcome::InvalidRequest, "native session closed");
    for (const auto& entry : state->requests)
        if (!entry.second->terminal && entry.second->operation != Operation::Get)
            throw NativeError(NativeOutcome::InvalidRequest, "native SET cannot be abandoned");
    auto& owner = *state->owner;
    owner.enter();
    owner.abandon(*state);
    owner.leave();
}
uint64_t Native::replies() const { return state->replies; }
const NativeIdentity& Native::identity() const { return state->identity; }
}
