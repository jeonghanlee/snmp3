#ifndef SNMP3_RUNTIME_H
#define SNMP3_RUNTIME_H

#include "BaseVersion.h"
#include "Supervisor.h"
#include "Wake.h"
#include <atomic>
#include <epicsEvent.h>
#include <epicsMutex.h>
#include <epicsThread.h>

namespace snmp3 {
enum class State { Cold, Starting, Running, Stopping, Stopped, IncompleteStopped, Failed };
struct ConfigState;
struct Snapshot {
    State state;
    bool admission;
    unsigned long activation, created, exited, joined;
};

class Runtime {
public:
    static Runtime& instance();
    bool start();
    void stop();
    Snapshot snapshot();
    // Number of passes the servicing loop has made since process start.
    uint64_t passCount() const { return passes.load(); }
    void report();
    static const char* stateName(State state);
    uint64_t bind(const std::string& definition);
    uint64_t bind(std::shared_ptr<const Binding> binding,uint64_t retainedBytes,uint64_t generationBytes);
    std::vector<ipc::Identity> admit(const std::vector<uint64_t>& handles,
                                   const std::vector<Value>& payload,unsigned budgetMs,uint64_t subscription=0,
                                   size_t marked=0);
    void queueLimit(const std::string& address,uint64_t count,uint64_t bytes);
    std::shared_ptr<Scheduler> schedulerOwner();
    void setQualification(const Qualification& mode);
    std::vector<SupervisionEvent> takeSupervisionEvents();
    // Wakes the servicing loop from another thread.
    void poke() { wake.signal(); }
private:
    Runtime();
    Runtime(const Runtime&) = delete;
    Runtime& operator=(const Runtime&) = delete;
    static void initialize(void*);
    static void fallback(void*);
    static void run(void*);
    void trace(const char* event);
    void prepare(const ConfigState& config);
    static void notify(void* runtime);
    void pause(uint64_t timerUs,bool retry,uint64_t limitUs);
    epicsMutex lifecycleMutex, operationMutex, stateMutex;
    epicsEvent ready;
    Wake wake;
    std::atomic<uint64_t> passes{0};
    epicsThreadId thread;
    Snapshot current;
    std::shared_ptr<Scheduler> scheduler;
    std::unique_ptr<Supervisor> supervisor;
    Qualification qualification;
    std::map<std::string,std::pair<uint64_t,uint64_t>> prestartLimits;
};
}
#endif
