# Work Register

Release line: 0.2.1
Milestone index: 0.2.1
Canonical path: `docs/milestone-0.2.1.md`
Canonical branch or ref: master
Git upstream: origin/master
Remote tracker: jeonghanlee/snmp3, no GitHub milestone

Next session entry point: M1 is Complete and on `origin/master` at `e865a82`; the release unit of `0.2.1` is not yet in this register and is added through the release cycle on the owner's word.

## Milestone

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Base | M1 | Build and run on EPICS Base 7.0.11 | Milestone | Complete | No | D1, D2, D3 | The module builds and its tests pass on Base 7.0.10 and on Base 7.0.11, and the documents name both; [detail](#m1---build-and-run-on-epics-base-7011) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | The release `0.2.1` is taken from `master`: it holds every change after the release `0.2.0` and the support of EPICS Base 7.0.11. No separate branch from the tag `0.2.0` is made. | 2026-12-26 |
| D2 | The module accepts Base 7.0.10 and every later release of 7.0, as the patch of the site environment does. | 2026-12-26 |
| D3 | The Base 7.0.11 of the tests is built as the site environment builds it, from its `master` with its patches, not from the plain Base source. | 2026-12-26 |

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

## Backlog

The unassigned work of the release line `0.2.0` stays in the Backlog of `docs/milestone-0.2.0.md`; this document holds none.

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |

### Backlog Details
