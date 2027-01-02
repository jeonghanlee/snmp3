# Work Register

Release line: 0.3.0
Milestone index: 0.3.0
Canonical path: `docs/milestone-0.3.0.md`
Canonical branch or ref: master
Git upstream: origin/master
Remote tracker: jeonghanlee/snmp3, no GitHub milestone

Next session entry point: M1 is Complete; choose the next work of `0.3.0` with the owner: M4 and M5 are Ready, M6 waits for the MIB files.

## Milestone

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Records | M1 | Reply time stamp on records | Milestone | Complete | No | D1, D4, D5, D6, D7, D8, D9 | With `TSE=-2` a record carries the receive time of the reply that gave its value, and with `TSE=0` it is unchanged; [detail](#m1---reply-time-stamp-on-records) |
| Diagnostics | M4 | Message for a worker of another frame version | Milestone | Not started | Yes | M1, D9, D10 | An IOC whose worker has another frame version names the cause on its console and in its report; [detail](#m4---message-for-a-worker-of-another-frame-version) |
| Tests | M5 | Mutation tables without a runner | Milestone | Not started | Yes | D12 | Every mutation table of `tests/rewrite` is run by a program of the repository, or is removed; [detail](#m5---mutation-tables-without-a-runner) |
| Devices | M6 | SNMP device of another vendor | Milestone | Open | No | D13 | An IOC reads a device of another vendor in the laboratory, and what it needed is recorded; [detail](#m6---snmp-device-of-another-vendor) |
| Security | M2 | Localized keys with the stronger algorithm sets | Milestone | Conditional | No | D3, D11 | The stronger sets are recorded as accepted or rejected per card generation; [detail](#m2---localized-keys-with-the-stronger-algorithm-sets) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | The reply time stamp on records is part of the release `0.3.0`. This ends its deferral of 2026-11-16, which rested on the record time already lying within 1 ms of the arrival of the reply. | 2026-12-30 |
| D2 | Performance execution is deferred without an acceptance exception. The once result, the failed sustained criterion, the baseline variation, the lost probe and the historical delay question are retained. Resumption requires a bounded product question, an acceptance criterion and a stop condition; tool changes and new equipment runs are not automatic. | 2026-11-06 |
| D3 | The stronger algorithm sets of the localized keys (SHA-256, AES-256) are tested after the SHA and AES-128 verification, by the owner adding a user with those algorithms on a unit, and only on a unit whose card offers them. | 2026-12-02 |
| D4 | The module is deployed from EPICS Base 7.0.11 on. | 2026-12-29 |
| D5 | The reply time stamp covers the input records of a subscription, which process with `SCAN=I/O Intr`, as it covers a record that sends its own request. | 2026-12-30 |
| D6 | A record with `TSE=-2` whose outcome comes from no reply (a timeout, a failure of the worker or of the channel, a stop, an alarm that the IOC makes, a processing without an outcome) takes the current time of its processing, as with `TSE=0`. A reply that carries an error status or a security report, and a reply that the worker rejects, are replies: their records take the receive time. A request that ends at its deadline takes the current time, also when its reply comes later: the IOC ends it then and drops the reply. | 2026-12-30 |
| D7 | With `TSE=-2` an output record takes the receive time of the reply to its SET, and a state record (`DTYP` `snmp3 state`), which has no reply, takes the current time of its processing. | 2026-12-30 |
| D8 | A result frame carries the wall-clock receive time once, as seconds and nanoseconds in 12 bytes after its member count, because one frame holds the results of one request and of one reply. A result record stays 52 bytes before its value. No monotonic time is carried, because nothing reads one. | 2026-12-30 |
| D9 | The version number of the frame header becomes 2, so that an IOC and a worker of different frame forms refuse each other at the first frame. The digest of the worker executable does not do this: the IOC compares it with the file at the configured path, whatever its build. | 2026-12-30 |
| D10 | The release `0.3.0` includes a message that names the cause when the IOC and its worker have different frame versions. | 2026-12-31 |
| D11 | The test of the stronger algorithm sets of the localized keys is part of the release `0.3.0`; its condition stays (D3). | 2026-12-31 |
| D12 | The mutation tables that no program runs are put in order in the release `0.3.0`. | 2026-12-31 |
| D13 | The module is tested with an SNMP device of another vendor than that of the laboratory units before the release `0.3.0`. | 2026-12-31 |

### Milestone Details

#### M1 - Reply time stamp on records

Origin: 0.3.0 / M1
Identity History: none
GitHub Issue: #6 - https://github.com/jeonghanlee/snmp3/issues/6
Status: Complete

##### Summary

A record's `TIME` is the time of its processing, so a client cannot tell when the value was read from the device. EPICS Base lets device support set the time stamp when the record has `TSE=-2`. This unit carries the worker's receive time of each reply through the IPC result and writes it into the record when `TSE=-2`; records with `TSE=0` keep the Base behavior.

The receive time is the wall-clock time at which the worker's callback gets the reply that Net-SNMP has read and parsed; it is not the arrival time of the datagram in the kernel. One result frame holds the results of one request and of one reply, so the values of one reply carry one receive time.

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

- `snmp3App/native`: the receive time in the native result, taken in the callback of a request when its reply arrives.
- `snmp3App/src/Ipc.h` and `Ipc.cpp`: the receive time of a result frame, 12 bytes after its member count (D8), the header version 2 (D9), and with the 12 bytes every limit computed from the size of a result frame: the frame check of a declared group in `Config.cpp`, the reservations of the scheduler and of the supervisor.
- `snmp3App/src/DeviceSupport.cpp` and `StateSupport.cpp`: with `TSE=-2` the device support writes `prec->time`, for a record that sends its own request and for a record of a subscription (D5), by the rules of D6 and D7.
- `docs/snmp-record-behavior.md`, `docs/snmp-native-reference.md`, `docs/snmp-worker-reference.md` and `CHANGELOG.md`: the time stamp with `TSE=-2`, the field, and the 12 bytes that a result frame gains with their effect on the limit of a group.
- `tests/rewrite/controls.pl`: a row kind for `snmp3IpcTest`, for the configuration test, for the reply-driven test and for the native adapter test, with what they need: `snmp3ConfigTest`, `snmp3NativeTest` and `snmp3NativeApiProbe` in the sanitizer build of `build_r5_sanitizers.py`, an option `--products` of `test_native.py`, and an option `--products` of `test_config.bash`, which judges the configuration documents with given products. `tests/rewrite/control-groups.json` names the 32 rows of T5 in a group, so that the stage `controls` of the matrix runs them.
- `tests/rewrite/stand-in.c`: the program that the configuration test and the native adapter test name as their worker path, built beside them.

Out of scope: UTAG, time synchronization of the IOC host, the arrival time of the datagram in the kernel, and a run on a unit, which belongs to the release verification.

##### Completion Criteria

- With `TSE=-2`, the `TIME` of a record whose outcome comes from a reply equals the receive time that the result carries, to the nanosecond, for every input and output record type, on a record with its own request and on a record of a subscription.
- With `TSE=-2`, the records that take their values from one reply have the same `TIME`.
- With `TSE=-2`, that `TIME` is not earlier than the time at which the fixture proxy forwards the reply. It is not later than the time at which the supervisor accepts the result frame, where the test reads that time, and not later than the `TIME` of a record of the same request with `TSE=0` on a production IOC.
- With `TSE=-2`, a record whose outcome comes from no reply, and a state record, have the `TIME` of their processing (D6, D7).
- With `TSE=-2`, a record that Base completed in simulation while its request was in flight does not give the receive time of that request to a later processing without a reply.
- A security report gives its receive time, and a request that the library fails to send gives none, on Net-SNMP 5.8 and on 5.9.
- With a `TSE` of -2 that a `TSEL` link gives, an input record, an output record and a state record hold the same rules from their first processing on.
- With `TSE=0`, `TIME` is unchanged from `0.0.1` behavior: it is the time of the processing, not earlier than the acceptance of the result frame.
- A frame whose header carries the version 1 is refused by the IOC and by the worker.
- A declared group that fits the frame with the 12 bytes of the receive time is accepted, and one that does not is rejected with the message of the frame limit.

##### Dependencies And Decisions

- D1 places this work in `0.3.0`; D4 sets the Base of its verification.
- D5 to D7 set which records take the receive time and what the others take; D8 and D9 set the form of the frame.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-30, with the tests T1 to T7 and their size, the 16 rows of T5 included; 2026-12-31, with the check of a time left by a simulated completion, the checks of the security report and three more rows of T5; 2026-12-31, with D6 corrected for a request that ends at its deadline, the check of a `TSEL` link, one more row of T5 and T8; 2026-12-31, with the `TSEL` rule for an output record and one more row of T5; 2026-12-31, with a check of the receive time of a rejected reply, a check of a processing without a reply and two more rows of T5; 2026-12-31, with checks of the three requests that no reply ends, four more rows of T5 for the frame and a stand-in program for the worker path of the tests; 2026-12-31, with checks of the records of a subscription against the receive time and without a reply, of output records without a reply, and three more rows of T5; 2026-12-31, with record checks of a security report, a rejected reply and a lost channel, and two more rows of T5; 2026-12-31, with a native timeout of 2 s for the answered requests of the record case; 2026-12-31, with the waits of the record case on what the fault proxy reports and the native timeout of 2 s for the answered requests of the other record tests
Implementation Authorization: 2026-12-30, implementation of this plan; 2026-12-31, the added checks and rows, the `TSEL` correction and T8; 2026-12-31, the `TSEL` correction of the long string output record; 2026-12-31, the checks of the rejected reply and of the processing without a reply; 2026-12-31, the checks of the three requests that no reply ends, the four frame rows and the stand-in program; 2026-12-31, the checks of the subscription records and of the output records without a reply, and their three rows; 2026-12-31, the record checks of a security report, a rejected reply and a lost channel, and their two rows; 2026-12-31, the native timeout of 2 s for the answered requests of the record case; 2026-12-31, the waits on the proxy reports and that timeout for the other record tests
Superseded Plan Artifacts: none

1. In `snmp3App/native`, add the wall-clock receive time to `NativeResult` and set it in the callback of a request when a reply arrives, also when the reply carries an error status or a security report or is rejected (D6); a result without a reply carries none. Closed by T2, and for a rejected reply, the security report and the failed send by the native adapter test of T6 and T8.
2. In `Ipc.h` and `Ipc.cpp`, add the receive time to the result frame after its member count, give it to each result that the frame holds, add its 12 bytes to the size of a result frame wherever that size is computed, and set the header version to 2 (D9); the worker fills the field from the native result. Closed by T1 and T4.
3. In `DeviceSupport.cpp`, write `prec->time` when `TSE=-2`, in the completion of a record's own request and in the processing of an outcome of a subscription: the receive time when the result carries one, the current time otherwise (D5, D6, D7). In `StateSupport.cpp`, write the current time when `TSE=-2`. Closed by T2 and T3.
4. Add the checks: the frame field in `IpcTest`, the record cases in `RecordTest` through `test_records.bash`, the subscription cases in `reply_driven.pl` and in `RecordTest`, the receive time checks of the native adapter test, and the 12 bytes in the group frame cases of the configuration test. Add the four row kinds to `controls.pl`, the rows of T5 to `tests/rewrite/mutations/controls.json`, and their names to a group of `tests/rewrite/control-groups.json`. Closed by T1 to T5, T7 and T8.
5. Change the four documents of the Scope. Closed by the second-person pass.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | IPC | `snmp3IpcTest`: a result with a receive time and one without, written and read back; a frame of the earlier form, without the 12 bytes, and a header of version 1 are refused | Debian 13 host, Base 7.0.11 | The time is read back to the nanosecond, the absent time stays absent, and the frame of the earlier form and the header of version 1 are refused |
| T2 | Record | `RecordTest` through `test_records.bash` against the fixture agent. The answered requests go through the fixture proxy in `pass` mode; the requests that no reply ends and the output records without a reply go through a proxy that drops or one that delays each reply; the rejected reply goes through a proxy that adds a variable; each of the two subscriptions has a delaying or dropping proxy of its own; the request that gets the security report goes to the agent directly. Inputs: each input record type and each output record type with `TSE=-2` and with `TSE=0`, a group of eight records, a reply with an error status, a security report, a reply that the worker rejects, a request that times out, a record that is switched to simulation while its request is in flight and is refused afterwards, a state record, a request that ends at its deadline before its reply comes, a request whose worker ends, a request whose channel to the worker is lost and a request that a stop ends, two output records without a reply, one round of each of two subscriptions of the record program, and records whose `TSE` comes from a `TSEL` link: a longin, a long string output and a state record | Debian 13 host, Base 7.0.11, ordinary product | The criteria of `TIME` hold: equal to the receive time of the result, one `TIME` in the group, within the bounds of the proxy and of the supervisor, the processing time without a reply and with `TSE=0` |
| T3 | Subscription | `test_reply_driven.bash`: a subscription of `I/O Intr` records with `TSE=-2`, whose objects need two requests, and one record with `TSE=0` in each request; a record of a subscription that is processed again without a reply | Debian 13 host, Base 7.0.11, production IOC | The records of one request have one `TIME`, the records of the two requests have different ones, and each lies within the bounds of its reply; the record processed again has a time between the two readings of the wall clock around the put |
| T4 | Configuration | The group frame cases of `test_config.bash` with the 12 bytes of the receive time | Debian 13 host, Base 7.0.11 | The group at the limit is accepted and the group above it is rejected with the frame message |
| T5 | Failure of the checks | `tests/rewrite/controls.pl --all`: the 32 rows of the table below, added to `controls.json` | Debian 13 host, Base 7.0.11, sanitizer products | The reference run of each row passes on the unchanged products, and each row is Killed by the checks it names |
| T6 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` | Debian 13 host, Base 7.0.11 | All cells PASS |
| T7 | Earlier negative controls | The same run of `controls.pl --all` as T5: the 163 rows that `controls.json` held before this unit, 101 of them on the source files that this unit changes | Debian 13 host, Base 7.0.11, sanitizer products | Every row applies and is Killed |
| T8 | Net-SNMP 5.8 | The native adapter test, its checks of the receive time among them | Rocky Linux 8.10 container, Net-SNMP 5.8, Base 7.0.10 | Every check passes; a security report and a rejected reply have a receive time and a failed send has none |

The bounds of `TIME`: the proxy and the supervisor record monotonic times, and `TIME` is a wall-clock time. T2 converts both bounds to the wall clock with an offset read before and after the run and widens each bound by the difference of the two offsets. In T3 the lower bound is the converted proxy time and the upper bound is the `TIME` of the record with `TSE=0` of the same request.

The rows of T5:

| Row | Change | Cell | Checks that fail |
| --- | --- | --- | --- |
| header-version-1-accepted | The header decoder accepts the version 1 | `snmp3IpcTest` | header-version-1-refused |
| earlier-frame-accepted | The result decoder accepts a frame without the 12 bytes | `snmp3IpcTest` | earlier-frame-refused |
| frame-time-nanoseconds-dropped | The encoder writes 0 for the nanoseconds | `snmp3IpcTest` | receive-time-round-trip |
| absent-time-read-as-zero | The decoder gives the time 0 for an absent time | `snmp3IpcTest` | absent-time-stays-absent |
| header-version-written-as-3 | The header carries the version 3, and the decoder takes it | `snmp3IpcTest` | header-carries-version-2 |
| encoder-takes-any-nanoseconds | The encoder does not check the nanoseconds | `snmp3IpcTest` | nanoseconds-refused-on-encode |
| decoder-takes-any-nanoseconds | The decoder does not check the nanoseconds of a time | `snmp3IpcTest` | nanoseconds-refused-on-decode |
| decoder-takes-seconds-without-time | The decoder does not check the seconds of an absent time | `snmp3IpcTest` | seconds-without-time-refused |
| worker-omits-time | The worker writes no receive time into the frame of a complete result | record | frame-time-present, subscription-time-equals-frame |
| time-taken-at-send | The native layer takes the time when it sends the request | record | time-within-bounds |
| current-time-for-reply | The device support writes the current time for an outcome with a reply | record | time-equals-frame, group-one-time, subscription-time-equals-frame, report-reply-time-equals-frame, rejected-reply-time-equals-frame |
| error-reply-time-left-out | The worker writes the receive time for a complete result only | record | error-reply-time-equals-frame, report-reply-time-equals-frame, rejected-reply-time-equals-frame |
| device-time-ignored | The device support writes no time with `TSE=-2` | record | no-reply-time-is-processing, late-reply-time-is-processing, worker-failure-time-is-processing, stop-time-is-processing, no-reply-output-time-is-processing, subscription-time-equals-frame, subscription-no-reply-time-is-processing, channel-failure-time-is-processing, report-reply-time-equals-frame, rejected-reply-time-equals-frame |
| device-time-forced | The device support sets `TSE` to -2 when it initializes a record | record | tse0-time-is-processing |
| output-records-left-out | The device support writes the time for input records and long string output records only | record | output-time-equals-frame, no-reply-output-time-is-processing |
| event-link-read-late | The device support writes the time only when `TSE` is already -2 | record | linked-event-time-equals-frame |
| long-string-output-read-late | The device support treats a long string output record as the other output records | record | linked-output-time-equals-frame |
| simulated-time-kept | The device support does not clear the time at the start of a processing | record | simulated-completion-leaves-no-time |
| rejected-reply-time-left-out | The native layer takes no time for a reply that it rejects while it reads it | native | rejected-reply-has-receive-time |
| security-report-time-left-out | The native layer takes a time for a received message only | native | report-has-receive-time |
| send-failure-time-taken | The native layer takes a time for every security error and failed send | native | no-receive-time |
| state-record-time-not-written | The state device support writes no time with `TSE=-2` | record | state-record-time-current |
| subscription-record-current-time | The processing of an outcome of a subscription writes the current time | record | subscription-time-equals-frame |
| subscription-record-time-not-written | The device support writes no time for a round of a subscription without a reply | record | subscription-no-reply-time-is-processing |
| output-without-reply-not-stamped | The device support writes no time for an output record without a reply, the long string one excepted | record | no-reply-output-time-is-processing |
| report-reply-time-not-sent | The worker writes no receive time for a security failure | record | report-reply-time-equals-frame |
| rejected-reply-time-not-sent | The worker writes no receive time for a response that it rejects | record | rejected-reply-time-equals-frame |
| processing-keeps-reply-time | The device support keeps the time of a reply after the processing that takes it | reply-driven | subscription-processing-without-reply-time-current |
| subscription-current-time | The processing of an outcome of a subscription writes the current time | reply-driven | subscription-request-one-time, subscription-time-within-bounds |
| subscription-round-time-reused | The second request of a round takes the time of the first | reply-driven | subscription-requests-differ |
| frame-time-left-out-of-group-check | The group check leaves the 12 bytes out | configuration | group-over-result-maximum_exit |
| frame-time-counted-twice | The group check counts 24 bytes | configuration | group-at-result-maximum_exit |

`controls.pl` runs the sixteen rows of the record cell with its row kinds of today; the other sixteen run with the kinds that this unit adds, one of them for the native adapter test. A change that writes the receive time with `TSE=0` is not a row: when `TSE` is not -2, Base writes the time after the device support of every processing that can take a receive time, so the change has no effect.

Size: T1 to T4, T6 and T8 run once each on the final bytes. T5 and T7 are one run of `controls.pl --all` with 195 rows; the 163 earlier rows took 1 h 47 min in the release verification of `0.2.1`. A run is repeated only when the environment made it Incomplete, when a prediction of a row was corrected, or after the bytes of a test changed. The check design table of T2 and T3 is written in `tests/rewrite/README.md` before their code.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2027-01-01T00:20Z (2026-12-31 16:20 PST) | Debian 13 host, Base 7.0.11, Net-SNMP 5.9.4.pre2, gcc 14.2.0 | Passed | `snmp3IpcTest`: 611 checks, exit status 0. T1 to T8 ran on one copy of the tree of this unit on `319b6f6` with its changes. The 208 files of `snmp3App` and `tests` had the same SHA-256 before the runs, after them in the working tree, and in the tree of T8. Each part of the script that ran them was first made to fail alone, and the script then ended nonzero. After the runs only comment lines of `tests/rewrite/records.pl` and `tests/rewrite/reply_driven.pl` and text of `tests/rewrite/README.md` changed; no program line of those files differs |
| T2 | 2027-01-01T00:20Z (2026-12-31 16:20 PST) | The same, ordinary product | Passed | `test_records.bash --case reply-time`: 41 checks, none failed, those of a security report, of a rejected reply, of the requests that no reply ends, of the output records without a reply and of the records of a subscription among them |
| T3 | 2027-01-01T00:20Z to 00:23Z (2026-12-31 16:20 to 16:23 PST) | The same, production IOC | Passed | `test_reply_driven.bash`, all its cases: 58 checks, none failed |
| T4 | 2027-01-01T00:23Z to 00:25Z (2026-12-31 16:23 to 16:25 PST) | The same | Passed | `test_config.bash`: 727 checks, none failed. The check `V3.3_wrong_owner` did not run, because the run cannot create a file of another owner |
| T5 | 2027-01-01T00:26Z to 01:01Z (2026-12-31 16:26 to 17:01 PST) | The same, sanitizer products | Passed | The 32 rows are Killed, within the run of T7, and every check that the table names for a row failed in it |
| T6 | 2027-01-01T01:02Z to 01:12Z (2026-12-31 17:02 to 17:12 PST) | The same | Passed | `run_matrix.py --stages environment,ordinary` in four parts of `--only`, three of them concurrent: the 53 cells that `--list` names for the ordinary stage are PASS. Each part also reports `tsan` as NOT RUN, because it needs the instrumented stage, which T6 does not name |
| T7 | 2027-01-01T00:26Z to 01:02Z (2026-12-31 16:26 to 17:02 PST) | The same, sanitizer products | Passed | All 195 rows are Killed, the 163 earlier rows among them. They ran as six concurrent `--id` parts and one row after them, in place of one `controls.pl --all` run, to shorten it. `binding-lookup-qualification` is the row that ran alone: its reference, the case `behind-retirement`, fails when several copies run at once, in 18 of 18 concurrent runs of `319b6f6` without this unit. The seven `startup` rows are judged in two phases each, so the parts report 202 verdicts. In the row `worker-idle-spins` a check that the table does not name also failed, `stop-settles-when-locks-release`, with 119 ms against its bound of 100 ms; the run records no time between the release and the return, and the cause is not established |
| T8 | 2027-01-01T01:12Z to 01:13Z (2026-12-31 17:12 to 17:13 PST) | Rocky Linux 8.10 container, Net-SNMP 5.8, Base 7.0.10 | Passed | `test_native.py --phase adapter`: 1053 checks, none failed |

##### Closure Evidence

- Implementation: commits `cea0b9b` (product, tests, documents) and `001afb8` (environment test) are on `origin/master`, whose head was `805e45b`, observed 2027-01-02T01:56Z (2027-01-01 17:56 PST) with `git fetch` and `git merge-base --is-ancestor`.
- Required checks: T1 to T8 passed (Verification Results). The second-person pass of step 5 found no defect in the documents on 2027-01-01 (2026-12-31 PST).
- Issue #6: closed as completed at 2027-01-02T01:56Z (2027-01-01 17:56 PST), observed with `gh issue view 6 --json state,closedAt`.

##### GitHub Projection

Title: Stamp records with the reply arrival time
Labels: enhancement
GitHub Milestone: none
Observed State: closed
Observed Labels: enhancement
Observed Milestone: none
Last Compared: 2027-01-02T01:56Z (2027-01-01 17:56 PST); issue updatedAt 2027-01-02T01:56Z (2027-01-01 17:56 PST); state closed, label and assignee jeonghanlee unchanged, no milestone; the body records the implementation in `cea0b9b` and the result of each acceptance criterion.

#### M4 - Message for a worker of another frame version

Origin: 0.3.0 / M4
Identity History: none
GitHub Issue: none
Status: Not started

##### Summary

An IOC and a worker of different frame versions refuse each other at the first frame (D9), but nothing names the cause. This happens when `snmp3WorkerPath` names the worker of another release.

Observed on 2026-12-31T01:16Z (2026-12-30 17:16 PST), with the IOC of the tree of M1 and the worker of the release `0.2.1`, both on EPICS Base 7.0.11, and one record scanned once per second, 6 s after the start: the report showed `ready=0 launches=4 reaps=4`, the record was COMM/INVALID with `deadline before send`, and neither the console nor the report named the version or the worker.

##### Scope

- The IOC tells a frame header of another version from other damage of a header, and keeps that cause for the address.
- One message on the standard error of the IOC for each address: the path of the worker, the version that it sent and the version of the IOC.
- The line `snmp3 worker` of the runtime report shows the cause while it holds.
- `docs/snmp-worker-reference.md`, `docs/value-troubleshooting.md` and `CHANGELOG.md`.

Out of scope: work with a worker of another version, a change of the frame, the alarm and the message of the records, and the number and the times of the starts of a worker.

##### Completion Criteria

- With a worker whose frames carry another version, the console shows the message once for each address, however often the worker is started, and the report shows the cause.
- With a worker of the same version, and with a worker that ends for another reason, neither shows it.
- After the worker path names a worker of the same version and the IOC has been started again, the records take their values.

##### Dependencies And Decisions

- M1 sets the frame version 2 that this unit reports (D9). D10 places the work in `0.3.0`.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. In `Ipc.cpp`, give the refusal of a header with the right first word and another version its own exception, which carries that version. Closed by T1.
2. In `Supervisor.cpp`, catch it, keep the version for the address and print the message at its first occurrence; in `Runtime.cpp`, add the cause to the line of the worker. Closed by T2 and T3.
3. Change the documents of the Scope. Closed by the second-person pass.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | IPC | `snmp3IpcTest`: a header of version 1, and one with a damaged first word | Debian 13 host, Base 7.0.11 | The first is refused with the version 1, the second without a version |
| T2 | IOC | The production IOC with a worker built from a scratch copy whose header version is 1, and with the shipped worker | Debian 13 host, Base 7.0.11 | The message once and the cause in the report with the first; neither with the second, and the record has its value |
| T3 | Failure of the checks | `tests/rewrite/controls.pl` with a row for each check of T1 and T2 | Debian 13 host, Base 7.0.11, sanitizer products | Each row is Killed |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Debian 13 host, Base 7.0.11 | Pending | none |
| T2 | Not run | Debian 13 host, Base 7.0.11 | Pending | none |
| T3 | Not run | Debian 13 host, Base 7.0.11, sanitizer products | Pending | none |

##### Closure Evidence

- none

#### M5 - Mutation tables without a runner

Origin: 0.3.0 / M5
Identity History: none
GitHub Issue: none
Status: Not started

##### Summary

A mutation table shows that a check fails on a defect only when a program runs it. `tests/rewrite/controls.pl` runs `controls.json`. No program of the repository runs the other ten tables of `tests/rewrite/mutations`: `config`, `lifecycle`, `r5_components`, `r5_operator`, `record_ca`, `record_shutdown`, `records`, `record_startup`, `spawn_descriptors` and `supervisor_ioc`, 111 rows. On 2026-12-31, at `319b6f6`, the old text of two rows of `records.json`, `R20` and `R35`, no longer occurs exactly once in its file.

##### Scope

- For each of the ten tables: rows that `controls.pl` runs, or removal of the table or row, with the reason when another row or check covers it.
- The two rows that do not apply.
- `tests/rewrite/README.md`.

Out of scope: a change of the product, new checks, and the tables of `tests/performance` and `tests/book`, which have their runners.

##### Completion Criteria

- No table or row is left in `tests/rewrite/mutations` that no program runs.
- Every kept row is Killed by the check that it names.

##### Dependencies And Decisions

- D12 places the work in `0.3.0`.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Compare each row with `controls.json` and with the checks of today, and propose for each table to run it or to remove it.
2. After the owner's choice, move the kept rows to `controls.json` with the row kinds that they need, and remove the others.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Negative controls | `tests/rewrite/controls.pl` with the moved rows | Debian 13 host, Base 7.0.11, sanitizer products | Every moved row is Killed |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Debian 13 host, Base 7.0.11, sanitizer products | Pending | none |

##### Closure Evidence

- none

#### M6 - SNMP device of another vendor

Origin: 0.3.0 / M6
Identity History: none
GitHub Issue: none
Status: Open

##### Summary

Every run of the module on equipment used power distribution units of one vendor, APC. Another device can implement SNMP less completely: other versions and security levels, smaller messages, missing objects, slower or irregular replies. Two other SNMP devices are in use, `E2D` and `DCDS`; one of them is set up in the laboratory and read by an IOC before the release, `E2D` probably first.

##### Scope

- One device of another vendor in the laboratory, read with GET.
- What the module or its documents need for that device.

Out of scope until decided: a SET to the device, and the second device.

##### Completion Criteria

- An IOC reads the chosen values of the device without an alarm for a stated time, and shows the right alarm when the device does not answer.
- Each difference from the units of today that the module or a document did not cover is corrected or recorded with a decision.

##### Dependencies And Decisions

- D13 places the work before the release `0.3.0`.
- Waits for the MIB files of the two devices, which the owner provides.
- Open: the device that comes first, its model, its SNMP version and security level, the values to read, and its place in the laboratory. The row moves to Not started when they are decided.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. After the open points are decided, read the MIB of the device and write the steps and the tests of this unit.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Device | An IOC with the chosen values, GET only | Laboratory IOC, the device | As the completion criteria state; the numbers are set with the plan |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Laboratory IOC, the device | Pending | none |

##### Closure Evidence

- none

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
- D3 states when the stronger sets are tested; D11 places the work in `0.3.0`.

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

### Assignment History

| Work Identity | From Canonical | To Canonical | Target Commit | Authority Moved At |
| --- | --- | --- | --- | --- |
| M2 | Backlog of this document | Milestone section of this document | this synchronization commit | this synchronization commit |

## Backlog

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Performance | M3 | Predictable acquisition performance and second-client impact | Carry-forward | Deferred | No | D2 | The committed performance criteria are met or changed by an explicit decision; [detail](#m3---predictable-acquisition-performance-and-second-client-impact) |

### Backlog Details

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
