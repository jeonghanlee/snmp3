# Native SNMP transport

The separate `snmp3Native` library implements SNMP v1, v2c, and v3 GET and SET through Net-SNMP. It has a local single-owner API and returns owned results. Native calls run in the separate worker process, never in the IOC (input/output controller).

## Scope

This page explains the ownership, the session lifetime, the capability check, the handling of security material, and the event service of the native library.

**Out of scope:** the result outcomes and value types (see [Native result outcomes and value types](snmp-native-reference.md)); the steps that run the verification (see [Verify the native transport](snmp-native-verification.md)); worker IPC, address queues, and IOC servicing (see [Address worker supervision](snmp-worker-supervision.md)).

For record conversion and FLNK, see [Module contract and record support](snmp-rewrite-contract.md). For the qualified product snapshots, operating systems, hardware scope, and sustained-test limits, see [Verification status of the module](https://github.com/jeonghanlee/snmp3/blob/5d2efbd/docs/introduction.md#verification-status-of-the-module) and [Limits of product acceptance](https://github.com/jeonghanlee/snmp3/blob/5d2efbd/docs/introduction.md#limits-of-product-acceptance).

Abbreviations on this page: FLNK is the forward link of a record, IPC is inter-process communication, PDU is a protocol data unit of SNMP, SHA256 is the secure hash algorithm with 256 bits, UDP is the user datagram protocol, and SNMP is the Simple Network Management Protocol.

## Products and dependencies

| Product | Purpose | Native dependency |
| --- | --- | --- |
| `libsnmp3Native.so` | Session, PDU, and event-service ownership | Net-SNMP |
| `snmp3NativeProbe` | Shared callable capability catalogue | Native library and Base Com |
| `snmp3Worker` | Address worker process | Native library, snmp3Wire, and Com |
| `snmp3NativeTest` | Actual Config, binding, and adapter verification | Native library, snmp3, and Com |
| `snmp3NativeApiProbe` | Direct library ownership and security preflight | Net-SNMP |
| `snmp3NativeAgent` | Disposable protocol and typed-value fixture | Net-SNMP agent library |

Production native flags are confined to `snmp3App/native` and its tests. The separate application binary interface (ABI) InventoryTest uses native headers only as a test input. The IOC and `libsnmp3` keep their Base-only dependency boundary.

The selected installed headers and libraries govern native behavior. Catalogue agreement alone does not prove binary identity, so test receipts also identify the actual loaded library paths and their SHA256 values.

The public API is declared in [Native.h](https://github.com/jeonghanlee/snmp3/blob/master/snmp3App/native/Native.h) and [Worker.h](https://github.com/jeonghanlee/snmp3/blob/master/snmp3App/native/Worker.h). The file [Native.cpp](https://github.com/jeonghanlee/snmp3/blob/master/snmp3App/native/Native.cpp) implements compatibility, discovery, PDU ownership, and response checks. The file [Worker.cpp](https://github.com/jeonghanlee/snmp3/blob/master/snmp3App/native/Worker.cpp) implements deadline service, completion delivery, and native shutdown. The sources include the installed headers `net-snmp-config.h`, `net-snmp-includes.h`, `library/keytools.h`, `library/large_fd_set.h`, `library/lcd_time.h`, `library/parse.h`, `library/scapi.h`, and `library/snmpusm.h`; `net-snmp-includes.h` brings in `session_api.h`, `library/snmp_api.h`, and `library/snmp_transport.h`. These headers supply the selected API declarations.

## Owner and session lifetime

Create one `Worker` on its servicing thread, once per process. Native initialization precedes session creation. Owner operations and destruction must use that same thread.

The library disables ordinary user and system configuration, persistent state, and native alarm signals. The owner closes sessions before native shutdown. Closing one session does not shut down other sessions.

The call `Worker::open(profile, endpoint, capabilities, waitBoundUs)` returns a distinct `Native` session. The bound `waitBoundUs` limits the one wait of the open for the unit, the engine discovery of an SNMPv3 session without a fixed engine ID: the retries of the profile go first, then its timeout; `UINT64_MAX`, the default, leaves the values of the profile. The call `Worker::discoverEngine(profile, endpoint, waitBoundUs)` asks an SNMPv3 unit for its engine ID without authentication, under the same bound. The worker uses it to check the engine ID that a profile fixes or that its localized keys were made for. A bound below 10 ms ends as Timeout without a request. The session identity includes the numeric address and port, the immutable profile, the version, the security level, the user, the algorithms, the security and context engine IDs, and the context name. Secrets stay private owned profile data, outside the reported identity.

The call `Native::submit(bindings, payload, completion)` admits one GET or SET batch and returns its opaque token. A GET batch of consecutive instances of one column of an SNMPv2c or SNMPv3 endpoint is sent as one GETBULK; the [Native reference](snmp-native-reference.md) states how its reply is checked. The bindings must match the session endpoint and the complete immutable profile, and they must share one operation. A GET has no payload. A SET has one typed value per binding. The library rejects empty and oversized batches before the send.

The request storage owns the binding handles, the SET values, and the callback context. A caller mutation of the submitted vectors does not alter the accepted operation.

The call `Worker::service(maximumWaitMs)` services native sockets and deadlines. The call `Worker::service(maximumWaitUs, channel, channelWrite)` adds one caller descriptor to the same wait. That descriptor is the IPC channel of the worker, and it is in the write set while bytes are unsent. The call returns in one of these cases:

- the channel or a library socket is ready;
- a library timer is due;
- the bound passes (in microseconds; `UINT64_MAX` is no bound);
- the wait is interrupted or fails.

The caller reads the channel itself.

The call `takeEvents()` transfers accumulated diagnostic events to the caller. Events include native operations, session and token identity, monotonic times, and the actual socket file descriptor. Callers must consume events. A default `Worker` keeps events without a bound. The address worker constructs a bounded `Worker`: it keeps at most 4096 events and counts the dropped ones, keeps a separate native session and security ledger, and refuses an open beyond 1024 live sessions or 1024 pinned associations with InvalidRequest.

Completions receive owned `NativeResult` data after the native call stack unwinds. A completion can submit another request or close a session. Keep the Worker alive throughout API calls and completion delivery. Destroying the Worker from its own completion is unsupported. The library records callback exceptions as `completion_exception`, and they do not escape through native frames.

The call `abandon()` ends every pending GET of a session with one Cancelled result and keeps the session. The library sends none of these GETs again, and a late reply to one is discarded. A session with a pending SET rejects the call with InvalidRequest. The call `replies()` returns the number of messages of the unit that reached the session, the engine discovery of its open included.

The call `close()` first prevents dispatch. It keeps pending contexts during the real native close callbacks and produces one Cancelled result for each remaining request. A repeated close produces no second native close and no second terminal result. Sessions can outlive owner shutdown as closed handles, and a submit then fails locally. Destroying the owner from the wrong thread terminates the process.

## Capability and USM association

The probe and the adapter use one callable capability implementation. Opening a session compares the native version and every canonical algorithm name, type, and object identifier (OID) against the immutable Config observation. A mismatch fails before discovery or profile-session open. There is no algorithm fallback.

For v3, the process pins private security material by the resolved security engine ID and the security user. Compatibility requires an equal security level, applicable algorithm metadata, and owned secret bytes. The native-derived keys and the existing native user entries must also agree. Profile names, context identity, and transport settings do not change this compatibility rule. Compatible contexts keep separate sessions.

The check order depends on the security engine ID:

- For an explicit security engine ID, check the tuple before registering candidate credentials.
- For an omitted ID, open a discovery-only native session with an empty user and no authentication or privacy. Resolve and close it, check compatibility, then derive keys and open the credential-bearing session.
- For a localized-key profile, the engine ID its keys were made for is the explicit security engine ID, and the open performs no discovery. The worker first compares that ID with the one the unit returns.

Discovery dispatches no application GET or SET and preserves existing shared user keys.

The first association stays pinned until process exit, including after its last session closes. A conflict returns SecurityConflict without replacing native users or keys and without dispatching candidate application operations. Native timeliness updates stay enabled. Different engines or users have independent tuples. Replacing credentials at runtime needs a new process.

For a passphrase profile, native APIs derive the master and localized keys and extend the privacy key. A localized-key profile passes its keys to the library unchanged. The module implements no custom user-based security model (USM) or crypto path. An omitted context engine ID inherits the resolved security engine ID. Explicit security and context IDs stay independent. Responses must keep the declared engine and context identity.

Native timeliness REPORT and retry handling can recover from a same-engine agent restart. The library supplies no application SET replay and no production worker restart policy.

## Event service and retry behavior

The owner initializes and separately zeros a dynamic large file-descriptor (FD) set. It merges the interests and deadlines from every active single-session handle, then calls the native large-FD select and read APIs.

Each session reports its own pending timer, so an idle session never discards the timer of another. The earliest timer and the bound of the caller set the wait. A failed wait other than EINTR sleeps 10 ms, so a repeating failure cannot become a busy loop. After each return from the wait, the owner services the native timeout of every active session. A return follows socket activity, a due timer, EINTR, or a failed wait.

The verification driver loads the shipped schema-1 Config and immutable bindings and calls the library over real UDP. Tests exercise successful traffic and timeout with an actual socket descriptor above `FD_SETSIZE`. They also exercise mixed deadlines while another session continues receiving traffic.

The immutable timeout and retry settings govern native behavior, except that the bound of an open shortens its discovery wait. Net-SNMP owns retransmission and discovery, and the library adds no application retry loop. The one send of the library itself is the immediate second send of a GET or GETBULK, or of the size read at the open of a session, whose reply cannot be parsed (see [Native result outcomes and value types](snmp-native-reference.md#a-second-send-after-a-reply-that-cannot-be-parsed)). Packet and callback timestamps and counts describe the actual sends. Native discovery and open can block; the bound of the open limits only its discovery. The test parent bounds the duration of its child. Native open blocks inside the separate worker process; [Address worker supervision](snmp-worker-supervision.md#containment-of-worker-failures) describes its containment.
