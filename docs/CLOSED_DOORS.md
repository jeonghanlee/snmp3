# Closed decisions

This document records examined behavior deliberately kept unchanged. Reopening requires a new dated decision and the product requirement that changes the recorded premise. It is not an active work list.

## Blocked-callback shutdown duration

Verdict: Keep
Decision Date: 2026-11-07
Carrying Commit: `3ec3da083424859801d3f094c6a6edb516af60ff` (the examined state)

Premise: accept the current stop sequence with the recorded blocked-callback observations. No shortened or overlapping wait is required for the accepted monitoring scope.

Evidence: the [committed observation and acceptance branches](https://github.com/jeonghanlee/snmp3/blob/3ec3da083424859801d3f094c6a6edb516af60ff/docs/milestone-5dff352.md#m12---stop-duration-with-a-blocked-callback-queue) identify the 2026-10-05 M6 T11 execution, tests `17c494a` and product `2544819`, with observed 2.5 s and 4.0 s stops. The repeated-drain explanation remains source analysis, not a dedicated verified run. No fresh duration measurement or universal bound is claimed.

Disposition: retire the optimization proposal, dedicated repeated-drain investigation and proposed change-only regressions/controls. Preserve their unexecuted status; make no product or Base change.

## PowerNet-MIB monitoring input

Verdict: Keep
Decision Date: 2026-11-07
Carrying Commit: `3ec3da083424859801d3f094c6a6edb516af60ff` (the examined state)

Premise: retain PowerNet-MIB 4.4.6, the current hash pin and monitoring set; add no `rPDU2Adv*` objects.

Evidence: the [static comparison result](https://github.com/jeonghanlee/snmp3/blob/3ec3da083424859801d3f094c6a6edb516af60ff/docs/powernet-460-review/evidence/compare-result.json) records 91 identical selected object definitions covering 358 instances. Result SHA-256: `ad2ff674ee4441ce3bfbce478576c589fefe5ab1ffb3392e7b769c1936ac1d5e`, rechecked on 2026-11-07. No new comparison or device run is claimed.

Disposition: retire conditional 4.6.0 adoption, independent resolution against an adopted 4.6.0 database, and regeneration/integration checks. The existing 4.4.6 evidence does not qualify 4.6.0 or additional device features.

## Dispatch order of the per-address queue

Verdict: Keep
Decision Date: 2026-12-21
Carrying Commit: `c74dc09ee21a88d23a41e6987e2fed251fdd3724` (the examined state)

Premise: keep the first-in, first-out (FIFO) dispatch of the per-address queue. Requests of a slower scan period are not interleaved with those of a faster one, and no priority is added to the configuration. The longest interval between new values on a slow unit is accepted as measured.

Evidence: the [comparison with the legacy module](https://github.com/jeonghanlee/snmp3/blob/c74dc09ee21a88d23a41e6987e2fed251fdd3724/docs/milestone-0.2.0.md) (M19, Verification Results T2 and T4) records, for the slow unit, a median interval of 1488 ms and a longest interval of 3347 to 3396 ms without a cut and 3347 and 3704 ms during a cut of the other unit, against 1975 ms and 3449 to 4370 ms for the legacy module. `Scheduler::dispatch` in [`snmp3App/src/Scheduler.cpp`](https://github.com/jeonghanlee/snmp3/blob/c74dc09ee21a88d23a41e6987e2fed251fdd3724/snmp3App/src/Scheduler.cpp) sends the contiguous front of the queue, one request per address at a time. An analysis of the request records of one run of T2, which are kept outside the repository, found 126 cycles with two large requests (mean 1.70 s) and 30 cycles with five (mean 2.76 s, longest 3.40 s): about every 10 s the three requests of the slower period precede the next read of the faster one. The 3704 ms interval held three consecutive slow replies of the unit (0.81, 1.25 and 1.01 s against about 0.3 s). The code that admits the requests of a scan was not read, and the estimate that interleaving would shorten the longest cycle to about 2.0 to 2.4 s is not a measurement.

Disposition: retire the proposal to interleave or prioritize requests in the dispatch. It would leave the median interval, the fast unit and the recovery after a cut unchanged, it would not remove the slow replies of the unit that produced the longest interval, and it would change the FIFO decision of `docs/decisions/snmp-worker-supervision.md`, the recovery and hold rules and their tests, and add a risk of expired deadlines for the delayed requests. Make no product change.

Exception: D46 of `docs/milestone-0.2.0.md` (2026-12-24 (2026-12-23 PST)) lets the first request of each subscription leave before the queue front after a silence of its unit. The requirement is the clause of C8 in D39, the first valid value within 1 s of the first reply of the unit. The verdict stands for a unit that answers.
