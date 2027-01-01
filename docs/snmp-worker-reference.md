# Worker commands, limits and timers

The values of the IOC commands, the runtime report, the request charge, the storage limits, and the timers. The reasons are in [Address worker supervision](snmp-worker-supervision.md). The configuration fields are in [Startup configuration](snmp-rewrite-config.md).

The [glossary](glossary.md) defines the abbreviations.

## Startup commands of the IOC

Build with EPICS Base 7.0.10 or a later 7.0 release and the Net-SNMP development libraries:

```bash
make -j4
```

`configure/RELEASE` sets `EPICS_BASE` to `${EPICS_PATH}/epics-base`; `configure/RELEASE.local` overrides it. `NET_SNMP_CONFIG` (default `net-snmp-config`) selects Net-SNMP. The build installs no packages.

A startup script of the IOC, with absolute paths:

```text
on error break
dbLoadDatabase("dbd/snmp3Ioc.dbd")
snmp3Ioc_registerRecordDeviceDriver(pdbbase)
snmp3WorkerPath("<worker_path>")
snmp3Load("<config_json>", "<native_probe>")
snmp3QueueLimit("<address>", 1024, 16777216)
iocInit
snmp3Report
snmp3ConfigReport
snmp3RuntimeReport
snmp3Stop
snmp3RuntimeReport
```

Set the worker path before `snmp3Load` or the first `snmp3Session`; both are rejected without it. After a load, a session, a binding, `iocBuild`, `iocInit`, or a stop, a different path is rejected. An IOC without endpoints starts no worker. `on error break` stops the script at a failed command; a script that continues does not prove success.

## Operator commands of the IOC

