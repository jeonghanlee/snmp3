# Work Register

Release line: 0.2.1
Milestone index: 0.2.1
Canonical path: `docs/milestone-0.2.1.md`
Canonical branch or ref: master
Git upstream: origin/master
Remote tracker: jeonghanlee/snmp3, no GitHub milestone

Next session entry point: the release line `0.2.1` is closed: M1 to M4 and G1 are Complete. No next release line is open (D13); the unassigned work, M7, M8 and M9, stays in the Backlog of `docs/milestone-0.2.0.md`.

## Milestone

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Base | M1 | Build and run on EPICS Base 7.0.11 | Milestone | Complete | No | D1, D2, D3 | The module builds and its tests pass on Base 7.0.10 and on Base 7.0.11, and the documents name both; [detail](#m1---build-and-run-on-epics-base-7011) |
| Tests | M2 | Fixture proxy that damages the PDU of a reply of SNMPv1 and SNMPv2c | Milestone | Complete | No | D4 | The cases of the second send and of the second size read for SNMPv1 and SNMPv2c run from the tree with the tracked fixture proxy, pass on the tree and fail on the builds before each change; [detail](#m2---fixture-proxy-that-damages-the-pdu-of-a-reply-of-snmpv1-and-snmpv2c) |
| Native | M4 | Size read of a new session after the report of the time window on Net-SNMP 5.8 | Milestone | Complete | No | D5 | A new session sends the read of the message size again at once after the report `notInTimeWindows` on Net-SNMP 5.8 as on 5.9, with `retries` 0 as well; [detail](#m4---size-read-again-after-the-report-of-the-time-window) |
| Release | M3 | Release 0.2.1 | Milestone | Complete | No | M1, M2, G1, M4 | Every Release Verification row passes, the tag `0.2.1` and its GitHub release exist on the released commit, and the release results are recorded; [detail](#m3---release-021) |
| Release | G1 | Rocky Linux 8.10 guest for Release Verification 4 | External gate | Complete | No | | The session that provides virtual machines has given the guest of the matrix; [detail](#g1---rocky-linux-810-guest-for-release-verification-4) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | The release `0.2.1` is taken from `master`: it holds every change after the release `0.2.0` and the support of EPICS Base 7.0.11. No separate branch from the tag `0.2.0` is made. | 2026-12-26 |
| D2 | The module accepts Base 7.0.10 and every later release of 7.0, as the patch of the site environment does. | 2026-12-26 |
| D3 | The Base 7.0.11 of the tests is built as the site environment builds it, from its `master` with its patches, not from the plain Base source. | 2026-12-26 |
| D4 | The fixture proxy of D51 of `docs/milestone-0.2.0.md` is taken into the release `0.2.1`: its unit moves from the Backlog of that document to this one as M2. | 2026-12-26 |
| D5 | The failure of the Rocky Linux 8.10 matrix is taken up in the module, not in the fault proxy alone: the module gets the size read sent again after the report of the time window on Net-SNMP 5.8. | 2026-12-28 |
| D6 | The check `burst-of-contexts-handed-over-in-one-wake` judges the order of the calls of the servicing thread, which `gdb` records, in place of a bound on a time. After this change of the tests only, Release Verification 2 to 4 run again the cells that the change touches, `rec-wake-loop`, `san-rec-wake-loop` and `ctl-d7-controls`; the other cells keep their results of `59427b7`. | 2026-12-28 |
| D7 | The rows of the case `wake-loop` in `ctl-d7-controls` run `test_records.bash`, which judges the case as the cells `rec-wake-loop` and `san-rec-wake-loop` do. They ran `test_records.py`, whose check still bounds a burst by a time, so the check of D6 did not reach them. The row `more-omitted` is judged only when the record of the order holds at least 10 calls of the service. After this change of the tests only, Release Verification 2 to 4 run `rec-wake-loop`, `san-rec-wake-loop` and the seven `wake-loop` rows again; the other 135 rows keep their results of `a9bcd9c`, and their runner is unchanged. | 2026-12-29 |
| D8 | The rows of `ctl-d7-controls` for the other record cases that `test_records.bash` runs, `deadline-queue`, `live-detach`, `rebuild`, `repeat-detach`, `stop-enqueue-failed`, `stop-inflight` and `stop-queued`, run that script as D7 has the `wake-loop` rows do, so the checks they test are the ones that judge the matrix cells. There are 79 such rows; each was Killed with its named check failed on the sanitizer products of the Base 7.0.10 tree of `59611c0` with this change, 2026-12-29. After this change of the tests only, Release Verification 2 to 4 run these 79 rows again; the other rows and cells keep their results. | 2026-12-29 |
| D9 | The module is deployed from EPICS Base 7.0.11 on. From `ac5441f`, the release verification runs on Base 7.0.11: Release Verification 5, the whole control table, on the Debian host, and the 79 rows of D8 on the Rocky Linux 8.10 guest with a Base 7.0.11 built as in M1. The 79 rows are not run again on Base 7.0.10, whose other results stay. | 2026-12-29 |
| D10 | The checks of the damage switch in `tests/performance/test_tools.bash` are judged only on an attempt whose two replies have the armed length, because the length of a reply varies between requests. After this change of the tests only, Release Verification 6 runs again on the first commit that holds it; the other results stay. | 2026-12-30 |
| D11 | The release `0.2.1` shortens the book: each page keeps the commands, values, defaults, limits, alarms and procedures, and leaves out the earlier SNMP module, internal design and verification detail. The diagnostics of the record cases move to `tests/rewrite/README.md`. The documents of this change are part of Version Changes. | 2026-12-30 |
| D12 | The book of the release `0.2.1` states the goals of the module and the measured differences from the earlier module on the page `why-snmp3.md`, and has a page for a value that does not arrive. This replaces the part of D11 that leaves the earlier module out, for that page only. Release Verification 8 runs again on the commit that holds the change, and the tag is on that commit. | 2026-12-30 |
| D13 | No next release line is opened now. The unassigned work stays in the Backlog of `docs/milestone-0.2.0.md`. | 2026-12-30 |

### Milestone Details

#### M1 - Build and run on EPICS Base 7.0.11

Origin: 0.2.1 / M1
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`snmp3App/src/BaseVersion.h` stops the build on every Base other than 7.0.10. The site environment uses Base 7.0.11 and builds the release `0.2.0` with that one condition changed. The module takes the change itself, so that the environment needs no patch.

##### Scope

- The version condition of `snmp3App/src/BaseVersion.h` and its message.
- The programs of `tests/rewrite` that accept Base 7.0.10 only.
- The documents that name Base 7.0.10 as the required version, and `CHANGELOG.md`.

Out of scope: a change of behaviour of the module, the legacy module, and the records of runs that were made on Base 7.0.10, which keep their version.

##### Completion Criteria

- The module builds with no error on Base 7.0.10 and on Base 7.0.11, and stops with its message on a Base below 7.0.10.
- The tests of `tests/rewrite` pass on Base 7.0.11 and pass on Base 7.0.10 as before.
- Each document that states the required Base names the supported versions.

##### Dependencies And Decisions

- D1 places this work in `0.2.1`; D2 sets the accepted range, and D3 the Base 7.0.11 of the tests.
- No Base 7.0.11 release of the site environment exists; step 4 builds that Base in a directory of this work.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-26
Implementation Authorization: 2026-12-26, implementation of this plan and the build of Base 7.0.11
Superseded Plan Artifacts: none

1. In `snmp3App/src/BaseVersion.h`, accept Base 7.0.10 and every later release of 7.0, and state that in the message. Closed by T1, T2 and T3.
2. In the programs of `tests/rewrite` that compare the version with `7.0.10`, accept the same range. T1 and T2 run these programs except `build_apcpdu.py`, which serves the APC application; no check of this unit runs it.
3. Change `README.md`, the installation and worker documents and `CHANGELOG.md`. Closed by the second-person pass.
4. Build Base 7.0.11 from the site environment `master` on the development host, outside every installed tree, and run T1 to T3.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Build and fixture | Clean build and the tests of `tests/rewrite` | Linux host, Base 7.0.10 | They pass as before the change |
| T2 | Build and fixture | Clean build and the tests of `tests/rewrite` | Linux host, Base 7.0.11 | They pass, and `snmp3Report` names 7.0.11 |
| T3 | Build | Build against a copy of the Base headers whose version is 7.0.9 | Linux host | The build stops with the message of `BaseVersion.h` |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-26T10:45Z to 10:59Z (2026-12-26 02:45 to 02:59 PST), and the tree before the change 10:31Z to 10:45Z | Linux host, Debian 13, gcc 14.2.0, Base 7.0.10 of the site environment distribution 1.5.0 | Passed | A clean build with the test programs and the 25 runs of `tests/rewrite` that a script of the session called one after the other: getbulk, library_names, localized_key, message_size, mib_names, mib_tools, module_state, r5_components, record_ca, records, record_shutdown, record_startup, recovery, reply_driven, request_sizing, set_contract, shell_config, supervisor_ioc with `--ioc`, r5_operator, spawn_descriptors, config, lifecycle, qualification, the adapter phase of `test_native.py` and `run_independence.py`: every run ended with exit status 0 and no FAIL line, with the change and on the source of the commit before it, with the same count of PASS lines in each. The sanitizer builds, the thread sanitizer test and the programs of the APC application were not run |
| T2 | 2026-12-26T10:59Z to 11:13Z (2026-12-26 02:59 to 03:13 PST) | The same host, with Base 7.0.11 built from `jeonghanlee/EPICS-env` at `d585fae` (`init.base`, `patch.base.pr.apply`, `conf.base`, `build.base`) into a directory of this work | Passed | A clean build with the test programs and the same 25 runs as T1: every run ended with exit status 0 and no FAIL line, with the same count of PASS lines as on 7.0.10. `ldd` of the IOC, the worker, two test programs and the module libraries names the Base libraries of the 7.0.11 tree only, and the reports of the runs read `snmp3: Base 7.0.11;` |
| T3 | 2026-12-26T11:13Z (2026-12-26 03:13 PST) | The same host; `g++ -fsyntax-only` of one file that includes `BaseVersion.h` | Passed | With a copy of the headers of Base 7.0.11 whose `EPICS_MODIFICATION` is 9, the compile ended with status 1 and the one error `snmp3 requires EPICS Base 7.0.10 or a later 7.0 release`; with the unchanged headers it ended with status 0 and no error |

##### Closure Evidence

- The second-person pass of 2026-12-26 returned no finding above its severity floor after its findings were applied.
- Landing: the commit `e865a82` holds the change. On 2026-12-26T18:12Z (2026-12-26 10:12 PST), after a fetch, `origin/master` was at `e865a82`, with the 14 paths of the commit.

#### M2 - Fixture proxy that damages the PDU of a reply of SNMPv1 and SNMPv2c

Origin: 0.2.0 / M27
Identity History: M27 of `docs/milestone-0.2.0.md` to M2
GitHub Issue: none
Status: Complete

##### Summary

The changes of M22 and M23 of the release line `0.2.0` send a request again at once after a reply that cannot be parsed. Their Closure Evidence shows this for SNMPv1 and SNMPv2c with a copy of `tests/rewrite/helpers/udp_fault.py` that the repository does not hold. The tracked proxy cuts the last byte off a reply. For a message of SNMPv1 or SNMPv2c the copy changed the tag of the request identifier inside the PDU, so that the message is read and its PDU is not. Before this unit a later reader could not repeat those showings.

##### Scope

- `tests/rewrite/helpers/udp_fault.py`: the option `--damage-pdu`. With it, the modes `malformed` and `malformed-size` change the tag of the request identifier of a reply of SNMPv1 or SNMPv2c in place of the cut; without it, and for a reply of SNMPv3, a reply is cut as before. The existing callers do not give the option, so they keep a damage that the library does not count.
- Six cases: `unreadable-once` for SNMPv1 and for SNMPv2c in the request sizing test, and `size-unreadable-once` and `size-unreadable-always` for SNMPv1 and for SNMPv2c in the native adapter test.

Out of scope: a change of the module, the relay `udp_relay.pl` and its switch `damage`, and a run on a unit.

##### Completion Criteria

- The six cases run from the tree with no file outside the repository.
- On the tree the second send leaves without waiting for the timeout in each case.
- On a build of `8864cf3`, the commit before the change of M22, the two cases of the second send fail; on a build of `fa09b62`, the commit before the change of M23, the four cases of the size read fail.
- The tests that use `udp_fault.py` pass as before the change.

##### Dependencies And Decisions

- D4 places this work in `0.2.1`.
- The changes that the cases show are those of M22 and M23 of `docs/milestone-0.2.0.md`.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-26
Implementation Authorization: 2026-12-26, implementation of this plan; 2026-12-26, the damage as an option in place of a change of the two modes
Superseded Plan Artifacts: none

1. In `tests/rewrite/helpers/udp_fault.py`, add the option `--damage-pdu`. Closed by T1 and T3.
2. Add the six cases beside the SNMPv3 cases. Closed by T1 and T2.
3. Run T1 to T3.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | The request sizing test and the native adapter test on the tree, once each | Linux host, fixture agent | The six added cases pass: the second send leaves at once and the values arrive |
| T2 | Failure of a check | The same two tests of the tree, run on a build of `8864cf3` and on a build of `fa09b62`, once each | Linux host, fixture agent | The check of the time of the second send fails in the cases of that change |
| T3 | Regression | The other tests of `tests/rewrite` that use `udp_fault.py`, once each | Linux host, fixture agent | They pass as on the tree before the change |

A run is repeated only when the environment made it Incomplete or after the bytes of the test or of the proxy changed.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-26T19:10Z to 19:11Z (2026-12-26 11:10 to 11:11 PST) | Linux host, Debian 13, Base 7.0.10, a fresh build of the tree with the three changed files | Passed | The request sizing test: 365 PASS and no FAIL, with `unreadable-once-v1` and `unreadable-once-v2c`. The native adapter test: 1021 checks, none failed, with the size read cases of SNMPv1 and SNMPv2c. In the six cases the proxy named its damage `request-id-tag`. First 16 digits of the SHA-256 of the files of this run and of T2 and T3: `udp_fault.py` d79a41099185f237, `request_sizing.pl` 0b9c5d7a6121af40, `test_native.py` 3b6ed237840914fa |
| T2 | 2026-12-26T19:11Z to 19:13Z (2026-12-26 11:11 to 11:13 PST); the run again of the sizing test ended at 19:19Z (11:19 PST) | The same host; builds of `8864cf3` and of `fa09b62` with the three changed files, and for `8864cf3` the `test_request_sizing.bash` of the tree | Passed | On `8864cf3` the check `request-2-against-the-timeout` failed in `unreadable-once-v1`, `unreadable-once-v2c` and the SNMPv3 case `unreadable-once`, and `second-read-before-the-timeout` failed in the size read cases of all three versions; the case `answered` passed. On `fa09b62` the request sizing test passed and `second-read-before-the-timeout` failed in the six size read cases, those of SNMPv1 and SNMPv2c among them; the `always` cases also failed `retry-at-the-timeout`. The first run of the sizing test on `8864cf3` was Incomplete, because its older runner did not take the options that `request_sizing.pl` of the tree gives to the proxy; it was run again with the runner of the tree |
| T3 | 2026-12-26T19:13Z to 19:18Z (2026-12-26 11:13 to 11:18 PST) | The same host and build as T1 | Passed | getbulk, record_ca, records, record_shutdown, record_startup, reply_driven, set_contract, shell_config and qualification ended with status 0, with the PASS counts, check names or cases of the runs of M1 on Base 7.0.10. The adapter test keeps its 969 earlier checks and adds 52. `test_apcpdu_operations.py` needs the APC application and was not run. The rows of the mutation tables of `tests/rewrite` that change `udp_fault.py` still find their text once; their series were not run |

##### Closure Evidence

- The second-person pass of 2026-12-26 returned no finding above its severity floor after its findings were applied.
- Landing: the commit `379be26` holds the change. On 2026-12-27T21:39Z (2026-12-27 13:39 PST), after a fetch, `origin/master` was at `379be26`, with the 5 paths of the commit.

#### M4 - Size read again after the report of the time window

Origin: 0.2.1 / M4
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

A new session reads `snmpEngineMaxMessageSize.0` of the unit. When the unit answers with the report `notInTimeWindows`, the module before this unit answered its callback with 0 and relied on the library to send the read again. Net-SNMP 5.8 sends it again at once only when the callback answers 1; so with 5.8 the read waits for its timeout, and with `retries` 0 the session does not learn the size and uses `maxMessageSize` of the profile. The Net-SNMP 5.9.4 of Debian 13 sends the read again at once. Release Verification 4 showed this: the case `unreadable` of the request sizing test failed on Rocky Linux 8.10, because the fault proxy took the first object request for the read that did not come.

##### Scope

- `snmp3App/native/Native.cpp`, the callback of the size read: after the report `notInTimeWindows` the library sends the read again at once on Net-SNMP 5.8 and on 5.9, and the read is sent once.
- A check of the native adapter test: after that report the second send of the read leaves before the timeout, with `retries` 0 and with `retries` 1, and one second send only.

Out of scope: application requests that receive the same report, which the module handles as before; the fault proxy; the failure of `rec-chain-flow` on Rocky Linux 8.10, which did not come again when the cell ran twice alone.

##### Completion Criteria

- On Net-SNMP 5.8 and on 5.9 the read leaves again before the timeout, once, and the session uses the size that the unit answers.
- The added check fails on a build without the change on Net-SNMP 5.8.
- The case `unreadable` of the request sizing test passes on Rocky Linux 8.10.

##### Dependencies And Decisions

- D5 (2026-12-28). M3 depends on this unit: its candidate changes, and its three matrix runs start again.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-28
Implementation Authorization: 2026-12-28, implementation of this plan
Superseded Plan Artifacts: none

1. In the callback of the size read, answer 1 for the report of the time window and leave the read open. Closed by T1 and T2.
2. Add the check to `tests/rewrite/test_native.py`. Closed by T1 and T2.
3. Read how the Net-SNMP library of Debian 13 sends the read again with the answer 1, from the events of T1. Closed by T1.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | The native adapter test and the request sizing test on the tree with the change | Debian 13 host, and the Rocky Linux 8.10 guest | The added check passes; one second read; `unreadable` passes |
| T2 | Failure of a check | The same two tests of the tree on a build without the change | Rocky Linux 8.10 guest | The added check and `unreadable` fail |

The whole matrix of each environment runs as Release Verification 2 to 4 of M3 and is not counted here.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-28T09:28Z to 09:32Z (2026-12-28 01:28 to 01:32 PST) | Debian 13 host, Base 7.0.10, Net-SNMP 5.9.4.pre2; Rocky Linux 8.10 guest, Net-SNMP 5.8; a copy of the tree with the change on each | Passed | On each platform the native adapter test ran 1041 checks, none failed, and the request sizing test 366 PASS and no FAIL, `unreadable` with them. With the report of the time window the second read left once, 0.4 ms after the first on Debian and 0.2 ms on Rocky Linux, with `retries` 0 and 1, and the session used the size of the unit. The library of Debian 13 sends the read once with the answer 1. First 16 digits of the SHA-256: `Native.cpp` b63d446e176e99bc, `test_native.py` 848ea3066b36d452 |
| T2 | 2026-12-28T09:32Z to 09:34Z (2026-12-28 01:32 to 01:34 PST) | The Rocky Linux 8.10 guest, the tree with the added check and the `Native.cpp` of `5f282e1` | Passed | `one-second-read-before-the-timeout` failed with `retries` 0 and 1, the second request leaving 100 ms after the first; with `retries` 0 `value-read` failed too; 3 of 1041 checks failed. The request sizing test failed in the case `unreadable`, 34 checks, and passed every other case |

##### Closure Evidence

- The second-person pass of 2026-12-28 returned no finding above its severity floor after its findings were applied.
- Landing: the commit `59427b7` holds the change. On 2026-12-28T09:47Z (2026-12-28 01:47 PST), after a fetch, `origin/master` was at `59427b7`.

#### M3 - Release 0.2.1

Origin: 0.2.1 / M3
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The release `0.2.1` holds every change of `master` after the tag `0.2.0` (D1): the changes of M15 to M26 of the release line `0.2.0` and M1, M2 and M4 of this document.

##### Scope

- The final candidate on EPICS Base 7.0.10 and 7.0.11: the matrix of `tests/rewrite/run_matrix.py` with every stage, the whole negative-control table, and the tests of `tests/performance` and `tests/book`.
- One device run on the two laboratory units with GET requests only.
- The version change: the `0.2.1` entry of `CHANGELOG.md`, and the places that name the release or the Base as an example.
- The tag, the GitHub release and an installation from the tag on a clean host.

Out of scope: M7, M8 and M9; new criteria for the device run; a SET on a unit and a cut of a link.

##### Completion Criteria

- Every Release Verification row passes, the tag `0.2.1` and its GitHub release exist on the released commit, and the release results are recorded.

##### Dependencies And Decisions

- D1 (2026-12-26) takes the release from `master`. M1 and M2 come first.
- G1: the Rocky Linux 8.10 runs need a guest of the session that provides virtual machines. Resume as In progress. Release Verification 1 to 3 and 5 to 7 do not depend on it and run meanwhile.
- The device run uses the laboratory units under the authority of their owner.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-27, with the three matrix runs, the device run of GET requests only and the Rocky Linux 8.10 guests
Implementation Authorization: 2026-12-27, items 1 to 3; each Release Execution action under its own delegation
Superseded Plan Artifacts: none

1. The candidate is the first commit that holds the repaired `tests/rewrite/mutations/controls.json`; Release Verification 1 to 7 on it, the three matrix runs from the beginning. The first candidate, `21429ca`, failed Release Verification 2 and 3 on six stale rows of that table; the six rows of the repaired table were each Killed on the sanitizer products of the Base 7.0.10 matrix on 2026-12-28T04:42Z (2026-12-27 20:42 PST). The check of D6 is in `a9bcd9c`, and the cells of D6 ran on it in each of the three environments, with `gdb` installed. The later candidate is `59611c0`, the first commit that holds the change of D7; the cells and rows of D7 ran on it in the same three environments, and the next candidate is `ac5441f`, the first commit that holds the change of D8; the rows of D8 and Release Verification 5 ran on it on Base 7.0.11 (D9). Release Verification 6 failed on it and ran again on `050710f`, the first commit that holds the change of D10, and Release Verification 7 runs on `050710f`. The other results stay those of `59427b7`, `a9bcd9c` and `59611c0`.
2. The version change, with its commit and push (Release Execution 1), then Release Verification 8.
3. The tag (Release Execution 2 and 3) and the GitHub release (Release Execution 4), each under its own authority, then Release Verification 9; a clean Rocky Linux 8.10 guest asked of the session that provides virtual machines, then Release Verification 10.

##### Integrated Verification

| Source Check | Re-run Trigger | Shared Surface | Release Verification Label | Expected Result | Result Evidence |
| --- | --- | --- | --- | --- | --- |
| M1 / T1 | A later change of the source or of the tests | The whole module | Release Verification 2 | As M1 / T1 | Passed: every cell, and `snmp3Report` names 7.0.10 |
| M1 / T2 | A later change of the source or of the tests | The whole module | Release Verification 3 | As M1 / T2 | Passed: every cell, and `snmp3Report` names 7.0.11 in the outputs of `record-ca` and `r5-operator` |
| M2 / T1 | A later change of the fault proxy or of its tests | `udp_fault.py` | Release Verification 2 | The six cases pass | Passed: `unreadable-once` of SNMPv1 and SNMPv2c in `request-sizing`, `size-unreadable-once` and `size-unreadable-always` of both in `native-adapter` |
| M4 / T1 | A later change of the source or of the tests | `Native.cpp` and the native adapter test | Release Verification 2, 3 and 4 | The check of the second read after the report of the time window passes | Passed: `native-adapter` of each of the three runs on `59427b7`, 1041 checks, none failed |

##### Production Environment Tests

| Release Verification Label | Timing | System | Version | Architecture | Deployment Path | Method | Expected Result | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Release Verification 7 | pre-change | Laboratory IOC host with both units | candidate | x86_64 | laboratory IOC startup | The module built on Base 7.0.11 as in M1. One steady run of 300 s and one hold of 480 s with a loss of 300 s of one unit made at its relay, by `compare_hold.bash`, judged by `compare_judge.bash`; GET only | No alarm event and no error line in the steady run; the four checks of `link_check.pl` pass in the hold | Passed (Release Verification 7) |
| Release Verification 10 | post-release | Clean Rocky Linux 8.10 host | 0.2.1 | x86_64 | the installation procedure page, from the tag `0.2.1` | Follow the page step by step and run its Verification section | The IOC of the page acquires from the fixture agent | Passed (Release Verification 10) |

##### Version Changes

| Field | File | Before | Planned After | Pre-check | Pre-check Label | Post-check | Post-check Label |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Release entry | `CHANGELOG.md` | `Unreleased` | `0.2.1`, with the tools of the measurements, the checks of the book and the fixture option added | Read the first heading | Release Verification 1 | Read the first heading and the entry | Release Verification 8 |
| Release tag of the example | `docs/installation-procedure.md` | `0.2.0`, with the sentence on its Base | `0.2.1` | Read the step | Release Verification 1 | Read the step | Release Verification 8 |
| Base version of the report line | `docs/start-ioc-procedure.md`, `docs/snmp-rewrite-contract.md`, `docs/snmp-worker-reference.md` | `snmp3: Base 7.0.10;` | the example lines unchanged, each with the sentence `The version is that of the EPICS Base that built the module.` | `grep -rn 'snmp3: Base' docs` | Release Verification 1 | The same | Release Verification 8 |
| Work register link and verified products | `docs/introduction.md` | the link to `milestone-0.2.0.md`; no row of `0.2.1` | the link to `milestone-0.2.1.md`, and a row of the verified products of `0.2.1`: Debian 13 with EPICS Base 7.0.10 and 7.0.11, Rocky Linux 8.10 with EPICS Base 7.0.10 (Release Verification 2 to 4), and the two laboratory units with Base 7.0.11 (Release Verification 7) | Read the two places | Release Verification 1 | The same | Release Verification 8 |
| Length of the book | `docs/SUMMARY.md` and its pages, `README.md`, `tests/rewrite/README.md`, `docs/snmp-worker-verification.md`, `docs/legacy-review.md`, `docs/snmp-native-transport.md` and the four pages of `docs/decisions` | 32,733 words at `5d2efbd`, counted on 2026-12-30 after Release Verification 1, with the earlier module described | about half, the earlier module described on `why-snmp3.md` only, and every link valid | Count the words of the pages of `docs/SUMMARY.md` | Release Verification 1 | Build the book and run `tests/book/check_book.pl` | Release Verification 8 |

##### Release Execution

| Step | Action | Authorization | Expected Result | Evidence |
| --- | --- | --- | --- | --- |
| 1 | Commit the version change and push it | Commit and Push scopes | The release commit on `origin/master` | Version change `ae612f9`, pushed 2026-12-30T04:55Z (2026-12-29 20:55 PST); release commit `fd1774d`, with the pages of D12, pushed 2026-12-30T08:24Z (2026-12-30 00:24 PST) |
| 2 | Create the annotated tag `0.2.1` | Tag create scope | The tag exists locally | Annotated tag object `d2061e9` on `fd1774d`, 2026-12-30T09:02Z (2026-12-30 01:02 PST) |
| 3 | Push the tag `0.2.1` | Tag push scope | The tag exists on `origin` | Pushed 2026-12-30T09:03Z (2026-12-30 01:03 PST) |
| 4 | Create the GitHub release `0.2.1` | Release scope | The release object exists | Published 2026-12-30T09:09:02Z (2026-12-30 01:09 PST) |

##### Release Verification Plan

| Label | Layer | Timing | Method | Environment | Expected Result | Evidence Target |
| --- | --- | --- | --- | --- | --- | --- |
| Release Verification 1 | Version | pre-change | Read the fields of Version Changes | repository | The values of Before | command output |
| Release Verification 2 | Whole product | pre-change | `tests/rewrite/run_matrix.py` with every stage on the candidate, and `run_independence.py`, which the matrix does not run | Debian 13 host, Base 7.0.10 | Every cell passes | `cells.tsv` |
| Release Verification 3 | Whole product | pre-change | The same as Release Verification 2 | Debian 13 host, Base 7.0.11 built as in M1 | Every cell passes | `cells.tsv` |
| Release Verification 4 | Whole product | pre-change | The same | Rocky Linux 8.10 guest, Base 7.0.10 | Every cell that its policy runs passes | `cells.tsv` |
| Release Verification 5 | Negative controls | pre-change | The whole negative-control table by `tests/rewrite/controls.pl --all`, as M12 / T2 of the line `0.2.0` | Debian 13 host, sanitizer products | Every row is killed | `results.json` of the runner |
| Release Verification 6 | Tools | pre-change | The tests and the changed copies of `tests/performance` and of `tests/book` | Debian 13 host | Every check passes and every copy fails its check | run logs |
| Release Verification 7 | Device | pre-change | As in Production Environment Tests | Laboratory IOC | As there | numbers recorded in the result |
| Release Verification 8 | Version | post-change | Read the fields of Version Changes; `git diff --stat` from the candidate | repository | The values of Planned After; only the files of Version Changes and this register differ | command output |
| Release Verification 9 | Release objects | post-release | `git ls-remote --tags origin refs/tags/0.2.1 'refs/tags/0.2.1^{}'` and `gh release view 0.2.1` | repository and GitHub | Tag and release on the release commit | command output |
| Release Verification 10 | Installation | post-release | As in Production Environment Tests | Clean Rocky Linux 8.10 guest | As there | installation record |

##### Release Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| Release Verification 1 | 2026-12-30T02:16Z (2026-12-29 18:16 PST) | repository at `050710f` | Pass | Each field has its value of Before: the first heading of `CHANGELOG.md` is `Unreleased`; `docs/installation-procedure.md` names `0.2.0` and states that it builds on EPICS Base 7.0.10 only; `grep -rn 'snmp3: Base' docs` finds the report line in the three documents, none with the sentence on the version; `docs/introduction.md` links `milestone-0.2.0.md` and names no `0.2.1` |
| Release Verification 2 | 2026-12-28T13:34Z to 17:02Z (2026-12-28 05:34 to 09:02 PST), and 2026-12-29 as below | Debian 13 host, Base 7.0.10, a clone at `59427b7`; the cells of D6 and D7 at `a9bcd9c` and `59611c0` | Pass | `run_matrix.py` with every stage: 98 cells PASS; `run_independence.py` ended with status 0. The run on the first candidate `21429ca` failed on six stale rows of the control table. The cells of D6 and D7 ran again: `rec-wake-loop`, `san-rec-wake-loop` and the seven `wake-loop` rows passed on `59611c0`, and the other 135 rows of `ctl-d7-controls` on `a9bcd9c` (the tables below) |
| Release Verification 3 | 2026-12-28T17:03Z to 20:31Z (2026-12-28 09:03 to 12:31 PST), and 2026-12-29 as below | Debian 13 host, Base 7.0.11 built as in M1, a clone at `59427b7`; the cells of D6 and D7 at `a9bcd9c` and `59611c0` | Pass | `run_matrix.py` with every stage: 98 cells PASS; `run_independence.py` ended with status 0. The run on the first candidate `21429ca` failed as Release Verification 2 did. The cells of D6 and D7 ran again: `rec-wake-loop`, `san-rec-wake-loop` and the seven `wake-loop` rows passed on `59611c0`, and the other 135 rows of `ctl-d7-controls` on `a9bcd9c` (the tables below). The rows of D8 passed on `ac5441f` with Base 7.0.11 (D9), as below |
| Release Verification 4 | 2026-12-28T09:48Z to 13:33Z (2026-12-28 01:48 to 05:33 PST), and 2026-12-29 as below | Rocky Linux 8.10 guest of 2 CPUs, Net-SNMP 5.8, Python 3.9.25, EPICS Base `R7.0.10`, an archive copy of `59427b7`; the cells of D6 and D7 at `a9bcd9c` and `59611c0` | Pass | `run_matrix.py` with every stage: 96 cells PASS, `mib-tools` NOT APPLICABLE (the MIB files it reads are not on the guest) and `ctl-d7-controls` FAIL; `run_independence.py` ended with status 0. In the cell 141 rows were Killed and `more-omitted` Survived: its check `burst-of-contexts-handed-over-in-one-wake` passed on the defective build, while `single-read-completes-without-waiting-for-the-poll` failed. The row alone, run five times on the guest, Survived twice and was Killed three times: the check bounds the time of a burst at 7000 us, the defective build took about 11000 us in the three kills and 220 and 1193 us in the two survivals, and the other check failed in all five. The row was Killed on both Debian runs. The run on `5f282e1` failed on `request-sizing`, which M4 took up, and on `rec-chain-flow`, which did not fail again. The cells of D6 and D7 ran again: `rec-wake-loop`, `san-rec-wake-loop` and the seven `wake-loop` rows passed on `59611c0`, and the other 135 rows of `ctl-d7-controls` on `a9bcd9c` (the tables below), and with them every cell that its policy runs has passed. The rows of D8 passed on `ac5441f` with Base 7.0.11 (D9), as below |
| Release Verification 5 | 2026-12-29T21:09Z to 22:56Z (2026-12-29 13:09 to 14:56 PST) | Debian 13 host, Base 7.0.11 built as in M1, Net-SNMP 5.9.4.pre2, sanitizer products of a clone at `ac5441f` | Pass | `controls.pl --all`: each of the 163 rows of the table Killed, 170 runs with the two phases of the startup rows; no row Survived or Incomplete, and none ran a second time |
| Release Verification 6 | 2026-12-30T02:13Z to 02:16Z (2026-12-29 18:13 to 18:16 PST) | Debian 13 host, Perl 5.40.1, Base 7.0.11 built as in M1, a clone at `050710f` | Pass | `test_check_book.bash`: 8 checks passed, and each of the 8 changed copies failed its checks. `test_tools.bash`: 33 checks passed, and each of the 26 changed copies failed the checks of its row. The run on `ac5441f` from 2026-12-30T00:47Z to 00:49Z failed on the row `T3`, which failed `relay-damage-count` and `relay-damage-log` too: the reply that gave the armed length had 64 bytes and the replies under the switch 65, so the relay damaged none |
| Release Verification 7 | 2026-12-30T02:49Z to 03:04Z (2026-12-29 18:49 to 19:04 PST) | Laboratory IOC host, Debian 13, both units through the relays, the module built from `050710f` on Base 7.0.11 as in M1 | Pass | GET only, no cable and no unit touched, no other IOC of this host running. A start of 75 s first: all 164 inputs of each unit valid, no error line. Steady run of 300 s: no alarm event and no error line, 164 records of each unit, 161 new values of `EngineTime` of PDU1 at a median of 1.47 s and 300 of PDU2 at 1.00 s. Hold of 480 s with the relay of PDU1 dropping its requests from 02:57:19.49Z to 03:02:19.50Z, 300.0 s: 150 requests dropped, no reply of PDU1 in the loss, the four checks of `link_check.pl` passed, 164 records of PDU1 and none of PDU2 in alarm, the first reply 0.941 s and the last of the 164 inputs of PDU1 valid 3.272 s after the restore, the replies of PDU2 with a median interval of 1000 ms; exit status 1 of the hold from the alarm of PDU1. No run had an incomplete reason, and each recorded the SHA-256 of the built library, worker and IOC (library 24a627c7ffacb327, worker b21ad0047ffb7e2c, first 16 digits) |
| Release Verification 8 | 2026-12-30T07:06Z (2026-12-29 23:06 PST), and 2026-12-30T08:26Z (2026-12-30 00:26 PST) | repository at `ae612f9`, then at `fd1774d` | Pass | Each field has its value of Planned After: the first heading of `CHANGELOG.md` is `0.2.1`; the installation procedure names `0.2.1`; the three documents with the report line carry the sentence on the version; `docs/introduction.md` links `milestone-0.2.1.md` and lists the verified environments; the pages of the book hold 15,846 words, no earlier module is described, and the build of `ae612f9` had no broken link (GitHub Actions run 52682634049 of `Deploy Docs`, which runs `check_book.pl`). `git diff --name-only 050710f` lists 24 files, the files of Version Changes and this register. `docs/SUMMARY.md` was missing from the files of the row of the length of the book and was added to it on this check. At `fd1774d`, the commit of D12, the version fields are the same, the pages of the book hold 16,685 words, the earlier module is described on `why-snmp3.md` and named in one sentence of `introduction.md` that leads there, `git diff --name-only 050710f` lists 25 files, the new page `value-troubleshooting.md` among them, and GitHub Actions run 52711422799 of `Deploy Docs` ended with success |
| Release Verification 9 | 2026-12-30T09:09Z (2026-12-30 01:09 PST) | repository and GitHub | Pass | `refs/tags/0.2.1` is the annotated tag object `d2061e9` on `fd1774d`; the release `0.2.1`, https://github.com/jeonghanlee/snmp3/releases/tag/0.2.1, published at 2026-12-30T09:09:02Z (2026-12-30 01:09 PST), is neither a draft nor a prerelease and is marked latest |
| Release Verification 10 | 2026-12-30T09:17Z to 09:22Z (2026-12-30 01:17 to 01:22 PST) | Fresh Rocky Linux 8.10 guest (kernel 4.18.0-553.el8_10, 2 vCPU, 8 GiB), with no compiler, Git, Net-SNMP development files or EPICS Base before the run | Pass | Prerequisites of the page: `dnf install gcc-c++ make perl git net-snmp-devel` gave gcc-c++ 8.5.0 and Net-SNMP 5.8; EPICS Base 7.0.11 was built from `jeonghanlee/EPICS-env` at `d585fae` as in M1, for which `patch` and `python3` were installed too. Steps of `docs/installation-procedure.md` as at the tag `0.2.1`: the clone with `--branch 0.2.1` is at `fd1774d`; `make -j4` ended with exit status 0 and no warning line; the list of `bin/linux-x86_64` holds the nine programs of the page; the IOC printed `-123` and `NO_ALARM` for the record that reads the fixture agent, and stopped with `exit`; no fixture agent process was left. The one change to the page was that `exit` was given on standard input |

The cells of D6 on `a9bcd9c`. Each run built `san-build` first, and in each `rec-wake-loop`, `san-rec-wake-loop` and `ctl-d7-controls` were PASS with 142 rows Killed. The seven `wake-loop` rows ran `test_records.py`, so their results are not evidence for the check of D6 (D7); on the two Debian runs the defective build of `more-omitted` took 10724 and 10738 us, over the bound of 7000 us. D7 keeps the results of the other 135 rows.

| Observed At | Environment |
| --- | --- |
| 2026-12-29T03:48Z to 05:37Z (2026-12-28 19:48 to 21:37 PST) | Rocky Linux 8.10 guest, Net-SNMP 5.8, EPICS Base `R7.0.10`, an archive copy of `a9bcd9c` |
| 2026-12-29T05:37Z to 07:11Z (2026-12-28 21:37 to 23:11 PST) | Debian 13 host, Base 7.0.10, Net-SNMP 5.9.4.pre2, a clone at `a9bcd9c` |
| 2026-12-29T07:12Z to 08:46Z (2026-12-28 23:12 to 2026-12-29 00:46 PST) | Debian 13 host, Base 7.0.11 built as in M1, Net-SNMP 5.9.4.pre2, a clone at `a9bcd9c` |

The cells and rows of D7 on `59611c0`. In each run `rec-wake-loop` and `san-rec-wake-loop` were PASS with 18 checks and no FAIL, and the seven `wake-loop` rows were Killed. In the record of the order of the row `more-omitted` no call of the service followed another before the thread waited, while the record of the reference held such calls.

| Observed At | Environment | Calls of the service in the record |
| --- | --- | --- |
| 2026-12-29T09:43Z to 09:57Z (2026-12-29 01:43 to 01:57 PST) | Debian 13 host, Base 7.0.10, a clone at `59611c0` | 40, with 20 second calls in the reference |
| 2026-12-29T09:58Z to 10:13Z (2026-12-29 01:58 to 02:13 PST) | Debian 13 host, Base 7.0.11 built as in M1, a clone at `59611c0` | 40, with 20 second calls in the reference |
| 2026-12-29T10:14Z to 10:29Z (2026-12-29 02:14 to 02:29 PST) | Rocky Linux 8.10 guest, an archive copy of `59611c0` | 20, with 10 second calls in the reference |

The rows of D8 on `ac5441f` with Base 7.0.11. On the Debian host they ran with the whole table of Release Verification 5. On the Rocky Linux 8.10 guest, Net-SNMP 5.8, with a Base 7.0.11 built there from `jeonghanlee/EPICS-env` at `d585fae` as in M1, the 79 rows ran from 2026-12-29T23:05Z to 2026-12-30T00:01Z (2026-12-29 15:05 to 16:01 PST): each was Killed with its named check failed.

##### Closure Evidence

- Release: the commit `fd1774d`, the annotated tag `0.2.1` (object `d2061e9`) and the GitHub release https://github.com/jeonghanlee/snmp3/releases/tag/0.2.1 (Release Verification 9).
- Landing: on 2026-12-30T09:30Z (2026-12-30 01:30 PST), after a fetch, `origin/master` was at `7c94876` and held `fd1774d`.
- Production results: the device run of Release Verification 7 and the installation from the tag of Release Verification 10, both Pass.
- Next release line: none opened (D13).
- The second-person pass of 2026-12-30 returned no finding above its severity floor after its findings were applied.

#### G1 - Rocky Linux 8.10 guest for Release Verification 4

Origin: 0.2.1 / G1
GitHub Issue: none
Status: Complete

##### Summary

The release verification runs the matrix on a Rocky Linux 8.10 guest (Release Verification 4). No guest exists for this release. The session that provides virtual machines gives it. M3 depends on it.

##### Completion Criteria

- The guest of the matrix exists and is reachable. The clean guest of Release Verification 10 is not part of this gate; step 3 of the plan of M3 asks for it after the tag.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-27T23:53Z (2026-12-27 15:53 PST) | Passed: the guest is running and accepts SSH with a key; it reports Rocky Linux 8.10, kernel 4.18.0-553.el8_10 and 2 CPUs | `cat /etc/rocky-release; uname -r; nproc` over SSH |

##### Closure Evidence

- The guest was provided and reachable (Verification Results), valid until 2026-12-29T20:00Z (2026-12-29 12:00 PST), extended on 2026-12-28 by the session that provides it.
- The guest was shut down on 2026-12-29 after the finished notice, with its disk kept. It was started again for the cells and rows of D7, and once more for the rows of D8, then with a validity until 2026-12-30T06:00Z (2026-12-29 22:00 PST), and shut down after each finished notice.

## Backlog

The unassigned work of the release line `0.2.0` stays in the Backlog of `docs/milestone-0.2.0.md`; this document holds none.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |

### Backlog Details
