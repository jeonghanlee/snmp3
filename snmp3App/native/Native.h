#ifndef SNMP3_NATIVE_H
#define SNMP3_NATIVE_H

#include "Binding.h"
#include <functional>

namespace snmp3 {
namespace detail { struct Session; }
class Worker;
enum class NativeOutcome {
    Complete, Timeout, OpenFailure, SendFailure, SecurityFailure, ProtocolFailure,
    SecurityConflict, CapabilityMismatch, ResponseRejected, Cancelled, InvalidRequest,
    // The request timed out while the library counted a reply it could not parse: an answer arrived and
    // could not be read, which a unit produces when it rejects an oversized reply with a faulty message.
    Unreadable
};
class NativeError : public std::runtime_error {
public:
    NativeError(NativeOutcome value, const char* message) : std::runtime_error(message), value(value) {}
    NativeOutcome outcome() const { return value; }
private:
    NativeOutcome value;
};
struct NativeVariable {
    std::vector<uint32_t> oid;
    Value value;
};
struct NativeResult {
    uint64_t token = 0;
    NativeOutcome outcome = NativeOutcome::Complete;
    long errorStatus = 0, errorIndex = 0;
    std::vector<NativeVariable> variables;
    // Set when a message of the unit ended the request: a response, also one with an error status or one that
    // is rejected, or a security report.
    ReceiveTime received;
};
struct NativeIdentity {
    uint64_t session = 0;
    Endpoint endpoint;
    Version version;
    SecurityLevel securityLevel;
    std::string profile, user, contextName;
    Algorithm authentication, privacy;
    std::vector<uint8_t> securityEngineId, contextEngineId;
    // The maximum message size that the unit reports in snmpEngineMaxMessageSize.0 when the session opens (0: it was not
    // read), and the message size of the session, advertised to the unit in an SNMPv3 request.
    uint32_t unitMessageSize = 0, messageSize = 0;
};
class Native {
public:
    using Completion = std::function<void(NativeResult)>;
    ~Native();
    Native(const Native&) = delete;
    Native& operator=(const Native&) = delete;
    uint64_t submit(const std::vector<std::shared_ptr<const Binding>>& bindings,
                    const std::vector<Value>& payload, Completion completion);
    void close();
    // Ends the pending GETs without a reply and keeps the session for later requests; the library sends none of them
    // again. Rejected while a SET is pending, because the library may still send it.
    void abandon();
    // Number of messages of the unit that reached this session.
    uint64_t replies() const;
    const NativeIdentity& identity() const;
private:
    friend class Worker;
    explicit Native(std::shared_ptr<detail::Session> state) : state(std::move(state)) {}
    std::shared_ptr<detail::Session> state;
};
}
#endif
