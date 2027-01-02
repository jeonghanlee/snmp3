# Independent IOC Verification

Most commands in this document write their results below `work/` of the
checkout, and some runners do not create a missing `work/`. To create it in a
fresh checkout, run this command from the checkout root:

```bash
mkdir -p work
```

## Local AP8932 Application

`build_apcpdu.py` creates a separate AP8932 24-outlet verification application
from apcpdu commit `54345c73c9f2c7fb8210a8b39e593564f61271b5`. It exports only
the selected committed generic DB, MIB, information scheduler and outer SNMP
fixture. Selected source files must still match that commit. It neither edits
the sibling checkout nor reads its deployed startup or credentials.

The existing Linux x86_64 Base 7.0.10 or later 7.0 release, PVXS and current snmp3 shared libraries,
DBD, native probe and worker must already be built. The helper runs the real
EPICS application build with the shipped snmp3 Main.cpp, generated registrar
and original APC scheduler. The result is `bin/linux-x86_64/snmp3ApcIoc` under
the chosen output directory. No dependency installation occurs.

```bash
APC_SRC=/absolute/path/to/apcpdu
BASE_PATH=/absolute/path/to/installed/base
PVXS_PATH=/absolute/path/to/installed/pvxs
APC_BUILD=tests/rewrite/build_apcpdu.py
python3 "$APC_BUILD" --apcpdu "$APC_SRC" --base "$BASE_PATH" --pvxs "$PVXS_PATH" --output work/ap8932-build
python3 tests/rewrite/test_apcpdu.py --ioc work/ap8932-build --output work/ap8932-test
```

Both output directories must be new and under this checkout's `work/`.
Build paths accept ASCII letters, digits, `_`, `.`, `-` and `/` only.
The runner requires local UDP/TCP and network-interface enumeration; a sandbox
that restricts these facilities cannot qualify the CA/PVA path.

The generated DB fixes the local prefix to `APCTEST:PDU:` and preserves all
400 original record names and types for that prefix. It has 178 explicit
numeric-OID bindings and the original 100-field read-only PVA group. Nine
scaled inputs use private raw snmp3 ai -> calc -> public soft ai completion
chains. Existing engineering units, alarm-limit consumers and public FLNK
links remain on the public ai; original request triggers address the raw ai.
Each outlet's raw-status completion processes its decoded status. The
periodic DeviceError summary uses currently available alarms and is not a
barrier waiting for all asynchronous reads to finish.

The source's 2-second scanner, 10-second information schedule and 10-second
setting readbacks remain configured. Local bindings use a 15,000 ms admission
deadline; the v2c profile uses 100 ms timeout, zero retries and maxVarbinds 24.
These are local verification settings, not measured production timing bounds.
Sensors and LIMIT_EN setting write-back are disabled. Command records load,
but this runner issues no command SET. Octet strings contain device text
without the legacy Net-SNMP formatting quotes.

`test_apcpdu.py` starts fresh loopback PDU fixtures and the real generated IOC
with isolated CA/PVA discovery and ports. It checks all public record types,
registration, engineering values, 24 outlet states, all 100 CA/PVA mappings
and their PVA types, group write rejection, cold unavailability, loss and
same-value recovery, zero unintended SET, loaded libraries and normal
worker/queue cleanup. A separate deliberate harness setup failure verifies
cleanup after the real IOC has started. Every case owns its own resources.

Startup cases run the same generated nested loaders with first/later invalid
configuration and an stdin sentinel to detect accidental shell entry. Valid
v1/v2c/v3 cases qualify configuration acceptance only; they do not call
iocInit. The communication case runs v2c through iocInit and real CA/PVA
clients. These startup cases do not establish full installed-application coverage.
Individual cases can run without an earlier suite:

```bash
APC_TEST=tests/rewrite/test_apcpdu.py
python3 "$APC_TEST" --ioc work/ap8932-build --case cleanup --output work/ap8932-cleanup
python3 "$APC_TEST" --ioc work/ap8932-build --case acceptance --output work/ap8932-acceptance
python3 "$APC_TEST" --ioc work/ap8932-build --case startup --output work/ap8932-startup
```

`test_apcpdu_delay.py` runs the same generated IOC against a loopback PDU
fixture that delays every reply by a declared time and records, per request,
its arrival, reply time, OIDs and source port. The profile timeout comes from
the generated configuration (100 ms, no retries). With a delay of 0.4 times the
timeout the public values equal the independently expected scaled values, each
published timestamp follows the reply that carried it, the fixture never holds
more than one unanswered request and the session does not change. With a delay
of 1.5 times the timeout the late replies are not published and the public
values stay INVALID; this phase outlasts the record deadline of the generated
application, so records queued behind the timeouts reach their deadline during
their own request, and the worker ends such a request on its own, opens a new
session and is not relaunched. The new session is seen by the fixture as a
change of source port; a phase without one counts as INCOMPLETE because the
deadline path was not exercised. With the delay removed the expected values
return. At stop one worker was launched and reaped, none was forced
and the queues are empty. The measured delay of every request is
checked against the declared one; a request count below 50, a measured delay
outside the declared one or a publication lag that cannot be told from a
period count as INCOMPLETE (exit 2), an observed violation as FAIL (exit 1).
`--control late-accepted` and `--control extra-request` change only the fixture
and must fail `beyond:public-invalid` and `within:one-request-outstanding`
respectively. `--timeout-ms` runs the scenario with another profile timeout
(the delays follow it) and `--beyond-hold` keeps the beyond-timeout delay for
more seconds after its observation window; both exist to reproduce a finding,
not to qualify. `--marks` and `--watch-children` add observations that change
the timing and are off by default.

```bash
python3 tests/rewrite/test_apcpdu_delay.py --ioc work/ap8932-build --output work/ap8932-delay
```

Evidence stays in the output directories on success and failure: build
commands and logs, source/product hashes, original expanded and migrated DB,
binding/group inventory, IOC and client logs, SNMP requests, process receipts,
loaded-library hashes and `result.json`. Success requires exit 0 and
`passed: true`; a build or partial check count alone is insufficient.

`test_apcpdu_reorder.py` holds actual response bytes produced by the pinned
PDU fixture. With the original scanner paused, a manually processed phase-current
GET times out; the next GET uses the same client port and a different request
ID. `old-first` delivers the expired response while the next GET is pending
and requires PACT and INVALID to remain until the current response arrives.
`new-first` delivers the current response first, then the expired one. Both
cases require the current 14.7 A value and timestamp to survive the old response,
then verify a fresh 15.9 A read and a duplicate old response. Each case starts
a fresh real IOC with the original DB, group and clients; only the outer UDP
delivery is held. The profile uses a 2,000 ms timeout and zero retries.

```bash
APC_REORDER=tests/rewrite/test_apcpdu_reorder.py
python3 "$APC_REORDER" --ioc work/ap8932-build --output work/ap8932-reorder
python3 "$APC_REORDER" --ioc work/ap8932-build --reverse --output work/ap8932-reorder-reverse
```

Select `--case old-first`, `--case new-first` or `--case cleanup` to run a
case alone. The cleanup case raises an intentional setup exception after an
actual response is held and verifies normal IOC/worker shutdown. The external
`--control accept-stale` changes the old response's request ID to the current
one and must fail `old-first:pending-remains-invalid`; `--control no-stale-delivery`
withholds the required delivery and must exit 2 (Incomplete). Controls require
`--case old-first`. The `--control no-pva` case sends actual PVA client searches
to an owned loopback UDP socket that does not answer and retains the discarded
search count; inability to establish the required baseline remains Incomplete,
while an observed baseline value mismatch remains Failed.
Logs retain the actual request IDs, client ports, captured
values, response delivery bounds and hashes, CA/PVA snapshots, loaded-library
identities and process outcomes without recording community bytes. A missing
required delivery or observation is Incomplete; a mismatch is Failed. This
qualifies one v2c OID and two selected delivery orders, not the full application matrix.

`test_apcpdu_operations.py` adds independent `commands`, `scanner`, `v3` and
`cleanup` cases to the generated application. Each starts a fresh IOC and
outer agents with the same isolated CA/PVA configuration. `--case all` runs
all four; each case can also run alone, without an earlier acceptance case.

```bash
APC_OPS=tests/rewrite/test_apcpdu_operations.py
python3 "$APC_OPS" --ioc work/ap8932-build --case all --output work/ap8932-operations
```

The command case writes each of the 24 public outlet commands, exercises On,
Off and Cycle values on the first outlet, and writes the master command. It
observes exact SET OID, value, response status, asynchronous completion alarm
and a subsequent independent GET of the command OID. The outer peer stores
only the command value: outlet status stays unchanged, so this does not
establish physical confirmation. A notWritable reply must end with INVALID
and no automatic retry; an explicit repeat after restoring write permission
must succeed. The profile has zero library retries. Idle and read-only
processing must issue no additional SET. `--control accept-rejected`, with
`--case commands`, makes the peer accept the intended rejected write and must
fail the named `OutletCmd1:set-value-order` check.

The scanner case leaves the shipped 2-second and 10-second schedules intact,
then changes only `SCANNER.SCAN` to `Passive`. A measured pause of at least
22 seconds must hold the counter and phase/information values, with no GET
for the selected phase and identity OIDs. Independent outlet timing records
must continue their 10-second reads. Changed peer values become visible after
restoring `2 second`; consecutive resumed information reads must be separated
by at least 8 seconds, allowing one scanner tick around the 10-second period.
This verifies the original scheduler through record processing, not a Python
reimplementation. It does not pause the entire IOC or every independent scan.

The v3 case compiles the shipped `NativeAgent.cpp` with the installed Net-SNMP
library. Its optional `PORT FAMILY CONFIG ENGINE_HEX OBJECTS` form registers
exact, read-only APC instances. The private OBJECTS file contains numeric OID,
ASN.1 tag and decimal integer or hexadecimal octets per row; OIDs must be below
`1.3.6.1.4.1.318`. The values and OIDs are exported from the pinned APC peer
and MIB, not copied into a second expected-value table. The original invocation
without OBJECTS retains the native test scalars and contexts.

Each of noAuthNoPriv, authNoPriv and authPriv must reach healthy CA/PVA
values, match all 100 group mappings and types, and exercise all 153 GET
bindings. Agent handler events identify protocol version and security level;
the shipped pass-through UDP fixture separately records discovery and actual
application packets, including encryption for authPriv. SHA and AES are the
selected algorithms. Separate fresh cases use incorrect authentication and
privacy secrets: real application packets must reach the wire while the raw
phase and public Model records remain INVALID and the agent dispatches no GET handler. Disposable
secrets/configurations are private; logs retain metadata without credentials.

Evidence includes `result.json`, actual client stdout/stderr and status,
per-case IOC/agent/proxy logs, command timelines, measured scanner intervals,
exported object indexes, build/source and loaded-library hashes, and owned
process shutdown outcomes. Exit 0 means PASS, 1 an observed assertion failure,
and 2 missing required evidence or a runner execution error; SIGINT
returns 130. The cleanup case raises setup exceptions after the original PDU
and IOC start, and separately after the native agent, UDP proxy and IOC start.
It verifies resource termination, worker reaping and empty queues. Existing evidence is never
overwritten, and all output directories must be new under `work/`.

