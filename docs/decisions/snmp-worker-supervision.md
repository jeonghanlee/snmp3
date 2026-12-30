# ADR: Address workers, exact-deadline FIFO and joint retirement

Date: 2026-10-01
Amended: 2026-10-03 (per-handle generations behind retirement; containment of answered requests)
Amended: 2026-10-10 (declared groups relax the equal-deadline rule for members of one declared group)
Amended: 2026-10-20 (the retire grace covers a transmitted request that reaches its deadline; the worker discards its sessions when it ends a batch at the deadline)
Amended: 2026-12-15 (a dispatched batch no byte of which was transmitted is withdrawn at a deadline of one of its requests, and the worker keeps running)
Amended: 2026-12-24 (a worker keeps the session of a GET that ends at its deadline when the unit has answered since the batch began; the first request of a subscription after a silence of its unit is its smallest one and leaves before the queue front)
Decision evidence: [committed decisions and acceptance](https://github.com/jeonghanlee/snmp3/blob/6f015f8aa1d6b8c7c92811d5a87ded0bac9228bf/docs/milestone-5dff352.md#decisions).
Status: accepted for the verified R5 component and IOC supervision boundary
Checkpoint boundary: this ADR records worker component acceptance. Its references to record integration as R6 describe that boundary. See the [record contract](../snmp-rewrite-contract.md) and [qualified products](https://github.com/jeonghanlee/snmp3/blob/5d2efbd/docs/introduction.md#verification-status-of-the-module) for integrated support and evidence.
Source Session: standalone author work in this repository
Source Decisions: User-approved `<local>/plan-r5-20260930-02.md`, SHA256
`f4209d83308b3518c70506a1dd0785276461ade07689bb584463ec98f45bbc38`, and
`<local>/contract-r5-20260930-02.md`, SHA256
`3b3d2f1a846a8870d283bfbcf57bc6aa44ea6d755e2147ff1e36107cae83798b`.
Note: `<local>/...` names a directory retained outside the repository, not tracked.
Abbreviations: IOC (input/output controller), FIFO (first in, first out), IPC (inter-process communication), PID (process identifier), SHA256 (secure hash algorithm, 256 bits), USM (user-based security model), UDP (user datagram protocol), ASan and UBSan (address and undefined behavior sanitizers), RSS (resident set size), DSET (device support entry table), FLNK (forward link), PACT (process-active flag), PV (process variable).

## Context

Native discovery/open can block. Device slowness or native failure must not stall
the IOC or another address. Accepted requests own bounded data and must have
admission-based deadlines. Consumption can precede actual native unwind, while
native retirement can precede consumption; either condition alone is insufficient
to release storage. Missing SET acknowledgement does not establish no side effect.

Retirement trails a terminal by the write of one frame. The worker sends Retired
in the same pass as Result, once Result is fully written. A Base reprocess
requested by a put during that interval therefore meets a handle that holds its
previous generation.

## Decision

Keep IOC Runtime/Scheduler/Supervisor and the shared wire library native-free.
Use one explicitly selected actual worker per canonical numeric address and one
native batch active per worker. Preserve distinct immutable endpoint/profile/
engine/context sessions inside that worker. Bootstrap owns frozen bytes and
Ready checks catalogue, executable and loaded library identity before dispatch.

Use private bounded STREAM frames with checked 64-byte version-1 headers and
explicit typed bodies. Validate size and reservations before allocation. Keep
bounded partial I/O, frame lifetimes and per-address quotas; malformed input
fails its address rather than scanning for a guessed boundary.

Admit atomically against count and full Q, then dispatch the contiguous FIFO
prefix with exactly equal absolute deadlines, session and operation. Never round
deadlines. Declared groups change this rule for their members only; see the
paragraph on declared groups below. Retain one count/full Q per generation until unique terminal consumption
AND matching actual retirement or closed-channel/exact old PID reap. No early
reservation transfer or extra uncharged completion queue is allowed.

Admit one new generation for a handle whose previous generation is consumed and
awaits only native retirement, and queue it behind that retirement in the
per-address single-batch FIFO. The new generation keeps the deadline of its own
admission and its own count and full Q. A handle therefore holds at most two
generations, and every Scheduler structure and lookup is keyed by binding and
generation. Stop and expiry treat the queued generation as never-sent work, and a
reap retires only the predecessor.

The first successfully transmitted Batch byte makes the entire batch ambiguous.
Only proven zero-byte requests can survive replacement with their original
identity/deadline. Do not replay ambiguous GET or SET. Net-SNMP retains ownership
of protocol retries and process-pinned USM compatibility.

Contain failed workers locally, retain the dispatch slot through native
unwind or reap, and restart with a new epoch only after old PID wait. A member
selected Complete or NativeFailure, or selected Deadline after its batch was
transmitted, triggers containment only when its Retired frame is missing
1000 ms after its deadline: the worker ends a transmitted batch at the deadline
on its own, so only a worker that sends nothing within the grace is contained.
At that deadline it discards its native sessions, except the session of a GET
in which the unit has answered since the batch began: the library sends the
ended GET no more, and a new session would cost the unit that has just returned
two more requests. A dispatched batch no byte of which was
transmitted is withdrawn when a deadline of one of its requests passes, and the
worker keeps running: the requests past their deadline end with Deadline, and
the others return to the front of the queue in their order. A matched Retired
frame resets the consecutive failure count of the address. Apply the
fixed backoff/rate and address fairness rules. Request-level security conflicts
do not restart healthy workers to change pinned material.

Use AfterFinishDevSup readiness before initial Base processing and AtShutdown
admission/dispatch closure with one join before callback services stop. Retain
unsettled ownership in IncompleteStopped after join and reconcile nonblockingly
before reuse.

Declared groups (decision of 2026-10-10) change one rule.
The contiguous queue-front members of one declared group batch whatever their
deadlines and share the earliest one. The scheduler holds such a group for at
most 2 ms. Ungrouped bindings, and a group of one, keep the exact equal-deadline
rule.

The first request of a subscription after a silence (decision of 2026-12-24)
departs from the FIFO prefix. When two requests of an endpoint in a row ended
with a native timeout, each of its subscriptions asks with its smallest batch, cut to
4 members, until one of its requests is answered, and these batches leave before
the queue front, the smallest one first, but never before a SET. In this state a
batch that ends with a native timeout ends the rest of its round as well. A
request that ends at its deadline does not count. A round that begins with
members marked `first` by their record links asks with these alone, before
the batches without a mark. The dispatch of a unit
that answers stays FIFO, with no priority between subscriptions. The worker
therefore rejects a request whose admission number it has already taken, and no
longer every number below the highest one.

The [worker reference](../snmp-worker-reference.md) lists the exact wire, charge,
numeric policy, and operator contracts. The [supervision page](../snmp-worker-supervision.md)
explains the ownership rules.

## Consequences

A handle can retain two charged generations, and so can a failed or incomplete
stop, so address limits must cover two generations per handle that can hold a
successor. A queued generation spends its budget while it waits for the
predecessor's retirement. Slow/blocked native work can require forced process
termination. A Deadline
terminal does not prove its request retired. Limits can temporarily be below
retained accepted totals after an operator decrease. Memory ceilings describe
module-owned requested storage, not native heap or total RSS. Config and pinned
credentials remain immutable for process lifetime; complete zeroization is not
guaranteed. Numeric diagnostics identify ownership without credential content.

Readiness proves servicing ownership rather than remote device availability.
R5 implements component transport; record DSET, conversions, callback completion
and FLNK remain R6. No SNMP PV or hardware qualification follows from the
constant-input Base record fixture.

## Alternatives Considered

SEQPACKET requires large values to fit atomic messages. STREAM with explicit
bounded framing supports partial writes without enlarging accepted reservations.
Keeping the rejection of a put during retirement would leave the record in an
alarm state and report a put callback as successful although the latest value
was never sent. Delivering record completion only after native retirement would
reject the reprocess after a Deadline completion and would need an
exemption for Stopping. Keeping PACT set and retrying admission from module
servicing would add a PACT state with no owner, which breaks drain and deadline
rules. Parallel native batches per address would complicate FIFO/expiry/native unwind.
Batching different deadlines would require cancellation that the actual native
API does not provide. A declared group avoids this by giving every member the
earliest deadline of the request. Releasing Q at consumption would leave live worker/native
copies uncharged. Replaying after missing acknowledgement can duplicate SET
side effects. These alternatives do not satisfy the selected ownership contract.

## Verification Or Enforcement

Production assertions, checked codecs and storage ledgers enforce the fixed
contract. Real component, actual IOC and Qualification products exercise the
shipped scheduler -> IPC -> actual worker -> Native -> real agent -> owned
consumer path. Negative IPC cases mutate actual frames at an external UNIX
socket boundary; positive responses and Ready are never internal substitutes.
OS signals and real UDP faults establish expiry, ambiguity, backoff, exact reap,
peer progress, concurrent stop and retained ownership.

Separate ASan/UBSan products instrument new R5 code, retain worker stderr and
identify every selected product/library. Dependencies remain uninstrumented,
leak detection is disabled, and missing observations block acceptance. Full
current R1-R4 regressions and third-person implementation/second-person operator
review qualify this boundary. The [verification sequence](https://github.com/jeonghanlee/snmp3/blob/master/tests/rewrite/README.md)
defines current runners and source/product/library identity checks. Historical receipts do not
qualify changed hashes; dependency instrumentation and record integration remain
outside this acceptance.

The [native ADR](snmp-native-transport.md) remains the historical R4 component
decision and is not overwritten by worker integration. No prior review-session
identity, role or shared README authority is inherited by this standalone work.
