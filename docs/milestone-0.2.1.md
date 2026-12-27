# Work Register

Release line: 0.2.1
Milestone index: 0.2.1
Canonical path: `docs/milestone-0.2.1.md`
Canonical branch or ref: master
Git upstream: origin/master
Remote tracker: jeonghanlee/snmp3, no GitHub milestone

Next session entry point: M1 and M2 are Complete on `origin/master`; the release unit of `0.2.1` is not yet in this register and is added through the release cycle on the owner's word.

## Milestone

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Base | M1 | Build and run on EPICS Base 7.0.11 | Milestone | Complete | No | D1, D2, D3 | The module builds and its tests pass on Base 7.0.10 and on Base 7.0.11, and the documents name both; [detail](#m1---build-and-run-on-epics-base-7011) |
| Tests | M2 | Fixture proxy that damages the PDU of a reply of SNMPv1 and SNMPv2c | Milestone | Complete | No | D4 | The cases of the second send and of the second size read for SNMPv1 and SNMPv2c run from the tree with the tracked fixture proxy, pass on the tree and fail on the builds before each change; [detail](#m2---fixture-proxy-that-damages-the-pdu-of-a-reply-of-snmpv1-and-snmpv2c) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | The release `0.2.1` is taken from `master`: it holds every change after the release `0.2.0` and the support of EPICS Base 7.0.11. No separate branch from the tag `0.2.0` is made. | 2026-12-26 |
| D2 | The module accepts Base 7.0.10 and every later release of 7.0, as the patch of the site environment does. | 2026-12-26 |
| D3 | The Base 7.0.11 of the tests is built as the site environment builds it, from its `master` with its patches, not from the plain Base source. | 2026-12-26 |
| D4 | The fixture proxy of D51 of `docs/milestone-0.2.0.md` is taken into the release `0.2.1`: its unit moves from the Backlog of that document to this one as M2. | 2026-12-26 |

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

## Backlog

The unassigned work of the release line `0.2.0` stays in the Backlog of `docs/milestone-0.2.0.md`; this document holds none.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |

### Backlog Details