| Command | Effect |
| --- | --- |
| `snmp3WorkerPath(absolutePath)` | Selects the worker program, before `snmp3Load`; at most 4096 bytes |
| `snmp3ProbePath`, `snmp3Session`, `snmp3Options`, `snmp3Subscription`, `snmp3Mib`, `snmp3Show` | Definitions by shell command; see [Configuration by shell commands](snmp-rewrite-config.md#configuration-by-shell-commands) |
| `snmp3QueueLimit(address,count,bytes)` | Changes the queue limits of an address, before or after `iocInit`: count 1 to 16384, bytes 1 to 67108864 |
| `snmp3Stop` | Freezes the configuration, stops admission, stops the workers, and joins |

A lower limit keeps the accepted work. There is no command to start the module again, reset rate limits, or replace credentials; new credentials need a new IOC process.

## Report commands of the IOC

| Command | Output |
| --- | --- |
| `snmp3Report` | `snmp3: Base 7.0.10; capability=owned-worker-transport; recordSupport=available`. The version is that of the EPICS Base that built the module. The line shows compiled support, not that the configuration or a device works |
| `snmp3ConfigReport` | Revision, freeze state, and definition counts |
| `snmp3RuntimeReport` | The lines below |

`state=Running` means the servicing thread is ready, not that a device answers. A worker shows `ready=1` after its start checks pass.

## Runtime report lines

`snmp3RuntimeReport` prints the `runtime` and `records` lines, then `queue`, `batch`, `bulk`, `peer`, and `admit` lines for each address, then the `worker` lines, one `endpoint` and `size` pair for each endpoint, and `loop`.

| Line | Content |
| --- | --- |
| `snmp3 runtime:` | `state`, `admission`, `activation`, and the threads `created`, `exited`, `joined` |
| `snmp3 records:` | Counters of the record contexts, listed below |
| `snmp3 queue:` | `count`, `bytes`, the classes `queued`, `active`, `undelivered`, `retirementPending`, the limits `countLimit`, `byteLimit`, and `behindRetirement`, `behindAdmitted`, `behindNeverSent` |
| `snmp3 batch:` | `limit` of values per request after a rejection (0 if none), and `splits` |
| `snmp3 bulk:` | `bulks`, the GETBULK requests handed to the worker |
| `snmp3 peer:` | `normal`, `changed`, or `unverified` engine state of the address |
| `snmp3 admit:` | Admission statistics, below |
| `snmp3 worker:` | Address, epoch, PID, `ready`, `closing`, active `batch`, `launches`, `reaps`, `forced` |
| `snmp3 endpoint:` | `id`, `address`, `state`, and `since` for `changed` or `unverified` |
| `snmp3 size:` | `id` and `unit`, the message size the unit reported; `unread` or `unknown` |
| `snmp3 loop:` | `passes` of the servicing thread |

The engine state is described in [Another engine ID at the address](snmp-record-behavior.md#another-engine-id-at-the-address).

`behindRetirement` counts queued requests waiting for the previous one to be released, `behindAdmitted` all such admissions, and `behindNeverSent` those that expired before sending.

### Fields of the records line

| Field | Meaning |
| --- | --- |
| `contexts` | Attached records |
| `active` | Records with a request in progress |
| `pending` | Completions whose callback enqueue was refused and is retried |
| `queued`, `running`, `entered` | Callbacks waiting, executing, and in record processing |
| `inert` | Callbacks that arrived after callback entry closed |
| `enqueueFailures`, `completions` | Cumulative counts |
| `entryOpen` | 1 while callbacks are accepted |
| `drainFailed` | 1 when a stop left work after 2000 ms; a new start is then refused |
| `detachAllowed` | 1 after shutdown permits detaching records |

### Fields of the admit line

A burst is a run of admission calls less than 5 ms apart. Values grow while the scheduler lives; times are in microseconds.

| Field | Meaning |
| --- | --- |
| `address` | Address of the line |
| `admissions`, `bursts` | Accepted admission calls, and bursts |
| `burstSpanMaxUs` | Longest time from the first to the last call of one burst |
| `burstGapMaxUs` | Longest time between two calls in a burst |

### Servicing-thread pass counter

Read `passes` twice, at least 10 s apart, with a live worker (`pid` not 0, `ready=1`, `closing=0`). An idle loop passes about 10 times per second, at most 130 times in 10 s. A refused callback enqueue raises it to about 100 per second while `pending` is above 0, and a stopping worker raises it too. Treat a higher rate as a busy loop only when every address has zero `count` and `active`, every worker zero `batch`, and `pending` is zero.

### Worker idle line

A worker whose standard error is kept writes:

```text
worker_loop <reason> <iterations> <monotonic_us> <address> <epoch> <pid>
```

The reason is `ready`, `idle` (every 10 s without a batch), or `exit`. A healthy idle worker adds 1 to `iterations` per 10 s, at most 30. Production sends worker standard error to `/dev/null`; only the test programs keep it.

## Charge formulas for a request

For each binding, `O` is four times the number of OID arcs, `V` is 8 plus the maximum value bytes, `S` is `V` for a SET and 0 for a GET, and `R` is `4 + O + V`. Value bytes are 8 for Integer, Counter64, and Float64; 4 for Unsigned32, IP, and Float32; the capacity for Octets; `4 + 4*capacity` for ObjectId; 0 for exceptions.

```text
Q = round64(4096 + 4*O + 4*S + 4*R + 144)
Record Q = Q + 512 + 4*(content + textBytes)
Batch payload = 8 + sum(48 + actual encoded SET Value bytes)
Result maximum = 20 + sum(52 + R)
```

The 20 bytes before the results are the member count, 8 bytes, and the receive time of the reply, 8 bytes of seconds and 4 of nanoseconds since the POSIX epoch. A frame that no reply produced carries zero seconds and the nanoseconds `0xFFFFFFFF`. Every frame header carries the version 2; the IOC and the worker refuse a frame of another version. Install the IOC and the worker of one release together. With a worker of another version, `snmp3RuntimeReport` shows `ready=0` with `launches` rising, and the records of its address are COMM/INVALID with `deadline before send`; no message names the version.

For a record, `content` is `4*capacity` for ObjectId and `capacity` otherwise; `textBytes` is `11*capacity` for ObjectId, 16 for IPv4, and `content` otherwise. A registration costs `sizeof(RecordContext)+128+link.capacity()+1`, at most 8192 bytes of fixed context, against a bound of 268435456 bytes. For each handle the scheduler adds `256+4*arcs`, the capacities of the binding ID and endpoint ID strings plus 1 each, and 256 bytes for a binding it did not count when it was built. A SET registration also reserves `256+2*min(binding capacity,record capacity)`. The charge is a module account, not process memory.

Each handle can hold two charged requests, so the limits of an address must cover two per handle. At 16777216 bytes, a nine-arc Integer GET charges 4608 bytes, which admits 3640 handles. A 128-arc Octets GET with capacity 1048576 charges 4202688 bytes and a SET 8397056 bytes; a record handle adds 8389120 bytes. Raise the byte limit before admitting more.

## Storage ceilings of the module

| Storage | Ceiling |
| --- | --- |
| Addresses per configuration | 64 |
| Queue per address, default | 1024 requests; 16777216 bytes |
| Registered handles per address | 16384 |
| Configuration and bootstrap ledger of the IOC | 268435456 bytes |
| Bootstrap body and workspace, per side and address | 16777216 bytes each |
| Decoded definitions of a worker | 33554432 bytes |
| Session and security ledger | 33554432 bytes; 1024 sessions and 1024 associations |
| Batch or Result payload | 2097152 bytes; at most 1024 members |
| Ready, Retired, and Fault payload | 65536, 32768, and 8 bytes |
| Native event storage | 4096 slots of at most 256 bytes |
| Diagnostic storage of the IOC | 1048576 bytes |

## Timers and fairness

| Timer or rule | Value |
| --- | --- |
| Poll of a stopping worker | 10 ms |
| Poll of a live worker | 100 ms, as a fallback to the channel hang-up |
| Hold of a declared group | Until the group is whole, 0.5 ms after the last member, or 2 ms after the first |
| Retry of a refused callback enqueue | 10 ms |
| Record drain at stop | 2000 ms budget |
| Data per address, direction, and loop pass | 65536 bytes and 64 frames, round-robin |
| Partial frame | 1000 ms from its first byte |
| Worker start to Ready | 5000 ms |
| Stop of a worker | Close, then TERM at +1000 ms and KILL at +1500 ms, observed to +2000 ms |
| Grace after a deadline | 1000 ms |
| Restart backoff | 250, 500, 1000, 2000, then 4000 ms; a matching Retired frame resets it |
| Restart rate | Four starts per address in 60000 ms |
| Worker starts | At most one per loop pass |

The servicing thread wakes on a worker channel, a signal (admission, stop, queue-limit change, or a released result at stop), or the earliest timer. Without endpoints it has no timed wake. A change to what the loop waits for changes the timer table above and the `wake-loop` check.
