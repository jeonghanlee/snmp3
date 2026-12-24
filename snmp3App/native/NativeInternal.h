#ifndef SNMP3_NATIVE_INTERNAL_H
#define SNMP3_NATIVE_INTERNAL_H

#include <net-snmp/net-snmp-config.h>
#include <net-snmp/net-snmp-includes.h>
#include "Worker.h"
#include <deque>
#include <thread>

namespace snmp3 { namespace detail {
struct Service;
struct Request;
struct Attempt;
struct Session {
    Service* owner = nullptr;
    void* handle = nullptr;
    bool closing = false;
    // Messages of the unit that reached the session, the engine discovery of its open included.
    uint64_t replies = 0;
    uint64_t reservation = 0;
    Profile profile;
    NativeIdentity identity;
    std::map<uint64_t, std::unique_ptr<Request>> requests;
    // What the library holds for this session, in the order in which it expires: every send and every resend starts
    // the same timeout.
    std::vector<std::unique_ptr<Attempt>> attempts;
    ~Session();
    void setRetries();
};
// One request held by the library, and the data of its callback. The library keeps it until a reply that it can parse
// or its last timeout, which can be after the end of the application request.
struct Attempt {
    Session* session;
    Request* request;       // null after the end of the application request
    uint64_t token;
    bool second;            // the immediate second send of a GET whose reply could not be parsed
    bool held;              // false after the callback through which the library gives it up
    Attempt(Session& owner, Request& sent, uint64_t id, bool again)
        : session(&owner), request(&sent), token(id), second(again), held(true) {}
};
struct Request {
    Session* session;
    uint64_t token;
    bool terminal = false;
    // Library count of unparsable replies when the request was sent; a larger count at its timeout means
    // that a reply arrived and could not be read. One request is in flight per worker process.
    unsigned parseErrors = 0;
    bool sentAgain = false;
    Operation operation;
    // The request is one GETBULK for consecutive instances of one column; the reply is mapped to the bindings by OID.
    bool bulk = false;
    std::vector<std::shared_ptr<const Binding>> bindings;
    std::vector<Value> payload;
    Native::Completion completion;
};
std::vector<uint8_t> discoverEngine(Service& owner, const Profile& profile, const Endpoint& endpoint,
                                   uint64_t waitBoundUs);
struct SecurityMaterial {
    SecurityLevel level;
    Algorithm authentication, privacy;
    std::vector<uint8_t> authSecret, privSecret, authKey, privKey;
};
using SecurityTuple = std::pair<std::vector<uint8_t>, std::string>;
struct Service {
    const std::thread::id thread = std::this_thread::get_id();
    bool accepting = true, delivering = false;
    bool bounded = false;
    uint64_t nativeBytes = 0, pinnedCount = 0, liveCount = 0, droppedEvents = 0;
    unsigned depth = 0;
    uint64_t nextSession = 1, nextToken = 1;
    std::vector<std::weak_ptr<Session>> sessions;
    std::map<SecurityTuple, SecurityMaterial> security;
    std::deque<std::pair<Native::Completion, NativeResult>> completions;
    std::vector<NativeEvent> events;
    Service();
    explicit Service(bool bounded);
    ~Service();
    void check() const;
    void enter();
    void leave();
    void event(const char* name, uint64_t session = 0, uint64_t token = 0,
               int operation = 0, long detail = 0);
    void finish(Request& request, NativeResult result);
    void close(Session& session);
    // Ends the pending requests of the session as Cancelled and keeps the session. What the library still holds of
    // them is not sent again, and a late reply to it changes nothing.
    void abandon(Session& session);
    void poll(unsigned maximumWaitMs);
    // Waits for a library socket, the owner's channel (read, and write while it has unsent bytes), a
    // library timer or maximumWaitUs (UINT64_MAX: none), then serves what is ready.
    void poll(uint64_t maximumWaitUs, int channel, bool channelWrite);
    void reserve(uint64_t bytes);
    void release(uint64_t bytes);
};
std::shared_ptr<Session> open(Service& owner, const Profile& profile, const Endpoint& endpoint,
                              const Capabilities& expected, uint64_t waitBoundUs);
uint64_t submit(Session& session, const std::vector<std::shared_ptr<const Binding>>& bindings,
                const std::vector<Value>& payload, Native::Completion completion);
// Sends every pending GET of the session a second time, once for each request.
void sendAgain(Session& session);
}}
#endif
