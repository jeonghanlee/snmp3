# Work Register

Release line: 0.3.0
Milestone index: 0.3.0
Canonical path: `docs/milestone-0.3.0.md`
Canonical branch or ref: master
Git upstream: origin/master
Remote tracker: jeonghanlee/snmp3, no GitHub milestone

Next session entry point: review the Implementation Plan of M1 in `docs/milestone-0.3.0.md` with the owner before any change of the source.

## Milestone

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Records | M1 | Reply time stamp on records | Milestone | Not started | Yes | D1, D4 | With `TSE=-2` the record time equals the worker receive time, and with `TSE=0` it is unchanged; [detail](#m1---reply-time-stamp-on-records) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | The reply time stamp on records is part of the release `0.3.0`. This ends its deferral of 2026-11-16, which rested on the record time already lying within 1 ms of the arrival of the reply. | 2026-12-30 |
| D2 | Performance execution is deferred without an acceptance exception. The once result, the failed sustained criterion, the baseline variation, the lost probe and the historical delay question are retained. Resumption requires a bounded product question, an acceptance criterion and a stop condition; tool changes and new equipment runs are not automatic. | 2026-11-06 |
| D3 | The stronger algorithm sets of the localized keys (SHA-256, AES-256) are tested after the SHA and AES-128 verification, by the owner adding a user with those algorithms on a unit, and only on a unit whose card offers them. | 2026-12-02 |
| D4 | The module is deployed from EPICS Base 7.0.11 on. | 2026-12-29 |

### Milestone Details

#### M1 - Reply time stamp on records

Origin: 0.3.0 / M1
Identity History: none
GitHub Issue: #6 - https://github.com/jeonghanlee/snmp3/issues/6
Status: Not started

##### Summary

A record's `TIME` is the time of its processing, so a client cannot tell when the value was read from the device. EPICS Base lets device support set the time stamp when the record has `TSE=-2`. This unit carries the worker's receive time of each reply through the IPC result and writes it into the record when `TSE=-2`; records with `TSE=0` keep the Base behavior.

The delay was measured on 2026-11-16 on the product of commit `37008cb` with `TSE=0`: the time from the arrival of a reply at the IOC host to the `TIME` of the record that takes its value, the `TIME` read through a Channel Access monitor.

| Where | Case | Updates | Min | p50 | p95 | Max |
| --- | --- | --- | --- | --- | --- | --- |
| Fixture agent, 40 s | Record with its own request | 41 | 31 us | 132 us | 397 us | 441 us |
| Fixture agent, 40 s | Eight records of one group, all | 328 | 78 us | 257 us | 586 us | 685 us |
| Fixture agent, 40 s | First and last record of the group | 41 each | 78 and 87 us | 238 and 271 us | 504 and 599 us | 590 and 685 us |
| NMC2 unit, 60 s | Record with its own request | 61 | 112 us | 227 us | 398 us | 556 us |
| NMC2 unit, 60 s | Eight records of one group, all | 488 | 159 us | 334 us | 627 us | 773 us |
| NMC3 unit, 60 s | Record with its own request | 61 | 40 us | 121 us | 269 us | 495 us |
| NMC3 unit, 60 s | Eight records of one group, all | 488 | 92 us | 209 us | 468 us | 588 us |

On the fixture the arrival is the instant the fault proxy in `pass` mode logs the reply before it forwards it, converted from the monotonic to the wall clock with an offset read before and after the run (drift 0 us). On the units (2026-11-16T16:06Z to 16:07Z, read only) it is the wall time a loopback relay logs right after it forwarded the reply, so the true delay is longer than the figure by the time of that forward. Each record is paired with the latest reply of its kind before its `TIME`; the one-value and the eight-value reply differ in length (140 and 299 bytes on the units, 63 each on the fixture). Both runs use a small IOC of 9 and 18 records processed once a second; the delay under a burst of some hundred records was not measured.

With `TSE=0` the record time therefore already lies within 1 ms of the reply in these runs. What this unit adds is an exactly equal time stamp for the values of one reply.

##### Scope

- Receive time (monotonic and wall clock) in the native result and the IPC result frame.
- Device support writes `prec->time` from the wall-clock receive time when `TSE=-2`.
- Documentation of the field in `docs/snmp-record-behavior.md` and `docs/snmp-native-reference.md`.

Out of scope: `I/O Intr`, UTAG, and time synchronization of the IOC host.

##### Completion Criteria

- With `TSE=-2`, record `TIME` equals the worker receive time recorded in the result within the IPC transfer latency, for every input record type.
- With `TSE=0`, `TIME` is unchanged from `0.0.1` behavior.

##### Dependencies And Decisions

- D1 places this work in `0.3.0`; D4 sets the Base of its verification.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Add the receive time to the native result and the result frame; raise the frame layout version.
2. Write `prec->time` in the completion when `TSE=-2`.
3. Add `RecordTest` cases and an `IpcTest` case for the frame field.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | IPC | `IpcTest` round trip of the receive time | Linux host | Field preserved |
| T2 | Record | `RecordTest` with `TSE=-2` and `TSE=0` per input record type against the fixture agent | Linux host, ordinary product | `TIME` as specified |
| T3 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` | Linux host | All cells PASS |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Linux host | Pending | none |
| T2 | Not run | Linux host, ordinary product | Pending | none |
| T3 | Not run | Linux host | Pending | none |

##### Closure Evidence

- none

##### GitHub Projection

Title: Stamp records with the reply arrival time
Labels: enhancement
GitHub Milestone: none
Observed State: open
Observed Labels: enhancement
Observed Milestone: none
Last Compared: 2026-12-30T19:07Z; issue updatedAt 2026-12-30T19:07:32Z; state open, label and assignee jeonghanlee unchanged, no milestone; the body states that the work is planned for release `0.3.0` and not implemented.

## Backlog

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Security | M2 | Localized keys with the stronger algorithm sets | Milestone | Conditional | No | D3 | The stronger sets are recorded as accepted or rejected per card generation; [detail](#m2---localized-keys-with-the-stronger-algorithm-sets) |
| Performance | M3 | Predictable acquisition performance and second-client impact | Carry-forward | Deferred | No | D2 | The committed performance criteria are met or changed by an explicit decision; [detail](#m3---predictable-acquisition-performance-and-second-client-impact) |

### Backlog Details

#### M2 - Localized keys with the stronger algorithm sets

Origin: 0.3.0 / M2
Identity History: none
GitHub Issue: none
Status: Conditional

##### Summary

The localized key work of `0.1.0` verified the localized key form with the algorithm set each laboratory unit is configured with, SHA and AES-128, and changed no setting on the units. Whether each card generation accepts SHA-256 and AES-256 with localized keys is not known; a test needs a user with those algorithms on the unit, which the owner adds, and a card that offers them.

##### Scope

- On each unit whose card offers SHA-256 or AES-256, the owner adds a user with those algorithms; keys made by the key tool `snmp3LocalizedKey.pl` for that user are used through the worker, with a wrong key as control.
- The accepted sets per card generation are recorded in `docs/localized-key-procedure.md`.

Out of scope: a card that does not offer the stronger algorithms, and changes of the module beyond what the test shows to be needed.

##### Completion Criteria

- For each card generation that offers them, the stronger sets are recorded as accepted or rejected through the worker, without addresses, user names or secrets.

##### Dependencies And Decisions

- Condition: a card of the laboratory units offers SHA-256 or AES-256 in its SNMPv3 user settings, observed by the owner on the unit; when observed, the row moves to Not started.
- D3 states when the stronger sets are tested.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. With the user the owner added, make keys with the key tool and read through the worker; repeat with a wrong key; record the result in the procedure page.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Device | Localized keys of the stronger sets through the worker, with a wrong key as control | Laboratory IOC, each unit whose card offers them | Accepted or rejected set recorded per card generation |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Laboratory IOC | Pending | none |

##### Closure Evidence

- none

#### M3 - Predictable acquisition performance and second-client impact

Origin: 0.3.0 / M3
Identity History: none
GitHub Issue: none
Status: Deferred

##### Summary

Remove avoidable software delay and serial-request cost while preserving request ownership and avoiding unnecessary delay to another client. Readiness wakeups and declared-group dispatch are implemented. The once result passed, the sustained normalized second-client ratio failed (1.98 against 1.25), and the baseline variation, lost probe and historical 103 ms difference remain unresolved. The committed criteria, test definitions and receipts are in the [performance record at `ba6c558`](https://github.com/jeonghanlee/snmp3/blob/ba6c558a1118c792e769aed79ded7581538c3888/docs/milestone-6f015f8.md#m3---predictable-acquisition-performance-and-second-client-impact).

##### Scope

- Preserve matched complete-pass comparison and the sustained schedule and second-client criteria as committed.
- Preserve request ownership, deadlines, joint failure and retirement behavior if any further product change is selected.

Out of scope: SET timing, other device models, changing Net-SNMP, an automatically selected cache redesign, new tools or repeated equipment measurements without a new decision.

##### Completion Criteria

- A new dated decision defines the concrete product question and bounded work before resumption.
- The committed complete-pass, sustained schedule and second-client criteria are met on their identified scope, or changed by an explicit decision.

##### Dependencies And Decisions

- D2 keeps execution Deferred.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-10-10, the readiness and grouping plan at `131842c`, with the later scope and execution decisions kept in the performance record at `ba6c558`
Implementation Authorization: the authority of 2026-10-10 is suspended by D2; new bounded direction and separate equipment authority are required before resumption
Superseded Plan Artifacts: none

1. Start with existing captures, identified tools and receipts; check input availability before proposing replay.
2. Define one remaining product judgment and its stop condition.
3. Obtain the resumption decision before product changes, tool changes or measurements.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture throughput | Real module `--once` and direct multi-object pass as committed | Identified Linux products and external fixture | Ratios at 20 and 100 ms at most 1.5 |
| T2 | Device complete pass | Five module and five direct passes per required device class | Identified ordinary products and authorized equipment | Median module/direct at most 1.5 |
| T3 | Sustained load and another client | Real 900 s module and direct loads with fresh idle phases | Identified ordinary products and authorized equipment | Normalized second-client ratio at most 1.25 |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-10-13 | Ordinary `e812d4c`, grouped K28, loopback fixture | Passed at judged delays | Ratios 1.11 at 20 ms and 1.03 at 100 ms; detail in the performance record at `ba6c558` |
| T2 | 2026-11-06 | Ordinary `fff3ab4`, generated358 K28 | Passed on the measured unit | Detail in the performance record at `ba6c558` |
| T3 | 2026-11-06 | Ordinary `fff3ab4`, generated358 K28 | Failed | Ratio 1.98 against 1.25; detail in the performance record at `ba6c558` |

##### Closure Evidence

- none; D2 is a deferral, not completion or a performance exception.

## History

| Reset Date | Prior State Commit |
| --- | --- |
| 2026-12-30 | f1e16e9cee0d422d03b38e2433932404cee6eaf9 |
