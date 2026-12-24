# Glossary of terms in this book

The terms below have a specific meaning in this book. Each page also defines an abbreviation at its first use, so you can open any page alone.

## Scope

This page lists each defined term once, in alphabetical order, with the definition that the pages use.

**Out of scope:** record field names of EPICS Base (see the EPICS Record Reference Manual) and the SNMP protocol terms that Net-SNMP defines.

| Term | Definition |
| --- | --- |
| Address worker | The separate native process that serves one numeric device address. It holds the Net-SNMP sessions for that address. |
| Admission | The atomic act of placing a request into the scheduler queue of one address. It publishes all members of a request or none. |
| AMSG | The alarm message field of an EPICS record. The module sets messages such as `deadline before send`, `no reply`, `tooBig`, `unreadable rejection`, `<status> index <n>`, `request not admitted`, `engine ID changed: restart IOC`, and `engine ID unverified: restart IOC`. |
| API | An application programming interface. |
| ASan | The address sanitizer, a compiler instrument that detects memory errors. |
| ASN | Abstract Syntax Notation One, the encoding of SNMP values. |
| Batch | Compatible FIFO queue members selected by the scheduler and sent by the supervisor as one native request. |
| Binding | An immutable definition that links a record to a device object set, defined in JSON (`@binding=<id>`) or by shell command and record link (`@<session or subscription> <object>`). |
| Burst | A run of admission calls, each less than 5 ms after the previous one. |
| Charge | The byte count, written Q, that the scheduler counts against the queue byte limit of an address for a request; it reserves no storage. It stays charged until consumption and retirement both finish. |
| Config | The immutable configuration snapshot of the process. The first API binding, `AfterFinishDevSup`, or `snmp3Stop` freezes it. |
| Deadline | The absolute time at which an unresolved admitted request expires. It covers queueing, relaunch, IPC, and native service; Base callback delivery can follow later. |
| Declared group | Bindings with the same `group` label. Compatible queued members share a batch deadline; batch limits can split the group across requests. |
| devSnmp | The legacy SNMP device support that links Net-SNMP into the IOC process and serves records from a polled OID cache. snmp3 retains it only as a comparator. |
| DSET | The device support entry table of an EPICS record type. The module provides eleven `snmp3` DSETs and two `snmp3 state` DSETs (`mbbi` and `longin`). |
| EPICS | The Experimental Physics and Industrial Control System. |
| Epoch | The count of launches of one address worker. A new worker gets the next epoch. |
| FIFO | First in, first out. The order of the per-address request queue. |
| FLNK | The forward link field of an EPICS record. |
| Frame | One unit of the IPC channel between the IOC and a worker. It has a 64-byte header. |
| Generation | One admission of a handle. A handle holds at most two generations: a consumed predecessor and a successor. |
| Handle | The registration of one record or component caller against a binding. |
| Hold bound | The 2 ms collection limit after admission of the front member of a declared group. Worker readiness and earlier requests can add queueing time. |
| IOC | The input/output controller, the EPICS process that runs the records. |
| IPC | Inter-process communication. Here it means the socket pair between the IOC and a worker. |
| JSON | JavaScript Object Notation. |
| K | The number of objects in one request. K\* is the group size chosen by the decision rule. |
| Localized key | An SNMPv3 authentication or privacy key derived from a passphrase and one unit's engine ID (RFC 3414), stored on the IOC host in place of passphrases. |
| LSI | The long string input record type of EPICS Base. |
| MIB | The management information base, the definition of the objects of a device. |
| NMC | The network management card of a power distribution unit. NMC2 and NMC3 are two generations. |
| OID | An object identifier, the numeric name of an SNMP object. |
| PACT | The process-active flag of an EPICS record. It is set while asynchronous work is pending. |
| PDU | Depending on context, a power distribution unit (the device) or a protocol data unit (an SNMP message). Each page states which. |
| PID | A process identifier. |
| PINI | The process-at-initialization field of an EPICS record. |
| PROC | The process field of an EPICS record. |
| PV | A process variable. |
| Quiet gap | The 0.5 ms interval without a new member after which the scheduler releases a held declared group. |
| Retire grace | The 1000 ms after a deadline allowed for the Retired frame of Complete or NativeFailure work, or transmitted work selected Deadline. Without that frame, the supervisor contains the worker. |
| Retired frame | The worker message that proves the native call unwound and the worker destroyed its request and result copies. |
| Retirement | The end of native ownership of a request, proved by a Retired frame or an exact reap of the worker process. |
| RPRO | The reprocess flag of an EPICS record. One flag covers several puts during a pending request. |
| RSS | Resident set size, the physical memory that a process uses. |
| SCAN | The scan field of an EPICS record. |
| Servicing thread | The module thread that handles deadlines, nonblocking IPC, and supervision. |
| SEVR | The alarm severity field of an EPICS record. |
| SHA256 | The secure hash algorithm with 256 bits. |
| Silent endpoint | An endpoint after one of its requests ends with a native timeout, until its unit answers: a completed request, an error status, a security failure, a changed engine ID, or a rejected response. A request of a silent endpoint that times out or reaches its deadline carries `no reply`. |
| SIMM | The simulation mode field of an EPICS record. |
| SIOL | The simulation input link field of an EPICS record. |
| SNMP | The Simple Network Management Protocol. |
| STAT | The alarm status field of an EPICS record. |
| Subscription | A named periodic read set on one session (`snmp3Subscription`) whose replies each trigger the processing of their `SCAN="I/O Intr"` records. |
| Successor | A generation admitted behind a retirement-pending predecessor of the same handle. |
| Terminal | The final result of one generation. A consumer borrows it with `take` and completes it with `release`. |
| Tier | A reading priority group of a monitoring set: state, measurement, or slow. |
| TIME | The time stamp field of an EPICS record. |
| TSan | The thread sanitizer, a compiler instrument that detects data races. |
| TSE | The time stamp event field of an EPICS record. |
| UBSan | The undefined behavior sanitizer, a compiler instrument that detects undefined behavior. |
| UDF | The undefined flag of an EPICS record. |
| UDP | The user datagram protocol. |
| Unit file | The installed startup file `iocsh/snmp3Unit.iocsh`. An IOC loads it once per unit with `iocshLoad` before `iocInit`; each load defines one SNMPv3 session at `authPriv` with localized keys and one subscription. See [One startup file per unit](snmp-rewrite-config.md#one-startup-file-per-unit). |
| USM | The user-based security model of SNMPv3. |
| UTC | Coordinated Universal Time. |
| VAL | The value field of an EPICS record. |
| Varbind | A variable binding, one object name and value pair in an SNMP message. |
| Withdrawal | The return of a dispatched batch none of whose bytes has been transmitted when a member deadline passes. Members past their deadline end with Deadline, the others return to the queue front, and the worker keeps running. |
| YAJL | Yet Another JSON Library, the JSON parser of Base. |