These runners cover local application subsets. They do not qualify hardware, the legacy
comparator, setting write-back, sensor/16-outlet/AP7800B variants, declared
binding groups, the full delay/reorder matrix, or all installed
startup/configuration failure cases. The existing
APC checker and pvxmonitor suite are not run by this runner; its 100-field
checks use actual caget/pvxget calls against the original group definitions.
Full application acceptance remains in the [committed qualification record](https://github.com/jeonghanlee/snmp3/blob/6f015f8aa1d6b8c7c92811d5a87ded0bac9228bf/docs/milestone-5dff352.md#m7---r7-apc-migration-and-comparison).

## Prepared Grouped AP8932 Candidate

`test_apcpdu_grouped.py` exercises an existing hash-identified candidate supplied
by the APC repository. Its original launcher, startup, module/unit loaders,
DB, QSRV2 mapping, binary and worker execute unchanged. The candidate's shipped
`tests/snmp_peer.py` and `fixture_value()` supply only the external UDP boundary.
The two configured loopback GET ports must be available. Run where the actual
CA/PVA clients can discover loopback interfaces. Evidence and the IOC working
directory remain in snmp3.

```bash
python3 tests/rewrite/test_apcpdu_grouped.py --candidate <candidate> --output work/grouped --case baseline
```

The baseline checks actual registration against the source DB, cold invalidity,
every input, scalar/plain PVA mappings, complete text arrays, enum choices,
declared units, alarms and timestamp presence/range. It waits for observed
input validity, allowing the source's 60-second slow period to run. Negative
scaled fixtures are checked as INVALID rather than assigned an invented value.
A PVA put targets an existing field, requires an actual refusal and checks
unchanged readback. Captured SNMP operations must be GET-only.

The module's bounded hold permits a request to contain a proper subset of one
declared group. The checker rejects unknown members, duplicates within a request,
mixed groups and non-GET operations, and requires observed member coverage.
Full and partial request sizes remain separate aggregation observations. The
original strict no-split result remains retained in the committed application qualification record linked above.

The `held` case changes actual outer-agent values and holds a real response.
It checks publication after delivery, exact timestamp transitions, completion
counters, next-chunk gating and unit isolation. The `split` case uses
`apcpdu_grouped_ca.py`, an independent client of the installed libca, to process
the two existing measurement heads concurrently. It preserves the actual
fanout/admission path and holds a later response only after an earlier partial
response was delivered. Raw DBR_TIME_LONG observations, exact native completion
deltas and counter/busy/cycle fields establish the exposed completion window.
No actual split within the bounded attempts is INCOMPLETE, never an inferred
PASS. The client checks its native structure layout against libca's exported
size/offset tables; CA timestamp seconds retain their explicit 1990 epoch.

The `outage` case drops one unit's real UDP responses, checks all public input
alarms and selected CA/PVA publications, observes bounded canary-only probing,
and restores responses for same-value recovery. A changed valid value from the
other unit establishes isolation. The `cleanup` case raises a setup failure
after real IOC initialization. `--reverse` changes the order of fresh case
instances. SIGINT and SIGTERM preserve native exit 130 and 143, with final
client, IOC, repeater and worker receipts retained even on interruption.

`--replay-wire` evaluates a separately frozen captured-input directory using
`--proof-sha256`; it does not start an IOC or establish a new integration run.
Missing files/members are INCOMPLETE, while observed mixed/duplicate members
fail. The external `wrong-value` and `no-pva` controls exercise the real runtime
value/discovery paths. Qualification status and exact results belong to the committed application qualification record linked above.

No whole-device timestamp equivalence, monitor-update, v3 wire, legacy-comparison,
equipment, deployment, service lifecycle or full application acceptance is established.
Native verdicts and separate stdout/stderr remain retained. A stopped IOC or
worker does not turn a failed or incomplete case into PASS.

## Installed AP8932 Startup

`test_apcpdu_startup.py` uses an existing APC installation's actual binary,
DBD, DB, generator and module/unit loaders. It does not rebuild or edit that
candidate. This is separate from the generated 400-record application above:
the selected installed candidate has 544 records and 358 SNMP inputs per unit.
The generator produces a complete two-unit configuration with 716 GET bindings.
All endpoint addresses are loopback, secrets are private disposable values,
and each case owns fresh IOC processes and UDP sinks.

```bash
APC_INST=/absolute/path/to/apcpdu
STARTUP_TEST=tests/rewrite/test_apcpdu_startup.py
python3 "$STARTUP_TEST" --apcpdu "$APC_INST" --output work/apcpdu-installed-startup
```

Select `--case valid`, `--case invalid` or `--case failed-state` to run a
subset alone. Valid v1/v2c and all three v3 security levels reach iocInit,
register both units' actual records and enter the shell. Negative cases put
missing-file, schema, endpoint-reference, duplicate-profile and missing-privacy
errors before any unit or after the first unit's loader; they must exit 1
before iocInit or the interactive-shell marker. The separate Failed-state
case sets a nonexistent worker path and continues the outer script through
the observed initialization failure; the installed main must reject it.

`--case invalid --control continue-after-error` omits the outer error-break
setting. This control must fail: in the measured candidate it continues through
iocInit and the shell and returns 0. Missing installation inputs are Incomplete/2.
Outputs preserve stdout and stderr separately, native IOC and generator status,
record names, loaded mappings, source/library hashes and process cleanup.
The enclosing scripts are controlled test inputs. The deployment `st.cmd`,
service lifecycle, remote SNMP authentication and CA/PVA values remain outside
this runner's qualification.

## Scope And Prerequisites

Linux x86_64, Python 3, GNU make, Perl, a C++ compiler, ldd and an existing
shared-library installation of EPICS Base 7.0.10 or a later 7.0 release are required. No installation
is performed. Run from the rewrite checkout. The runner creates
`configure/RELEASE.local` using `--base`; an existing differing override
is rejected. The effective Base, RULES and install location are checked
before building. Site overrides must not introduce other production code.

## Execution

Use the existing Base path and a new evidence directory. Each invocation
below is one physical line. BASE_PATH is an operator-selected variable.

```bash
BASE_PATH=/absolute/path/to/installed/base
python3 tests/rewrite/run_independence.py --base "$BASE_PATH" --output work/r1-evidence
```

The separate native products additionally require an installed Net-SNMP library and
`net-snmp-config` with the catalogue APIs used by the shipped source.
`NET_SNMP_CONFIG` selects that build tool for the separate native product.

The runner forces the real application build with `make -B -j2 --output-sync=recurse`; it never
builds or modifies the selected Base. Evidence is retained on success and
failure. Repeating a run requires a different `--output` directory.
The process returns zero only when every foundation check passes.

## Observations And Evidence

`results.json` records check outcomes, object names, selected Base,
source/product SHA256 values, loaded-library paths and repeater cleanup.
Adjacent files retain build/configuration/dry-run commands and output,
dependency contents, ldd output, startup files, IOC stdout/loader stderr,
negative controls and per-command exit outcomes.

The real IOC loads the generated registration, reports its capability,
processes a standard longin through PROC and prints its fields. A trace
line is mandatory: constant initialization alone cannot pass processing.
Unknown commands in a script beginning with `on error break` and a missing
startup file must fail. Invalid CLI/Base paths must fail before changing
configuration or building. Dynamic library checks cover actual loader
initialization as well as the link dependency listing.

The runner owns its private caRepeater and waits for termination. Normal
IOC completion is observed through its real exit status. Timeouts are
failures, with forced termination recorded in command outcome files.
Concurrent IOC tests use different private CA ports.

## Limits

PASS qualifies only the independent build and Base foundation. It does
not qualify SNMP requests, conversions, queues, native session cleanup,
APC CA/PVA consumers or in-flight lifecycle behavior. Module-thread
qualification requires the separate lifecycle runner below.
The foundation fixture exercises standard Base support. The product also
registers the eleven candidate snmp3 DSETs; the separate record runner below
qualifies their executed paths. There are no IOC session commands. Full two-OS
and one-hour resource checks remain separate work.
Startup command-error propagation requires `on error break`; the Base
script default remains unchanged.

## Lifecycle Verification

Use the same existing Base path and a new directory:

```bash
bash tests/rewrite/test_lifecycle.bash --base "$BASE_PATH" --output work/r2-evidence
```

This runner first executes the complete shipped independence runner, then
builds a separate tests/rewrite product. The default production build remains
unchanged in scope; it does not compile the test product. The separate test
product links the same snmp3 library and its actual generated Base
registrar. No internal mock replaces thread creation, join, processing or
Base shutdown. Test code never enters the production support library.

Eight case processes exercise normal IOC PINI/shutdown, cold fallback,
pre-init error, partial iocBuild error, explicit/repeated stop, direct Runtime
concurrent stop/repeated activations, actual OS-limit failure and two isolated
databases. The module case runs twenty activations with eight real joinable
caller threads per activation. Test owners join the callers. A separate
Base testdb cycle checks actual record fields and hook restoration after cleanup.
It also requires the same process-owned Config snapshot and frozen flag after
both real database cleanups.

The failure case requires non-root Linux execution with an effective
RLIMIT_NPROC restriction. It initializes Base thread facilities and Runtime,
limits only the child, calls real epicsThreadCreateOpt and restores the limit.
An ineffective limit fails the case. The case then executes the shipped Main
source under a renamed test entry point: a successful Continue-policy script
must still exit 1 because Runtime retains Failed. This direct Main/module
case does not claim an actual iocInit failure integration test.

The main results.json records named checks, input/product SHA256, actual
loaded-library paths and private repeater cleanup. Per case, the command, stdout,
stderr, exit status (`<name>.rc`) and startup scripts remain alongside it; the exit status of the private repeater is in
`repeater.returncode`.
Normal cases require exit 0. Intentional script/failure cases require exit 1;
that expected exit never represents an unobserved graceful success. A timeout
or forced termination always fails. Before execution, a differing local Base
selection or an existing output directory is rejected.

The lifecycle checkpoint has no SNMP request, production completion callback,
queue, native session or worker. In-flight shutdown/FLNK, callback pressure,
storage quiescence, two-OS, sanitizers and one-hour resource qualification
require later implementations and real integration tests. The existing Base
callback-queue issue remains an unresolved external dependency for those tests;
this checkpoint neither patches Base nor demonstrates that issue resolved.

## Configuration verification

Run the complete configuration checkpoint with the existing Base path and a
new evidence directory:

```bash
bash tests/rewrite/test_config.bash --base "$BASE_PATH" --output work/r3-evidence
```

With `--products DIRECTORY` the cell judges the configuration documents only, with the programs and libraries of that directory. The directory holds both together, as the directory `products` in an output of `build_r5_sanitizers.py` does. The negative controls of the configuration use this form.

This invocation runs the complete foundation and lifecycle runners first,
including actual rebuilds. It then executes the shipped ConfigTest, native
helper, IOC, and [startup example](config/startup.cmd). Generated secrets are
disposable fixtures in a private evidence directory; no real credentials are
required. IOC/support production targets exclude test source. Separate native
test products are declared in `snmp3App/native/tests` and audited independently.

| Area | Actual exercised path |
| --- | --- |
| Strict JSON | Production YAJL callbacks, JSON5/comments/duplicates/UTF-8 rejection, depth/size/entry bounds |
| Schema | Profile defaults and limits, all security levels, numeric endpoints, OID and capacity validation |
| Secrets | Real opened files, effective ownership when supported, modes, symlink/directory/FIFO/content rejection |
| Publication | Exact retained snapshot/revision on failure, whole replacement, concurrent bind/freeze races |
| Owned values | Actual shipped Value factories/accessors, limits, binary lifetime, floating bits, exception tags |
| Native catalogue | Actual enumeration and crypto calls, every advertised algorithm, loaded native library hashes |
| Helper faults | Real spawn failure, malformed/oversized output, timeout, closed stdout, wait/reap identity |
| IOC startup | Generated registration, pre-PINI freeze, iocBuild/init/stop rejection, Continue-policy preservation |
| Operator contract | Shipped JSON/startup example, command help, numeric reports, diagnostic secret exclusion |

The race gate waits at the external process boundary and then execs the
production helper. Positive capability checks never substitute an internal
native function or catalogue. Fault scripts replace only the selected child
executable for negative cases.

`results.json` records named checks, component assertion counts, actual loaded
library paths/hashes, unchanged source/product hashes, fixture hashes/metadata,
native observations, and cleanup. Per-case stdout, stderr, command outcome,
and startup files remain in the evidence directory. Unreadable fixture content
is hashed before its deliberate permission restriction; metadata identifies it.

The runner requires five-second helper deadlines to return within its outer
ten-second allowance and verifies the recorded child PID/start-time is absent
after return. A helper failure preserves the exact valid snapshot. The private
repeater is waited for; a timeout or forced process termination fails the run.

If the environment cannot create a real differently owned secret file, the
receipt records `V3.3_wrong_owner` under `not_run`. This condition does not
produce a simulated PASS. Non-root Linux with effective RLIMIT_NPROC limits
remains required by the lifecycle regression.

Unique generated secret sentinels must be absent from actual module diagnostics
and the JSON receipt. Plaintext fixture files intentionally contain disposable
secret data; they are not diagnostic output. Retain evidence privately.

PASS qualifies the configuration and idle-thread checkpoint for the identified
products and environment. Actual SNMP session/discovery, native response
ownership, record binding/conversion, queues, two-OS, sanitizers, and sustained
resource qualification are outside this runner. The
[configuration reference](../../docs/snmp-rewrite-config.md) defines exact limits
and startup behavior; it does not advertise IOC SNMP device communication.

## Native Transport Verification

The [native transport reference](../../docs/snmp-native-transport.md) supplies
the actual preflight, adapter and separate ASan/UBSan commands. Its fixture links
the real installed Net-SNMP agent library and listens on private loopback ports.
The adapter matrix covers versions/security/algorithms, process-pinned USM
compatibility, native retries, positional/typed ownership, large FD and EINTR,
pending close/reentry and actual external UDP faults. No internal mock replaces
the native or adapter path. Native dependencies remain excluded from the IOC.

Run the complete configuration regression after native changes to qualify the
current IOC/support products; previous PASS receipts retain their original
hashes. Native component acceptance does not imply production worker, record,
hardware, two-OS or sustained resource qualification.

## Address Worker Verification

The [worker reference](../../docs/snmp-worker-reference.md) defines implemented
R5 commands, charge/retirement, IPC/timer/storage limits and actual verification
commands. Build the separate test products before the component/IOC runners:

```bash
make -C tests/rewrite -j4
bash tests/rewrite/test_r5_components.bash --output work/r5-components
bash tests/rewrite/test_supervisor_ioc.bash --ioc --output work/r5-ioc
python3 tests/rewrite/test_qualification.py --output work/r5-qualification
bash tests/rewrite/test_r5_operator.bash --output work/r5-operator
```

The actual generated IOC registrar exercises pre-PINI readiness, live limits,
retired-but-unconsumed incomplete stop, nonblocking reconciliation, two isolated
activations and concurrent stop of a SIGSTOP-blocked real worker. Each servicing
thread is joined once and every actual worker PID is waited for. The component
caller uses shipped Runtime APIs; it does not substitute a record DSET.

Qualification includes exact deadline batching/FIFO, all owned types and aliases,
caller mutation, two-address isolation, zero-byte recovery, actual SET commit
followed by worker loss without replay, full/partial/coalesced/stale/malformed IPC,
bootstrap/executable/library rejection, early expiry during real Native/discovery,
live admission/limit/consumption races, high FD, restart exhaustion/backoff,
immutable post-freeze file changes and real pinned-USM conflict. Actual positive
traffic traverses Config/Scheduler/Supervisor/IPC/Worker/Native/agent/consumer.
Only outer process, filesystem or socket boundaries supply faults.

The `timers`, `ipc-hold-retired`, `ipc-partial-timeout` and `ipc-full-channel` cases (`python3 tests/rewrite/test_qualification.py --cases timers ipc-hold-retired ipc-partial-timeout ipc-full-channel --output work/r5-qualification-wake`; the default case list includes them) read the supervisor's wake sources from the driver's own loop with equalities: an idle supervisor holds no event timer and polls its worker every 100 ms; a contained worker is polled every 10 ms; a hung-up channel leaves the wait set; a channel with unsent bytes is waited on for write readiness; with the IPC proxy withholding the Retired frame of an answered member, the end of its retire grace (the deadline plus 1 s) is the supervisor's next event timer, and once a stopped worker is contained no event timer lies in the past, and the containment follows the end of the grace within 50 ms; a frame that stops after one byte arms the 1 s partial-frame limit of a ready worker as an event timer, and the containment follows that timer within 50 ms. The loop that combines these is exercised by the `wake-loop` case of `test_records.bash`, which also pairs each worker native completion with the supervisor's acceptance of its Result frame (at most 2 ms), and by the `stop-enqueue-failed` case of `test_records.bash`. The `wake-loop` case also idles for 22 s and reads the worker's `worker_loop idle` lines: the iteration count of the idle worker over 10 s, the difference of two consecutive idle lines of one worker that are 9.5 to 10.5 s apart, is at most 30, and at least one such pair must exist.

The worker's own wake rules are exercised by qualification cases (`python3 tests/rewrite/test_qualification.py --cases ipc-withhold-bootstrap ipc-stall-batch ipc-hold-close native-retransmit native-multisession ipc-forward ipc-bulk --output work/r5-qualification-worker`; the default case list includes them, and `ipc-withhold-bootstrap` takes about 5.3 s because it waits for the 5 s limit) that isolate each timer from the supervisor's actions: `ipc-withhold-bootstrap` (the proxy withholds Bootstrap and Close: the worker ends itself at its 5 s limit), `ipc-stall-batch` (one byte of a Batch and nothing after: the 1 s partial-frame limit acts), `ipc-hold-close` (every Close withheld: the batch deadline of a request to an agent that never answers ends the request), `native-retransmit` (the library's second attempt follows the first by its 300 ms timeout), `native-multisession` (a second, idle session of the same worker does not discard the pending timer of the first one), `ipc-forward` (Retired follows Result within 5 ms) and `ipc-bulk` (100 SET and then 100 GET members of one octet string: a Batch and Result frames larger than 64 KiB cross 4 KiB send buffers that the proxy reads slowly). Each of these commands needs an `--output` directory that does not exist yet. The interval per record of the worker path is measured with `EPICS_BASE=/abs/base python3 docs/snmp-performance/tools/run_fixture_module.py --output /abs/new-dir --delays 0` (0 ms added round trip); the plan repeats that interval with the measurement tool of its step 2, which is not built.

Run separate ASan/UBSan products through the worker reference's selected-product
commands. Private stderr must be present and free of sanitizer reports and secret
sentinels. Base/system/vendor dependencies remain uninstrumented; leak, TSan,
two-OS and sustained resource checks are excluded. No internal positive response
or Ready fixture replaces the actual selected worker.

After production changes, run complete current configuration regressions (which
include R1/R2) and both native phases against the same selected Base:

```bash
bash tests/rewrite/test_config.bash --base "$BASE_PATH" --output work/r5-regressions
python3 tests/rewrite/test_native.py --phase preflight --output work/r5-native-api
python3 tests/rewrite/test_native.py --phase adapter --output work/r5-native-adapter
```

Each PASS qualifies its identified current sources/products, not historical
receipts or record integration. A completion record must map all V5 gates and
include full third-person implementation and second-person operator review.
Privilege-dependent wrong-owner remains an explicit NOT RUN when unavailable.
Evidence directories are mode 0700, generated secrets mode 0600, failed runs are
retained, and diagnostic drops or unwaited children fail qualification.

## Record Verification

Build the current test product and run each case with a new private output
directory. All traffic traverses the shipped record/DSET/Runtime/Scheduler/IPC/
worker/native path and a real loopback agent. Base record support, its callback
queue, FLNK and isolated shutdown run unchanged.

The endpoint `Local` has a native timeout of 2 s, so that a pause of the proxy or of the host does not end a request that
the agent answers. The profile `Local` keeps 100 ms for the endpoints that drop every request and use it. The cases
`retirement-flow`, `chain-flow`, `final-clauses` and `scan-proc` set their own timeout for the profile `Local`, and it
holds for the endpoint `Local` too. In `alarm-flow` the proxy also drops replies on the endpoint `Local` on purpose; each
such request ends by the native timeout after 2 s, before its record deadline of 5 s.

The case `wake-loop` needs `gdb`. It runs the program a second time with `gdb` attached and
`tests/rewrite/helpers/loop_order.gdb`, which records the order of the calls of the servicing thread; the times of the
first run stay without a debugger.

```bash
make -C snmp3App/native/tests -j4
make -C tests/rewrite -j4
bash tests/rewrite/test_records.bash --case baseline --output work/r6-records
python3 tests/rewrite/test_records.py --case scan-proc --output work/r6-scan-proc
python3 tests/rewrite/test_records.py --case alarm-flow --output work/r6-alarm-flow
python3 tests/rewrite/test_records.py --case chain-flow --output work/r6-chain-flow
bash tests/rewrite/test_records.bash --case queued-simm --output work/r6-queued-simm
bash tests/rewrite/test_records.bash --case delayed-simm --output work/r6-delayed-simm
python3 tests/rewrite/test_records.py --case boundaries --output work/r6-boundaries
bash tests/rewrite/test_records.bash --case retirement-flow --output work/r6-retirement
bash tests/rewrite/test_records.bash --case edges --output work/r6-edges
bash tests/rewrite/test_records.bash --case alarms --output work/r6-alarms
python3 tests/rewrite/test_records.py --case active --output work/r6-active
bash tests/rewrite/test_records.bash --case policy --output work/r6-policy
python3 tests/rewrite/test_records.py --case numeric --output work/r6-numeric
bash tests/rewrite/test_records.bash --case shutdown --output work/r6-shutdown
bash tests/rewrite/test_records.bash --case queued-shutdown --output work/r6-queued
bash tests/rewrite/test_records.bash --case stop-queued --output work/r6-stop-queued
python3 tests/rewrite/test_records.py --case active-unforced --output work/r6-unforced
bash tests/rewrite/test_records.bash --case accounting --output work/r6-accounting
bash tests/rewrite/test_records.bash --case deadline-queue --output work/r6-deadline-queue
bash tests/rewrite/test_records.bash --case near-deadline --output work/r6-near-deadline
bash tests/rewrite/test_records.bash --case rebuild --output work/r6-rebuild
bash tests/rewrite/test_records.bash --case rebuild-maximum --output work/r6-rebuild-maximum
bash tests/rewrite/test_records.bash --case rebuild-drained --output work/r6-rebuild-drained
bash tests/rewrite/test_records.bash --case rebuild-abandoned --output work/r6-rebuild-abandoned
bash tests/rewrite/test_records.bash --case stop-inflight --output work/r6-stop-inflight
bash tests/rewrite/test_records.bash --case stop-enqueue-failed --output work/r6-stop-enqueue
bash tests/rewrite/test_records.bash --case stop-downstream --output work/r6-stop-downstream
bash tests/rewrite/test_records.bash --case wake-loop --output work/r6-wake-loop
bash tests/rewrite/test_records.bash --case live-detach --output work/r6-live-detach
bash tests/rewrite/test_records.bash --case repeat-detach --output work/r6-repeat-detach
bash tests/rewrite/test_records.bash --case reply-time --output work/r6-reply-time
```

| Case | Shipped fixtures and observed boundary |
| --- | --- |
| baseline | records.db and record-output.db; all eleven DSET kinds, independent handles, exact Counter64 and long strings, refused live links, direct DTYP identity checks, actual GET/SET callback pressure |
| edges | record-edges.db and record-order.db; startup rejection, Base SIZV clamps, precision/capacity rejection with prior-data preservation, binary/OID/IPv4 input, FLNK before PACT clearing, six input simulation switches/SDLY, ai RAW, actual binary32 SET/GET bits across four rounding modes, unusable SET rejection and maximum lsi/lso payloads under live queue limits |
| alarms | record-alarms.db and actual outer UDP response dropping; all eleven record kinds receive native timeout before their 5000 ms record deadline, preserve record-specific UDF/publication state and report COMM/INVALID; a separate 1 ms record deadline is observed as IPC Deadline |
| active | record-active.db; actual 750 ms UDP response delay, dbPutField on all five active outputs, immutable first payload and latest RPRO value, exact DBR_INT64, 200-byte first lso payload, Base FLNK, same-value explicit retry, configured native retry and separate GET after successful SET response loss |
| policy | record-policy.db; three first-pass/completion IVOA branches for all five outputs, initial/live longout OOPT rejection, synchronous/delayed output simulation, terminal release/error/FLNK when DSET is bypassed, ao drive/rate/OVAL capture, lso supervisory/closed-loop DOL, short IVOV and Base pre-DSET capacity boundary with actual SET/GET |
| numeric | record-numeric.db; all 68 advertised numeric GET pairs, including 48 native-tag/waveform-FTVL pairs; all 20 numeric SET pairs; range/precision boundaries, previous data and NORD preservation after valid input, complete Counter64 range, nonfinite input and rejected SET with separate native GET |
| shutdown | An actual module callback has entered but waits for a held Base record lock; drain expiry closes the gate, shutdown waits for the lease to finish and restart is refused |
| queued-shutdown | An external callback holds the actual Base queue; a module completion remains queued after gate closure/detach and retains its storage until actual isolated queue cleanup |
| stop-queued | record-queue.db and actual outer UDP response dropping; a stopped worker leaves a Deadline-selected predecessor retirement-pending while a Base RPRO successor is queued behind it, then `Runtime::stop`, the operation behind `snmp3Stop`, completes the successor once and reaps the predecessor; the `stop_queued` event in `record-observations.json` records the wait rule of the [stop-queued case](#the-stop-queued-case) |
| alarm-flow | records.db and record-output.db; real SETs establish agent values, then each of the six input types completes a valid GET before each of eight external response faults. Checks prior bytes/UDF/LEN/NORD, native-success history, no failed publication, Base FLNK, actual DBE_ALARM subscriptions, native error metadata, competing ai limit/UDF alarms and recovery. |
| chain-flow | record-chain.db with the existing input/output records; all eleven source types drive actual FLNK observers and a native ai target on success, protocol failure, deadline and duplicate response. Independent IPv4/IPv6 fanout targets reverse response delays. |
| queued-simm | record-active.db and record-queued-simm.db; five output types switch SIMM while their second SET is actually queued behind retirement, on normal and never-sent Deadline paths. Real GETs distinguish delivered and undelivered payloads; DBE_ALARM metadata observes the changed deadline message. |
| delayed-simm | record-active.db and record-delayed-simm.db; five output types change SIMM from YES to NO while their delayed simulation (SDLY 0.01) waits behind an external callback that holds the actual Base queue; each delayed processing ends once with WRITE/INVALID, one FLNK, no native generation and no SET, and the following processing sends one SET through the 750 ms delayed UDP proxy that completes with NO_ALARM |
| boundaries | record-boundaries.db; independent Binding/SIZV/NELM limits for octets, formatted OID/IPv4 and arrays; full previous-input preservation, text SET termination/LEN/capacity rejection and real Base oversized VAL$ handling with separate native GETs. |
| retirement-flow | record-retirement.db; six input types retain two charged generations behind actual retirement, allow independent-address GET progress, complete normal/never-sent Deadline paths and recover through explicit retry; input DBE_ALARM message events. |
| final-clauses | record-final.db; actual Pending/Queued/Running callback ownership across the original deadline, exact int64out drive clipping above 2^53 and positive/negative adjacent-halfway SET/GET in four ambient modes. |
| scan-proc | records.db and record-output.db; all eleven record types use actual .1 second periodic scan and active PROC writes against 750 ms delayed UDP responses. Periodic scan reaches two generations and observes LCNT while active without RPRO. Two PROC writes while active coalesce into one successor. Each route requires two completions, two Base FLNK executions, NO_ALARM and two matching native requests/responses; no direct record-processing substitute drives the periodic path. |
| active-unforced | record-active.db; no external callback holds the Base consumer, so each of the five outputs is rewritten while its first SET is delayed 750 ms and the reprocess is admitted behind the first request's native retirement; two generations, two completions, the latest value on the wire and NO_ALARM; the case reports in how many trials the queued-behind-retirement branch ran and the Result-to-Retired gap |
| accounting | record-active.db; three trials of the unheld rewrite observe the window with one consumed generation awaiting retirement and one queued (count 2, charged bytes twice a single generation); a count limit of 1 rejects the reprocess synchronously as WRITE/INVALID with PACT cleared, and raising the limit admits an explicit request |
| deadline-queue | record-queue.db and actual outer UDP drop-all; the Retired frame of the worker is held past the retire grace so that the supervisor contains it, and three sampling trials with a 1000 ms budget measure reap, relaunch and Ready after that containment, one below-threshold and one above-threshold budget trial follow, and a follow-up SET after the unsent generation is observed; each trial records the put-to-dispatch interval, the AMSG, the alarm and the report counters, and the case reports the threshold as the range over every relaunch it measured |
| near-deadline | record-queue.db and an outer UDP response delay of 300 ms; ten fresh processes with record budgets of 314 to 322 ms place the response just before the deadline and report whether the worker was contained after its result had been selected |
| rebuild | record-queue.db and actual outer UDP drop-all; the stop-queued state (a stopped worker, a retirement-pending predecessor and a queued Base RPRO successor) is stopped and cleaned up in isolation, then the same process loads the databases again and starts a second activation; the second activation runs the complete baseline on a new worker, the first activation's worker is gone, and the report counters start again at zero |
| rebuild-maximum | record-rebuild.db (`lso`/`lsi` of SIZV 32767 on fixture index 27, bindings of capacity 32766) and actual outer UDP drop-all; the address queue byte limit is set to 4 MiB, a 32766-byte SET is held retirement-pending by a stopped worker while a second 32766-byte SET is queued behind it through RPRO and a 32766-byte GET is unfinished; `Runtime::stop` completes the queued SET and the GET once each with a communication alarm and no published input, the drain succeeds and the state is Stopped; after isolated cleanup the same process loads the databases again, a new worker starts, the agent holds the first SET only, and one 32766-byte SET and GET on the new database complete with the full length |
| rebuild-drained | records.db and record-output.db; an external callback holds the actual Base queue while one module completion waits behind it and the IOC shutdown starts; the runtime thread ends at its 2 s stop bound, the record drain starts after its join, and the queue is released 1 s after that exit is observed, inside the 2 s record drain budget; the completion is finalized once, the drain succeeds, the state is Stopped with no context, and the second activation runs the complete baseline on a new worker while the first worker is gone |
| rebuild-abandoned | records.db and record-output.db; the queued-shutdown state (a module completion held in the actual Base queue past the record drain budget, finalized once by isolated cleanup, state IncompleteStopped, restart refused), then the same process loads the databases again and runs iocInit: every record of DTYP snmp3 is refused at initialization with a null DPVT and a pending LINK/INVALID alarm, the activation and thread counts do not change, no batch is queued to a worker in the 0.5 s after iocInit, a direct start is refused, and no context exists after iocInit, the second stop or cleanup |
| stop-inflight | record-stop.db (the eleven Timeout records of the alarms case, each with a FLNK to one counter) and actual outer UDP drop-all; all eleven records are admitted on one address, the case waits until a batch is on the worker channel and stops the runtime; one generation is sent and the others are queued, and every record completes once as a communication alarm with INVALID severity, no native publication, PACT and waveform BUSY clear and exactly one FLNK each, the drain succeeds and the worker is reaped |
| stop-enqueue-failed | record-stop.db and actual outer UDP drop-all, three processes; the low-priority Base callback queue is filled by an external blocker before the eleven records are admitted, so every completion enqueue is refused and the stop retries them; released while the runtime thread still runs, or after its 2 s stop bound while only the record drain retries, every record completes once with a communication alarm and one FLNK and the drain succeeds; released after the drain budget has expired, the drain fails, the stop returns without waiting for the queue, the records stay active with PACT set, restart is refused and the isolated cleanup finalizes the eleven completions once without FLNK; while the refused enqueues are retried the loop passes 10 to 100 times in 300 ms, the first process's stop returns within 50 ms of the last record completion (the release of its terminal), as `last_completion_to_return_us`, and the second process's drain closes callback entry within 5 ms of it, as `last_completion_to_drain_end_us` |
| wake-loop | a generated database of 200 longin records on an actual outer UDP drop-all endpoint plus one record on the answering agent, one process; the idle loop passes at most 130 times in 10 s and, over a 22 s idle phase, the idle worker iterates at most 30 times in 10 s; ten single reads started on an idle loop each complete within 40 ms; a worker killed from outside three times is reaped within 20 ms of the kill and the loop passes at most 10 times while its channel is hung up; with the worker stopped, the 200 records admitted, every lock set held and the stop requested, all 200 terminals are handed to the callback queue (more contexts than one 128-visit pass covers), and the order of the calls that `gdb` records shows a second call of the service before the thread waits; after the worker is continued and reaped and the locks are released, the stop returns within 100 ms and every record completes once |
| stop-downstream | record-stop.db with every FLNK pointed through a Channel Access link at a record in another lockset, and actual outer UDP drop-all, two processes; the downstream record's lock is held past the drain budget while the runtime stops: the stop completes with every record completed once, the drain succeeded and the worker reaped, no downstream processing while held, and eleven downstream processings (one per link; Base keeps one pending put per CA link) on Base's CA link thread after the release; held through the IOC shutdown instead, the snmp3 stop completes first and Base's CA link shutdown waits for the lock; the downstream count after that release is reported, not asserted |
| live-detach | record-stop.db and actual outer UDP drop-all, two processes; an input and an output record are replaced through Base's own link put while their requests are in flight, after they complete, after the operator stop, and, in the second process, during the record drain of a stop whose completions the full Base callback queue refuses: Base refuses every attempt, each record keeps its context and binding, and each in-flight request completes once with a communication alarm |
| repeat-detach | record-stop.db ai/ao plus the baseline databases; idle isolated shutdown, first detach at AfterCloseLinks, two real INP and two real OUT puts, retained contexts at BeforeFree and zero contexts after testdbCleanup; every refusal preserves the original full INST_IO text/type and dset with null dpvt/context record pointers |
| support-transition | record-support.db passive ai/ao; five fresh-process modes combine DTYP and compatible INP/OUT puts, first transfer to Base Soft Channel, post-detach refusal and rejected return to snmp3 |
| live-dtype | record-dtype.db passive ai/ao; four fresh-process modes exercise idle refusal, active mismatch, restoration before completion and changed-DTYP isolated shutdown, with real UDP and Base lifecycle observations |
| reply-time | record-time.db, loaded once with `TSE=-2` and once with `TSE=0`, and record-time-subscription.db, behind an outer UDP proxy in `pass` mode and one that drops every reply; all eleven record kinds, an error status, a request without a reply, a group of eight records, three state records, an input record and a long string output record whose `TSE` comes from a `TSEL` link, a simulated completion, two requests after the stop, three requests that no reply ends: at a deadline, behind a proxy that delays each response by 1 s, with a killed worker, and with a stop, two output records that get no reply, a security report, a reply that the worker rejects behind a proxy of its own, a request whose channel is lost, and first one round of each of two subscriptions of the record program, behind a delaying and a dropping proxy of their own; the checks are in [Reply time checks](#reply-time-checks) |

### Diagnostics of the record cases

#### The wake-loop case

The `wake-loop` case reads two idle lines of one worker 9.5 to 10.5 s apart. The first idle line comes 10 s after Ready and the second 20 s after, so the case observes for at least 20 s after Ready and waits 22 s. It checks `worker-idle-iterations-within-bound` in the `workers.stderr` file of its output directory.

#### The stop-queued case

A record cell that stops the runtime behind a Base reprocess must first observe that reprocess. The Base function `recGblFwdLink` clears RPRO and hands the record to `scanOnce`. Between the completion of the predecessor and the reprocess, the record shows neither PACT nor RPRO.

The `stop-queued` cell therefore counts FLNK of `Records_QueueCompleted` from before the predecessor completes. It waits up to 3 s for one of two results:

- A queued successor holds PACT (`wait_exit` is `queued`).
- The counter has risen by 2, so a rejected reprocess has completed its own FLNK (`wait_exit` is `rejected`).

Otherwise the cell records `timeout`.

A run writes its `stop_queued` event to `record-observations.json` and its trial output to `records.stderr` in the output directory of the run. Under an output of the negative-control runner `controls.pl`, these files are in:

- `<control>/cell/run/` and `reference-record-stop-queued/run/`;
- `<control>-attempt2/cell/run/` and `reference-record-stop-queued-attempt2/run/` when `controls.pl` runs an Incomplete control again. That second run decides the outcome.

The event carries `wait_exit` and the record state when the wait ended: `wait_rpro`, `wait_pact`, `wait_generation`, and `wait_flnk_delta`. A passing run shows `queued`, 0, 1, 2, and 1. The `pact` and `generation` fields are read after the stop has drained the record, so they do not describe the wait.

A run is inconclusive in either of two cases:

- Its event shows `timeout`.
- It has no event, and its `records.stderr` has a `record test failed after N checks` line. That trial stopped before the wait, and the line names the failed step.

For such a run, the runner writes the events, skips the product checks, and reports `aborted`. The runner is `test_records.bash`, which the controls of `controls.pl` also run; the thread sanitizer cell runs `test_records.py`, which does the same. `controls.pl` counts it neither as a passing reference nor as a detected defect. Rerun it. If a timeout recurs, the `wait_` fields show which of three states applies:

- The reprocess was never scheduled (RPRO is set).
- The reprocess is pending (neither PACT nor RPRO).
- The record held PACT without a generation increase.

A run without the event and without the failure line ended without its failure report, such as inside the stop under test. The file `records.stderr` and the exit status show where it ended; the status is in `records.rc` (`test_records.bash`) or `records.receipt.json` (`test_records.py`). The product checks of that run are judged and fail. A trial that exceeds the 180 s child bound is killed, shows 1 as the second value in `records.rc` (`test_records.bash`) or `forced_cleanup` in `records.receipt.json` (`test_records.py`), and is judged the same way. `controls.pl` counts neither kind of run as a detected defect.

#### Receipts of the verification runs

Receipts keep the sources, headers, products, and libraries; the argument vector without secrets; the monotonic identity and events; the terminal consumption; the native observations; the file descriptor and PID cleanup; and every child wait. Generated secret sentinels must be absent from diagnostics. A PASS qualifies the identified invocation only. Full completion also requires current foundation, configuration, lifecycle, and native regressions and full reviews.

### Reply Time Checks

With `TSE=-2` a record takes the time at which the worker received the reply that gave its outcome, and the current time when no reply gave it. With `TSE=0` Base stamps the record with the time of its processing. The case `reply-time` of `test_records.bash` checks this for records that send their own request and for one round of each of two subscriptions, and the case `reply-time` of `test_reply_driven.bash` for the records of a subscription in the production IOC.

The column Clause names the statement that a check comes from. `TSE` -2, `TSE` 0, Input record, Output record, Error reply, Without a reply, Deadline and State record are the rows of the two tables in [Time stamp of a record](../../docs/snmp-record-behavior.md#time-stamp-of-a-record), and One reply is the sentence between them. Result frame and Frame version are the frame form in [the worker reference](../../docs/snmp-worker-reference.md).

The proxy, the supervisor and the test read the monotonic clock for an event; `TIME` is a wall-clock time. Each run reads the offset between the two clocks before its first and after its last request. A lower bound uses the smaller of the two offsets and an upper bound the larger one.

The case of `test_records.bash` processes one record at a time, except the eight records of its group, which process together, and the seven records of its two subscriptions, whose locks it holds together. It holds the lock of a record until the result has arrived, and 20 ms longer; so the processing of the outcome is at least 20 ms later than the receipt of the reply, and the two times cannot be confused. A request that a reply answers has a native timeout of 2 s or more, so a pause of the proxy or of the host below that does not end it. The program reads the receive time from the result that the supervisor decoded, before the record processes. The time that the device support writes does not pass through that reading.

| Check | Clause | Claim | Input and its distance from the boundary | State that the check reads, and what sets it | Expected value and its source |
| --- | --- | --- | --- | --- | --- |
| `reply-time-observed` | The run itself | The run holds every row of the case | 13 requests with `TSE=-2`, the same 13 with `TSE=0`, two request records with a `TSEL` link, one group, three state records, one simulated completion, two requests after the stop, three requests that no reply ends, two output records that get no reply, a security report, a rejected reply, one round of each of two subscriptions, one request whose channel is lost | The events of the program | The counts of `record-time.db` and `record-time-subscription.db` |
| `frame-time-present` | Result frame | A result frame carries the time of its reply, and none without a reply | The 12 requests with a reply and the one without, in both sets | The decoded result of each request | Present for a reply, absent without one |
| `time-within-bounds` | `TSE` -2 | `TIME` is not earlier than the forwarding of the reply and not later than the acceptance of the frame | The 12 requests with a reply, `TSE=-2`; a time taken at the send is earlier than the reply by the way through the proxy and the agent, more than 0.1 ms | `TIME` after the processing; the one `fault_response` of the proxy and the one accepted frame between the start and the end of the request | The times of the proxy and of the supervisor |
| `time-equals-frame` | Input record | `TIME` equals the receive time to the nanosecond | The six input kinds, `TSE=-2`, processed 20 ms after the receipt | `TIME`; the decoded result of the same request | The receive time of the result |
| `output-time-equals-frame` | Output record | The same for a SET | The five output kinds | The same | The same |
| `linked-event-time-equals-frame` | `TSE` -2 | A `TSE` of -2 that the `TSEL` link gives holds from the first processing on | A longin record with `TSE=0` whose `TSEL` names a record with the value -2, processed once; Base reads the link after the device support | The same | The same |
| `linked-output-time-equals-frame` | Output record | The same for the output record that Base stamps only after the device support | An lso record with `TSE=0` whose `TSEL` names a record with the value -2, processed once; the other four output kinds read the link before the device support and are not the boundary | The same | The same |
| `error-reply-time-equals-frame` | Error reply | A reply with an error status is a reply | An object that the agent answers with `genErr` | The same | The same |
| `report-reply-time-equals-frame` | Error reply | A security report is a reply: the record takes its receive time | A request of an SNMPv3 user that the agent does not know, which the agent answers with a report | The same | A security failure with a receive time, and `TIME` equal to it |
| `rejected-reply-time-equals-frame` | Error reply | A reply that the worker rejects is a reply: the record takes its receive time | A request behind a proxy that adds a variable to the first response | The same | A rejected response with a receive time, and `TIME` equal to it |
| `group-one-time` | One reply | The values of one reply have one `TIME` | Eight records of one group, which process one after the other | The eight `TIME`; the replies at the proxy in that time | One value, one reply |
| `no-reply-time-is-processing` | Without a reply | Without a reply `TIME` is the time of the processing | A request that the proxy drops (timeout 100 ms), and a request after the stop of the runtime | `TIME`; the wall clock right before the processing of the outcome and after its end | Between the two |
| `simulated-completion-leaves-no-time` | Without a reply | A request that Base completed in simulation leaves no time to a later processing | A record whose `SIMM` becomes YES after its result has arrived, with `SIMM` NO again and a request after the stop of the runtime | `TIME` after that request; the wall clock right before and after it | Between the two; the time of the reply is earlier by the stop |
| `tse0-time-is-processing` | `TSE` 0 | With `TSE=0` `TIME` is the time of the processing | The 13 requests with `TSE=0`, processed 20 ms after the receipt | The same, and the acceptance of the frame | Between the two, and not before the acceptance |
| `state-record-time-current` | State record | A state record has the time of its processing | An mbbi and a longin state record with `TSE=-2`, and a longin one whose `TSEL` gives -2 | `TIME`; the wall clock right before and after the processing | Between the two |
| `late-reply-time-is-processing` | Deadline | A request that ends at its deadline takes the time of its processing, also when its reply comes later | A longin record with `deadline_ms=500` behind a proxy that delays each response by 1 s; its profile waits 10 s, so only the deadline ends the request, and the reply leaves the proxy 500 ms after it | The result of the request; `TIME` after the processing, and again 500 ms after the proxy reports the delivery, a time assumed to be enough for the worker and the IOC to act on the late reply; the time of that reading | Outcome Deadline without a receive time, `TIME` between the two readings and unchanged, and the one delivery later than the outcome and before the second reading |
| `worker-failure-time-is-processing` | Without a reply | A request whose worker ends while it is in flight takes the time of its processing | A request to a proxy that drops every reply, with a profile that waits 10 s and a deadline of 5 s; the worker is killed once the proxy has reported the request | The result; `TIME` after the processing; the request at the proxy between the start and the kill | Outcome WorkerFailure or ChannelFailure, which the supervisor chooses by whether it reads the end of the channel or reaps the process first, without a receive time, and `TIME` between the two readings |
| `channel-failure-time-is-processing` | Without a reply | A request whose channel to the worker is lost takes the time of its processing | The same as for the worker, with the worker stopped by a signal once the proxy has reported the request, so that it cannot end first, and the supervisor's end of its channel then shut down | The same | Outcome ChannelFailure without a receive time, and `TIME` between the two readings |
| `stop-time-is-processing` | Without a reply | A request that a stop ends while it is in flight takes the time of its processing | The same as for the worker, with a stop of the runtime in place of the kill | The same | Outcome Stopping without a receive time, and `TIME` between the two readings |
| `no-reply-output-time-is-processing` | Without a reply | An output record without a reply takes the time of its processing | An ao and an lso record, the two kinds that the device support stamps by different conditions, behind the proxy that drops every reply (timeout 100 ms) | `TIME`; the wall clock right before the processing of the outcome and after its end | A native timeout without a receive time, and `TIME` between the two |
| `subscription-time-equals-frame` | Input record | A record of a subscription has the receive time of its reply to the nanosecond | One record of each of the six input kinds on a subscription of one hour, behind a proxy that delays each response by 1 s; the test holds the six locks before the reply can be there | Whether a record had processed when its lock was taken; the decoded result of each record; `TIME` after the processing; the requests at the proxy | No record processed early, one request, and `TIME` equal to the receive time of the result |
| `subscription-no-reply-time-is-processing` | Without a reply | A round of a subscription that gets no reply gives its record the time of the processing | One record on a subscription of one hour, behind a proxy that drops every reply, with a timeout of 1.5 s | The same; the wall clock before the lock is released and after the processing | No record processed early, a native timeout without a receive time, and `TIME` between the two readings |

The case of `test_reply_driven.bash` runs the production IOC. One subscription of 2 s reads six objects in two requests of three. Each request holds one record with `TSE=0`, which processes first, and two with `TSE=-2`. The last record of a round copies the six `TIME` to string records, which stay until the next round 2 s later. Four rounds are read; a reading that a new round interrupts is recognized by its two counters and does not count.

| Check | Clause | Claim | Input and its distance from the boundary | State that the check reads, and what sets it | Expected value and its source |
| --- | --- | --- | --- | --- | --- |
| `subscription-request-one-time` | One reply | The records of one reply have one `TIME` | The two records with `TSE=-2` of each request; they process one after the other | The copies of `TIME` of one round | Equal within each request, in at least three rounds |
| `subscription-requests-differ` | One reply | Another reply has another `TIME` | The two requests of a round; the second one leaves after the first reply | The same | Different |
| `subscription-time-within-bounds` | Input record | `TIME` is not earlier than the forwarding of the reply and not later than the processing | The same; the record with `TSE=0` of the request processes before the others, so a time taken at their processing is later than its `TIME` | The copies; the replies of the round at the proxy, which are two for each round | The time of the proxy, and the `TIME` of the record with `TSE=0` |

The case `reply-time-processing` of `test_reply_driven.bash` runs the production IOC with one record on a subscription of 60 s, behind a proxy that delays every response by 1 s.

| Check | Clause | Claim | Input and its distance from the boundary | State that the check reads, and what sets it | Expected value and its source |
| --- | --- | --- | --- | --- | --- |
| `subscription-processing-without-reply-time-current` | Without a reply | A processing without a reply gives a record of a subscription the time of that processing, not the time of the last reply | One `dbpf` to `PROC` after the first reply; the period of 60 s keeps a further request out of the case; a time that was kept is the time of the reply, which is earlier than the reading before the `PROC` | The copy of `TIME` that the forward link of the record makes, and a counter of its processings, before and after the `PROC`; the wall clock before the `PROC` and after the reading that follows it; the requests of the agent | One processing, one request, and `TIME` between the two readings of the wall clock |

The native adapter test reads the outcome and the receive time of the one result of a session.

| Check | Clause | Claim | Input and its distance from the boundary | State that the check reads, and what sets it | Expected value and its source |
| --- | --- | --- | --- | --- | --- |
| `report-has-receive-time` | Error reply | A security report is a reply | A request that the agent answers with a report | The result that the native layer gives | A security failure with a receive time |
| `rejected-reply-has-receive-time` | Error reply | A reply that is rejected while it is read is a reply | A reply with reordered, missing, additional or repeated variables | The same | A rejected response with a receive time |
| `no-receive-time` | Without a reply | A request that the library fails to send has no receive time | A send that fails | The same | A send failure without a receive time |

`snmp3IpcTest` checks the frame itself. It stops at its first failed check.

| Check | Clause | Claim | Input and its distance from the boundary | State that the check reads, and what sets it | Expected value and its source |
| --- | --- | --- | --- | --- | --- |
| `header-carries-version-2` | Frame version | The header carries the version 2 | One encoded header | Its bytes 4 and 5 | 0 and 2 |
| `header-version-1-refused` | Frame version | A header of another version is refused | The same header with the version 1 | The decoder | Refused |
| `receive-time-round-trip` | Result frame | The receive time travels in 12 bytes after the member count | A time with 999999999 ns, two results | The bytes and the decoded results | The 12 bytes, and the time on both results |
| `absent-time-stays-absent` | Result frame | A frame without a time says so | The same results without a time | The same | Zero seconds, `0xFFFFFFFF`, and no time on either result |
| `earlier-frame-refused` | Result frame | A frame without the 12 bytes is refused | One and two results in the earlier form | The decoder | Refused |
| `nanoseconds-refused-on-encode` | Result frame | Nanoseconds of a second or more are not written | 1000000000 ns | The encoder | Refused |
| `nanoseconds-refused-on-decode` | Result frame | Nanoseconds of a second or more are not read | A frame with 1000000000 in the field | The decoder | Refused |
| `seconds-without-time-refused` | Result frame | Seconds without a time are not read | A frame without a time and with seconds 1 | The decoder | Refused |

The documents `group-at-result-maximum` and `group-over-result-maximum` of the configuration cell check the size of the frame in the limit of a group.

No check covers these:

- The two conditions that drop the receive time of a session that is closing, in `Native.cpp` and `WorkerMain.cpp`. No record shows their effect.

No mutation has made `reply-time-observed` fail.

The group `--time-controls` of `control-groups.json` names the 32 negative controls of these checks. They run against an instrumented build:

```bash
python3 tests/rewrite/build_r5_sanitizers.py --output work/r6-time-sanitizers
BUILD_RECEIPT=work/r6-time-sanitizers/sanitizer-build.json
TIME_CONTROLS=$(jq -r '.["--time-controls"][]' tests/rewrite/control-groups.json)
perl tests/rewrite/controls.pl --build-receipt "$BUILD_RECEIPT" $(printf -- "--id %s " $TIME_CONTROLS) --output work/r6-time-controls
```

### Device-Support Transitions

`--case support-transition` loads passive ai Integer GET and ao OpaqueFloat SET
records from `record-support.db`, alongside the baseline databases. It runs all
five modes in separate isolated IOC processes. `--support-mode` selects one
mode for diagnosis or a restricted compiled control; it is rejected for other
cases. A selected-mode result qualifies only that mode.

The loaded device menus must contain exact `snmp3` and `Soft Channel` choices.
The driver resolves their DSET/DSXT identities and requires Base's built-in
`devSoft_DSXT` for CONSTANT support. The generated test DBD, installed Base
headers and loaded libraries are retained with the results. Changing DTYP
alone does not change installed support. A numeric CONSTANT link put selects
new support from current DTYP and asks the installed DSET's extension to detach
first. Each mode separately probes an incompatible INST_IO link; its Base
validation error is not snmp3 detach-refusal evidence.

| Mode | Required behavior |
| --- | --- |
| idle | Compatible INP/OUT puts are refused while original contexts remain attached. Restore DTYP and explicitly process real GET/SET successfully. |
| active | Observe ai then ao UDP requests and change DTYP/link before delayed response delivery. Refuse link replacement; finish the original request once with LINK/INVALID and no input publication. |
| drain | Hold actual Base callbacks until both native terminals are queued. During real shutdown, observe Runtime exit, closed admission, open completion entry and detach permission still false; refuse both puts, then release callbacks and complete while attached. |
| before-close | In AtShutdown after production stop and detach permission, transfer to Soft Channel through real old delete/new add. Attempt returning to snmp3; its add refuses. Base retains the replacement INST_IO link with null DSET/dpvt and PACT true. No rollback or later processing is expected. |
| after-close | After Base's first detach, change DTYP and attempt compatible links twice per record. The installed snmp3 extension refuses empty-dpvt deletion, preserving original link/DSET and the explicitly changed DTYP. |

`support` observations record exact current DTYP, installed and resolved
DSET/DSXT identities, both original pointer associations, complete link/type,
context/binding/handle/request identities, value/publication, alarm, PACT and
FLNK, Runtime/Requests gates, and scheduler reservations. Every required phase
is ordered and typed before value checks run. Expected DTYP/support/link and
request states are derived from the explicit operations, separately for ai and
ao. Missing or duplicate phases, unknown modes, malformed fields and unjustified
processing skips fail `support-events`. The drain terminal outcome requires an
integer Complete value and a boolean matching-identity flag.

Original contexts are retained separately from record dpvt; another support's
dpvt is never cast to a snmp3 context. Observations use record locks and
quiescent context phases. BeforeFree retains all 14 contexts; after actual
`testdbCleanup`, inventory must be zero and Runtime stopped. No record/context
is read after destruction. A transmitted SET can change the real agent even
when record completion rejects changed DTYP. The agent must record `7.25` and
the input publishes `-123` only after successful restored processing.

Run from the repository root, using fresh output directories. Build ordinary
and instrumented products before executing the complete matrix:

```bash
make -j2
make -C tests/rewrite -j2
python3 tests/rewrite/build_r5_sanitizers.py --output work/support-sanitizers
ST_RUNNER=tests/rewrite/test_records.py
ST_PRODUCTS=work/support-sanitizers/products
python3 "$ST_RUNNER" --case support-transition --output work/support-ordinary-1
python3 "$ST_RUNNER" --case support-transition --output work/support-ordinary-2
python3 "$ST_RUNNER" --case support-transition --output work/support-ordinary-3
python3 "$ST_RUNNER" --case support-transition --products "$ST_PRODUCTS" --sanitizers --output work/support-asan
ST_RECEIPT=work/support-sanitizers/sanitizer-build.json
perl tests/rewrite/controls.pl --build-receipt "$ST_RECEIPT" --id support-permission --id support-empty --id support-add --output work/support-controls
perl tests/rewrite/controls.pl --build-receipt "$ST_RECEIPT" --id dtype-comparison --id dtype-release --id dtype-dpvt --id dtype-record --output work/support-dtype-controls
```

The three support controls compile three isolated defective libraries and run
each with a passing instrumented reference of the same restricted mode:

| Control | Mode | Required named failure |
| --- | --- | --- |
| support-permission | idle | `support-idle-refusal` when detach permission is ignored |
| support-empty | after-close | `support-after-close-refusal` when empty-dpvt deletion succeeds |
| support-add | before-close | `support-return-to-snmp3-refused` when post-initialization add succeeds |

The permission control skips reference-only restored processing after observing
unexpected transfer. `support_resume` explicitly records that decision, and the
inventory accepts the skip only when the actual pointer/DSET observations show
the original attachment was lost. It still requires real shutdown and cleanup;
no state is repaired. This fault never runs with accepted active work. The
other controls do not process a transferred or partially supported record.
Actual defective-library identity, the unique named failure, complete safe
phases and normal IOC/agent/proxy exits are mandatory. Abort, timeout, missing
observations, sanitizer errors or forced cleanup do not qualify. The three
controls do not independently discriminate every observed property; existing
four live-DTYP controls remain separate regressions.

Re-run `baseline`, `live-detach`, `repeat-detach`, `live-dtype` and
`queued-shutdown` with both product sets using the same runner options and a
fresh output path per case. Parser validation passes retained actual events
through `support_checks`, varying missing/duplicate phases, types, current
DTYP/DSET/link and pointer/attachment outcomes. These are parser replays,
not additional IOC executions. This suite qualifies these two record kinds
and five modes only. It does not establish general concurrency, all-record,
leak-free or timing-equivalent behavior. ASan/UBSan covers rebuilt module/test
products; Base/system/vendor dependencies are uninstrumented and leak detection
is disabled.

### Live DTYP Changes

`--case live-dtype` uses `record-dtype.db` with passive ai Integer GET and ao
OpaqueFloat SET records and separate Base FLNK counters. It runs four fresh
IOC processes through real Base field writes and the module, worker, native
library and loopback agent. Use the prerequisites above, the selected Base in
`configure/RELEASE.local`, and new output directories for every invocation.
The loaded DTYP menus supply valid alternate choices; the installed DSET is
never replaced. A successful DTYP put changes a field, not the binding.

| Mode | Stimulus and required result |
| --- | --- |
| idle | Change DTYP, explicitly process and observe LINK/INVALID without admission or wire I/O. Restore DTYP without work, then explicitly process successfully with the original binding. |
| active | For each record, observe its real UDP request, change DTYP before the delayed response is delivered, then complete once with LINK/INVALID. Preserve input value/publication state; reject a later mismatched processing attempt without new wire I/O. |
| restored | Change and restore each DTYP during its delayed request. The original request completes successfully once with the same identity and binding. |
| shutdown | Hold the real Base callback consumer until both native terminals are queued. Start isolated IOC shutdown; observe admission closed, Runtime thread exited and completion entry still open before changing DTYP. Release the hold, observe attached mismatch completion, then actual detach and cleanup. |

The agent records the captured SET value `7.25` separately from input
publication. A SET already transmitted can change the agent even when DTYP
mismatch later rejects record completion; no rollback is implied. The input
starts at `42` and receives `-123` only on the successful path. The proxy
retains request/response IDs and delivery times. Active/restored requests run
one record at a time because the address shares a worker.

Each `dtype` snapshot records identity, binding, pointers, link/type, alarms,
PACT, value/publication state, per-record FLNK, Runtime/Requests state and
scheduler reservations. AfterCloseLinks records both pointer clears and
emits `dtype_detach_checks` before destruction. A subsequent real DTYP put
must not attach another context or admit work. BeforeFree retains all 14
contexts, including the baseline fixtures; post-cleanup observes zero through
inventory only. PACT is not required to be zero after Base closes links.
Missing, duplicate or malformed required observations fail `dtype-events`.
The shutdown `stop_window` requires an exact integer `terminal` and boolean
`terminal_same` for each record; a boolean or float cannot stand in for the
integer native outcome. The shutdown proof separately requires success and
matching terminal identity.
Each mode's `dtype-<mode>-current-dtype` check compares both records at every
required phase with their initial loaded-menu original/alternate values.
Only explicit DTYP puts update the expectation, separately for
the sequential ai/ao requests. Completion, refusal, stop and detach preserve
that expectation until the next explicit put; matching two wrong observations
does not pass. Wrong-value probes derived from retained real observations
validate these predicates separately from IOC executions and compiled controls.

Build ordinary and fresh instrumented products, then run three ordinary
invocations and one ASan/UBSan invocation. The sanitizer builder also covers
RecordTest; Base/system/vendor dependencies are uninstrumented and leak
detection is disabled.

```bash
make -j2
make -C tests/rewrite -j2
python3 tests/rewrite/build_r5_sanitizers.py --output work/dtype-sanitizers
DT_RUNNER=tests/rewrite/test_records.py
DT_PRODUCTS=work/dtype-sanitizers/products
python3 "$DT_RUNNER" --case live-dtype --output work/dtype-ordinary-1
python3 "$DT_RUNNER" --case live-dtype --output work/dtype-ordinary-2
python3 "$DT_RUNNER" --case live-dtype --output work/dtype-ordinary-3
python3 "$DT_RUNNER" --case live-dtype --products "$DT_PRODUCTS" --sanitizers --output work/dtype-asan
DT_RECEIPT=work/dtype-sanitizers/sanitizer-build.json
perl tests/rewrite/controls.pl --build-receipt "$DT_RECEIPT" --id dtype-comparison --id dtype-release --id dtype-dpvt --id dtype-record --output work/dtype-controls
```

The command runs the four dtype controls. The source/product hashes
in the build receipt must match. Each defective library is separately compiled
and loaded by the unchanged real runner and driver; the original products and
installed Base remain unchanged.

| Control | Named failure and qualification limit |
| --- | --- |
| dtype-comparison | `dtype-idle-refusal` fails when the DTYP comparison is omitted. The shared validator also governs completion; this control does not establish independent necessity of its two call sites. |
| dtype-release | `dtype-retirement-settled` fails when terminal release is omitted. Both reservation count and bytes must settle on the reference. |
| dtype-dpvt | `dtype-shutdown-dpvt-cleared` fails when first detach omits the record dpvt clear. |
| dtype-record | `dtype-shutdown-record-cleared` fails when detach omits the context record-pointer clear. Its defective copy also bypasses the cleanup assertion using `CONTEXT_CLEANUP_GUARD`, so the unchanged faulty pointer is observed and judged before real context destruction. It does not independently test that bypassed assertion. |

Scenario preconditions are the complete event inventory, real request/response
and delayed-delivery windows, Runtime exit during the shutdown hold, real Base
phase order and safe retained storage. Binding/identity, alarm/publication,
FLNK, refusal and detach observations supplement the named controls; the four
controls do not independently discriminate every predicate. No crash, abort,
watchdog, missing phase or forced cleanup qualifies a control. The same named
check must appear exactly once and pass on the instrumented reference, then
fail on the actual defective-library run. Both edits of the compound pointer
control are recorded; neither the driver nor runner repairs the pointer.
Normal IOC, agent and proxy exits, complete cleanup and absence of sanitizer
diagnostics remain mandatory for every control.

Regression checks cover `baseline`, `live-detach`, `repeat-detach` and
`queued-shutdown` on ordinary and instrumented products. Use a fresh directory
for each command, following the record invocation pattern above. Parser probes
apply missing, duplicate and malformed observations to retained real event
files through `dtype_checks`; they are parser checks, not additional IOC
executions. Results and per-mode child receipts distinguish those evidence
classes. This suite qualifies two record kinds and these four modes only;
it makes no all-record, race-free, leak-free or timing-equivalence claim.

### Repeated Detach

The driver captures the initialized ai/ao attachment, complete INST_IO text,
link type, dset and nonzero global context count under the applicable locks.
After Base closes links, `repeat_detach` records the first detach before any
put. Base discards the shutdown del_record return; the test checks its effects,
not a fabricated first-call status. The driver then calls real `dbPutField`
in this order: INP 1, OUT 1, INP 2, OUT 2. Each replacement has valid snmp3
syntax and differs from the original. Every immediate snapshot is compared
with the pre-shutdown original, including the full string beyond 39 bytes.

Required events, in order, are one `repeat_detach_baseline`, one
`repeat_detach`, four uniquely identified `repeat_detach_attempt` observations,
one `repeat_detach_before_free` and one `repeat_detach_cleanup`. Missing,
duplicate or malformed observations fail. An unsafe attachment or changed
context count suppresses saved-context access and subsequent puts; skipped
puts fail the four-attempt precondition. The hook records failures without
throwing through Base or repairing product state. The later BeforeFree hook
runs after the module hook and reads only the locked Requests count. Cleanup
checks use value snapshots and never access saved record/context pointers.

The runner names first-detach checks `repeat-detach-first-{r}-{property}` and
post-put checks `repeat-detach-{r}-{n}-{property}`, where `r` is `ai` or `ao`
and `n` is `1` or `2`. Properties are `link-type`, `link`, `dset`, `dpvt-null`,
`context-record-null` and `contexts-retained`; post-put checks also include
`refused` for the exact Base `S_dev_badInpType` status. The separate checks
`repeat-detach-contexts-retained-before-free`,
`repeat-detach-cleanup-contexts-zero` and `repeat-detach-cleanup-stopped`
require retained storage until queue destruction, then zero contexts and
Runtime Stopped after actual isolated cleanup. Event order, initial fixture
validity and four executed calls are scenario preconditions, separately named
`repeat-detach-events`, `repeat-detach-fixture-ready` and
`repeat-detach-four-attempts`. Existing exit, child cleanup, secret-sentinel,
dependency and sanitizer checks remain active.

This case qualifies idle isolated ai/ao shutdown. It does not qualify
in-flight non-isolated retention, startup failure, another DTYP/support,
every record kind individually, or production CA access during shutdown.
An error return alone does not prove preserved state: if del_record wrongly
succeeds, Base can replace the link and clear dset when add_record refuses,
while returning the same error code. No product policy is changed by this test.

Build both ordinary targets before the sanitizer build consumes the generated
registrar. Run from the repository root with unused output directories:

```bash
RD_RUN=work/repeat-verification
RD_BUILD=work/repeat-sanitizers
RD_DRIVER=tests/rewrite/test_records.bash
make -j2
make -C tests/rewrite -j2
python3 -B tests/rewrite/build_r5_sanitizers.py --output "$RD_BUILD"
RD_PRODUCTS="$RD_BUILD/products"
bash "$RD_DRIVER" --case repeat-detach --output "$RD_RUN-ordinary"
bash "$RD_DRIVER" --case repeat-detach --products "$RD_PRODUCTS" --sanitizers --output "$RD_RUN-asan"
bash tests/rewrite/test_records.bash --case live-detach --output "$RD_RUN-live"
bash tests/rewrite/test_records.bash --case live-detach --products "$RD_PRODUCTS" --sanitizers --output "$RD_RUN-live-asan"
bash tests/rewrite/test_records.bash --case rebuild --output "$RD_RUN-rebuild"
bash tests/rewrite/test_records.bash --case rebuild --products "$RD_PRODUCTS" --sanitizers --output "$RD_RUN-rebuild-asan"
```

Retain ordinary build stdout/stderr and exit codes as well as executable
hashes. The sanitizer builder retains its compilation receipts; `test_records.bash`
retains source/product/loaded-library hashes, raw events and a receipt of the
fault proxy only; `records-live.rc` and `records-drain.rc` of `live-detach` and
`records.rc` of `repeat-detach` and of `rebuild` hold the exit status of each run
of the program and, after it, 1
when that status is 124 or 137 (its time bound ended it, or another SIGKILL did)
and 0 otherwise, and `agent-ipv4-1.stop` holds the exit status of the agent and 1
when it had to be killed and 0 otherwise.
Module/test products are instrumented; Base/system/vendor dependencies are
uninstrumented and leak detection is disabled.

The pressure cases fill the actual Base low-priority queue with external
callbacks. Failed module enqueue retains the terminal, full reservation and
PACT, then retries once consumers can proceed. Shutdown faults hold only the
external callback or actual record-lock boundary; no internal function or
terminal fixture replaces the path.

The alarm case observes the actual borrowed IPC terminal while its callback
holds an entry lease and waits for the test-owned record lock. It requires
NativeFailure/native code 2 for each native timeout and Deadline for the
separate record deadline. UDP proxy receipts identify actual responses dropped
after the agent handled the GET or SET. A failed SET response remains distinct
from the agent's committed value; the module adds no retry.

The active case observes actual SET transmission before changing VAL through
dbPutField. An external callback holds the Base consumer until native retirement
of SET and a following GET, so admission is available for RPRO. FIFO GET observes
the first captured payload; a separate GET after RPRO observes the latest value.
Response-drop metadata distinguishes new request IDs on explicit retries from
the same request ID on configured native retries. A separate GET confirms agent
application despite lost successful SET responses. Channel Access writes are
covered by the separate production runner below. The unforced and accounting
cases do not hold the Base consumer, so the reprocess is admitted behind the previous
request's native retirement instead of being rejected.

The policy case holds only the external Base callback consumer while an actual
SET times out. Live IVOA, SIMM and OOPT changes exercise unchanged Base branches
without replacing DSET or terminal processing. Completion preserves errors and
requested values and releases ownership once, including DSET bypass. Simulation
before admission, with synchronous or delayed Base callbacks, sends no native
request. First-pass invalid-output values and ao prepared OVAL are checked with
separate real GETs. lso DOL uses a long-string CHAR-array link: the 200-byte value
is exact, while Base reduces an oversized 300-byte source to the 255-byte buffer
capacity before DSET capture. This boundary is distinct from snmp3 rejecting
oversized native payloads.

The numeric case initializes 148 numeric record contexts in addition to the
12 baseline contexts. Every advertised GET pair first receives an exact zero
through an actual SET and GET, before tag-specific range/precision values.
Independent declared acceptance masks cover INT32/UINT32 boundaries, 2^24,
2^53, signed-64 boundaries, finite floating extrema, subnormals and signed zero.
Fixed agent OIDs provide Counter64 2^63/UINT64_MAX and opaque NaN/infinities;
each of these 60 record/tag pairs first receives the exact value 7 through
the actual native GET path. The controlled UDP boundary changes only that
successful response's numeric varbind value, retaining its native tag, OID,
request identity and protocol envelope. It then forwards the fixed agent
response unchanged. All 55 rejected fixed pairs must preserve the successful
input; five exact high-Counter64 destinations accept the fixed value.
Raw proxy events retain the original and seed value bytes. No internal
conversion, binding, record storage or callback is replaced to seed the input.
Rejected input preserves full prior value bytes and NORD, follows the actual
Base UDF rule and leaves the diagnostic native-success state unchanged.
Successful int64in and INT64/UINT64 waveform values are also read through
actual dbGetField requests using DBR_INT64/DBR_UINT64. Numeric int64out
requests use dbPut with DBR_INT64 under the record lock, followed by the
existing explicit dbProcess path. These checks include signed minima/maxima,
UINT32/UINT64 boundaries and 2^53+1 without a floating-point intermediary.
The numeric_db_read/numeric_db_write observations identify each record,
request type (for reads) and complete decimal value. This is IOC database
access; dbPut does not itself supply the process-passive behavior of dbPutField.
Output cases capture the real Base-prepared value and use separate GETs to
verify wire state, including unchanged agent state after a rejected SET.
Agent SET-action counts distinguish accepted output/stimulus commands from
rejected outputs. The case covers IOC database access; CA qualification uses
the separate production runner below.

For separate ASan/UBSan products:

```bash
python3 tests/rewrite/build_r5_sanitizers.py --output work/r6-sanitizer-build
R6_PRODUCTS=work/r6-sanitizer-build/products
bash tests/rewrite/test_records.bash --case edges --products "$R6_PRODUCTS" --sanitizers --output work/r6-asan-edge
bash tests/rewrite/test_records.bash --case alarms --products "$R6_PRODUCTS" --sanitizers --output work/r6-asan-alarm
python3 tests/rewrite/test_records.py --case active --products "$R6_PRODUCTS" --sanitizers --output work/r6-asan-active
bash tests/rewrite/test_records.bash --case policy --products "$R6_PRODUCTS" --sanitizers --output work/r6-asan-policy
python3 tests/rewrite/test_records.py --case numeric --products "$R6_PRODUCTS" --sanitizers --output work/r6-asan-num
bash tests/rewrite/test_records.bash --case shutdown --products "$R6_PRODUCTS" --sanitizers --output work/r6-asan-stop
```

Run queued-shutdown with the same selected products in another new output
directory. New module, wire, worker and native code are instrumented;
Base/system/vendor dependencies are uninstrumented and leak checks are disabled.

Production CA access uses a separate runner:

```bash
bash tests/rewrite/test_record_ca.bash --output work/r6-ca
bash tests/rewrite/test_record_ca.bash --products "$R6_PRODUCTS" --sanitizers --output work/r6-asan-ca
```

This runner launches the actual snmp3Ioc Main and generated registrar with
record-ca.db, the unchanged Base CA server, actual worker/native products and
loopback agent. Private CA ports and a private repeater isolate the clients;
all child exit statuses and loaded-library identities are recorded. The sanitizer
builder includes a separate production snmp3Ioc for this path. Base caget/caput
and Base/system/vendor dependencies remain uninstrumented.

For each of the five active outputs the runner also writes a first and then a
latest value while the first SET response is held by the outer UDP proxy, once
with plain puts (RPRO) and once with put-callbacks that Base defers until the
pending request completes. It observes two SETs on the wire, the agent storing
the first and then the latest value, the record idle without alarm, and the
put-callback completing only after the second SET.

The maximum-capacity step uses an lso and an lsi of SIZV 32767 on fixture
OCTET STRING index 27, with bindings of capacity 32766, `maxMessageSize` 65507
on both profiles and `EPICS_CA_MAX_ARRAY_BYTES` 65536 for the IOC and every
client. It writes 300 data bytes, then 4000 and 32766 data bytes while the
first SET response is held by the proxy, and observes two SETs, the agent
storing the 300-byte and then the 32766-byte value, no SET of the 4000-byte
value, and the lso idle without alarm. caput rejects a 32767-byte VAL$ write
before put, the 32766-byte value remains, and a native GET of the lsi reads
it back with LEN 32767.

Actual decimal CA STRING access preserves 2^53+1 and INT64_MAX through
int64out SET/int64in GET; UINT64 waveform reads UINT64_MAX exactly. lso/lsi
VAL$ CHAR arrays qualify 0/39/40/200/255 data bytes and LEN, while ordinary
CA STRING exposes 39 data bytes. caput rejects an oversized 300-byte VAL$
write before put; the requested value and later native GET remain unchanged.
This differs from Base DOL reducing a long source before DSET entry in the
policy case. PINI input, Base FLNK and normal non-isolated exit also run.
The `scan-proc` case separately qualifies periodic scan and active PROC for all eleven record types. The non-isolated outstanding-work cases are documented below.

Real-path negative controls build defective copies of the production support
in private directories. Each row of `tests/rewrite/mutations/controls.json`
names its edits (each old text exactly once in its file), the products it
rebuilds, its cell and its named check (or none, or for the base group the
line its record diagnostics must show). `tests/rewrite/controls.pl` applies a
row, records the hashes of each source before and after in `mutation.json`,
rebuilds the products with the compiler arguments of an identified sanitizer
build (the other products are linked, and the other shared libraries copied so
that a worker loads the rebuilt ones), runs the row's cell and writes one `result.json` per row with one
outcome. A `d7` row of the record cases `deadline-queue`, `live-detach`, `rebuild`, `repeat-detach`,
`stop-enqueue-failed`, `stop-inflight`, `stop-queued` and `wake-loop` runs `test_records.bash`, so the checks of
`records.pl` judge it as they judge the matrix cell; a `d7` row of another record case runs `test_records.py`:

| Outcome | Condition |
| --- | --- |
| Killed | The run is admissible and its named check failed, or its cell failed for a row without a check, or for a base row its line is in the record diagnostics |
| Survived | The run is admissible and that detection does not hold |
| Incomplete | A build failure, a time bound, a reference that does not pass the row's check, a defective library that is not the one loaded, or a run that its group does not admit (an abort, a forced cleanup, a missing stop event, an incomplete lifecycle, a cell status other than 0 or 1 for a row with a named check, or that check failed in a cell that ended with status 0) |

An Incomplete row runs again once, alone, with its reference run again. Other
failures of an admissible run are recorded and not judged, except the checks a
row names under `require`, which must pass or the row is Incomplete. The runner selects
rows by `--id`, `--group`, `--changed FILE` (the rows whose edits touch that
file, named relative to the repository root or absolute inside it) or `--all`;
startup rows run in both phases unless `--phase` names one. It exits 0 when
every selected row is Killed or when `--changed` touches no row, 1 otherwise
and 2 on a usage, table or receipt error.

```bash
BUILD_RECEIPT=work/r6-sanitizer-build/sanitizer-build.json
perl tests/rewrite/controls.pl --build-receipt "$BUILD_RECEIPT" --group base --output work/r6-controls
```

The d7 rows alter one shipped support source (`Scheduler.cpp`; `DeviceSupport.cpp` or `Request.cpp` for the never-sent message, waveform BUSY, drain retry and detach controls; `Runtime.cpp` for the report, restart and operator-stop detach controls; `Supervisor.cpp` for the withdrawal of an unsent batch; `Native.cpp` for the bound of the discovery wait) and run their named
component, qualification, record or recovery cell against the same build. A recovery cell runs its one scenario, and its IOC starts under `stdbuf`, so the runner gives it `verify_asan_link_order=0` with the sanitizer products. Each control
directory keeps `cell/cell.stdout` and `cell/cell.stderr`; qualification and
record cells also keep their run output under `cell/run/`. A record cell whose
trial was killed at its child bound, or a stop-queued, stop-inflight, stop-enqueue-failed, stop-downstream or live-detach
cell without its `stop_queued`, `stop_inflight`, `stop_enqueue_failed`, `stop_downstream` or `live_detach` event, qualifies neither a reference nor a control:

```bash
D7="per-handle-bound early-release uncharged-successor binding-lookup-component binding-lookup-qualification"
D7="$D7 binding-lookup-record"
D7="$D7 queued-deadline-restart stop-one-generation storage-validation"
D7="$D7 grace-native-failure grace-all-outcomes never-sent-overcount behind-flag-always take-without-identity"
D7="$D7 grace-channel-failure grace-worker-failure grace-stopping"
D7="$D7 never-sent-message-always never-sent-message-absent"
D7="$D7 never-sent-message-any-outcome never-sent-message-not-reset report-never-sent-miscounted"
D7="$D7 queued-deadline-extended rebuild-reuses-scheduler stop-queued-not-selected waveform-busy-held drain-without-retry detach-always-allowed"
D7="$D7 detach-allowed-when-idle stop-permits-detach detach-allowed-while-pending refused-detach-raises-alarm refused-detach-perturbs-active-handle"
D7="$D7 entry-reported-open-after-stop detach-reported-allowed-after-stop drain-always-failed refused-detach-toggles-active-handle refused-detach-toggles-idle-handle refused-detach-perturbs-stopped-handle refused-detach-perturbs-pending-handle completion-counted-twice"
D7="$D7 retried-completion-leaves-record-active refusal-releases-record refusal-releases-record-with-alarm"
D7="$D7 admission-burst-gap-inclusive admission-burst-span-from-last admission-gap-keeps-last"
D7="$D7 group-hold-omitted group-quiet-gap-ignored group-bound-ignored group-whole-counts-records group-put-back-held"
D7="$D7 group-other-group-joins group-deadlines-must-match group-deadline-not-shared ungrouped-equal-deadlines-split"
D7="$D7 group-of-one-grouped group-hold-omitted-wire group-hold-timer-omitted group-hold-timer-busy"
D7="$D7 group-deadline-not-shared-wire"
perl tests/rewrite/controls.pl --build-receipt "$BUILD_RECEIPT" $(printf -- "--id %s " $D7) --output work/r6-d7-controls
```

Each d7 row runs its named component, qualification, record or recovery case, which
must pass on the unmodified products and fail on the control. The controls fall
into these groups:

| Group | Controls |
| --- | --- |
| Scheduler admission and ownership | per-handle-bound, early-release, uncharged-successor, storage-validation, binding-lookup-component, binding-lookup-qualification, binding-lookup-record, stop-one-generation |
| Containment grace | grace-native-failure, grace-all-outcomes, grace-channel-failure, grace-worker-failure, grace-stopping |
| Counting and identity | never-sent-overcount, behind-flag-always, take-without-identity |
| Never-sent message | never-sent-message-always, never-sent-message-absent, never-sent-message-any-outcome, never-sent-message-not-reset |
| Queue report | report-never-sent-miscounted |
| Wake and timers | see Wake And Timer Controls below |
| Queued deadline | queued-deadline-restart, queued-deadline-extended |
| Restart | rebuild-reuses-scheduler |
| Stop in flight | stop-queued-not-selected, waveform-busy-held, drain-without-retry |
| Unsent batch | unsent-batch-contained (recovery scenario `unsent`) |
| Discovery wait | discovery-wait-unbounded (recovery scenario `discovery`) |
| Live detach | detach-always-allowed, detach-allowed-when-idle, detach-allowed-while-pending, stop-permits-detach, refused-detach-raises-alarm, refused-detach-perturbs-active-handle, entry-reported-open-after-stop, detach-reported-allowed-after-stop, drain-always-failed, refused-detach-toggles-active-handle, refused-detach-toggles-idle-handle, refused-detach-perturbs-stopped-handle, refused-detach-perturbs-pending-handle, completion-counted-twice, retried-completion-leaves-record-active, refusal-releases-record, refusal-releases-record-with-alarm |

The shipped controls cover communication-alarm classification, integer
precision, text capacity, binary32 tie selection, ambient-rounding dependence,
callback retry and terminal release.
The stale-generation control remains pending. Current partial coverage and the complete
required T1-T14 matrix belong to the canonical
[committed qualification record](https://github.com/jeonghanlee/snmp3/blob/6f015f8aa1d6b8c7c92811d5a87ded0bac9228bf/docs/milestone-5dff352.md); passing these cases does not
close R6 or advertise record support. Receipts retain source/product/library
hashes, request identities, alarms/UDF/publication state, actual child exits and
cleanup observations without credentials.

### Wake And Timer Controls

These 27 controls each remove one rule of the readiness-driven servicing loop or of the worker's wait. They run through `controls.pl` against an instrumented build made after the last source change; the build receipt lists 18 products, including `snmp3LifecycleTest`. Each control must pass its named case on the unmodified products and fail on its defective copy. The rows of the record case `wake-loop` need `gdb`:

```bash
WAKE="grace-timer-omitted grace-offered-after-containment partial-timer-omitted reap-poll-uniform reap-backstop-omitted write-readiness-omitted next-wake-without-poll"
WAKE="$WAKE retry-timer-omitted retry-spins stop-notifier-omitted drain-ignores-wake more-omitted"
WAKE="$WAKE channel-readiness-omitted channel-pollin-omitted admit-signal-omitted poll-spins stale-wake-kept"
WAKE="$WAKE worker-bootstrap-limit-omitted worker-partial-limit-omitted worker-deadline-timer-omitted worker-write-readiness-omitted"
WAKE="$WAKE worker-output-reentry-omitted worker-library-timer-omitted worker-channel-read-omitted worker-block-carried-over"
WAKE="$WAKE worker-idle-report-timer-omitted worker-idle-spins"
perl tests/rewrite/controls.pl --build-receipt "$BUILD_RECEIPT" $(printf -- "--id %s " $WAKE) --output work/r6-wake-controls
```

The first seven rows and `stale-wake-kept` are qualification or lifecycle cells without a named check. `controls.pl` counts a failed cell as detection, and the driver's stderr message names the condition: `cell/run/<case>-4/qualification.stderr` for qualification cells, `cell/cell.stderr` for `stale-wake-kept`. The runner also reports `qualification:return`, `real-qualification-complete` and `every-worker-exact-reap` as failed in the seven qualification cells because the driver ends early; `stale-wake-kept` has no `results.json`, only `cell/cell.stderr`. `write-readiness-omitted` reports the generic "actual progress deadline exceeded" of the driver's wait helper; the other qualification messages of the first seven rows name the condition. For record cells the table lists every check that fails on the defective copy; the first is the named check and the others fail together with it. The 2 ms check of the Result frame (`result-frame-accepted-within-2ms-of-completion`) belongs to `channel-readiness-omitted` and `channel-pollin-omitted`. The rows beginning with `worker-` are qualification cells with a named check, except `worker-block-carried-over`, which has no named check, and `worker-idle-report-timer-omitted` and `worker-idle-spins`, which are record cells; the checks of the qualification cells are read from `cell/run/<case>-4/results.json`; for these cells `controls.pl` itself requires only a failed cell, so a defective copy that fails for another reason would also count as detected. When the defective worker leaves the driver waiting, the qualification runner `test_qualification.py` kills the driver at its 8 s limit (return code -9, no stderr message) and the runner also fails `qualification:return` and `real-qualification-complete`; the table lists the checks as results.json reports them.

| Control | Case | Failing check or message | What is removed |
| --- | --- | --- | --- |
| grace-timer-omitted | qualification `ipc-hold-retired` | "retire grace is not the supervisor's next timer" | The retire grace (deadline plus 1 s) of an answered, unretired member as an event timer. |
| grace-offered-after-containment | qualification `ipc-hold-retired` | "a past event timer remained after containment" | The condition that the grace is offered only until the worker is contained. |
| partial-timer-omitted | qualification `ipc-partial-timeout` | "partial-frame limit was not an event timer before the containment" | The 1 s partial-frame limit of a ready worker as an event timer. |
| reap-poll-uniform | qualification `timers` | "contained worker is not polled for its exit soon" | The 10 ms exit poll of a contained worker (the backstop interval is used instead). |
| reap-backstop-omitted | qualification `timers` | "idle worker is not polled at the backstop interval" | The 100 ms backstop poll of an idle live worker. |
| write-readiness-omitted | qualification `ipc-full-channel` | "actual progress deadline exceeded" | The write flag of a channel with unsent bytes in the wait set. |
| next-wake-without-poll | qualification `timers` | "loop wake time does not include the backstop poll" | The exit poll from the loop's wake time (`Supervisor::nextWake`). |
| retry-timer-omitted | record `stop-enqueue-failed` | `enqueue-retry-passes-on-timer-without-spinning`, also `release-within-budget-completes-every-record-once` | The bounded retry timer for refused callback enqueues. |
| retry-spins | record `stop-enqueue-failed` | `enqueue-retry-passes-on-timer-without-spinning` alone | The wait before a refused enqueue is retried. |
| stop-notifier-omitted | record `stop-enqueue-failed` | `release-settles-stop-without-waiting-for-bound`, also `release-within-budget-completes-every-record-once` | The wake raised when a terminal is released while stopping. |
| drain-ignores-wake | record `stop-enqueue-failed` | `drain-returns-on-completion-wake`; the late mode also fails `records-late:return`, `release-after-stop-bound-completes-every-record-once` and `retained-records-finalized-once-at-cleanup` | The drain's wait on the completion notification (it sleeps a fixed time). |
| more-omitted | record `wake-loop` | `burst-of-contexts-handed-over-in-one-wake`, also `single-read-completes-without-waiting-for-the-poll` | The continuation after a 128-visit pass until every context has been visited. The check reads the order of the calls that `gdb` recorded: a second call of the service follows the first one before the thread waits. The row is judged only when `loop-order-recorded` passes, that is, when the record holds at least 10 calls of the service. |
| channel-readiness-omitted | record `wake-loop` | `hung-up-channel-reaps-at-once-without-spinning`, also `single-read-completes-without-waiting-for-the-poll` and `result-frame-accepted-within-2ms-of-completion` | The worker channels in the loop's wait set. |
| channel-pollin-omitted | record `wake-loop` | `single-read-completes-without-waiting-for-the-poll`, also `result-frame-accepted-within-2ms-of-completion` | Read readiness of the worker channels (write readiness and hang-up remain). |
| admit-signal-omitted | record `wake-loop` | `single-read-completes-without-waiting-for-the-poll` alone | The wake raised by an admission. |
| poll-spins | record `wake-loop` | `idle-service-passes-within-bound`, also `hung-up-channel-reaps-at-once-without-spinning` and, in some runs, `burst-of-contexts-handed-over-in-one-wake` | The wait of the exit poll (it is always due). |
| stale-wake-kept | lifecycle `snmp3LifecycleTest module` | "runtime thread left before any stop request" | The clearing of a wake left from the previous activation, at the start of an activation and in the loop of a runtime without an address, and the rule that this loop goes on after a wake. |
| worker-bootstrap-limit-omitted | qualification `ipc-withhold-bootstrap` | `worker-bootstrap-limit-ends-worker-at-5s` | The worker's own 5 s bootstrap limit as a wake time (the proxy withholds Bootstrap and Close, so only that timer ends the worker before the supervisor's SIGTERM). |
| worker-partial-limit-omitted | qualification `ipc-stall-batch` | `worker-partial-frame-limit-acts-at-1s`, also `qualification:return` and `real-qualification-complete` | The worker's 1 s partial-frame limit as a wake time (one byte of a Batch arrives and nothing follows). |
| worker-deadline-timer-omitted | qualification `ipc-hold-close` | `worker-batch-deadline-acts-without-close` | The worker's batch deadline as a wake time (the proxy withholds every Close). |
| worker-write-readiness-omitted | qualification `ipc-bulk` | `frame-larger-than-64KiB-both-directions-complete`, also `qualification:return`, `real-qualification-complete` and `every-worker-exact-reap` (the driver is killed at its 8 s limit) | Write readiness of the worker's channel in its wait (4 KiB send buffers read slowly by the proxy). |
| worker-output-reentry-omitted | qualification `ipc-forward` | `retired-follows-result-within-5ms`, also `qualification:return` and `real-qualification-complete` | Re-entering the output step until no progress, so Retired waits for another event. |
| worker-library-timer-omitted | qualification `native-retransmit` | `library-retransmit-timer-fires-at-its-time`, also `qualification:return` and `real-qualification-complete` | The library's pending timer as the worker's wait time. |
| worker-channel-read-omitted | qualification `ipc-forward` | `retired-follows-result-within-5ms` (the worker is not woken by incoming frames), also `qualification:return` and `real-qualification-complete` | Read readiness of the channel in the worker's wait. |
| worker-block-carried-over | qualification `native-multisession` | no named check: the request waits for its 6 s deadline and the driver is killed at its 8 s limit (reference run 6.9 s); results.json fails `qualification:return`, `real-qualification-complete` and `every-worker-exact-reap` | The per-session reset of the library's pending-timer flag, so a later idle session discards the timer an earlier session reported. |
| worker-idle-report-timer-omitted | record `wake-loop` | `worker-idle-iterations-within-bound` | The worker's idle count line as a wake time: the idle worker prints no line, so no iteration count over 10 s exists. |
| worker-idle-spins | record `wake-loop` | `worker-idle-iterations-within-bound` | The wait of the idle count line (it is always due), so the idle worker loops without sleeping. |

### Repeated Detach Controls

These 45 controls run the repeat-detach case of `test_records.bash` and the
shipped fixtures against
compiled defective support copies. All undeclared product spans remain intact.
Here `r` expands to `ai` and `ao`, and `n` expands to `1` and `2`; every
combination is a separate named control. The normal source tree is not edited.

| Control or family | Count | Targeted property |
| --- | --- | --- |
| `repeat-first-{r}-link`, `repeat-first-{r}-link-type`, `repeat-first-{r}-dset` | 6 | First detach preserves full text, link type and dset independently. |
| `repeat-first-{r}-dpvt-null`, `repeat-first-{r}-context-record-null` | 4 | First detach clears each pointer independently. |
| `repeat-{r}-{n}-refused` | 4 | Each call returns the exact refusal code; another nonzero code fails. |
| `repeat-{r}-{n}-link`, `repeat-{r}-{n}-link-type`, `repeat-{r}-{n}-dset` | 12 | Each call preserves each original field independently. |
| `repeat-{r}-{n}-dpvt-null`, `repeat-{r}-{n}-context-record-null` | 8 | Each call leaves each pointer null independently. |
| `repeat-{r}-{n}-contexts-retained` | 4 | Context storage remains present immediately after each call. |
| `repeat-{r}-empty-accepted` | 2 | A zero detach return with empty dpvt must fail the first post-put link check, even if add_record returns the usual error. |
| `repeat-release-after-close` | 1 | Both first-detach context-count checks fail after premature release. |
| `repeat-release-after-stop-callback` | 1 | The mandatory BeforeFree count check fails if callback join releases storage. |
| `repeat-release-before-free` | 1 | The same check fails if the module BeforeFree hook releases storage before Base queue destruction. |
| `repeat-cleanup-retains-contexts` | 1 | Actual cleanup must leave zero contexts. |
| `repeat-cleanup-not-stopped` | 1 | Actual cleanup must leave Runtime Stopped. |

Every property-specific family targets its corresponding runner name by
replacing the leading `repeat-` with `repeat-detach-`. The three release
controls target `repeat-detach-first-ai-contexts-retained` (AfterCloseLinks)
or `repeat-detach-contexts-retained-before-free` (the later two); both
first-detach counts read the same global storage before any put.

Context-record faults deliberately leave a non-null record pointer. Their
mutation also removes the `queuesDestroyed` assertion on that pointer so the
real cleanup can finish and the named observation can be judged. The repeat
variants therefore declare both DeviceSupport.cpp and Request.cpp edits;
first-detach variants use Request.cpp only. No test repairs the pointer, no
cleanup span is replaced, and no crash counts as detection. A link-type fault
also makes the typed INST_IO text unavailable; the separate text-only control
establishes independent string discrimination. A safety skip can cause later
precondition failures, but only the specified observed property failure
qualifies its control.

The positive reference must exit successfully with the exact named check
present once and passing. The defective run must emit the lifecycle event,
fail that named check, exit its record driver normally and finish without
runner abort, timeout, forced cleanup, sanitizer diagnostics or secret sentinel.
Forced cleanup is aggregated across all child receipts, including the external
agent and UDP proxy. Their `normal-stop` checks must also be present and pass;
an abnormal external exit fails qualification even without forced cleanup.
Its actual loader receipt must identify the defective library and its hash.
All required event counts/order must still pass. These stricter reference and
control conditions are scoped to repeat-detach; other d7 controls keep their
existing rules.

Use the fresh sanitizer receipt above and an unused control output directory.
The name list is read from the shipped control definitions with `jq`, which
must be installed; each control has its own product and run directory. A single
named control can replace `$RD_CONTROLS` in the last command.

```bash
RD_RECEIPT="$RD_BUILD/sanitizer-build.json"
RD_CONTROLS=$(jq -r '.mutations[].id | select(startswith("repeat-"))' tests/rewrite/mutations/controls.json)
perl tests/rewrite/controls.pl --build-receipt "$RD_RECEIPT" $(printf -- "--id %s " $RD_CONTROLS) --output "$RD_RUN-controls"
```

### Non-isolated shutdown with outstanding records

`test_record_shutdown.bash` runs two fresh-process cases with `record-shutdown.db`:
passive low-priority ai Integer GET and ao OpaqueFloat SET, 60000 ms record
deadlines, initial values 71 and 19.5, and a shared calc FLNK counter.
`--case inflight|retained|all` selects the case; the default is `all`.

The `inflight` case runs the production `snmp3Ioc`, its generated registrar and
unchanged Main. Actual CA puts admit both records while an outer UDP proxy
forwards requests but drops replies. Before shell `exit`, both PACT fields must
be true, Runtime must have two active contexts and zero completions, an actual
application request must have reached the proxy, and neither the record nor
native timeout may have elapsed. The final fallback report must be Stopped with
closed admission/entry, two retained inactive contexts, exactly two completions,
no callback activity and successful drain. The worker identified before exit by
PID/start time must be reaped. This case does not read private record pointers
or per-record alarm fields after server shutdown.

The `retained` case runs `snmp3ShutdownTest`, built from the same production
Main plus an observer and a generated test registrar. Its explicit setup command
registers the observer after the production hook. It uses ordinary `iocInit`
and shell `exit`, with no isolated test initialization or cleanup. A real
external callback holds the single low-priority Base consumer while actual CA
requests traverse the pass-through proxy, worker/native path and NativeAgent.
Two selected successful native results must have real Result/Retired events
before exit; both callbacks remain queued and both generations remain charged
and unconsumed. `Scheduler::settled()` is not a readiness condition here.

Real Runtime drain expires. AtShutdown observes closed entry and detach
permission; AfterCloseLinks observes null record dpvt and context record
pointers, then releases only the external hold. AfterStopCallback observes two
Inert callbacks, retained contexts/results/reservations, zero completions and
unchanged record values/publication flags/FLNK. The callback queue system still
exists after its threads join. AfterShutdown preserves that state, reports
IncompleteStopped, and a real Runtime start attempt must fail without a new
activation/thread/worker. The later fallback report is checked separately.
There must be no BeforeFree phase.

`retained-terminal-preserved` requires both contexts to retain a non-null,
sent, identity-matched successful terminal at queued, AtShutdown,
AfterCloseLinks, AfterStopCallback, AfterShutdown and restart. Both pointer
checks require null associations from AfterCloseLinks through restart; the
Inert count must remain two from AfterStopCallback through restart.

Every required observer phase (`prepared`, `queued`, `AtShutdown`,
`AfterCloseLinks`, `AfterStopCallback`, `AfterShutdown`, `restart`) occurs once,
in order, with complete typed fields and monotonic timestamps. Missing,
duplicate or malformed observations fail. Inventory is checked before reading
saved context pointers. A watchdog can release the external hold for cleanup,
but any watchdog, abnormal child exit, forced cleanup, sanitizer diagnostic,
credential sentinel, missing receipt or runner abort fails the case. IOC, CA
clients, private repeater, agent and proxy have individual exit statuses (`NAME.stop`);
`results.json` records whether all were clean. Loaded-library and input/product hashes accompany
raw stdout/stderr and per-case observations.

Build root and tests before generating the separate instrumented products.
Every output directory below must be unused; use a fresh prefix for another
execution. Run from the repository root. The required matrix is three ordinary
trials and one instrumented trial, both cases passing in every trial, followed
by isolated queued-shutdown and production CA regressions on both product sets.

```bash
NS_BUILD=work/nonisolated-san
NS_RUN=work/nonisolated
NS_DRIVER=tests/rewrite/test_record_shutdown.bash
make -j2
make -C tests/rewrite -j2
python3 tests/rewrite/build_r5_sanitizers.py --output "$NS_BUILD"
NS_PRODUCTS="$PWD/$NS_BUILD/products"
bash "$NS_DRIVER" --output "$NS_RUN-1"
bash "$NS_DRIVER" --output "$NS_RUN-2"
bash "$NS_DRIVER" --output "$NS_RUN-3"
bash "$NS_DRIVER" --products "$NS_PRODUCTS" --sanitizers --output "$NS_RUN-asan"
NS_ISOLATED=tests/rewrite/test_records.bash
bash "$NS_ISOLATED" --case queued-shutdown --output "$NS_RUN-reg-isolated"
bash "$NS_ISOLATED" --case queued-shutdown --products "$NS_PRODUCTS" --sanitizers --output "$NS_RUN-reg-iso-asan"
NS_CA=tests/rewrite/test_record_ca.bash
bash "$NS_CA" --output "$NS_RUN-reg-ca"
bash "$NS_CA" --products "$NS_PRODUCTS" --sanitizers --output "$NS_RUN-reg-ca-asan"
```

The shutdown group (`--group shutdown`) has six controls. Each compiles a
declared defective support copy and the unchanged companion sources using the
fresh sanitizer receipt. The receipt's source and product hashes must still
match. A shared positive reference must pass the whole case and contain exactly
one passing occurrence of each named check. A defective copy qualifies only when
its named check occurs once and fails, the intended library hash is observed in
the IOC, all phases complete, and every child cleans up normally. A crash,
timeout or sanitizer termination is not detection. Other control groups retain
their existing behavior.

```bash
NS_RECEIPT="$NS_BUILD/sanitizer-build.json"
perl tests/rewrite/controls.pl --build-receipt "$NS_RECEIPT" --group shutdown --output "$NS_RUN-controls"
```

| Defective support control | Independently targeted check |
| --- | --- |
| nonisolated-release-after-join | retained-contexts-after-callback-join |
| nonisolated-release-after-shutdown | retained-contexts-after-shutdown |
| nonisolated-detach-dpvt | retained-record-dpvt-detached |
| nonisolated-detach-record | retained-context-record-detached |
| nonisolated-late-entry | retained-late-callbacks-inert |
| nonisolated-false-drain | retained-drain-expiry-recorded |

The following term map distinguishes targeted discrimination from observed
preconditions and coverage limits. Execution outcomes belong in the canonical
[record results](https://github.com/jeonghanlee/snmp3/blob/6f015f8aa1d6b8c7c92811d5a87ded0bac9228bf/docs/milestone-5dff352.md#m6---r6-record-integration); this table defines what the checks can establish.

| Checks/properties | Evidence class and limit |
| --- | --- |
| Six named checks above | Each has its own compiled control. Other terms failing in the same run are not credited as independent discrimination. |
| Phase inventory and field types | Required observation preconditions; missing/duplicate/malformed validation uses copies of retained real events and is parser validation, not additional integration execution. |
| Terminal presence, sent status, terminal identity match and successful outcome at each ownership phase; pointer and Inert preservation at later phases | Direct synchronized observations. Wrong-but-well-typed value changes in retained real observations validate the assertions only; they are not separately compiled product controls. |
| Bind readiness, actual IOC/CA requests, both PACT values, pending Runtime counts, native/wire GET and SET, native retirement, queued counts and deadlines | Actual fixture and scenario preconditions; no individual defective-product control for each conjunct. |
| Closed entry, zero entered processing, detach permission, exact generation identity, unchanged publication/native-success flags and values, zero FLNK/completions, retained count/bytes and unconsumed results | Direct synchronized observations across named phases. The six controls can also disturb some combinations; those combined failures do not independently qualify each term. |
| IncompleteStopped, restart rejection and unchanged activation/thread counters | Direct public Runtime call and pre/post snapshots; no separate restart control in this group. Native launch events and final worker counts are additional observations, not a replacement for the snapshots. |
| Live queue after callback join, no BeforeFree, hook order, separate fallback state | Actual Base lifecycle and queue-status observations; thread join is not a proof of queue destruction. No independent Base mutation is in scope. |
| Production Stopped exit, two inactive contexts, exactly two completions and closed entry | Actual production Main/registrar case and complete final Runtime report. The retained-companion controls do not independently discriminate these production-case terms. |
| Worker identity/reap, all child receipts, secret/sanitizer scans, IOC loaded libraries | Required execution/provenance preconditions. A control cannot qualify by failing cleanup or crashing; sanitizer silence alone does not establish pointer safety. |

Scope is this ai/ao pair on the selected local Base 7.0.10/Linux installation.
Retained allocations at non-isolated process exit are expected; no leak-free
claim is made. ASan/UBSan instruments fresh module, companion, worker/native and
test products; installed Base, CA tools and system/vendor dependencies remain
uninstrumented, and leak detection is disabled. The production inflight case
uses the production worker stderr policy; the retained companion additionally
captures worker stderr through the public qualification setting. Startup
failure, all eleven record kinds individually, long-string/maximum-capacity
buffers, isolated reuse and the remaining [deferred record cells](https://github.com/jeonghanlee/snmp3/blob/a349ba3fb5779dbe8adc291510b2634fb0ae98ac/docs/milestone-0.1.0.md#m14---deferred-record-verification-cells) require separate evidence.


## Record Startup Failure

`test_record_startup.bash` runs ten fresh processes on local Linux/Base 7.0.10.
The shipped `db/record-startup.db` contains valid ai Integer GET and ao
OpaqueFloat SET records, an ai referencing an unknown binding, and an ao
referencing the GET binding. The latter two are rejected individually during
device initialization. They do not imply that the whole IOC failed to start.
All records are passive without PINI processing, with distinguishable initial
values. No equipment endpoint is used; the runner starts the existing native
agent and a loopback UDP observer in each case.

| Case | Executable | Required behavior |
| --- | --- | --- |
| normal | snmp3StartupTest | Two usable contexts and two rejected records; valid GET/SET complete through the real worker/native/agent path; successful Main exit and non-isolated shutdown |
| production-break | snmp3Ioc | Real Runtime preflight failure with the Break script policy; exit 1 through unchanged Main |
| production-continue | snmp3Ioc | Successful commands run after the failed startup hook, but unchanged Main still exits 1 |
| failure-break | snmp3StartupTest | Same failure plus observations of initialization, processing attempts, repeated stop, pointer detachment, context retention and refused restart |
| failure-continue | snmp3StartupTest | The same internal observations under Continue, followed by Main exit 1 |
| thread-normal | snmp3StartupTest | Traced normal GET/SET and exit 0, with unchanged OS limits |
| thread-break | snmp3StartupTest | Real OS refusal of Runtime thread creation after preflight; processing refusal, repeated stop, detach, retained contexts and refused restart |
| thread-continue | snmp3StartupTest | The same thread-failure observations under Continue, followed by Main exit 1 |
| production-thread-break | snmp3Ioc | Real Runtime thread creation failure through unchanged Main and Break policy; exit 1 |
| production-thread-continue | snmp3Ioc | Real Runtime thread creation failure through unchanged Main and Continue policy; exit 1 |

The companion links unchanged production Main with a generated registrar and
`StartupTest.cpp`. Its setup command registers the observer after production
registration and before iocInit. AfterInitDatabase captures the two valid
contexts before Runtime starts. Missing-worker cases give `snmp3WorkerPath` a
link to the worker inside their private evidence directory. The startup
script reads a FIFO after `snmp3Load`, and the runner removes the link while
the IOC waits there: the load sees the worker, and real Supervisor
construction fails before Requests starts or a Runtime thread is created.
No internal function is replaced. Preflight failure has activation zero and
closed Requests entry. Thread failure has activation one and no created,
exited or joined Runtime thread. Requests entry is open at started/attempted,
but Runtime admission rejects the actual requests; both stop calls close entry.
The existing observer and database are used unchanged for both failure phases.

### Real OS Thread Limit

The five `thread-` cases require non-root Linux x86_64, a kernel supporting
PTRACE_GET_SYSCALL_INFO, permission to trace the owned child, readable child
`/proc/<pid>/mem` for clone3 arguments, and effective RLIMIT_NPROC enforcement.
Run in an execution environment that permits these operations; tracing denial
is not a passing result and does not authorize changing host security policy.
The original five cases remain individually available with `--case`.

`helpers/runtime_thread_limit.py` starts the actual IOC with PTY stdout and
observes its main thread. After the existing Runtime starting line, it lowers
only the owned IOC's process soft limit immediately before a CLONE_THREAD
syscall, lets the real kernel call run, and restores the original limit at
syscall exit before user code resumes. The hard limit and parent limits remain
unchanged. A clone3 ENOSYS may fall back to clone; only EAGAIN qualifies as the
intended failure. No instruction, register, return value or internal function
is replaced. The normal traced case observes the same path without limiting it.

Missing or duplicate markers, unsupported ABI, ineffective limits, denied
tracing, restoration errors, unexpected trace stops and deadlines are
non-passing. The helper records syscall flags/results/timestamps, original and
restored limits, parent-limit observations, PID, exit/reaping and cleanup
errors in `thread-trace.json`. A 60-second trace deadline bounds execution;
forced cleanup never qualifies. The outer runner additionally retains loaded
library and input identities. Successful thread-failure cases have a Supervisor
report but zero worker launches/reaps/current PID and no native requests.

### Record And Shutdown Observations

The failure companion calls actual `dbProcess` on both valid records after
initial processing, then observes READ/INVALID and WRITE/INVALID, PACT clear,
unchanged values, no generation/admission identity, and no accepted reservation
or completion. Two actual Runtime stops follow. The normal companion calls
`dbProcess` through its exercise command and waits for real completion and
native retirement; GET publishes -123 and SET sends 19.5. Output success does
not mark an input publication or native-success flag.

AtShutdown is observed after production stop and detach permission. Real Base
link closure clears record dpvt and context record pointers; both are checked
again after callback join, AfterShutdown and the failed-case restart attempt.
Saved contexts are dereferenced only when inventory still contains two contexts
and there is no active/entered work. Non-isolated context storage remains
allocated. No BeforeFree or isolated cleanup helper participates. Base may set
PACT while closing links, so the PACT-clear refusal check belongs before
shutdown. Failed must survive repeated stop and the refused restart, with no
new activation or thread.

From the repository root, build the ordinary products before running:

```bash
make -j2
make -C tests/rewrite -j2
bash tests/rewrite/test_record_startup.bash --output work/startup-check
```

Every output directory must be new. `--case` selects one row above; its default
`all` runs all ten, including the tracing prerequisite above. Fresh instrumented
products include the startup companion:

```bash
python3 tests/rewrite/build_r5_sanitizers.py --output work/startup-sanitizers
products=work/startup-sanitizers/products
runner=tests/rewrite/test_record_startup.bash
bash "$runner" --products "$products" --sanitizers --output work/startup-sanitized-check
```

Recheck `edges` and `repeat-detach` with `test_records.bash`, and both cases of
`test_record_shutdown.bash`, on ordinary and instrumented products. Their commands
and evidence requirements are defined in their sections above. The startup
runner retains the real startup scripts, raw output, ordered typed events,
source/product/library hashes, child exit statuses,
checks and per-case results. Script EOF reaches Main naturally; no explicit
exit bypasses Main's Failed check. Expected IOC exits are 0 for both normal cases and 1
for all eight failed starts. Crashes, timeouts, forced cleanup, missing events,
observer errors, secret sentinels or sanitizer diagnostics fail the run.

### Startup Controls

The controls build separate defective support copies against a fresh sanitizer
build receipt. The tracked product sources remain unchanged. Each runs the
actual `failure-break` (preflight) or `thread-break` companion with the shipped
fixture and normal Base shutdown. Controls do not qualify from an abnormal exit or failed cleanup.

```bash
receipt=work/startup-sanitizers/sanitizer-build.json
perl tests/rewrite/controls.pl --build-receipt "$receipt" --group startup --phase preflight --output work/startup-controls
perl tests/rewrite/controls.pl --build-receipt "$receipt" --group startup --phase thread --output work/thread-controls
```

`--phase` names `preflight` or `thread`; without it the startup rows run in both
phases. Each command runs all seven controls. The thread phase also requires a
real kernel refusal, restored child limits, unchanged parent limits and
successful trace/reaping evidence in every reference and defective execution.

| Control | Required failed check |
| --- | --- |
| startup-failed-state-lost | startup-failed-state-preserved |
| startup-ownerless-accepted | startup-no-accepted-work |
| startup-refusal-alarm-omitted | startup-admission-refused-with-alarm |
| startup-release-after-join | startup-storage-retained-after-join |
| startup-release-after-shutdown | startup-storage-retained-after-shutdown |
| startup-detach-dpvt | startup-record-pointers-cleared |
| startup-detach-record | startup-context-pointers-cleared |

Every reference must pass its full case and contain the named check exactly
once. A defective execution must reach the initial two-context and real failed
startup observations, complete the full ordered lifecycle, load the identified
support library, exit 1, clean up every child normally, and fail that exact
check. A lost Failed state may permit a later preflight attempt; this is an
additional failure, not grounds to skip observing the intended earlier failure.
The ownerless-acceptance control deliberately leaves records active without a
Runtime producer; the real drain then expires. Its preflight variant bypasses
missing Requests producers, while its thread variant bypasses closed Runtime
admission after Requests has started and marks its ownerless callback Inert.
That defective branch leaves the request active through the real drain timeout;
it does not ask Scheduler to look up a nonexistent identity. No test repairs
that state.

| Properties | Discrimination and limits |
| --- | --- |
| Seven named checks above | Each has its own compiled control. Additional checks failing in that run are combined observations, not independent controls for every term. |
| Initial values, two distinct handles, rejected records, phase order/types and real processing attempts | Fixture and observation preconditions; no separate defective-product control for each term. |
| Values, context counts, handles, generation identities, publication flags, reservations and later pointer preservation | Direct observations; no separate control for each field at each phase. |
| Refused restart and unchanged counters | Actual Runtime start call with before/after snapshots. The state-loss control can also disturb this result, but is not a dedicated restart control. |
| Production policy and exit behavior | Actual production Main/registrar processes under both policies. Companion controls do not independently discriminate every production assertion. |
| Normal GET/SET, wire bytes, invalid-record isolation and worker reap counters | Actual native-path evidence; no normal-case control group. The final worker report requires one launch/reap and zero current PID. |
| Child cleanup, library identity and sanitizer/secret scans | Mandatory qualification preconditions, not optional outcome checks. |

The scope is ai/ao initialization rejection, preflight failure and OS-induced
Runtime thread creation failure with attached contexts on this Base version. Retained process-exit allocations are expected;
no leak-free claim is made. New module/native/test products are instrumented;
installed Base and system/vendor libraries remain uninstrumented and leak
checks are disabled. Traced normal success establishes functional progress,
not timing equivalence. All eleven kinds separately, long-string/max-capacity
buffers, isolated reuse and other lifecycle cells remain outside these cases. Execution results belong in the canonical milestone.

## Periodic Scan And Active PROC

Build the ordinary record driver with `make -C tests/rewrite -j4`, then run the
`scan-proc` command above with a fresh output directory. For ASan/UBSan, build
separate products with the sanitizer builder and select those products:

```bash
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/scan-proc-sanitizers
SP_PRODUCTS=work/scan-proc-sanitizers/products
SP_RUNNER=tests/rewrite/test_records.py
python3 -B "$SP_RUNNER" --case scan-proc --products "$SP_PRODUCTS" --sanitizers --output work/scan-proc-asan
```

The fixture starts with Passive records. For each of the eleven types, the
runner enables the real Base `.1 second` scan, observes at least two active
scan attempts in each of two generations, then returns SCAN to Passive before
waiting for the second completion. Active scans must not set RPRO or replace
the accepted generation. In the separate PROC route, one `dbPutField(PROC)`
starts processing and two further writes while PACT is true must retain the
first identity and set RPRO; Base then completes exactly one successor.

`results.json`, the child receipt, `records.stdout`, and `scan-proc-delay.stdout`
retain all 22 record/route observations, 44 matching native requests/responses,
loaded libraries and source/product hashes. Each route requires two completions,
two Base-owned FLNK executions, cleared PACT/RPRO and NO_ALARM. The run includes
normal isolated shutdown and context cleanup. A missing active observation,
extra generation or packet, failed child, sanitizer diagnostic or cleanup
failure rejects qualification. Ordinary `baseline` and `active` cases remain
separate regressions. This case does not qualify the deferred long active client
writes, maximum-capacity CA access or delayed output-simulation mode change.

## Failure After A Valid GET

The `alarm-flow` case uses the existing six input types, real module/worker/native
products and the loopback agent. A controlled UDP proxy changes only actual agent
responses: general errorStatus with index 1, tooBig with index 0, an invalid
errorIndex, noSuchObject, noSuchInstance, endOfMibView, an incompatible value type,
and response loss. `response-mode.txt` selects the next response behavior; the
IOC changes it only after the preceding generation and native retirement settle.
The proxy records original response metadata and the forwarded fault metadata.

Every fault follows a successful GET on the same record. The case compares full
input storage, UDF and applicable LEN/NORD, checks that native-success history is
retained without a new publication, and observes INVALID through a real Base
DBE_ALARM subscription. Protocol/type/exception errors report READ; response loss
reports COMM. Actual terminal observations distinguish native failures from
exception values returned in a successful native response. Separate ai checks
establish a competing MAJOR limit alarm, verify native INVALID takes precedence,
verify UDF remains true on failure, then recover through a valid GET.

```bash
make -C tests/rewrite -j4
python3 -B tests/rewrite/test_records.py --case alarm-flow --output work/alarm-flow-normal
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/alarm-flow-sanitizers
AF_PRODUCTS=work/alarm-flow-sanitizers/products
AF_RUNNER=tests/rewrite/test_records.py
python3 -B "$AF_RUNNER" --case alarm-flow --products "$AF_PRODUCTS" --sanitizers --output work/alarm-flow-asan
```

Use fresh output paths. The receipt requires all 48 record/fault combinations,
50 observed fault terminals, the competing-alarm result, 105 actual native
requests/responses, normal child exit and isolated cleanup, and no sanitizer or
secret-sentinel diagnostic. `baseline`, `alarms`, `policy` and the native adapter
suite remain separate regressions for shared driver/proxy changes. This case
qualifies these T2/T5 cells only; queued-deadline alarm-message monitors and
values observed by downstream FLNK records remain separate required coverage.


## Record Chains And Independent Fanout

The `chain-flow` case loads `record-chain.db` over the existing input/output
fixtures in eleven fresh IOC processes, one per source type. Real SETs establish
the input agent state. For every source type,
a successful generation establishes a valid value before four chain trials:
success, actual response errorStatus, an actual duplicate response, and record
deadline after response loss. The source deadline is 300 ms; its native timeout
is 1500 ms. A real calc FLNK target reads source PACT/STAT/SEVR/UDF, a Soft Channel
lsi reads the complete long-string source through its local VAL$ link, and a native ai target on the
IPv6 agent completes a second GET and increments a final calc counter.

The driver holds the source record lock until its real terminal callback enters,
then confirms that the FLNK target has not started. Releasing the lock runs the
unchanged module preparation and Base record processing. Every trial requires
source PACT=1 at FLNK, final source alarm/UDF visible downstream, exactly two
native completions, one final FLNK count and retired ownership. lsi/lso targets
must see all 200 data bytes and LEN=201. For waveform, BUSY is explicitly true
while the source callback waits; successful completion and cleared BUSY prove
that the real completion path reaches Base processing. This is not a direct
instrumentation of rset entry.

Two fanout trials always issue IPv4 then IPv6, using different IP addresses
because Scheduler queues are keyed by address, not port. First the IPv4 response
is delayed 750 ms and IPv6 100 ms; the second trial reverses those delays. A real
fanout FLNK counter advances while both targets remain active, the fast target
finishes while the slow one is still active, and both finish exactly once.
Four UDP traces prove the actual delays and request/response identities.

```bash
make -C tests/rewrite -j4
python3 -B tests/rewrite/test_records.py --case chain-flow --output work/chain-flow-normal
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/chain-flow-sanitizers
CF_PRODUCTS=work/chain-flow-sanitizers/products
CF_RUNNER=tests/rewrite/test_records.py
python3 -B "$CF_RUNNER" --case chain-flow --products "$CF_PRODUCTS" --sanitizers --output work/chain-flow-asan
```

Use fresh output paths. Qualification requires all 44 chain observations, 22
fanout observations, 110 source-side requests/responses, 11 duplicated responses,
normal child exit and isolated cleanup. The independent chain target completes
44 native GETs; each fanout target completes eleven GETs across the fresh IOCs. `baseline`,
`edges`, `alarm-flow` and the native adapter suite are separate regressions for
shared driver/proxy changes. The case does not establish full record qualification or
qualify the deferred record groups. Queued-deadline AMSG monitor transitions remain
separate required T5 coverage.


## SIMM Changes On Queued Output SETs

The `queued-simm` case runs ten fresh IOC processes: ao, longout, int64out,
stringout and lso on each of the normal and deadline paths. A real active VAL put
requests a second generation through Base RPRO. The driver changes SIMM only
while that second generation has PACT set and the real Scheduler reports one
queued request, one pending retirement and two charged generations. A missed
window fails qualification. This tests admitted native SET ownership; the
`delayed-simm` case covers the delayed output-simulation mode change.

On the normal path, the outer UDP proxy delays each actual response by 750 ms.
Before admission, `helpers/retired_hold.py` verifies the worker's actual parent
and executable, attaches with Linux ptrace, and observes its syscalls. It holds
the first genuine Retired header immediately before the worker's sendto call;
it changes no register, frame or result. The driver holds the first completion
on the real record lock, observes its successful native terminal and the helper's
hold marker, then lets Base complete and admit the RPRO successor. After SIMM
changes in the actual queued state, a release marker lets the helper detach and
the original send execute. The trace receipt retains PID, complete frame header
identity and hold/release timestamps. A missed hold or cleanup failure is non-passing.
The SIMM change must precede the first Retired observation. The second SET still
reaches the real agent because admission already captured its payload. Both
source generations finish, Base FLNK runs twice, requested VAL/LEN is preserved,
and a separate native GET returns the latest value.

On the deadline path, the proxy drops actual responses. After the first SET is
observed on the wire, SIGSTOP holds only that actual worker so the successor's
retirement wait is observable. Both record budgets are 300 ms. The second
request ends Deadline without a native SET, with COMM/INVALID and AMSG
`deadline before send`, despite SIMM selecting simulation at completion. A real
DBE_ALARM subscription requires both the first COMM/INVALID with an empty
message and the subsequent COMM/INVALID with the new message. The worker is
resumed, native ownership settles, and a separate GET returns only the first
SET's value. Scope guards release the normal-path marker or resume the
deadline-path worker if the driver fails; the helper also detaches on error.

Both paths require exact terminal identity, two source generations/completions
and FLNK executions, cleared PACT/RPRO and no borrowed terminal. Returning SIMM
to normal must not replay an output. Short active text writes are intentional;
the first lso payload is 200 bytes, but long active client writes remain in the deferred record scope.
The unchanged Base, module, scheduler, worker and native paths perform all
processing; no internal function or record support is replaced. These controlled
process-boundary cases do not measure the unheld retirement interval; use the
separate `active-unforced` case for that observation.

The normal-path helper requires Linux x86_64, readable owned-process `/proc`
metadata and permission to trace the test's own descendant worker. A denied
ptrace call is a non-passing environment result, never skipped coverage. Its
12-second deadline is separate from record budgets; forced IOC cleanup is not
qualification. Installed Base and system/vendor libraries remain uninstrumented
in ASan/UBSan runs, and leak detection is disabled.

```bash
make -C tests/rewrite -j4
python3 -B tests/rewrite/test_records.py --case queued-simm --output work/queued-simm-normal
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/queued-simm-sanitizers
QS_PRODUCTS=work/queued-simm-sanitizers/products
QS_RUNNER=tests/rewrite/test_records.py
python3 -B "$QS_RUNNER" --case queued-simm --products "$QS_PRODUCTS" --sanitizers --output work/queued-simm-asan
```

Use fresh output paths. Receipts require all ten record/path observations,
ten actual normal-path SET requests/responses, five deadline-path SET
requests/responses, ten successful readback GETs, normal IOC/fixture cleanup
and no sanitizer or secret-sentinel diagnostic. `active-unforced`,
`deadline-queue` and `alarm-flow` are separate shared-driver regressions.
The output message-monitor coverage is a bounded T5 result; queued input
message monitors and the rest of the record matrix remain separate requirements.


## SIMM Changes During Delayed Output Simulation

The `delayed-simm` case runs one IOC process with the five active outputs
ao, longout, int64out, stringout and lso of `record-active.db`, which
`record-delayed-simm.db` gives an SIOL target and SDLY 0.01. For each output,
an external callback holds the actual Base callback queue, the record is
processed with SIMM YES so that Base schedules the delayed reprocessing and
sets PACT, SIMM is put to NO with `dbPutField`, and the callback is released.

Base reprocesses the record with PACT set and calls the device write without
reading SIMM again. The module has no SET of that record in progress, so it
ends the processing with WRITE/INVALID. The case requires, for each output,
that PACT is set before the SIMM put and before the release, that the delayed
processing completes once with WRITE/INVALID and one FLNK, and that the native
generation, the completion count and the SET requests of the delayed UDP proxy
do not change. One ordinary processing with SIMM NO follows; it must send
exactly one SET, add one generation, one completion and one FLNK, and complete
with NO_ALARM. The proxy delays every response by 750 ms; its trace must hold
five SET requests and five responses with matching request IDs.

```bash
make -C tests/rewrite -j4
bash tests/rewrite/test_records.bash --case delayed-simm --output work/delayed-simm
```


## Text And Structured Data Boundaries

The `boundaries` case loads seven instances of the shipped
`record-boundaries.db` into one actual IOC. It varies the following capacities
independently; the fixed short string storage is 40 bytes, including NUL.

| Row | Octet Binding | SIZV | Octet NELM | OID Binding | OID NELM | IPv4 NELM |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | 15 | 16 | 16 | 6 | 7 | 3 |
| 1 | 16 | 16 | 15 | 7 | 6 | 4 |
| 2 | 39 | 41 | 40 | 8 | 8 | 5 |
| 3 | 40 | 40 | 39 | 6 | 8 | 4 |
| 4 | 255 | 256 | 256 | 8 | 6 | 5 |
| 5 | 256 | 257 | 255 | 7 | 7 | 4 |
| 6 | 32767 | 32767 | 32767 | 8 | 8 | 4 |

Real preparatory SETs through the public Runtime API establish each native agent
value, including binary octets, OID and IPv4 that text output records cannot
represent. These are stimulus operations, not output-DSET qualification.
Every tested GET goes through actual Base record processing, DSET, Scheduler,
worker and native UDP. Stringin/lsi formatting uses a wide 128-arc OID Binding;
the OID Binding column applies to waveform, so formatted-text and native-arc
limits are tested independently. IPv4 Binding capacity is the fixed scalar 1.

Octet samples contain 0/1/14/15/16/17/38/39/40/41/254/255/256/257/32765/32766/32767
bytes, embedded NUL with a high byte, and non-NUL high bytes. Each sample follows
an actual successful seed GET in all three input types. OID samples contain
6/7/8 arcs and text lengths 39/40, each after a valid two-arc GET. IPv4 zero and
all-255 addresses exercise deterministic formatting and 3/4/5-element storage;
the three-element array always rejects and is explicitly initial-failure
coverage. Accepted values, LEN including NUL, exact NORD and waveform tail
preservation are checked. Rejection must preserve the entire previous storage,
LEN/NORD and native-success history, with Base-specific UDF behavior.

Stringout and lso SETs use every sample length that fits their storage, then
unterminated buffers. Lso also tests LEN=0 and a LEN inconsistent with its first
NUL. Unsafe LEN greater than allocated storage is not injected into Base.
Rejected captures must create no admission or module completion, retain the
requested bytes/LEN, report WRITE/INVALID and leave the actual agent unchanged.
Every output trial starts with a real seed SET and ends with a separate full
32767-element native waveform GET. Successful lso sends LEN-1 bytes without NUL.
An oversized idle `dbPutField(VAL$, DBR_CHAR)` exercises Base's real truncation
to SIZV-1 before DSET entry; the resulting complete prefix is accepted only when
it fits the independent Binding. This is distinct from truncating native input.

From the repository root, build as in the record-test prerequisites and use
fresh output paths. The instrumented build is separate from ordinary products.

```bash
make -C tests/rewrite -j4
python3 -B tests/rewrite/test_records.py --case boundaries --output work/boundaries-normal
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/boundaries-sanitizers
BD_PRODUCTS=work/boundaries-sanitizers/products
BD_RUNNER=tests/rewrite/test_records.py
python3 -B "$BD_RUNNER" --case boundaries --products "$BD_PRODUCTS" --sanitizers --output work/boundaries-asan
```

The runner requires the complete ordered input/output inventory, independently
computed acceptance decisions, exact native GET/SET and agent commit counts,
normal child cleanup and no sanitizer/secret diagnostic. The UDP proxy passes
all genuine packets and provides external evidence; it does not create values
or substitute for an internal path. Receipts identify shipped inputs, products
and loaded libraries. Re-run `numeric` and `edges` for existing numeric and
binary32 coverage on the same driver. Installed Base/system/vendor dependencies
remain uninstrumented and leak checks are disabled. Deferred CA maximum/signed
minimum variants and long active client writes remain outside this case.


## Input Retirement, Independent Progress And Retry

The `retirement-flow` case runs twelve fresh IOC processes: ai, longin,
int64in, stringin, lsi and waveform on normal and deadline paths. Five actual
native SETs prepare the agent, then a successful GET seeds the selected input.
An active PROC put requests one Base RPRO successor. Both generations retain
full queue charges while the successor waits for the first native operation to
retire. The driver checks the exact terminal identity, unchanged prior input
storage and LEN/NORD, native-success history, UDF, PACT/RPRO, waveform BUSY,
completion counts and three source FLNK executions including the explicit retry.

Normal trials use the same external Linux x86_64 ptrace helper as `queued-simm`.
It attaches to the identified owned worker after the seed GET and holds that
worker's next genuine Retired send. No frame, register or result is changed.
The pending successor must remain unsent until the original send is released.
Deadline trials drop the actual first GET response and SIGSTOP its worker;
both record budgets are 300 ms. The successor expires without sending a GET.
After Base consumes it, the still-held predecessor retains one count and its
full byte charge. Resuming the worker permits genuine Retired or exact reap to
release that charge. The driver waits for settlement and a new Ready worker
before explicit retry. Scope guards resume/release on failure.

While two generations remain charged on IPv4, a real native ai GET through an
independent IPv6 agent must complete with -123 and no alarm. Source and progress
UDP traces establish its timing before boundary release. Each source then
completes two test generations, followed by an explicit successful GET retry.
Deadline trials require real DBE_ALARM events for both COMM/INVALID with empty
AMSG and the subsequent `deadline before send` message at the same alarm level.
Retry clears that message and preserves the full valid input. These are native
GET retries driven by record processing, not automatic module readback.

```bash
make -C tests/rewrite -j4
python3 -B tests/rewrite/test_records.py --case retirement-flow --output work/retirement-normal
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/retirement-sanitizers
RT_PRODUCTS=work/retirement-sanitizers/products
RT_RUNNER=tests/rewrite/test_records.py
python3 -B "$RT_RUNNER" --case retirement-flow --products "$RT_PRODUCTS" --sanitizers --output work/retirement-asan
```

Use fresh output directories. A complete receipt requires all twelve trials,
six genuine Retired hold receipts, 60 setup SETs and 42 source GETs on IPv4,
12 independent GETs on IPv6, six dropped responses and normal cleanup. There
are 120 module completions including setup, seed, queued work, progress and
retry; six queued deadline completions have no native request. A denied ptrace
call or a missed hold is non-passing. The helper's separate 12-second timeout
and required Linux permissions are described in the queued-output procedure.
ASan/UBSan instruments the rebuilt products; installed Base and system/vendor
libraries remain uninstrumented, with leak detection disabled. This controlled
retirement hold does not measure the natural unheld interval. The deferred
client/rebuild groups, compiled negative controls and final full-matrix
reconciliation are separate from this case.


## Initialization, Successful Input Simulation And Live LINR

The `contract` case loads `record-contract.db` together with the baseline
record fixtures. Forty-seven unusable records must acquire no context:
13 link/deadline grammar variants, reversed GET/SET operations and incompatible
native classes for all eleven DSET kinds, nine unsupported waveform FTVL
combinations, ai/ao LINR SLOPE and I/O Intr SCAN. The eleven valid DSET kinds
receive distinct handles. Default lsi/lso SIZV is 41, frozen storage matches,
and Base refuses a live SIZV write. Both deadline endpoints (1 and 600000 ms)
initialize. Default and initially nonzero waveform BUSY become false.
No native request is allowed before the initialization observation.

Six input kinds select distinguishable SIOL values before admission and again
when a genuine successful native terminal waits in the real Base callback
queue. Each terminal is consumed once without native publication; return to
normal mode publishes the actual agent value. PACT, UDF, LEN/NORD, waveform
BUSY, native-success history and three Base FLNK executions are checked.
For ai/ao, real dbPutField(LINR) exercises idle and active changes to SLOPE,
LINK/INVALID, exact completion ownership and recovery with NO CONVERSION.
LINR is a process-passive field: an idle write also processes the record, and
an active write requests Base RPRO. Its idle rejection returns -1 after keeping
the requested LINR; the test requires this exact behavior.

```bash
make -C tests/rewrite -j4
python3 -B tests/rewrite/test_records.py --case contract --output work/contract-normal
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/contract-sanitizers
CT_PRODUCTS=work/contract-sanitizers/products
CT_RUNNER=tests/rewrite/test_records.py
python3 -B "$CT_RUNNER" --case contract --products "$CT_PRODUCTS" --sanitizers --output work/contract-asan
```

Use fresh directories. Passing requires 17 contexts, 47 rejected records,
six successful-input SIMM observations, both live LINR observations, 26 actual
native requests/responses (17 GET, nine SET) and normal isolated cleanup.
Deadline endpoints are initialization checks, not timing qualification at the
extremes. Frozen SIZV writes are Base refusal checks. The callback hold is an
external Base queue boundary; the module, worker and native adapter run intact.
ASan/UBSan covers rebuilt module/test products; Base/system/vendor dependencies
remain uninstrumented and leak detection is disabled. This case excludes the deferred record cells
and does not qualify stale-generation controls or the final regression matrix.


## Callback Phases, Integer Drive Limits And Adjacent Rounding

The `final-clauses` case loads `record-final.db` and runs three remaining
contract checks through real Base records, the worker, native adapter and agent.
Two external Base callbacks first fill the queue and then hold its consumer.
Actual GET and SET completions traverse Pending, Queued and Running; the running
callback waits on the real record lock. The original admission deadline is read
before the delayed native response. A successful terminal remains owned past
that deadline, with unchanged identity and full count/byte reservation, and
completes once with one Base FLNK after release. This observes preservation of
the selected outcome across the deadline; it does not expose or modify the
Scheduler's private stored deadline after terminal selection.

Actual DBR_INT64 writes below, within and above int64out drive limits verify
Base clipping and independent native GET readback at exact values above 2^53.
Four binary64 values immediately beside positive/negative binary32 halfway
points run in four ambient rounding modes, with native SET/GET verification.
The existing `edges` case supplies the exact-halfway and other rounding cases.

```bash
make -C tests/rewrite -j4
python3 -B tests/rewrite/test_records.py --case final-clauses --output work/final-clauses-normal
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/final-clauses-sanitizers
FC_PRODUCTS=work/final-clauses-sanitizers/products
FC_RUNNER=tests/rewrite/test_records.py
python3 -B "$FC_RUNNER" --case final-clauses --products "$FC_PRODUCTS" --sanitizers --output work/final-clauses-asan
```

Use fresh output directories. Passing requires both callback observations,
three integer drive observations, sixteen adjacent-rounding observations,
exactly twenty native GETs and twenty SETs, forty module completions, and normal
isolated cleanup. The external UDP delay prevents terminal selection before
the admission-deadline observation. No internal path is substituted. ASan/UBSan
covers rebuilt module/native/test code; Base/system/vendor dependencies are
uninstrumented and leak detection remains disabled. CA variants remain separate.


## Record Generation Validation At The IPC Boundary

The `stale-record` case uses the real ai record, Scheduler, worker and native
GET path. After a successful seed, an external Python process forwards the
owned worker's actual UNIX socket frames. The IOC duplicates only the idle
kernel socket descriptors; Runtime, Supervisor, IPC decoding and worker code
are unchanged. The helper's two inherited descriptors connect the existing
worker to the existing IOC channel. It never creates a substitute worker or
terminal result.

The helper holds the genuine Retired for generation 2 while Base completes its
Result and admits one active-PROC/RPRO successor, generation 3. It then sends a
copy of that Retired with only generation changed from 2 to 1; binding,
admission, activation, epoch, revision and batch remain unchanged. A stale copy
of the genuine Result follows as a parsing sentinel. Actual Supervisor event
16 proves parsing passed the forged Retired. Both generations must remain
charged (count 2, full byte reservations), with the successor queued and no
extra terminal or completion. Releasing the original Retired permits one
successor GET and one Base FLNK. The complete case has three native GETs,
three module completions and three source FLNK executions, including the seed.

Sequence numbers account for the two injected frames so ordinary protocol
ordering remains valid. The emitted changed-byte offsets identify the sole
Retired payload alteration. The helper stays connected through actual Runtime
stop and must exit and be reaped without termination signals. Scope cleanup
releases a held frame and stops the owned Runtime on failure; forced helper
cleanup is non-passing. Final isolated Base cleanup must leave no contexts or
queue charges. This case requires no ptrace permissions.

```bash
make -C tests/rewrite -j4
python3 -B tests/rewrite/test_records.py --case stale-record --output work/stale-normal
python3 -B tests/rewrite/build_r5_sanitizers.py --output work/stale-sanitizers
SG_PRODUCTS=work/stale-sanitizers/products
SG_RUNNER=tests/rewrite/test_records.py
python3 -B "$SG_RUNNER" --case stale-record --products "$SG_PRODUCTS" --sanitizers --output work/stale-asan
SG_RECEIPT=work/stale-sanitizers/sanitizer-build.json
perl tests/rewrite/controls.pl --build-receipt "$SG_RECEIPT" --id stale-generation --output work/stale-control
```

Use fresh output directories. Qualify the unmodified case before the control.
The `stale-generation` control compiles a disposable Scheduler copy whose
Retired matching still checks binding and admission but omits generation.
The unchanged record case must fail its named assertion, `stale generation
retired the current record request`, with the defective library loaded, normal
external fixture cleanup and no sanitizer termination. A timeout, unrelated
failure or missing helper receipt does not qualify detection. Product sources
and ordinary installed products are never replaced by the control.

This is bounded generation/retirement discrimination through an actual record,
not every stale-frame or multi-activation combination. The existing IPC stale
and stale-behind qualification cases remain separate regressions. ASan/UBSan
instruments rebuilt module/test products; Base/system/vendor dependencies are
uninstrumented and leak detection is disabled. Deferred record exclusions remain separate.

## Integrated Matrix

`run_matrix.py` runs the qualification matrix of one environment and writes `environment.json`, one log per cell, `cells.tsv` (name, status, return code, seconds, detail) and `summary.json`. The output directory must not exist.

```bash
python3 tests/rewrite/run_matrix.py --output work/matrix-<environment>
```

Stages are `environment`, `ordinary`, `instrumented`, `controls` and `load`; `--stages` selects some of them and `--only <text>` runs the cells whose name contains the text. `--list` prints the cells. The instrumented products and the control groups (`control-groups.json`) run on Debian 13 and Rocky Linux 8.10 only (`--instrumented auto`); elsewhere those cells and the thread sanitizer cell are written as NOT APPLICABLE with the reason, never as PASS. The load stage runs the module database tool for `--load-seconds` (default 3600) after `--warmup-seconds` (default 300) of idle phase, sampling resources every `--sample-seconds` (default 10) into `resources.csv` and `counters.csv`.

A cell is PASS, FAIL, INCOMPLETE, NOT RUN or NOT APPLICABLE. FAIL means the cell ran and wrote a `results.json` that does not pass. INCOMPLETE means the evidence is missing: a required product is absent (the run stops at the `preconditions` row), or the cell ended without a `results.json` (or `module-results.json`). The exit code is 1 when any cell is FAIL, otherwise 2 when any cell is INCOMPLETE, otherwise 0. `environment.json` records the usable CPU count and the memory size.

Before a long run on a new environment, build the module and `tests/rewrite`, then run the bounded rehearsal. It runs `spawn-descriptors`, `rec-baseline`, `supervisor-ioc` and a 30 s idle plus 60 s load. A rehearsal never stands for the complete matrix.

```bash
python3 tests/rewrite/run_matrix.py --rehearsal --output work/rehearsal-<environment>
```

An environment that receives the sources by `git archive` has no `.git`. Write the commit identifier into a `.commit` file at the root of the copy; the runner records it in `environment.json` as `commit` with `commit_source` `archive` and `tree_modified` null, because the content of an archive copy cannot be compared with the commit. Without the file, `commit` is empty and `commit_source` is `unknown`.

```bash
git -C <checkout> archive HEAD | tar -x -C <copy>
git -C <checkout> rev-parse HEAD > <copy>/.commit
```
