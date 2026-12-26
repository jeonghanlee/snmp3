# Work Register

Release line: 0.2.0
Milestone index: 0.2.0
Canonical path: `docs/milestone-0.2.0.md`
Canonical branch or ref: master
Git upstream: origin/master
Remote tracker: jeonghanlee/snmp3, GitHub milestone none
Recorded date: 2026-12-11
Source baseline: tag `0.1.0` at `05e666bfa029b182a053419e972f809499a5e7aa`

Next session entry point: the release `0.2.0` (M14) is complete by D37 on 2026-12-20, and no unit is open in the Milestone section: Release Verification 1 to 10 passed, the annotated tag `0.2.0` (object `8b567dc`, naming `547eed7`) and the GitHub release `0.2.0` exist, and the document of the next line `0.2.1` is not opened because no work is assigned to it. M1 to M6, M10, M12, M13, M14 and M15 are complete, and M11 was retired into item 2 of M14 by D21. M15, the revision of the pages under `docs/` to `0.2.0`, is on `origin/master` at `321a8df`. The work that remains is in the Backlog: M7 is Conditional and M8 and M9 are Deferred, each on its dated decision; M16, the checks of the book build, is Complete on `origin/master` at `13c4bd8`; M17 and M18 are two defects of the code that the survey of the documents found. M17 was Complete on 2026-12-22 (2026-12-21 PST): T1 to T4 passed, and its change is on `origin/master` at `83fbce1`; D49 (2026-12-25) opened it again for one change of its tool, which is on `origin/master` at `130d4cf`, and it is Complete again on 2026-12-25. M18 is Complete on 2026-12-22 (2026-12-21 PST): T1 passed, T2 was observed, and its change is on `origin/master` at `6f324be`. M20, the definitions of a lost request in the performance reference (D41, found by M17), is Complete on 2026-12-22: T1 and T2 passed, and its change is on `origin/master` at `ae0e8e6`. M21, the pass of `device_sweep` that does not end on a refused authentication (D42, found by the plan review of M20), is Complete on 2026-12-22: T1 and T2 passed, and its change is on `origin/master` at `540f6d8`. M19, the comparison of the release with the installed legacy module in numbers (D38), landed its results on 2026-12-24 and was opened again by D48 for T9, with which it is Complete on 2026-12-25: G2, the legacy IOC, is Complete on 2026-12-21 (2026-12-20 PST), its plan is accepted and authorized by the owner on 2026-12-21 (2026-12-20 PST) with the comparison criteria C1 to C8, and T1 to T4 ran on 2026-12-21 (2026-12-20 PST): C1 to C6 are met and C7 and C8 are not met. T5, four more cuts of the link of PDU2 per module, and T6, a trial of the loss of PDU1 made at the relay, ran on 2026-12-21: C7 and C8 stay not met by the wording of the plan, and the amounts of T5 lie inside the spread recorded with no cut and between cuts. By D39 (2026-12-21) the owner revised one clause of C7 and one of C8, and both are met by it. The owner named one further run, a cut of the link of PDU1; after the owner swapped the cables of the two units it ran as T7 on 2026-12-22: with the two units exchanged, C8 is not met by the wording of the plan and by D39, and C7 is met after the correction of its measurement in Scope (not met before it). C8 is settled by T8, which ran on 2026-12-24 (2026-12-23 PST) with `EngineTime` in a subscription of its own (D47): it is met by D39 in the six cuts, the change is on `origin/master` at `400cfb0` and its record at `a325879`. M22, the immediate second request after a reply that cannot be parsed (D43, found by T7 of M19), is Complete on 2026-12-23: T1 to T5 passed, and its change is on `origin/master` at `4e871e3`. M23, the wait for the timeout after a reply to the read at the open of a session (D44, found by T7 of M19), is Complete on 2026-12-24 (2026-12-23 PST): T1 to T3 passed, and its change is on `origin/master` at `8bdba9d`. M24, a session that is kept when the deadline of a GET passes, was Deferred by D45 and taken up again by D46: T1 to T3 passed, and its change is on `origin/master` at `400cfb0`; D48 adds T4 on a laboratory unit. By D40 (2026-12-21) the programs of the session that M19 used become tools of the repository in a work unit of their own after that run; that unit is M26, created on 2026-12-25; D50 decided its open questions, and its plan is accepted and authorized on 2026-12-25. M26 is Complete: T1 to T5 passed on 2026-12-26 (2026-12-25 PST), and its change is on `origin/master` at `f8a99e6`. D51 (2026-12-26) decided its two questions: the copy of the fixture proxy that the Closure Evidence of M22 and M23 names gets its tracked form in M27, in the Backlog with a draft plan, and the table of changed copies names every check of the test. Beside M26, a next session starts only on the owner's word: it accepts a plan from the Backlog, or assigns work to a new release line, whose document opens through the release cycle. The Rocky Linux 8.10 guests that G1 and Release Verification 10 used stay with the provider session, whose owner decides their shutdown and removal. M25, the first values of a unit that answers again (D46), landed on `origin/master` at `400cfb0` with T1 to T4 passed. By D48 (2026-12-24) M19, M24 and M25 were opened again: the mark `first` of a record link is made (M25, steps 6 and 7), and T5 to T7 of M25, T4 of M24 and T9 of M19 ran on 2026-12-25 (2026-12-24 PST) and passed; in T9 C7 and C8 are met by the wording of the plan and by D39 with the subscriptions of T7, one pair of cuts having been repeated once. The change is on `origin/master` at `0d92751` and its record at `ea1db1f`, and M19, M24 and M25 are Complete on 2026-12-25.


## Scope

The release line `0.2.0` takes up what `0.1.0` left unfinished and the known limits of its `CHANGELOG.md` entry that are named as rows here (D8, D9). The earlier register is [`docs/milestone-0.1.0.md` at its release records](https://github.com/jeonghanlee/snmp3/blob/2382babcde862d1d6b7a85514911d6244a1ed7e2/docs/milestone-0.1.0.md). The release is planned by D20 (2026-12-16): the documents (M13), the changelog (M11), the whole negative-control table (M12) and the release `0.2.0` (M14), which repeats the device runs of `0.1.0`.

## Milestone

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Records | M1 | UDF of the compatibility serial-number record | Milestone | Complete | No | D8, D14 | Retired by D14 (2026-12-14): the record reads `UDF=0` on the real IOC because its Base carries the site `lsi` patch; the limit holds only on a Base without it; [detail](#m1---udf-of-the-compatibility-serial-number-record) |
| Tests | M2 | Drain bound failure of the cell ctl-d7-controls | Milestone | Complete | No | D8, D15 | The cause is shown by a run and corrected, or a dated decision records how the failure is treated; D15 (2026-12-14) ends the 5 ms interval where the drain closes callback entry; [detail](#m2---drain-bound-failure-of-the-cell-ctl-d7-controls) |
| Worker | M3 | Default limits of the queue of an address | Milestone | Complete | No | D8, D16 | A dated decision fixes the default limits or their documented sizing, and the product or the page follows it; [detail](#m3---default-limits-of-the-queue-of-an-address) |
| Tools | M4 | Negative-control harness outcome classification | Carry-forward | Complete | No | D1, D17 | Under D17 the controls run from one mutation table through one Perl runner with three outcomes, T1 and T2 pass, and the test matrix runs the runner; [detail](#m4---negative-control-harness-outcome-classification) |
| Worker | M5 | Worker stop by a deadline before the send | Milestone | Complete | No | D5, D18 | A request that reaches its deadline dispatched and unsent does not leave its address without a worker for up to 60 s, or the limit is documented by a dated decision; [detail](#m5---worker-stop-by-a-deadline-before-the-send) |
| Worker | M6 | Worker wait in the session discovery beyond the request deadline | Milestone | Complete | No | D6, D19 | While a unit does not answer, its address is not left without a worker by the stops that follow from the wait, or the behavior is documented by a dated decision; [detail](#m6---worker-wait-in-the-session-discovery-beyond-the-request-deadline) |
| Startup | M10 | Per-unit startup file for several units of one IOC | Milestone | Complete | No | D11, D12, D13 | A file of one unit, its values as macros, loaded once per unit by `iocshLoad`, defines the unit; two units run in one IOC against the fixture agent without a hand-merged file, or a dated decision names why not; [detail](#m10---per-unit-startup-file-for-several-units-of-one-ioc) |
| Release | M11 | Changelog entry of the 0.2.0 release | Milestone | Complete | No | M10, D14, D16, D21 | Retired by D21 (2026-12-16): the `0.2.0` entry of `CHANGELOG.md` with the three changes of its detail is written by item 2 of M14; [detail](#m11---changelog-entry-of-the-020-release) |
| Release | M12 | Whole negative-control table at release readiness | Milestone | Complete | No | M4, D22 | The whole table of `tests/rewrite/mutations/controls.json` runs through the runner of M4, its killed set is compared with that of the Python harness on the same sanitizer build (D22), and `tests/rewrite/test_record_controls.py` is removed; [detail](#m12---whole-negative-control-table-at-release-readiness) |
| Documents | M13 | Documents of the 0.2.0 changes | Milestone | Complete | No | M2, M3, M5, M6, M10, D14, D20 | Every page that states a behavior changed in 0.2.0 matches the code, and the commands it shows run; [detail](#m13---documents-of-the-020-changes) |
| Documents | M15 | Book and documents revised to the 0.2.0 release | Milestone | Complete | No | D23, D24, D25, D26, D27, D28, D29, D30, D31, D32, D33, D35, D36 | Every item of the survey of 2026-12-18 that the code at the tag `0.2.0` decides is corrected or found not to hold, the book builds, and the changed pages pass a second-person review; [detail](#m15---book-and-documents-revised-to-the-020-release) |
| Release | G1 | Rocky Linux 8.10 test host for the release checks | External gate | Complete | No | D20 | A Rocky Linux 8.10 guest is provided for the matrix of the release |
| Release | M14 | Release 0.2.0 | Milestone | Complete | No | M11, M12, M13, G1, D20, D21, D37 | The matrix on both hosts, the whole negative-control table, the two-unit acceptance and the repeated comparison with the 0.1.0 results pass on the candidate; tag `0.2.0` and its GitHub release exist; [detail](#m14---release-020) |

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | The negative-control harness classification is placed outside the gate of the `0.1.0` release, with its hold of 2026-10-04. | 2026-11-09 |
| D2 | Defer performance execution without an acceptance exception. Retain the once result, failed sustained criterion, baseline variation, lost probe and historical delay question. Resumption requires a bounded product question, acceptance criterion and stop condition; tool changes and new equipment runs are not automatic. | 2026-11-06 |
| D3 | The reply time stamp on records is deferred: measured on 2026-11-16 with the fixture agent and on both units, the TIME of a record with `TSE=0` already lies within 1 ms of the arrival of its reply, so what remains is an exactly equal time stamp for the values of one reply. The measurements are kept in the detail of M8. | 2026-11-16 |
| D4 | The stronger algorithm sets of the localized keys (SHA-256, AES-256) are tested after the SHA and AES-128 verification, by the owner adding a user with those algorithms on a unit, and only on a unit whose card offers them. | 2026-12-02 |
| D5 | The stop of a worker by a request that reaches its deadline dispatched and unsent, with the limit of four starts of a worker in 60 s per address, was found on 2026-12-08 with records of a deadline of 1 ms; the unchanged product behaves the same, and deadlines of seconds, as the units use, do not meet it. Whether the product changes or the limit is only documented is decided when M5 is taken up. | 2026-12-08 |
| D6 | The wait of the worker in the engine discovery and the open of the SNMPv3 session beyond the deadline of its requests, with the stops of the worker and the limit of its starts that follow from it, is a unit of its own. Whether it joins M5 is decided when it is taken up. | 2026-12-11 |
| D7 | The refusals `request not admitted` of the first link cut of the `0.1.0` verification are a startup configuration below the documented sizing of the queue, not a defect of the product: probes on the fixture agent showed that 246 records of one address exceed the default byte limit while the unit does not answer, and that none is refused with the limit raised to 16777216 bytes (local evidence `work/m31-evidence/probe`). The verification ran with 1024 requests and 16777216 bytes per address. | 2026-12-11 |
| D8 | The release line `0.2.0` is opened with the release `0.1.0` and takes up the known limits of its `CHANGELOG.md` entry. | 2026-12-11 |
| D9 | The register is reset at `0.2.0`: all work that `0.1.0` left unfinished, and the queue sizing, the `ctl-d7-controls` failure and the `lsi` `UDF` limit of its known limits, are placed in `## Milestone` of this document. Each carried row keeps its status; the assignment resolves no open scope and lifts no deferral or condition. | 2026-12-11 |
| D10 | A change of SIMM from YES to NO during a delayed output simulation (SDLY >= 0, IVOA Continue normally) ends that processing with a WRITE alarm of INVALID severity and no SET; the next processing follows the new mode. Base reprocesses the record with PACT set and calls the device write, which the module treats as the completion of a SET it never started. | 2026-12-05 |
| D11 | One IOC that serves several units loads one startup file per unit, once per unit, with its values as macros, as the per-device iocsh file of an EPICS IOC application does; the owner asked for this on 2026-12-11 after a request of an IOC application that serves several PDU units. Not decided: the means (iocsh files shipped over the existing session commands, or a command that adds the definitions of a unit to the published snapshot), and whether units are added only before `iocInit` or also while the IOC runs. | 2026-12-11 |
| D12 | The units of one IOC are added only before `iocInit`, by one load of the unit file per unit; a unit is not added while the IOC runs. The owner confirmed this on 2026-12-12; it settles the point that D11 left open. | 2026-12-12 |
| D13 | The unit file is an iocsh file that holds the existing commands `snmp3Session` and `snmp3Subscription` of one unit, with its values as macros, and is loaded by `iocshLoad` once per unit before `iocInit`; no command that adds definitions to the published snapshot is made. The owner chose this on 2026-12-12; it settles the means that D11 left open. | 2026-12-12 |
| D14 | M1 is retired. The `UDF` of the compatibility serial-number `lsi` record is 0 with a valid value on the real IOC, because the Base 7.0.10 library of the `EPICS-env-distribution` 1.5.0 carries the site patch `7.0.10-site03-lsi-udf`; the limitation exists only on a Base 7.0.10 without that patch, where upstream `devLsiSoft.c` does not clear `UDF` after a read from a link. The application does not change; a definition of `UDF` in its database stays with the application session, whose owner deferred it. The owner confirmed this on 2026-12-14. | 2026-12-14 |
| D15 | The 5 ms bound of the check `drain-returns-on-completion-wake` of the record case `stop-enqueue-failed` ends where the record drain closes callback entry, not at the return of the stop. A run of 2026-12-14 showed the stop thread in the `write` of its lifecycle output line to stdout for about 11 ms after the drain had ended; the wake of the drain was not late. The product does not change; the 50 ms check of the same case keeps the return of the stop as its end. The owner decided this on 2026-12-14. | 2026-12-14 |
| D16 | The default byte limit of the queue of an address becomes 16777216; the default count limit stays 1024, and the capacity bound of an octets value stays 1048576. The byte limit is only an account of admitted charges and reserves no storage, and the two generations of each handle already bound what an address can hold. The inventory of the PDU application holds 396 bindings per unit, whose two generations charge 4341152 bytes by the formulas of `docs/snmp-worker-reference.md`; a probe of 246 records on the fixture agent refused none with 16777216 (D7). The owner decided this on 2026-12-15. | 2026-12-15 |
| D17 | The negative controls are redesigned in place of the classification of the outcomes of `tests/rewrite/test_record_controls.py`. Their rows move into one mutation table, `tests/rewrite/mutations/controls.json`, whose rows carry their edits in several files, their phase edits and the products they rebuild, so its form differs from the other tables of that directory, and one Perl runner applies a row, builds the defective library, runs the cell of the row and records one of three outcomes: Killed (the qualifying rule of the former harness holds: the named check failed, or the cell failed for a row without a named check, and its run is admissible; other failures are recorded and not judged), Survived (the named check passed, or the cell passed) or Incomplete (no judgment: a failed build, a cell that cannot be judged, the time bound of the row, a forced cleanup), an Incomplete row running again once alone. The rows whose files a change touches run with that change, and the whole table runs at release readiness. The conversion is checked by a comparison of every row of the table (161 controls) with the definitions of the Python harness, by about ten rows run against the retained full result of 2026-12-10, and by the whole table at the next release readiness; this defers to that run the comparison of all killed sets that the conversion rule of the test framework asks for. It ends the hold of D1. The owner decided this on 2026-12-15. | 2026-12-15 |
| D18 | A batch dispatched to the worker of an address of which no byte has entered the channel when a deadline of one of its requests passes is withdrawn, and the worker keeps running: the frame is taken back from the channel and its frame sequence number with it, the requests past their deadline end with `deadline before send`, and the other requests return to the front of the queue in their order, as the recovery of zero-byte requests at a reap already does. A run of 2026-12-15 on the unchanged product showed a record of a deadline of 11000 ms with `deadline before send` for about 40 s after four such stops within 60 s, with 24 records of a deadline of 1 ms on the same address. The limit of four starts of a worker in 60 s stays. The owner decided this on 2026-12-15. | 2026-12-15 |
| D19 | The waits of a worker in the engine discovery and in the open of an SNMPv3 session are bounded by the earliest deadline of the batch it holds, so that the wait ends at the deadline at the latest and the worker returns to its channel and ends that batch within the grace after the deadline when the unit does not answer; a batch whose remaining time cannot hold the wait ends as an unanswered request would. Runs of 2026-12-15 on the unchanged product, with a session of localized keys (`timeoutMs=2000`, `retries=1`, deadline 11000 ms) and the agent stopped for 120 s, showed the worker stopped about every 12 s and twice no worker for about 26 s, and the restarted worker blocked in `Worker::discoverEngine` within `snmp_sess_synch_response`. An asynchronous open is not made. The owner decided this on 2026-12-15. | 2026-12-15 |
| D20 | The release line is released as `0.2.0`, and later releases go up by the last number (`0.2.1`, `0.2.2`). M7, M8 and M9 move to the Backlog; M11 and M12 move to the Milestone; a unit checks the documents of the line's changes (M13); the release (M14) repeats the device runs of `0.1.0` with the same tools and criteria and states what changed from the `0.1.0` results; a Rocky Linux 8.10 test host is an external gate (G1). The owner decided this on 2026-12-16. | 2026-12-16 |
| D21 | M11 is retired into item 2 of M14: the `0.2.0` entry of `CHANGELOG.md`, with the three changes recorded in M11, is written with the version change of the release, so that the first heading of `CHANGELOG.md` on the candidate is still `0.1.0` (Release Verification 1) and the entry is checked after the change (Release Verification 8). | 2026-12-16 |
| D22 | M12 compares the killed sets of the Python harness and of the runner on one sanitizer build of the same commit, each harness run over the whole table once, in place of the retained results of 2026-12-10, which came from products of an earlier commit. | 2026-12-16 |
| D23 | The pages under `docs/` are revised to the release `0.2.0` as M15, from the survey of 2026-12-18: the items that the code at the tag decides are corrected one page at a time, and the items that need a decision of the owner wait for it. | 2026-12-18 |
| D24 | Of the two procedure pages with subheadings, `configure-procedure.md` is split within M15: its second method and its MIB task become procedure pages of their own, and its list of library names moves to the contract page. `localized-key-procedure.md` stays one page until the rule of the technical-writing skill on the stages of one task is settled. | 2026-12-18 |
| D25 | The command tables of the reference pages are held in one place within M15: `snmp-worker-reference.md` describes the operator and report commands with their limits, and `snmp-rewrite-config.md` keeps the rows of `snmp3Load` and `snmp3ConfigReport` and links to it. The sections on verification inside the reference pages stay where they are. | 2026-12-18 |
| D26 | The proposal for an automated build of the book leaves `docs/`: its content becomes the Backlog unit M16, and `docs/book-automation-proposal.md` is removed from the repository, because the page describes work not done and no page of the book links to it. | 2026-12-18 |
| D27 | The decision record `docs/decisions/snmp-worker-supervision.md` is amended to D18: its sentence on a batch no byte of which was transmitted states the withdrawal, with an `Amended` line of 2026-12-15, the date of D18. The text of D19 stays as decided: `Worker::open` and `Worker::discoverEngine` both take the bound, the only wait of an open for the unit is its engine discovery, and `docs/snmp-native-transport.md` states this. | 2026-12-19 |
| D28 | Of the paths cited as sources, the two paths under a home directory in `docs/legacy-review.md` are replaced by the repository or source and its identity, and the home path of the session in two decision records becomes "this repository". The paths under `work/netsnmp-src` of `docs/legacy-review.md` stay, because the page states how to recreate the directory; the `<local>` lines of the decision records stay, because each states that its directory is outside the repository and gives a SHA256; and `docs/snmp-performance/tools/ORIGINS.json` stays, as the record of the origin and hash of each tool. | 2026-12-19 |
| D29 | The output paths under `work/` in the commands and the output examples of `docs/snmp-native-verification.md` and `docs/snmp-worker-verification.md` stay: they are not cited as evidence, the reader creates them by running the commands, and `work/` is ignored by the repository. | 2026-12-19 |
| D30 | `docs/introduction.md` gets no row for `0.2.0` in its table of qualified products: one sentence under the table points to the entries of the releases in `CHANGELOG.md`, which hold the results, so that a later release changes no row. The limit on SET in the same page states what the release checks set on the laboratory units, one outlet of each unit, and that they set no other object. | 2026-12-19 |
| D31 | Of the values of the pages whose source the survey did not find: the ratio of about 26 of `docs/snmp-performance/module-database-procedure.md` and the 103 ms of `docs/snmp-performance/results.md` have their source in the register `docs/milestone-5dff352.md` at `6f015f8`, and each page states the condition of its value. The rows of `docs/snmp-worker-reference.md` on a fixed I/O scratch of 131072 bytes and a fixed control storage of 262144 bytes with eight frames are removed, because the code holds neither value for such storage. | 2026-12-19 |
| D32 | The heading `Scope` of the pages under `docs/` stays until the skills agree: `markdown-authoring` asks for a `Scope` heading with an `Out of scope` line, and `technical-writing` asks for headings of 3 to 11 words that are not generic. The question is with the owner of the skills, together with the rule on subheadings of D24. | 2026-12-19 |
| D33 | The four names of `docs/SUMMARY.md` that differ from the first heading of their page take that heading: the introduction, the architecture page, the startup configuration reference and the glossary. The other 11 pages already carry one name in both places. | 2026-12-19 |
| D34 | The two defects of the code that the survey of the documents found are Backlog units, and the code of `0.2.0` stays: M17 for the count of lost requests of `run_module_database.py`, and M18 for the size of a result record in the group frame check of `Config.cpp`. | 2026-12-19 |
| D35 | The technical-writing skill settled both open rules on 2026-12-19: a one-word `Scope` heading is an exception to its heading rule, so the pages of D32 stay; and a procedure page of one task whose stages chain may head each stage, while another task or a list of values is split off. `localized-key-procedure.md`, which D24 left whole, is split by that rule: it keeps the stages that create and install the keys, with its Verification section; the rotation of the passphrases, the new keys after an engine ID change, and the scan of the repository for secrets become procedure pages of their own; and its table of where the secret files live moves to `snmp-rewrite-config.md`. | 2026-12-19 |
| D36 | `docs/installation-procedure.md` and `docs/start-ioc-procedure.md` name the prompt of the IOC shell without its text. Release Verification 10 showed `epics> `, the default of the upstream Base, where the pages showed `7.0.10 >`, the prompt of the Base that built the pages; the text of the prompt is not set by this module. | 2026-12-19 |
| D37 | The canonical document of the next line `0.2.1` is not opened with the release `0.2.0`: Release Execution 5 of M14 is not performed, because no work is assigned to that line. M7, M8, M9, M16, M17 and M18 stay in the Backlog of this document, and a new release line opens its document through the release cycle when the owner assigns work to it. The owner decided this on 2026-12-20, and M14 is closed without that step. | 2026-12-20 |
| D38 | The comparison of `0.2.0` with the installed legacy module `snmp-1.1.0.4ja` in numbers is the Backlog unit M19, gated by G2. It has two parts: the numbers already recorded for both modules (Release Verification 7 and the register of the tag `0.1.0`, D8, M2 and M20) are collected in one table without a run, and then both modules are measured again in turn in one session on the two laboratory units with GET only, for the steady state, the start of the IOC and one link cut; it is recorded in this document; and the verdict is a set of comparison criteria that the owner fixes in the plan before the first run, and that no run changes. The owner decided this on 2026-12-20. | 2026-12-20 |
| D39 | Two clauses of the comparison criteria of M19 are revised after its runs. Each compared a longest value of a few runs, so it followed the spread of the unit and of the link and not the module. C7, third clause: in each cut of PDU2, the median interval between new values of the `EngineTime` record of PDU1 in the cut window is not more than 10 percent above the median of that interval in T2 of `0.2.0`; the longest interval is recorded and not judged. C8, second clause: in each cut, the time from the first reply of PDU2 that reaches the relay after the restore to the first line of the `EngineTime` record of PDU2 without an alarm status is not above 1 s. The other clauses of C7 and C8 stand. For these two clauses only, this decision revises the rule of D38 that no run changes the criteria. The marks by the wording of the plan stay in the Verification Results beside the marks by this decision. The owner decided this on 2026-12-21, after T5 and T6. | 2026-12-21 |
| D40 | The programs of the session that M19 used and that the repository does not hold are added to `docs/snmp-performance/tools` as a work unit of their own, after the run of M19 with the moved cable: a switch of `udp_relay.pl` that stops the forwarding of requests, the time from the start of the IOC to the first valid value of every input record, the time from the restore of a link and from the first reply of the unit to the first valid value, and the number of records in alarm in a time window. Until then they stay outside the repository, and the Verification Results of M19 name them as programs of the session. The owner decided this on 2026-12-21. | 2026-12-21 |
| D41 | The difference that M17 found between the metric `Lost requests` of `docs/snmp-performance/test-reference.md` (a request that ended in a timeout or send failure) and the term `lost` of the same page (a processing of a record with status `COMM`, other than an unsent record) is the Backlog unit M20. M17 keeps the term `lost` for the count of `run_module_database.py`. | 2026-12-22 |
| D42 | The defect that the plan review of M20 found in `device_sweep`, a pass that does not end when the unit refuses the authentication, is the Backlog unit M21 and is not corrected in M20. | 2026-12-22 |
| D43 | The module sends a GET again at once when its reply arrives and cannot be parsed, in place of the wait for the timeout of the request. It does so once for a request and never for a SET. The module does not decrypt such a reply itself with a corrected engine time, because that would place a part of the SNMPv3 security processing of Net-SNMP in the module. The work is the Backlog unit M22 and is no part of M19, which compares the released `0.2.0`. | 2026-12-23 |
| D44 | The wait for the timeout after a reply to the read at the open of a session, found in cut 6 of T7 of M19, is a defect of the module and becomes the Backlog unit M23. The causes of the late recovery that T7 showed are recorded in M19. The delivery of the values of a subscription after its last reply stays as it is. | 2026-12-23 |
| D45 | A session that is kept when the deadline of a GET passes is the Backlog unit M24 and is Deferred: the measured gain is about 0.03 s for a deadline, and the change has to stop the library from repeating a request after its deadline. M23 leaves it out. | 2026-12-23 |
| D46 | C8 of M19 is not closed as not met; the module is changed until the clause of D39 holds, and the limit of 1 s stays. The values of a subscription are given to its records as each reply arrives, which revises the last sentence of D44. After a silence of a unit the smallest request of a subscription leaves first; this is an exception from the closed decision of 2026-12-21 on the dispatch order (`docs/CLOSED_DOORS.md`), which stands for a unit that answers. Both are the Backlog unit M25. The session that is kept at the deadline of a GET, which D45 deferred, is taken up again as M24: M22 has since added the means to stop the library from repeating an ended GET, which was one of the reasons against it. The owner decided this on 2026-12-24 (2026-12-23 PST). | 2026-12-24 |
| D47 | In T8 of M19 each `EngineTime` record has a subscription of its own with the period of 1 s, in place of the subscription it shared with 67 other records in T2 to T7. The rules of M25 bring the smallest request of a subscription first, and with the shared subscription `EngineTime` was not in it but in a request of 32 values, whose reply takes about 0.7 s and can take more than 1 s. The limit of 1 s and the way it is measured are unchanged. The owner decided this on 2026-12-24 (2026-12-23 PST), after the first cut of T8 with the shared subscription, which took 3.26 s. | 2026-12-24 |
| D48 | M19, M24 and M25 are opened again, so that nothing in their Closure Evidence stays not proven by a run. A read of PDU1 on 2026-12-24 with requests of at most 4 objects and the shared subscription of T7 showed that smaller requests do not bring `EngineTime` within 1 s: its round has 17 requests, a request of 4 outlet objects takes 121 ms (median), and the reply with `EngineTime` came 2.27 s (median, 1.69 s at least) after the start of a round, because the unit spends its time for each object. The module therefore gets a mark of the record link, `first`, that puts a record at the front of its round and into the first request after a silence. T9 of M19 repeats the six cuts of PDU1 with the shared subscription of T7 and this mark, and runs the legacy module in the same session. The limit of 1 s stays. The owner decided this on 2026-12-24. | 2026-12-24 |
| D49 | What the Closure Evidence of M17, M18, M21, M22 and M23 names as not proven by a run is run, although each run lies outside the Scope of its unit; the results are added to the Closure Evidence of the units, which stay Complete, except M17. M17 is opened again: `run_module_database.py` keeps the record state of a pass that ends the run as invalid, so that the count of unsent records by `classify()` is shown by the tool as shipped. For M21 the owner agreed to requests with a wrong authentication key to PDU2 and then to PDU1, and asked for a way to make the same test on PDU2; the requests with an unknown user and with a wrong privacy key to PDU2 were sent to look for one. The owner decided this on 2026-12-25. | 2026-12-25 |
| D50 | M26 holds every part of its Scope that D40 does not name: the switch of the relay that delays replies, the switch that damages them, the measure of the replies that carry a record, and the time to the last of all input records. The programs of the session that are in Python are written again in Perl. The programs of the comparison with the legacy module are kept in the repository, without the file `ver3.txt` and without any other credential file. The new tools are `start_times.pl`, `return_times.pl` and `reply_intervals.pl`, the number of records in alarm in a window is an option of `link_check.pl`, and the test of the tools is under `tests/performance/`. The programs of the comparison are `compare_hold.bash`, which holds one IOC once, and `compare_judge.bash`, which judges a cut, a start or a steady run. The owner decided this on 2026-12-25. | 2026-12-25 |
| D51 | The copy of the fixture proxy that the Closure Evidence of M22 and of M23 names, which damages the PDU of a reply of SNMPv1 or SNMPv2c, gets a tracked form in a unit of its own, M27 in the Backlog; M26 keeps its Scope and closes without it. In M26 the table of changed copies gets rows until every check of `tests/performance/test_tools.bash` is named by a row. | 2026-12-26 |
| D52 | The documentation book is built by GitHub Actions and published on GitHub Pages at a push to `master` that changes `docs`, `book.toml`, `tests/book` or the workflow, as `.github/workflows/docs.yml` does. The checker of the internal links and anchors is a tracked Perl program of the repository that the workflow runs. | 2026-12-26 |

### Assignment History

| Work Identity | From Canonical | To Canonical | Target Commit | Authority Moved At |
| --- | --- | --- | --- | --- |
| 0.2.0 / M7 | 0.2.0, `docs/milestone-0.2.0.md` Milestone, master | 0.2.0, `docs/milestone-0.2.0.md` Backlog, master | this synchronization commit | this synchronization commit |
| 0.2.0 / M8 | 0.2.0, `docs/milestone-0.2.0.md` Milestone, master | 0.2.0, `docs/milestone-0.2.0.md` Backlog, master | this synchronization commit | this synchronization commit |
| 0.2.0 / M9 | 0.2.0, `docs/milestone-0.2.0.md` Milestone, master | 0.2.0, `docs/milestone-0.2.0.md` Backlog, master | this synchronization commit | this synchronization commit |
| 0.2.0 / M11 | 0.2.0, `docs/milestone-0.2.0.md` Backlog, master | 0.2.0, `docs/milestone-0.2.0.md` Milestone, master | this synchronization commit | this synchronization commit |
| 0.2.0 / M12 | 0.2.0, `docs/milestone-0.2.0.md` Backlog, master | 0.2.0, `docs/milestone-0.2.0.md` Milestone, master | this synchronization commit | this synchronization commit |

### Milestone Details

#### M1 - UDF of the compatibility serial-number record

Origin: 0.2.0 / M9
Identity History: M9 -> M1 (rows numbered from the smallest work to the largest, 2026-12-11)
GitHub Issue: none
Status: Complete

##### Summary

In the APC application, which lives in a repository of its own (qualified commits `96fa207` and `3314b1e`, `docs/introduction.md`), the compatibility serial-number `lsi` record keeps `UDF=1` with a valid value, an inherited time stamp and no alarm on a Base 7.0.10 without the site patch `7.0.10-site03-lsi-udf` of EPICS-env: upstream `devLsiSoft.c` does not clear `UDF` after a read from a link. The Base of the `EPICS-env-distribution` 1.5.0 carries that patch, and on it the record reads `UDF=0` (D14). The limitation accepted for the GET-only application in `docs/snmp-rewrite-contract.md` holds for a Base without the patch.

##### Scope

- Decided by D14: the application does not change; the limitation is documented as a property of a Base without the site patch.

Out of scope: the UDF rules of the module device support, which the observed limitation does not concern.

##### Completion Criteria

- The record reads `UDF=0` with a valid value on the real IOC, or a dated decision keeps the limitation. Met by the observation of D14.

##### Dependencies And Decisions

- D9 places this work here, as a known limit that D8 takes up. D14 (2026-12-14) retires the row; its scope was the decision that D14 records.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. None; the row is retired by D14 and no implementation follows.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | The real IOC and worker with the APC application against the fixture agent; read the `UDF` field of the record | Linux host, ordinary product | By the decision: `UDF=0`, or the documented limitation |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Linux host, ordinary product | Waived by D14 | Closure Evidence |

##### Closure Evidence

- Decision D14, 2026-12-14: M1 is retired and T1 is waived, because the observations below show `UDF=0` on the real IOC and the cause.
- The pdu application session reported on 2026-12-13 that `UDF` read 0 on all 64 `lsi` records of each of two real units, on the `EPICS-env-distribution` 1.5.0 Debian 13 Base 7.0.10 tree (a report of that session, 2026-12-13).
- A soft IOC run on the same tree on 2026-12-13: a `Soft Channel` `lsi` with `INP` of another `lsi` `.VAL$` read `UDF` 1 before and 0 after the read, as a `stringin` control did (`work/tmp/lsi-udf/`).
- The disassembly of `read_string` in `libdbRecStd.so` of that tree (2026-12-14) shows a `LEN` test, a `dbLinkIsConstant` call on `INP` and a zero store at the offset of `udf`; the offsets (`udf` 0x24c, `len` 0x2c4, `inp` 0x2d0) equal `offsetof` of the `lsiRecord.h` of the same tree (`work/tmp/lsi-udf/off.c`). The upstream `devLsiSoft.c` has none of these.
- Not established: the Base of the first observation of `UDF=1` is not recorded; `docs/introduction.md` names only "EPICS Base 7.0.10" for the qualified application. The site patch was committed to EPICS-env on 2026-10-27.

#### M2 - Drain bound failure of the cell ctl-d7-controls

Origin: 0.2.0 / M8
Identity History: M8 -> M2 (rows numbered from the smallest work to the largest, 2026-12-11)
GitHub Issue: none
Status: Complete

##### Summary

One run of the Debian 13 matrix of the release `0.1.0` failed the cell `ctl-d7-controls` once: a drain waited 11053 us against a bound of 5000 us. The failure was not reproduced in 40 further runs of that case or in the next complete run of the matrix. The local evidence is in `work/m11-evidence/item4b`. Repeated under a load of 20 busy processes on 2026-12-14, the case failed the same check three times (10392, 11235 and 11161 us), and the third failure showed where the time went: after the drain had closed callback entry, the stop thread was in the `write` of its lifecycle output line to stdout. The check measured to the return of the stop and so included that output.

##### Scope

- Decided by D15: the 5 ms interval of the check ends where the drain closes callback entry; the test program reports that point, both judges of the case read it, and `docs/snmp-worker-reference.md` states the two intervals. The product does not change.

Out of scope: the classification of control outcomes (M4); the lifecycle output of the stop and the lock it is written under.

##### Completion Criteria

- The cause is shown by a run and corrected, or a dated decision records how the failure is treated.

##### Dependencies And Decisions

- D9 places this work here, as a known limit that D8 takes up. D15 (2026-12-14) decides its scope; the row left Open for In progress on 2026-12-14.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-14
Implementation Authorization: 2026-12-14
Superseded Plan Artifacts: none

1. `tests/rewrite/RecordTest.cpp`: the watcher of the case samples the last completion, the exit of the last callback and the close of callback entry, and the event reports `last_completion_to_drain_end_us` with the three spans to the return of the stop. Closed by T1.
2. `tests/rewrite/records.pl` and `tests/rewrite/test_records.py`: the check `drain-returns-on-completion-wake` reads `last_completion_to_drain_end_us` with the bound of 5000 us unchanged; the 50 ms check is unchanged. Closed by T1 and T2.
3. `docs/snmp-worker-reference.md`: the sentence on the case states the two intervals and what lies outside the first. Closed by a second-person review.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | `tests/rewrite/test_records.bash --case stop-enqueue-failed --products <products of the sanitizer build> --sanitizers --output <new directory>`, one run | Linux host, sanitizer products | Every check of the case passes, with `drain-returns-on-completion-wake` among them |
| T2 | Negative-control harness | `python3 tests/rewrite/test_record_controls.py --build-receipt <sanitizer-build.json of the sanitizer build> --d7-controls drain-ignores-wake --output <new directory>`, one run | Linux host, sanitizer products | The unchanged product passes the case, and the product with the control fails `drain-returns-on-completion-wake` |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-14T23:11Z | Debian 13 host, sanitizer products built from the working tree | Passed: 20 checks passed and none failed; the late mode reported 0 us to the close of entry and 6 us to the return of the stop | `work/m2-drain/try-6/`, `work/m2-drain/try-6.sha256` |
| T2 | 2026-12-14T22:21Z | Debian 13 host, sanitizer products built from the working tree | Passed: the unchanged product passed the case; the product with the control failed `records-late:return`, `drain-returns-on-completion-wake`, `release-after-stop-bound-completes-every-record-once` and `retained-records-finalized-once-at-cleanup`, the set that `tests/rewrite/README.md` names. The run preceded an edit of comments and of the document sentence; no executed line changed after it | `work/m2-drain/mut-5/` |

##### Closure Evidence

- Decision D15, 2026-12-14.
- The cause, by runs of 2026-12-14 with a test program that carried added measurements (not committed) under a load of 20 busy processes: run 12 of the first series failed with 10392 us (`work/m2-drain/loop.txt`); run 64 of the second failed with 11235 us, of which the stop thread spent 0 us on a CPU and 27 us waiting for one (`work/m2-drain/loop2.txt`); run 184 of the third failed with 11161 us, all of it after the close of callback entry, with the stop thread in `write` on stdout for 37 bytes and a call stack of `Runtime::stop`, `Runtime::trace`, `printf`, `write` (`work/m2-drain/loop3.txt`, `work/m2-drain/stack-184/`).
- Not established: why a `write` of 37 bytes to a file took about 10 ms, and where the first two failures waited (their call stacks were not taken). The same watcher thread samples both ends of the new interval every 100 us, so a watcher that runs late can report 0 us for a real delay; the control of T2 delays the drain by 1 s, and a delay near 5 ms was not tried. The repetition under load was not run on the changed check.
- Landing: commit `f3d71c7` was observed on `origin/master` at 2026-12-15T01:13Z after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both).

#### M3 - Default limits of the queue of an address

Origin: 0.2.0 / M7
Identity History: M7 -> M3 (rows numbered from the smallest work to the largest, 2026-12-11)
GitHub Issue: none
Status: Complete

##### Summary

Until D16 the queue of an address held 1024 requests and 1048576 bytes unless `snmp3QueueLimit` set others, and its limits must cover two generations of each record handle (`docs/snmp-rewrite-config.md`). In the checks of the release `0.1.0` the 164 input records of one unit exceeded the default bytes while the unit did not answer, and records of a subscription then showed `request not admitted`; with a limit of 16777216 bytes for the address they showed `no reply` (D7). The inventory of that application holds 396 bindings per unit on 2026-12-15.

##### Scope

- Decided by D16: the default byte limit of an address becomes 16777216; the documents and the checks that state the default follow it.

Out of scope: the wait of the worker in the session discovery (M6); the default count limit and the capacity bound of an octets value; the `request not admitted` that subscription records show when the IOC exits.

##### Completion Criteria

- A dated decision fixes the behavior, and the product or `docs/snmp-rewrite-config.md` follows it, shown by a check on the real path when the product changes.

##### Dependencies And Decisions

- D9 places this work here, as a known limit that D8 takes up. D16 (2026-12-15) decides its scope; the row left Open for Not started on 2026-12-15.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-15
Implementation Authorization: 2026-12-15
Superseded Plan Artifacts: none

1. `snmp3App/src/Ipc.h`, `snmp3App/src/Scheduler.h`: a default queue byte limit of its own, 16777216, used where a queue starts; `DefaultBytes` keeps bounding the capacity of an octets value (`snmp3App/src/Ipc.cpp`).
2. The tests that state or derive the default byte limit (`tests/rewrite/IpcTest.cpp`, `RecordTest.cpp`, `SchedulerTest.cpp`, `QualificationTest.cpp` and the scripts that read `byteLimit=`) follow the new default where they mean the queue default. Closed by T2.
3. `docs/snmp-worker-reference.md` (the default, the examples at the default limit) and the other pages that state the queue default (`docs/snmp-rewrite-config.md`, `docs/snmp-rewrite-contract.md`, `docs/snmp-record-behavior.md`) state 16777216. Closed by a second-person review.
4. Run T1 and T2.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | The real IOC and worker against the fixture agent, stopped, with records whose two generations charge more than 1048576 and less than 16777216 bytes, and no `snmp3QueueLimit` | Linux host, ordinary product | While the agent is stopped the records show `no reply` and none shows `request not admitted`; `snmp3RuntimeReport` shows `byteLimit=16777216` |
| T2 | Unit and cell | The tests changed by item 2, on the real products | Linux host, ordinary and sanitizer products | Every check passes |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-15T03:47Z | Debian 13 host, ordinary product of the working tree | Passed: 300 passive integer records of one session were processed while the fixture agent was stopped; with no `snmp3QueueLimit` the queue held 300 requests and 1557600 bytes under `byteLimit=16777216`, and after their deadline of 3000 ms all 300 showed `no reply` and none `request not admitted`. A control with `snmp3QueueLimit` of 1048576 bytes held 201 requests and 1043592 bytes, and 99 records showed `request not admitted` | `work/m3-t1/default-2/`, `work/m3-t1/control-2/`, `work/m3-t1/run.bash` |
| T2 | 2026-12-15T03:43Z | Debian 13 host, ordinary products and sanitizer products built from the working tree | Passed: `snmp3IpcTest` passed its 558 checks on both products; the record cases `edges` and `accounting` passed on both products, the maximum payload check still refusing its third GET for its bytes under an explicit limit of 1048576; `test_r5_operator.bash` passed with `countLimit=1024 byteLimit=16777216` | `work/m3-t1/ipc.txt`, `work/m3-t1/ipc-san.txt`, `work/m3-t1/rec-edges/`, `work/m3-t1/rec-edges-san/`, `work/m3-t1/rec-accounting/`, `work/m3-t1/rec-accounting-san/`, `work/m3-t1/operator/` |

##### Closure Evidence

- T1 and T2 passed on 2026-12-15 (Verification Results). A first T1 run of periodic records with a deadline of 20000 ms (`work/m3-t1/default/`, `work/m3-t1/control/`) refused none under the new default and 109 under the control, but most records were still waiting at the read, so it did not show the expected `no reply`; the passive design above replaced it.
- Not run: the complete test matrix. The tests that state or derive the default byte limit were found by a search of the sources; a cell that depends on the former default without naming it would not be found that way.
- Landing: commit `648a9e5` was observed on `origin/master` at 2026-12-15T09:18Z after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both).

#### M4 - Negative-control harness outcome classification

Origin: 0.2.0 / M1
Identity History: M1 -> M4 (rows numbered from the smallest work to the largest, 2026-12-11)
GitHub Issue: none
Status: Complete

##### Summary

`tests/rewrite/test_record_controls.py` qualifies a control only when its reference passes and the defective run fails without aborting. Forced-cleanup, child-bound, stop-queued and missing-event outcomes are classified by code reading only. The retained scope and observations are in the [prior register](https://github.com/jeonghanlee/snmp3/blob/ba6c558a1118c792e769aed79ded7581538c3888/docs/milestone-6f015f8.md#m1---negative-control-harness-outcome-classification).

##### Scope

- Decided by D17: the controls move into `tests/rewrite/mutations/controls.json` and run through one Perl runner with the outcomes Killed, Survived and Incomplete. The former items of this row map onto it: a forced cleanup and the time bound of a row give Incomplete for that row alone; the outcomes reduce to three; the result of a row records the names and messages of its failed checks.
- The test matrix (`tests/rewrite/run_matrix.py`) runs the new runner in place of `test_record_controls.py`.

Out of scope: product changes; the stop-queued wait rule in `docs/snmp-worker-supervision.md`; check names for the 47 component, qualification and lifecycle controls, which have none, so those rows are judged by the exit status of their cell as before.

##### Completion Criteria

- The table and the runner replace the Python harness in the test matrix, and T1 and T2 pass. The run of the whole table and the removal of the Python harness belong to the release readiness (M12).

##### Dependencies And Decisions

- D9 places this work here with its status Open. D1 kept it outside the gate of `0.1.0` with the hold of 2026-10-04. D17 (2026-12-15) ends that hold and decides the scope; the row left Open for Not started on 2026-12-15. The whole-table run and the removal of the Python harness moved to M12 on 2026-12-15. The plan was revised on 2026-12-15 so that the runner makes its copies itself in the form of `build-mutants.py`, and accepted again that day.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-15
Implementation Authorization: 2026-12-15
Superseded Plan Artifacts: none

1. `tests/rewrite/mutations/controls.json`: one row per control of `test_record_controls.py` (161: 8 base, 140 d7 with dtype, support, wake and repeat, 6 shutdown, 7 startup) with its id, group, cell kind, cell and mode, named check or none, and its edits in order with their files, extracted once from the Python definitions. The qualifying rules of a group (the must-pass checks of repeated detach, the completion of dtype and support, the phase records of shutdown and startup, the stop event, the loaded defective library) move into the runner. Closed by T1.
2. `tests/rewrite/controls.pl` (Perl, core modules): for each selected row, a reference run of the unchanged products per cell first; then the edited copy of the source, made with the guards and the `mutation.json` record of `scripts/build-mutants.py` of the test framework (`old` found exactly once, the copy differing from the source, `original_sha256` and `mutated_sha256`) without calling that script, so that the repository alone runs it; the defective library built with the compiler arguments of the sanitizer build receipt, the cell runner of the row, its `results.json` read, and one result file per row with the outcome, the failed checks and their messages, the exit status and the SHA-256 of the built source. A time bound per row; an Incomplete row runs again once alone. Closed by T2.
3. Selection: by row identifiers, by the files a change touches, or the whole table.
4. `tests/rewrite/run_matrix.py` and `tests/rewrite/README.md` (the section on real-path negative controls) follow the new runner. Closed by a second-person review.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Table | Compare every row of `controls.json` with the control definitions of `test_record_controls.py` by a script that reads both | Repository | Every row equals its definition: group, kind, cell, mode, named check, expected line, products, and the edited text of every file and phase |
| T2 | Negative-control runner | About eleven rows on identified sanitizer products: one per cell kind (record, component, qualification, lifecycle), one with edits in several files, one of each generated group (repeated detach, wake), one whose named check the edit cannot reach, one whose edit cannot build, and one whose run the former rules would not admit although it is neither a build failure nor Survived (a cell that ends with status 2) | Linux host, sanitizer products | The first rows are Killed as in the retained results of 2026-12-10 (`work/m11-evidence/item4b/matrix-debian-3/c-*`); the unreachable row is Survived; the unbuildable row and the inadmissible row are Incomplete |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-15T09:58Z | Repository | Passed: the 161 rows equal the 161 definitions in fields and in the edited text of every file, the two startup phase overrides included; a control copy of the table with two rows altered failed on exactly those two rows | `work/m4/t1.txt`, `work/m4/t1-control.txt`, `work/m4/compare.py`, `work/m4/extract.py`, `work/m4/t1.sha256` |
| T2 | 2026-12-15T10:21Z | Debian 13 host, sanitizer products built from the working tree | Passed: of the eleven rows, the eight table rows (record with a named check, component, qualification, lifecycle, edits in two files, repeated detach, wake with the worker rebuilt, wake on a record) were Killed, each a qualifying control of the retained results with the same failed checks; the unreachable row was Survived; the unbuildable row and the row whose cell ended with status 2 were Incomplete after their second run. Four further runs took the base, shutdown and startup paths (`precision`, `nonisolated-late-entry`, `startup-ownerless-accepted` in both phases): all Killed, all qualifying in the retained results, the thread phase with its own edit | `work/m4/t2/`, `work/m4/t2b/`, `work/m4/t2-table.json`, `work/m4/t2.sha256` |

##### Closure Evidence

- T1 and T2 passed on 2026-12-15 (Verification Results).
- The runner holds the admission rules of every group of the former harness, the phase records of shutdown and startup included, and is 644 lines, more than the 300 to 400 lines first estimated.
- Not run: the test matrix with the new runner. `tests/rewrite/run_matrix.py` was changed and compiled; its control cells were not run.
- Landing: commit `aac8d6e` was observed on `origin/master` at 2026-12-15T17:52Z after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both).

#### M5 - Worker stop by a deadline before the send

Origin: 0.2.0 / M5
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

A request that was dispatched to the worker of its address and of which no byte has left when its deadline passes stops that worker at once (`Scheduler::expire` in `snmp3App/src/Scheduler.cpp`, and the batch not yet sent in `Supervisor.cpp`); a request that was sent gets a grace of 1 s. A worker is started at most four times in 60 s per address (`attempts` in `Supervisor.cpp`). Four such requests within 60 s therefore leave the address without a worker until the 60 s have passed, and every record of that address then ends with `deadline before send`. Observed on 2026-12-08 in the checks of the [record message work of `0.1.0`](https://github.com/jeonghanlee/snmp3/blob/2382babcde862d1d6b7a85514911d6244a1ed7e2/docs/milestone-0.1.0.md#m27---record-message-of-a-unit-that-does-not-answer) with 24 input records of a deadline of 1 ms on a fixture agent (the paragraph on the forms of its scenario there; `work/m27-evidence/series` and `probe`), on the unchanged product as on the changed one; with a deadline of 50 ms behind a proxy that delays the responses, one such stop occurred in 3 of 10 IOCs (`work/m27-evidence/series3`). The record behavior document does not state the limit of four starts.

##### Scope

- Decided by D18: a dispatched batch of which no byte has entered the channel at a deadline is withdrawn without a stop of the worker.
- A check of the recovery cell that reaches the case on the real path and fails on the unchanged product, a negative-control row for the rule, and the text of `docs/snmp-record-behavior.md` on the deadline before the send and the limit of worker starts.

Out of scope: the grace of a sent request, the deadline budget, the limit of four starts in 60 s, and the record messages of a unit that does not answer.

##### Completion Criteria

- With records whose deadline passes between dispatch and send, the other records of the address keep being read, shown by a check that fails on the present product; or a dated decision keeps the behavior and `docs/snmp-record-behavior.md` states it.

##### Dependencies And Decisions

- D9 places this work here with its status Open. D18 (2026-12-15) decides its scope; the row left Open for Not started on 2026-12-15.
- Read on 2026-12-15: the channel holds one outgoing frame and counts its bytes sent (`snmp3App/src/Ipc.h`, `Ipc.cpp`); the worker accepts a frame only with the next frame sequence number and a batch only with a batch number above its last one (`snmp3App/native/WorkerMain.cpp`), so the sequence number of a withdrawn frame is taken back and a skipped batch number is accepted; `Scheduler::reaped` already returns zero-byte requests to the queue in their order. That the withdrawal leaves the worker and its channel consistent is checked by T1 and T2, not by reading.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-15
Implementation Authorization: 2026-12-15
Superseded Plan Artifacts: none

1. `snmp3App/src/Ipc.h`, `Ipc.cpp`: a channel operation that drops the outgoing frame when none of its bytes has been sent.
2. `snmp3App/src/Scheduler.cpp`, `Scheduler.h`: an operation that withdraws the active batch of an address: the members past their deadline are selected Deadline and retired, the others return to the front of the queue in their order as `reaped` does, and the batch is cleared.
3. `snmp3App/src/Supervisor.cpp`: where a batch with no byte sent meets a deadline (the present containment with Deadline), drop the frame, take back its frame sequence number, withdraw the batch, record a supervision event and keep the worker.
4. `tests/rewrite/test_recovery.bash`, `recovery.pl`: a scenario `unsent` with 24 inputs of a deadline of 1 ms processing every 0.5 s and 24 inputs of a deadline of 11000 ms read in every sample, on one address of a fixture agent that keeps answering; its checks: the inputs of the long deadline are without alarm in every sample, the inputs of the short deadline show `deadline before send`, and the address keeps one worker. Closed by T1 and T2.
5. `tests/rewrite/mutations/controls.json` and `tests/rewrite/control-groups.json`: a row that restores the stop at the deadline, with the scenario's check as its named check; `controls.pl` runs a recovery cell for it, and the recovery judge judges the scenarios a run selects. Closed by T3.
6. `docs/snmp-record-behavior.md` (the withdrawal of a batch that has not left, and the limit of four worker starts in 60 s), `docs/snmp-worker-supervision.md` (the rule of a batch no byte of which was transmitted) and the comment of `Scheduler::expire`. Closed by a second-person review.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | The scenario of item 4 on the unchanged product (`HEAD` before the change), then on the changed product | Linux host, ordinary product | Unchanged: the check of the long record fails, as observed on 2026-12-15 (`work/m5/before/`); changed: every check of the scenario passes |
| T2 | Fixture and unit | On the changed products: the scheduler unit test, the whole qualification cell and the record cases `deadline-queue`, `near-deadline` and `wake-loop`, each on the ordinary and the sanitizer products, and the whole recovery cell on the ordinary products | Linux host, ordinary and sanitizer products | Every check passes |
| T3 | Negative-control runner | The row of item 5 through `controls.pl` | Linux host, sanitizer products | Killed |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-15T19:09Z | Debian 13 host, ordinary products of `HEAD` and then of the working tree | Passed: the scenario `unsent` on the unchanged products failed `unsent-long-read` (`INVALID [deadline before send]`) and `unsent-one-worker` (`launches=8`); on the changed products its three checks passed (`launches=1`, 64 samples) | `work/m5/t1-before.txt`, `work/m5/t1-before/`, `work/m5/t1-after.txt`, `work/m5/t1-after/` |
| T2 | 2026-12-15T19:27Z | Debian 13 host, ordinary products and sanitizer products built from the working tree | Passed: the scheduler unit test (2117 checks), the whole qualification cell and the record cases `deadline-queue`, `near-deadline` and `wake-loop` on both products; the whole recovery cell (13 scenarios) on the ordinary products | `work/m5/t2.txt`, `work/m5/t2/`, `work/m5/t2.bash`, `work/m5/t2.sha256` |
| T3 | 2026-12-15T19:18Z | Debian 13 host, sanitizer products built from the working tree | Passed: `unsent-batch-contained` was Killed, failing `unsent:v2c:unsent-long-read` and `unsent:v2c:unsent-one-worker`; its reference, the scenario on the changed sanitizer products, passed all three checks | `work/m5/t3b/` |

##### Closure Evidence

- T1, T2 and T3 passed on 2026-12-15 (Verification Results). The plan was widened that day, with the owner's acceptance, in T2 (the qualification cell, the scheduler test and `wake-loop`), in item 5 (a recovery kind of the runner and a judge of the selected scenarios) and in item 6 (the supervision document and the comment).
- Not established: how often the changed product withdrew a batch in T1; the supervision event of a withdrawal is not printed by the IOC. The same load stopped the worker seven times on the unchanged product, and the changed product kept one worker.
- The first run of T3 (`work/m5/t3/`) was Incomplete: the recovery cell starts its IOC under `stdbuf`, ahead of the ASan runtime, and the runner now gives that cell `verify_asan_link_order=0`. The recovery cell has no sanitizer mode of its own; T2 ran it on the ordinary products.
- Landing: commit `e0781a6` was observed on `origin/master` at 2026-12-15T19:46Z after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both).

#### M6 - Worker wait in the session discovery beyond the request deadline

Origin: 0.2.0 / M6
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

While a unit does not answer, the worker of its address opens the SNMPv3 session again and waits in the engine discovery and the open (`batch` in `snmp3App/native/WorkerMain.cpp`, the comment "Open may block in discovery"), each up to `timeoutMs x (retries + 1)` of the profile. With the profile of the units (`timeoutMs=2000`, `retries=1`), on the link cut of [Release Verification 6 of `0.1.0`](https://github.com/jeonghanlee/snmp3/blob/2382babcde862d1d6b7a85514911d6244a1ed7e2/docs/milestone-0.1.0.md#m11---release-010), requests of the address reached their deadline of 11000 ms while the worker waited. A worker that has not retired a request sent to it 1 s after its deadline is stopped (`Scheduler::expire` in `snmp3App/src/Scheduler.cpp`), and a worker is started at most four times in 60 s per address (`snmp3App/src/Supervisor.cpp`), so the address can stay without a worker for the rest of the 60 s; the message IDs of the relay log, whose base changes four times and then pauses for about 35 s, suggest this happened (D6). M5 holds the same limit of starts for another cause of a stop. With the queue limits of D7 the records show `no reply` in that time (the same verification); the wait, the stops and the limit are not changed.

##### Scope

- Decided by D19: the engine discovery and the open of a session are bounded by the earliest deadline of the batch the worker holds.
- A check of the recovery cell that reaches the case on the real path and fails on the unchanged product, the qualification case `discovery-expiry` changed to the bounded wait and shown failing on the unchanged product, and the text of the documents that state the wait.

Out of scope: the record messages of a unit that does not answer, the queue limits of D7, the restart interval of the session, an asynchronous open, and the limit of four worker starts in 60 s.

##### Completion Criteria

- With a stopped agent and an SNMPv3 endpoint whose discovery and open take longer than the deadline of its requests, the address is not left without a worker by the stops that follow from the wait, shown by a check that fails on the present product; or a dated decision keeps the behavior and `docs/snmp-record-behavior.md` states it.

##### Dependencies And Decisions

- D9 places this work here with its status Open. D6 makes it a unit of its own; D19 (2026-12-15) decides its scope, and the row left Open for Not started on 2026-12-15. M5 is complete and does not touch this path, which concerns sent requests.
- Shown by runs of 2026-12-15 (`work/m6/before/`, `work/m6/stacks/`): with the agent stopped, the first worker waited in `Service::poll`, and every restarted worker waited in `Worker::discoverEngine`, which a profile with `keyEngineId` calls before it opens a session (`snmp3App/native/WorkerMain.cpp`), inside the synchronous `snmp_sess_synch_response` of Net-SNMP; the worker was stopped about every 12 s (deadline and grace) and the address had no worker twice for about 26 s.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-15
Implementation Authorization: 2026-12-15
Superseded Plan Artifacts: none

1. `snmp3App/native/WorkerMain.cpp`, `Worker.cpp`, `Worker.h`, `NativeInternal.h`, `Native.cpp`: the batch passes the time left to its earliest deadline to the engine discovery, alone or inside the open; its timeout and retries are reduced so that the wait ends within that time, and a discovery with less than 10 ms left ends as an unanswered request without asking. An open that does not wait for the unit is not bounded. The profile values stay the upper bound.
2. `tests/rewrite/test_recovery.bash`, `recovery.pl`: a scenario with a session of localized keys (`timeoutMs=2000`, `retries=1`, deadline 11000 ms) and the agent stopped for 120 s; its checks: the address has a worker in every sample of the loss, its worker started once, the inputs show `no reply` in the loss and are normal after the return. Closed by T1 and T2.
3. `tests/rewrite/QualificationTest.cpp`: the case `discovery-expiry`, which required the worker still blocked in the discovery after the deadline, requires instead that the worker retires the expired batch itself and is not contained. Closed by T2 and T3.
4. `tests/rewrite/mutations/controls.json`, `control-groups.json`, `controls.pl`: a row that removes the bound at its call site, with `discovery-before-normal` required; the runner copies the shared libraries it does not rebuild into the defective product directory. Closed by T4.
5. The documents that state the wait of the discovery and the open (`docs/snmp-worker-supervision.md`, `docs/snmp-record-behavior.md`, found by a search when the change is made). Closed by a second-person review.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | The scenario of item 2 on the unchanged product, then on the changed product | Linux host, ordinary product | Unchanged: the worker checks fail, as observed on 2026-12-15 (`work/m6/before/`); changed: every check of the scenario passes |
| T2 | Fixture and unit | On the changed products: the native tests, the whole qualification cell and the record cases that use deadlines, each on the ordinary and the sanitizer products, and the whole recovery cell on the ordinary products | Linux host, ordinary and sanitizer products | Every check passes |
| T3 | Fixture (unfixed code) | The qualification case `discovery-expiry` of item 3 on the products of `HEAD` before the change, three runs | Linux host, ordinary products | Every run fails the check `bounded discovery contained the worker` |
| T4 | Negative-control runner | The row of item 4 and a row of the same edit on `discovery-expiry` through `controls.pl`, in an output directory whose name sorts after the product directory; the sample rows of M4 / T2 again with the changed runner | Linux host, sanitizer products | The two rows Killed on the checks written before the run; the sample rows as in M4 / T2 |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-15T21:25Z | Debian 13 host, ordinary products of `HEAD` and then of the working tree | Passed: the scenario `discovery` on the unchanged products failed `discovery-worker-present` (1 of 10 samples without a worker) and `discovery-one-start` (`launches=10`); on the changed products all five checks passed, in the whole recovery cell of T2 | `work/m6/t1-before.txt`, `work/m6/t1-before/`, `work/m6/t2b/recovery/` |
| T2 | 2026-12-15T21:36Z | Debian 13 host, ordinary products and sanitizer products built from the working tree | Passed: the native adapter cell and the record cases `deadline-queue`, `near-deadline` and `wake-loop` on both products and the whole recovery cell (14 scenarios) on the ordinary products (`work/m6/t2b/`); the whole qualification cell on both products with the changed `discovery-expiry` (`work/m6/t2c-qualification/`, `work/m6/t2c-qualification-san/`) | `work/m6/t2b/`, `work/m6/t2c-qualification/`, `work/m6/t2c-qualification-san/`, `work/m6/final.sha256` |
| T3 | 2026-12-16T00:14Z | Debian 13 host, ordinary products of `e0781a6` built in a worktree with the changed `QualificationTest.cpp` | Passed: all three runs failed `bounded discovery contained the worker` after 31 checks | `work/m6/head-qde-1/` to `work/m6/head-qde-3/`, `work/m6/head-commit.txt` |
| T4 | 2026-12-16T05:12Z | Debian 13 host, sanitizer products built from the working tree | Passed: in `work/m6/zz-t3f/`, a name that sorts after the product directory, `discovery-wait-unbounded` was Killed with `discovery-before-normal` passed and `discovery-worker-present` (1 of 10 samples without a worker) and `discovery-one-start` (`launches=10`) failed, and the row on `discovery-expiry` was Killed at `bounded discovery contained the worker`, both as written before the run; the eleven sample rows of M4 / T2 gave the same outcomes and reasons as there | `work/m6/zz-t3f/`, `work/m6/zz-t3f-predictions.txt`, `work/m6/zz-t2reg/` |

##### Closure Evidence

- T1, T2 and T3 passed on 2026-12-15 and 2026-12-16 (Verification Results). The plan was revised with the owner's acceptance: item 3 changes the qualification case in place of a negative-control row, and T3 shows the changed case failing on the unchanged code.
- A first change also bounded the open itself; the whole recovery cell then failed `unsent-short-deadline` (`no reply` on a request of 1 ms whose session was opened), because an open that does not wait for the unit was refused below 10 ms. The bound was moved to the discovery alone (`work/m6/t2/`).
- Found on 2026-12-16: the defective copies of the native library had their workers refused at their Ready frame because the worker loaded the unchanged `libsnmp3Native.so`. `controls.pl` linked the products it did not rebuild, the supervisor gives a worker the directories of the real paths of its libraries in their sorted order, so the directory of the unchanged products came first whenever its name sorted before that of the defective copy (`work/m6/t3d/`, `work/m6/t3e/` failed; `work/m6/noop/`, `work/m6/noop-q/`, `work/m6/native-ref/` sorted before it and ran). The worker's Ready frame named `.../san3/products/libsnmp3Native.so` (`work/m6/diag3/`). The runner now copies the shared libraries it does not rebuild, and the row of the bound returned to the table. The former Python harness links the same way.
- `controls.pl` takes an optional `require` list of a row, checks that must pass for the run to be admitted; the row of the bound came out Incomplete under it rather than Killed for the wrong reason.
- Landing: commit `5554812` was observed on `origin/master` at 2026-12-16T04:51Z after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both). The change of items 4 and T4 landed in commit `ace2cd2`, observed on `origin/master` at 2026-12-16T07:57Z after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both).

#### M10 - Per-unit startup file for several units of one IOC

Origin: 0.2.0 / M10
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

An IOC that serves several PDU units asks to load one file per unit, so that a unit is added without merging the units by hand. `snmp3Load` replaces all definitions and never merges them (`docs/snmp-rewrite-config.md`, publication and freeze conditions), so a second load drops the first unit. The command `snmp3Session` defines one unit, with the key file fields and `keyEngineId` among its options; `snmp3Options` sets options of sessions that already exist. The owner asked on 2026-12-11 for one startup file per unit, loaded once per unit with its values as macros (D11).

##### Scope

- The means is an iocsh file of the existing commands, one file per unit (D13); no command that adds definitions to the published snapshot is made.
- Units are added only before `iocInit`, as the present freeze allows (D12); no unit is added while the IOC runs.
- The report line of the unit file (`snmp3ConfigReport`, which shows the revision, the frozen flag and the definition counts) is switched by a macro, off by default, and only the load of the last unit switches it on; the other optional lines of the unit file follow the same form.
- The files, their macros and the documentation follow D13.

Out of scope: the localized key files of a unit and the read of its engine ID, which the owner of the units decides for each unit.

##### Completion Criteria

- Two units defined by two loads of one unit file run in one IOC against the fixture agent, each with its own profile, and the records of both read; the second load does not drop the first unit.
- Or a dated decision records why the present commands and `snmp3Load` stay as they are.

##### Dependencies And Decisions

- D11 records the owner's request; D12 records that units are added only before `iocInit`; D13 records the means.
- An option of `snmp3Session` with an empty value is rejected, so one line cannot leave out the fields a unit does not use. The owner decided on 2026-12-14 that the unit file serves one form, an SNMPv3 unit at `authPriv` with localized keys; a unit of another form is defined by `snmp3Session` directly. The plan was revised for this and accepted again on 2026-12-14.
- A run of 2026-12-15 showed that a line of the unit file with a macro that is not given is not run, and that a failure inside the load did not stop a startup script that begins with `on error break`: the IOC started without that unit. The owner decided on 2026-12-15 that the unit file begins with `on error break`, so that such a load fails and stops that startup script.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-14
Implementation Authorization: 2026-12-14
Superseded Plan Artifacts: none

1. Write the unit file with the commands `snmp3Session` and `snmp3Subscription` for an SNMPv3 unit at `authPriv` with localized keys, the macros that differ between units (name, address, user, algorithms, key files, `keyEngineId`, read period, subscription name), and the macro that switches the report line. The source is `snmp3App/iocsh/snmp3Unit.iocsh`, installed as `iocsh/snmp3Unit.iocsh` by a rule of the form of `snmp3App/mibs`; Base has no install rule for iocsh files.
2. Describe the unit file and a startup example with two loads in `docs/snmp-rewrite-config.md`.
3. Run T1.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | The real IOC and worker; load the unit file twice with the values of two units of the fixture agent; read the records of both units | Linux host, ordinary product | Both units read; the second load leaves the first unit defined |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-15T03:04Z | Debian 13 host, ordinary product of the working tree, the installed `iocsh/snmp3Unit.iocsh` | Passed: two loads of the unit file defined the sessions `PDU1` and `PDU2` and the subscriptions `PDU1Read` and `PDU2Read`, each on its own fixture agent with its own engine ID and localized keys; one `I/O Intr` record of each subscription read its value without alarm; the report of the unit file printed once, after the second load, with two profiles and two endpoints. A run that left `SNMP_USER` out of the first load and set it in the environment of the IOC gave the same result. A run that left `SNMP_USER` out of the first load with no such environment variable ended at that load: the line was not run, the startup script failed before `iocInit`, and the IOC exited with status 1. A run whose startup script did not begin with `on error break` loaded both units and then ran a command that fails: the next line ran and `iocInit` completed, so the `on error break` of the unit file did not reach that script | `work/m10-t1/normal-4/`, `work/m10-t1/environment-4/`, `work/m10-t1/missing-4/`, `work/m10-t1/leak-4/`, `work/m10-t1/run.bash` with its SHA-256 and those of the unit file in `work/m10-t1/run-4.sha256` |

##### Closure Evidence

- T1 passed on 2026-12-15 (Verification Results). The earlier runs of the same day, before the unit file began with `on error break`, are in `work/m10-t1/normal/`, `work/m10-t1/environment/` and `work/m10-t1/missing/`; the runs of T1 were repeated on one version of the script and the unit file at 2026-12-15T03:04Z.
- Observed: the IOC shell prints each line of the unit file with its macros expanded, so the console of the IOC shows the key file paths and `keyEngineId` of every unit, as it does for an `snmp3Session` line written in the startup script; the keys themselves are not printed.
- Landing: commit `a82940c` was observed on `origin/master` at 2026-12-15T03:13Z after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both).

#### M11 - Changelog entry of the 0.2.0 release

Origin: 0.2.0 / M11
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`CHANGELOG.md` gets its `0.2.0` entry when that release is made; it has no section for unreleased changes. Three changes of the line belong in that entry and are recorded here so that they are not looked for again.

##### Scope

- The `lsi` `UDF` limit of the `0.1.0` entry holds only on a Base 7.0.10 without the EPICS-env site patch `7.0.10-site03-lsi-udf` (D14); the released `0.1.0` entry stays as it is.
- The default byte limit of the queue of an address is 16777216 (D16).
- The unit file `iocsh/snmp3Unit.iocsh` defines one SNMPv3 unit at `authPriv` with localized keys per `iocshLoad` (M10).

Out of scope: the wording of the other parts of the entry, which follows the release.

##### Completion Criteria

- The `0.2.0` entry of `CHANGELOG.md` states the three changes above.

##### Dependencies And Decisions

- D14, D16 and M10 are the sources of the three changes. The owner placed this row in the Backlog on 2026-12-15, and D20 moved it to the Milestone on 2026-12-16.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Write the three changes into the `0.2.0` entry when the release is prepared.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Document | A second-person review of the `0.2.0` entry against D14, D16 and M10 | Repository | Each change is stated and matches its source |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Repository | Pending | none |

##### Closure Evidence

- Retired by D21 on 2026-12-16: the entry is written with the version change of the release, item 2 of M14, and checked by Release Verification 8 of M14.

#### M12 - Whole negative-control table at release readiness

Origin: 0.2.0 / M12
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

D17 runs the whole table of negative controls at release readiness and defers to that run the comparison of all killed sets that a change of the harness language asks for. The Python harness stays until that comparison holds.

##### Scope

- Run every row of `tests/rewrite/mutations/controls.json` through the runner of M4 on identified sanitizer products.
- Run the Python harness `tests/rewrite/test_record_controls.py` with each group option of `tests/rewrite/control-groups.json` on the same sanitizer products, and compare the killed sets of the two harnesses row by row (D22). A row killed by the Python harness and not by the runner is a defect of the conversion and is resolved before the removal; a row that survives in both is recorded as a weakness both harnesses share and is not changed here.
- The row `group-deadline-not-shared-wire` was in the table and in no group of `tests/rewrite/control-groups.json`, so the matrix did not run it; Killed by both harnesses in T2 and T3, it joins the group `--d7-controls`, as in the d7 list of the Python harness (2026-12-16).
- Remove `tests/rewrite/test_record_controls.py` with `git rm` when the comparison holds.
- Every place of the documents that names `test_record_controls.py` or its group options follows `controls.pl` in the same change: the nine commands of `tests/rewrite/README.md` with the sentences that describe those options, and the four sentences of `docs/snmp-worker-reference.md` on the output of the d7 controls; the changed commands run as written (T5).
- Rows that the Python harness does not define (`unsent-batch-contained` and `discovery-wait-unbounded`, added on 2026-12-15 and 2026-12-16) are judged on the result of the runner alone.
- The Python harness links the products it does not rebuild, so a native-library row loads the rebuilt library only when its output directory sorts before the product directory (M6, 2026-12-16); its output directory is chosen to sort before the product directory, and a difference on such a row is checked against that first.

Out of scope: changes of the rows or of the runner, which return to M4 or a new row.

##### Completion Criteria

- Every row is Killed by the runner, no row is killed by the Python harness alone, the Python harness is removed, and no document names it.

##### Dependencies And Decisions

- M4 builds the table and the runner; D17 (2026-12-15) places this run at release readiness. The owner placed this row in the Backlog on 2026-12-15, and D20 moved it to the Milestone on 2026-12-16. D22 (2026-12-16) sets the comparison on one build.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-16; item 5 widened to every place that names the Python harness or its options, with T5, and accepted again the same day
Implementation Authorization: authorized by the owner on 2026-12-16
Superseded Plan Artifacts: the one-item draft of 2026-12-15, which compared with the retained results of 2026-12-10

1. Build the sanitizer products of `HEAD` and keep their build receipt; record the SHA-256 of `controls.pl`, `controls.json`, `control-groups.json` and `test_record_controls.py`. Closed by T1, T2 and T3.
2. Run one row of each kind (base, component, record, recovery, shutdown, startup) through both harnesses, rows known to be Killed, before the series (T1).
3. Run the whole table through the runner with `--all` (T2) and every group of `control-groups.json` through the Python harness (T3), each once; an Incomplete row runs again once, alone, by its harness.
4. Compare the killed sets row by row (T4).
5. When T2 and T4 pass: remove `tests/rewrite/test_record_controls.py` with `git rm`, change every place of the documents that names it or its group options to `controls.pl` and run the changed commands (T5); a second-person review of the changed text before the commit.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Known-positive control | One row of each kind through both harnesses on the products of item 1 | Debian 13 host, sanitizer products | Each row Killed by both, failing its named check |
| T2 | Negative-control runner | `controls.pl --all` on the products of item 1 | Debian 13 host, sanitizer products | Every row Killed, failing its named check |
| T3 | Python harness | `test_record_controls.py` with each group option of `control-groups.json` on the same products | Debian 13 host, sanitizer products | The killed set of the Python harness, recorded |
| T4 | Comparison | The outcomes of T2 and T3 compared row by row | Repository | No row Killed by T3 and not by T2; each row that survives in both, and each row of one harness only, listed |
| T5 | Document | The `controls.pl` commands of `tests/rewrite/README.md` changed by item 5, copied from the page, with the receipt variables set to the products of item 1 | Debian 13 host, sanitizer products | Each command exits 0 and every row it selects is Killed |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-16T17:42Z | Debian 13 host, sanitizer products of `25bb285` | Passed: `precision` (base), `per-handle-bound` (component), `binding-lookup-record` (record), `nonisolated-late-entry` (shutdown) and `startup-ownerless-accepted` (startup, both phases) were Killed by both harnesses, each failing its named check or showing its expected line, with the defective library loaded; `unsent-batch-contained` (recovery), which the Python harness does not define, was Killed by the runner failing `unsent:v2c:unsent-long-read` | `work/m12/t1-new/`, `work/m12/a-t1-old-*/`, `work/m12/sources.sha256`, `work/m12/head.txt` |
| T2 | 2026-12-16T19:23Z | Debian 13 host, sanitizer products of `25bb285` | Passed: `controls.pl --all` ran the 163 rows, the seven startup rows in both phases, 170 runs from 17:42Z to 19:23Z; all 170 were Killed and none ran again: each row with a named check failed that check, the eight base rows showed their expected line, and each of the 47 rows without a check failed its cell (46 with status 1, `stale-wake-kept` of the lifecycle cell with status 2 and its failure line) | `work/m12/t2/results.json`, `work/m12/t2.log` |
| T3 | 2026-12-16T21:08Z | Debian 13 host, sanitizer products of `25bb285` | Passed: `test_record_controls.py` ran each group option of `control-groups.json` (the d7 option without `unsent-batch-contained` and `discovery-wait-unbounded`, which it does not define, and with `group-deadline-not-shared-wire`), the startup option in both phases, from 19:32Z to 21:08Z; every group reported `passed`, and each of the 168 distinct row and phase pairs was detected with its defective library loaded; the rows of the dtype and support options ran in the d7 option and in their own option with the same result | `work/m12/a-t3-*/`, `work/m12/t3-outcomes.tsv` |
| T4 | 2026-12-16T21:08Z | Repository | Passed: of the 170 row and phase pairs of T2, the 168 that the Python harness defines were Killed by both harnesses; `unsent-batch-contained` and `discovery-wait-unbounded` were Killed by the runner and are not defined by the Python harness; no row was killed by the Python harness alone and no row survived in both | `work/m12/t4.tsv`, `work/m12/t2-outcomes.tsv`, `work/m12/t3-outcomes.tsv` |
| T5 | 2026-12-16T22:18Z | Debian 13 host, sanitizer products of `25bb285` | Passed: the nine `controls.pl` commands of `tests/rewrite/README.md`, copied from the page with every receipt variable set to the products of item 1 in place of the build of each section, ran from 21:20Z to 22:18Z; each exited 0 and all 104 selected runs were Killed (support 3, dtype 4 twice, wake 27, repeat detach 45, shutdown 6, startup 7 in each phase, stale generation 1) | `work/m12/t5.bash`, `work/m12/t5.log` |

##### Closure Evidence

- T1 to T5 passed on 2026-12-16 (Verification Results); `tests/rewrite/test_record_controls.py` is removed and no document other than this register names it. The comment of `tests/rewrite/controls.pl` that heads its rules of admission names it as the former harness and stays.
- The changed pages had a second-person review on 2026-12-17. Its corrections changed no `controls.pl` command of `tests/rewrite/README.md`; the nine commands of T5 are in the page as they ran.
- Changed after the runs: `tests/rewrite/control-groups.json` gained the line `group-deadline-not-shared-wire` in its group `--d7-controls` (Scope); `controls.pl` and `controls.json` are as recorded in `work/m12/sources.sha256`. `controls.pl` takes the group of a row from the table, so no result of T1 to T5 depends on that file. `tests/rewrite/run_matrix.py` reads it, and its controls stage has not run with the changed file; the matrix of M14 runs it.
- Not established: why each of the 47 rows without a named check was Killed. Such a row counts as Killed when its cell fails (T2). Both harnesses judged them so, the table had this weakness before the conversion, and it is not changed here; no row of this register records it.
- Landing: commit `04f8b2b` was observed on `origin/master` at 2026-12-17T02:22Z and commit `af259db` at 2026-12-17T07:32Z, each after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both).

#### M13 - Documents of the 0.2.0 changes

Origin: 0.2.0 / M13
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The release line changed behavior that users and operators read about: the condition of the `lsi` `UDF` limit (D14), the drain bound of a test (D15), the default byte limit of an address queue (D16), the withdrawal of an unsent batch (D18), the bounded discovery wait (D19), the per-unit startup file (M10) and the negative-control runner (D17). Each change updated the pages it touched; this unit checks the whole set of pages once against the code before the release.

##### Scope

- Every page of `docs/`, `README.md` and `tests/rewrite/README.md` that states one of the changes above, found by a search of its terms, read against the code and corrected where it differs.
- The commands that those pages show for the changed behavior run as shown.

Out of scope: the `CHANGELOG.md` entry (M11); pages that state none of the changes.

##### Completion Criteria

- T1 and T2 pass and the corrected pages pass a second-person review.

##### Dependencies And Decisions

- D20 (2026-12-16) places this unit in the release.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-16
Implementation Authorization: authorized by the owner on 2026-12-16
Superseded Plan Artifacts: none

1. List the pages that state each change, by a search of its terms, and read each against the code.
2. Correct what differs, and run the commands that the changed passages show.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Document | The list of item 1 with, for each page and change, the code it was read against | Repository | Every listed statement matches the code |
| T2 | Document | The commands of the changed passages run as written on a checkout of the candidate | Linux host | Each command does what its page states |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-16T08:55Z | Repository at `ff16c30` | Passed: the statements of D14 to D19 and M10 in `docs/`, `README.md` and `tests/rewrite/README.md` were read against the code; three differed and were corrected: the queue limit of the case `rebuild-maximum` (set to 4 MiB, below the default of D16), the measure of the second process of the case `stop-enqueue-failed` (`last_completion_to_drain_end_us`, ending where the drain closes callback entry, D15), and the bound of `Worker::open` and its discovery wait in `docs/snmp-native-transport.md` (D19) | `work/m13/t1.md` |
| T2 | 2026-12-16T08:57Z | Debian 13 host, ordinary products of `ff16c30`, the installed `iocsh/snmp3Unit.iocsh` | Passed: the two `iocshLoad` lines of the unit file example of `docs/snmp-rewrite-config.md`, with the values of two fixture agents in place of the placeholders, and the line `snmp3QueueLimit("127.0.0.1", 1024, 16777216)` of `docs/snmp-worker-reference.md` ran in one IOC under `on error break`; the sessions `PDU1` and `PDU2` and the subscriptions `PDU1Read` and `PDU2Read` were defined, the report line printed after the second load, one record of each unit read without alarm, and the queue showed `countLimit=1024 byteLimit=16777216`. The commands of `controls.pl` in `tests/rewrite/README.md` are run by M12. | `work/m13/t2.bash`, `work/m13/t2-run/` |

##### Closure Evidence

- T1 and T2 passed (Verification Results); the corrected pages passed a second-person review on 2026-12-16.
- Landing: commit `25bb285` was observed on `origin/master` at 2026-12-16T17:16Z after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both).

#### G1 - Rocky Linux 8.10 test host for the release checks

Origin: 0.2.0 / G1
GitHub Issue: none
Status: Complete

##### Summary

The matrix of the release runs on Debian 13 and on Rocky Linux 8.10. The Rocky Linux 8.10 guests of `0.1.0` were removed on 2026-12-16; a new guest is asked of the provider session, whose owner decides it. This gate covers the guest of the matrix only; the clean host of the installation check after the tag is asked in item 3 of M14.

##### Completion Criteria

- A Rocky Linux 8.10 guest is provided and reachable for the matrix of M14 (Release Verification 3).

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-17T02:21Z | Passed: the guest is running, accepts SSH with a key and finished its first-boot setup; it reports Rocky Linux 8.10, kernel 4.18.0-553.el8_10 and 2 CPUs | the status command of the provider tool (exit 0), and `cat /etc/rocky-release; nproc; uname -r` over SSH |

##### Closure Evidence

- The guest is provided and reachable (Verification Results); it was provided until 2026-12-19T08:00Z, and its use ended on 2026-12-17 with Release Verification 3.

#### M14 - Release 0.2.0

Origin: 0.2.0 / M14
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The release `0.2.0` of the line. After it, releases go up by the last number (`0.2.1`, `0.2.2`) (D20). The candidate repeats the device runs of `0.1.0` with the same tools and criteria and states, next to the `0.1.0` results, what changed in stability and in use.

##### Scope

- The final candidate: the matrix of `tests/rewrite/run_matrix.py` with every stage on Debian 13 and on Rocky Linux 8.10; the whole negative-control table (M12).
- The device runs of `0.1.0` repeated on the laboratory IOC with both units: the acceptance with one link cut (its Release Verification 6) and the comparison with the earlier module (its Release Verification 11, M20 of `0.1.0`), with `measure_run.pl`, `link_check.pl` and `outlet_set_time.pl`.
- The `0.2.0` entry of `CHANGELOG.md` with the three changes recorded in M11 (D21), which is the version change; tag and GitHub release.

Out of scope: M7, M8 and M9 (Backlog, D20); new criteria for the device runs.

##### Completion Criteria

- Every Release Verification row passes, the tag `0.2.0` and its GitHub release exist on the released commit, and the release results are recorded.

##### Dependencies And Decisions

- D20 and D21 (2026-12-16). M12 and M13 come first; the entry of M11 is written in item 2. G1 blocked the matrix on Rocky Linux 8.10 until 2026-12-17, when it was Complete and this row returned to Not started. The clean host of Release Verification 10 is asked of the provider session after the tag `0.2.0` exists (item 3).
- The device runs use the laboratory units under the authority of their owner; each SET of outlet 8 is confirmed by the owner, and the link cut is done by the owner.
- D37 (2026-12-20) does not open the document of the line `0.2.1` with this release, and closes this unit without item 4.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-16; revised by D21 and accepted again the same day
Implementation Authorization: items 1 and 2 authorized by the owner on 2026-12-17, item 3 on 2026-12-18; item 4 not performed (D37)
Superseded Plan Artifacts: none

1. After M12 and M13: the candidate commit; Release Verification 1 to 7 on it.
2. The version change: the `0.2.0` entry of `CHANGELOG.md` with the three changes recorded in M11 (D21), with its commit and push (Release Execution 1), then Release Verification 8.
3. The tag (Release Execution 2 and Release Execution 3) and the GitHub release (Release Execution 4), each under its own authority, then Release Verification 9; a clean Rocky Linux 8.10 guest asked of the provider session, then Release Verification 10.
4. The canonical document of the next line `0.2.1` (Release Execution 5).

##### Integrated Verification

| Source Check | Re-run Trigger | Shared Surface | Release Verification Label | Expected Result | Result Evidence |
| --- | --- | --- | --- | --- | --- |
| M5 / T1 | Later changes of the worker and its supervision | Supervisor, scheduler and worker | Release Verification 2 | The recovery cell, with `unsent`, passes | passed: cell `recovery`, 2026-12-17T13:00Z |
| M6 / T1 | Later changes of the worker and its supervision | Supervisor, scheduler and worker | Release Verification 2 | The recovery cell, with `discovery`, passes | passed: cell `recovery`, 2026-12-17T13:00Z |
| M3 / T2 | Later changes of the queue | Scheduler | Release Verification 2 | The record and operator cells pass | passed: the record and operator cells, 2026-12-17T13:00Z |
| M10 / T1 | Later changes of the session commands | Configuration commands | Release Verification 2 | M10 / T1 repeated on the candidate: both units read, and the second load leaves the first unit defined | passed: `work/rv/m10-t1/`, 2026-12-17T09:40Z |

##### Production Environment Tests

| Release Verification Label | Timing | System | Version | Architecture | Deployment Path | Method | Expected Result | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Release Verification 6 | pre-change | Laboratory IOC host with both units | candidate | x86_64 | laboratory IOC startup | As Release Verification 6 of `0.1.0`: every input of both units filled, then a link cut by the owner and restored, judged by `link_check.pl` | All inputs filled; `no reply` on the cut unit only; without alarm after the restore with the IOC left running | passed: `work/rv/rv6/rv6-20261217T205043Z`, 2026-12-17T21:10Z |
| Release Verification 7 | pre-change | Laboratory IOC host with both units | candidate | x86_64 | laboratory IOC startup | As Release Verification 11 of `0.1.0`: three matched pairs of 300 s with `measure_run.pl` and the three SETs of outlet 8, results set beside those of `0.1.0` | The criteria of M20 of `0.1.0` are met; the change from `0.1.0` is stated | passed: `work/rv/rv7`, 2026-12-17T21:59Z |
| Release Verification 10 | post-release | Clean Rocky Linux 8.10 host | 0.2.0 | x86_64 | the installation procedure page, from the tag `0.2.0` | Follow the page step by step and run its Verification section | The IOC of the page acquires from the fixture agent | passed, 2026-12-19T09:28Z; the prompt of the IOC differs from the page |

##### Version Changes

| Field | File | Before | Planned After | Pre-check | Pre-check Label | Post-check | Post-check Label |
| --- | --- | --- | --- | --- | --- | --- | --- |
| First release heading | `CHANGELOG.md` | `0.1.0` | `0.2.0` | Read the first heading | Release Verification 1 | Read the first heading; `git diff --stat` from the candidate | Release Verification 8 |

##### Release Execution

| Step | Action | Authorization | Expected Result | Evidence |
| --- | --- | --- | --- | --- |
| 1 | Commit the version change and push it | Commit and Push scopes | The release commit on `origin/master` | `13cb09f` on `origin/master` at 2026-12-18T05:41Z (`git rev-parse HEAD @{upstream}` printed the same commit for both) |
| 2 | Create the annotated tag `0.2.0` on the release commit | Tag create scope | The tag exists locally | The annotated tag `0.2.0` (object `8b567dc`) names `547eed7`, whose parent is the release commit `13cb09f` and which changes only this register, as the tag `0.1.0` names the commit that recorded its release commit (decision of the owner, 2026-12-18) |
| 3 | Push the tag `0.2.0` | Tag push scope | The tag exists on `origin` | `git ls-remote --tags origin refs/tags/0.2.0` printed the object `8b567dc` at 2026-12-18T08:41Z |
| 4 | Create the GitHub release `0.2.0` | Release scope | The release object exists | Published at 2026-12-18T08:41:09Z with the title `0.2.0`, neither draft nor prerelease, its notes the `0.2.0` entry of `CHANGELOG.md` |
| 5 | Open the canonical document of the next line `0.2.1` (D20) | Commit and Push scopes | `docs/milestone-0.2.1.md` on `origin/master` | not performed (D37, 2026-12-20): the file `docs/milestone-0.2.1.md` does not exist, and no work is assigned to the line `0.2.1` |

##### Release Verification Plan

| Label | Layer | Timing | Method | Environment | Expected Result | Evidence Target |
| --- | --- | --- | --- | --- | --- | --- |
| Release Verification 1 | Version | pre-change | Read the first heading of `CHANGELOG.md` | repository | `0.1.0` | command output |
| Release Verification 2 | Whole product | pre-change | `tests/rewrite/run_matrix.py` with every stage on the candidate, and M10 / T1 repeated on the candidate | Debian 13 host | Every cell passes; M10 / T1 as in its Test Plan | `cells.tsv`, and the run record of M10 / T1 under `work/` |
| Release Verification 3 | Whole product | pre-change | The same on Rocky Linux 8.10 | Rocky Linux 8.10 host (G1) | Every cell that its policy runs passes | `cells.tsv` |
| Release Verification 4 | Negative controls | pre-change | M12 / T1 on the candidate | Debian 13 host, sanitizer products | As M12 / T1 | `results.json` of the runner |
| Release Verification 5 | Documents | pre-change | M13 / T1 and M13 / T2 on the candidate | repository | As M13 | the M13 results |
| Release Verification 6 | Device acceptance | pre-change | As in Production Environment Tests | Laboratory IOC | As there | run record under `work/` summarized here |
| Release Verification 7 | Device comparison | pre-change | As in Production Environment Tests | Laboratory IOC | As there | run record under `work/` summarized here |
| Release Verification 8 | Version | post-change | Read the first heading; `git diff --stat` from the candidate | repository | `0.2.0`, an entry that states the three changes recorded in M11; only `CHANGELOG.md` and this register differ | command output |
| Release Verification 9 | Release objects | post-release | `git ls-remote --tags origin refs/tags/0.2.0 'refs/tags/0.2.0^{}'` and `gh release view 0.2.0` | repository and GitHub | Tag and release on the release commit | command output |
| Release Verification 10 | Installation | post-release | As in Production Environment Tests | Clean Rocky Linux 8.10 guest (item 3) | As there | installation record |

##### Release Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| Release Verification 1 | 2026-12-17T09:35Z | repository at `0354849` | Pass | `work/rv/rv1.txt`: the first heading of `CHANGELOG.md` is `0.1.0` |
| Release Verification 2 | 2026-12-17T13:00Z | Debian 13 host, a clean clone at `0354849` | Pass | `work/rv/candidate/work/matrix-debian13/cells.tsv`, `work/rv/m10-t1/`, `work/rv/deviations.txt`: `run_matrix.py` with every stage ran from 09:38Z to 13:00Z with exit status 0, all 98 cells PASS; the d7 control group ran with `group-deadline-not-shared-wire`, Killed. M10 / T1 repeated at 09:40Z: both units read without alarm in the cases normal, environment and leak, and in the case missing the IOC exited with status 1 before `iocInit`. The clone needed the directory `work` made by hand before the first `--output work/<name>` |
| Release Verification 3 | 2026-12-17T19:51Z | Rocky Linux 8.10 guest (G1), an archive copy of `0354849`, EPICS Base 7.0.10, Net-SNMP 5.8, Python 3.9.25 | Pass | `work/rv/rocky8/candidate/work/matrix-rocky8/cells.tsv` and `environment.json` there: `run_matrix.py` with every stage ran from 16:12Z to 19:51Z with exit status 0, 97 cells PASS and `mib-tools` NOT APPLICABLE, because the MIB files it reads are not on the guest; the control groups gave the same rows, all Killed, as on Debian 13. M10 / T1 was not repeated on the guest: it reads the laboratory units and belongs to Release Verification 2 (Integrated Verification) |
| Release Verification 4 | 2026-12-17T13:06Z | Debian 13 host, sanitizer products of the matrix of `0354849` | Pass | `work/rv/candidate/work/rv4/results.json`: with the runner alone, as the Python harness that M12 / T1 also ran is removed (M12): the six rows of M12 / T1, the startup row in both phases, were Killed in 7 runs |
| Release Verification 5 | 2026-12-17T09:40Z | repository at `0354849`, ordinary products of the clone | Pass | `work/rv/rv5/t1.md`, `work/rv/rv5/t2-run/`: `snmp3App` and `configure` equal those of `ff16c30`, against which M13 / T1 read the pages, and the listed statements were read again and match; the commands of M13 / T2 gave the results of M13 / T2 |
| Release Verification 6 | 2026-12-17T20:50Z to 21:10Z | Laboratory IOC, candidate `0354849` (the products of the Debian 13 matrix), startup with the queue limits of D88 of `0.1.0` | Pass | `work/rv/rv6/rv6-20261217T205043Z` (`judge.json`): the four checks of `link_check.pl` passed, with the same tools, settle time and back time (60 s) as in `0.1.0`. All 328 input records were without alarm before the cut. The link of PDU2 was cut as in `0.1.0`, by the outlet that feeds the switch in front of it, with the approval of the owner: off by a command at 20:52:06.068Z, on at 20:57:06.650Z. The first `no reply` came at 20:52:20Z; from 60 s after the cut to the restore the 164 records of PDU2 showed `no reply` alone, and those of PDU1 stayed without alarm. The records of PDU2 were without alarm again from 20:57:27Z, 21 s after the command (22 s in `0.1.0`), with the IOC left running. The records `Bulks` of both units stayed 0, as in the run of `0.1.0`: no request held consecutive instances of one column |
| Release Verification 7 | 2026-12-17T21:16Z to 21:59Z | Laboratory IOC, candidate `0354849` (the products of the Debian 13 matrix), startup as in Release Verification 6 | Pass | `work/rv/rv7` (`judge.out`, `*.count.json`, `t3-compare.txt`, `*.set.json`), with the tools and the rules of `0.1.0`. Three matched pairs, all six runs complete: alarm events of the 164 input records of each unit 0 and records not read 0 in every run of both modules; error lines of the IOC log 0 in the three runs of the candidate and 0, 0 and 1 in those of the earlier module (`error parsing ScopedPDU`). Median interval of new `EngineTime` values, the three runs and their median: PDU1 earlier module 1955, 1970, 2013 ms (1970), candidate 1487, 1486, 1496 ms (1487); PDU2 earlier module 1248, 1247, 1286 ms (1248), candidate 1000, 1000, 1000 ms (1000). Of the 315 records whose value did not change, 300 are equal as shown, 10 without the quotes and 5 with the `ESLO` applied, as in `0.1.0`. The three SETs of outlet 8, off then on, each allowed by the owner, with no alarm and the original state restored: earlier module on PDU1 3209 ms and 1959 ms; candidate on PDU1 1935 ms and 1695 ms; candidate on PDU2 502 ms and 406 ms. Change from `0.1.0`: the median of the candidate is 1487 ms against 1472 ms on PDU1 and 1000 ms in both on PDU2; the errors and the values read are the same; the SETs of `0.1.0` took 4206 ms and 2785 ms on PDU1 and 162 ms and 447 ms on PDU2, one SET each, so no change of the SET time is concluded |
| Release Verification 8 | 2026-12-18T05:41Z | repository at `13cb09f` | Pass | `work/rv/rv8.txt`: the first heading of `CHANGELOG.md` is `0.2.0`, and its entry states the three changes recorded in M11 (the condition of the `lsi` limit, the default byte limit 16777216 and the unit file); from `0354849` only `CHANGELOG.md` and this register differ |
| Release Verification 9 | 2026-12-18T08:41Z | repository and GitHub | Pass | `git ls-remote --tags origin refs/tags/0.2.0 'refs/tags/0.2.0^{}'` printed `8b567dc` for the tag and `547eed7` for the commit it names, the release commit `13cb09f` with only this register changed (Release Execution 2); `gh release view 0.2.0` shows the release on that tag, published, its body the `0.2.0` entry of `CHANGELOG.md` between a bold title line and a `Full Changelog` line that compares `0.1.0` with `0.2.0` |
| Release Verification 10 | 2026-12-19T09:21Z to 09:28Z | Fresh Rocky Linux 8.10 guest of the provider session (kernel 4.18.0-553.el8_10, 2 vCPU, 8 GiB), with no compiler, Git, Net-SNMP development files or EPICS Base before the run | Pass | Prerequisites of the page: `dnf install gcc-c++ make perl git net-snmp-devel` gave gcc-c++ 8.5.0 and Net-SNMP 5.8, and EPICS Base was built from the upstream tag `R7.0.10` (`bf11a0c`) with exit status 0. Steps of `docs/installation-procedure.md` as at the tag `0.2.0`: the clone with `--branch 0.2.0` is at `547eed7`; `make -j4` ended with exit status 0 and no warning line; the list of `bin/linux-x86_64` holds the nine programs of the page; the IOC printed `DBF_LONG: -123 = 0xffffff85` and `"NO_ALARM"` and left with exit status 0 after `exit`; `kill %?snmp3NativeAgent` ended the agent and no process of the module was left. One difference from the page: the prompt was `epics> `, the default of the upstream Base, where the page shows `7.0.10 >`. The use of the guest ended with a finished notice to the provider session. |

##### Closure Evidence

- Release Verification 1 to 10 passed (Release Verification Results), and every non-final unit of the line is Complete or retired: M1 to M6, M10, M12, M13 and M15 are Complete, and M11 was retired into item 2 of this unit by D21.
- Candidate: the commit `0354849`, on which Release Verification 1 to 7 ran, including the device acceptance with one link cut (Release Verification 6) and the device comparison with `0.1.0` (Release Verification 7) on the laboratory IOC with both units.
- Release objects: the release commit `13cb09f` carries the `0.2.0` entry of `CHANGELOG.md`; the annotated tag `0.2.0` (object `8b567dc`) names `547eed7`, and the GitHub release `0.2.0` is published on that tag (Release Execution 1 to 4, Release Verification 9).
- Installation result: the page `docs/installation-procedure.md` at the tag `0.2.0` was followed on a fresh Rocky Linux 8.10 guest, and its IOC acquired from the fixture agent (Release Verification 10).
- Next line: not opened, by D37 (2026-12-20); Release Execution 5 is not performed, and the Backlog of this document keeps M7, M8, M9, M16, M17 and M18.
- Closure review: the closure change of this unit had a second-person review on 2026-12-20, called by the owner, in two passes. The first pass found one minor finding, that D37 and Release Execution 5 named a condition that D20 does not state, and it was corrected; the second pass found nothing above the floor. The closure change is the commit `ab163de`, pushed to `origin/master` at 2026-12-20T08:15Z (2026-12-20 00:15 PST).

#### M15 - Book and documents revised to the 0.2.0 release

Origin: 0.2.0 / M15
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

A survey of 2026-12-18 read every page under `docs/` against the code at the tag `0.2.0` and found about 60 statements that differ from the code, about 25 words that compare with an earlier state, and about 70 sentences that can be shorter or plainer without losing a claim. The largest differences: the unit file `iocsh/snmp3Unit.iocsh` is missing from the installation, configuration, contract, architecture and localized-key pages; the bound of the discovery wait is stated too widely in `snmp-record-behavior.md` and too narrowly in `snmp-native-transport.md`; pages describe an unsent batch as contained instead of withdrawn; the result size of the worker reference uses 48 bytes per member where the code uses 52.

##### Scope

- The pages of `docs/SUMMARY.md` (13 at the survey, 15 after the split of D24, 18 after the split of D35), the other pages under `docs/` (`snmp-native-reference.md`, `snmp-native-transport.md`, `snmp-native-verification.md`, `snmp-worker-verification.md`, `legacy-review.md`, `book-build.md`), and the pages under `docs/snmp-performance/`.
- Each item of the survey is read again against the code at the tag `0.2.0`; it is corrected when the code confirms it and left unchanged when it does not.
- Sentences are made concise and plain with the rules of the technical-writing skill; every claim, number, condition and link stays.

Out of scope: `docs/milestone-0.2.0.md`, `docs/CLOSED_DOORS.md` and `CHANGELOG.md`; the code and the tools; the sections of reference pages that are not reference, which D25 leaves in place.

##### Completion Criteria

- T1, T2 and T3 pass.

##### Dependencies And Decisions

- D23 (2026-12-18) opens this unit and fixes its scope.
- D24 (2026-12-18) splits `configure-procedure.md` into three places and leaves `localized-key-procedure.md` whole.
- D25 (2026-12-18) holds the command tables in `snmp-worker-reference.md` and leaves the verification sections of the reference pages in place.
- D26 (2026-12-18) moves the proposal for an automated build to the Backlog unit M16 and removes its page.
- D27 (2026-12-19) amends the decision record of worker supervision to D18 and leaves the text of D19.
- D28 (2026-12-19) replaces the home paths cited as sources and leaves the other source lines.
- D29 (2026-12-19) leaves the output paths under `work/` of the two verification procedures.
- D30 (2026-12-19) links the introduction to the release results of `CHANGELOG.md` and states the range of the SET that the releases checked.
- D31 (2026-12-19) states the condition of two values of the performance pages and removes two rows of the worker reference that the code does not support.
- D32 (2026-12-19) leaves the heading `Scope` until the two skills agree.
- D33 (2026-12-19) gives the four differing names of `docs/SUMMARY.md` the first heading of their page.
- D35 (2026-12-19) records the two rules of the technical-writing skill and splits `localized-key-procedure.md` by them.
- D36 (2026-12-19) takes the text of the IOC prompt out of the two procedure pages, after Release Verification 10 of M14.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-18
Implementation Authorization: authorized by the owner on 2026-12-18
Superseded Plan Artifacts: none

1. Page by page, read each item of the survey against the code at the tag `0.2.0` and correct the page where the code confirms it.
2. Run a changed command, if any, as the page shows it.
3. Build the book with the command of `docs/book-build.md`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Document | Each changed statement read against the code it names, at the tag `0.2.0` | Repository | Every changed statement matches the code |
| T2 | Document | The build command of `docs/book-build.md` | Debian 13 host with Docker | The book builds without a warning |
| T3 | Document | A second-person review of the changed pages | Repository | No finding above the floor |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-18T09:40Z | Repository, working tree on `aa51b78` | Pass | Each changed statement of the 27 pages was read against the code at the tag `0.2.0` that it names; the reading also unified the terms `servicing thread` and `probe` across the pages and corrected the bound of the open in `snmp-native-transport.md`, which limits only its discovery (`Native.cpp`, `boundWait` called from `discover` alone). At 2026-12-18T17:21Z, after the split of D24, every line of the earlier `configure-procedure.md` was found unchanged in one of the four pages that now hold it, except the two section headings, the two introductory sentences and one optional step, which the new pages restate. At 2026-12-18T21:18Z, for D25, each fact of the five rows removed from `snmp-rewrite-config.md` was found in `snmp-worker-reference.md`; the rule on an address absent from the configuration and on more than 64 addresses, and the list of the report lines, were carried there first. On 2026-12-19T09:38Z, for the split of D35: every line of the former `localized-key-procedure.md` was found in one of the four procedure pages or in `snmp-rewrite-config.md`, but the headings, the links that now cross pages, and three introductory sentences, which are restated; and the three commands of `secret-scan-procedure.md` ran as shown on this checkout and each scan ended with `no leaks found`. |
| T2 | 2026-12-18T09:42Z | Debian 13 host with Docker, image `jeonghanlee/mdbook:0.5.4` | Pass | The build command of `docs/book-build.md` exited 0 with its three INFO lines and no warning; every relative link with an anchor between the pages resolves in the built book. The build ran again at 2026-12-18T17:21Z after the split of D24 and exited 0 with the same three lines; the built book holds the two new pages and the anchor `shared-library-names` of the contract page. It ran again at 2026-12-18T21:18Z after D25 with the same result, and the three anchors that the changed text links to exist in the built worker reference. On 2026-12-19T09:38Z, after the changes of D26 to D35, the build exited 0 with its three INFO lines and no warning; the book has the three pages of D35, the 18 names of `docs/SUMMARY.md` equal the first heading of their page, and the anchors that the changed links name exist. |
| T3 | 2026-12-18T09:50Z | Repository, working tree on `aa51b78` | Pass | A second-person review of every changed passage of the 27 pages and of this unit gave no finding above the floor. The changes of D24 and D25 came after this review; a second-person review of those changes at 2026-12-18T21:40Z ran the steps of the two new procedure pages as written, with the address `127.0.0.1` and a copy of `PowerNet-MIB`, found their output as the pages show it, and ended with no finding above the floor. On 2026-12-19, by 2026-12-19T10:22Z, a second-person review of the changes of D26 to D35 and of the record of Release Verification 10, on the working tree on `6c1f051`, read every changed passage from the seat of the operator and of the next session. Its first loop gave three findings above the floor (the text of a link to the page of the engine ID change, a sentence of the entry point left from before the review with the owner, and the prerequisite of that page that named the passphrases where the steps read the passphrase files); they were corrected and the loop ended with none. A second loop gave two (this record of the review, and a scope item of M18 without a completion criterion), which were corrected. A third loop read the text taken out of the two procedure pages by D36 and gave no finding above the floor; it confirmed that the Base of the host sets the prompt `7.0.10 > ` and that the module sets none. |

##### Closure Evidence

- T1, T2 and T3 passed (Verification Results); the changes of D24 and D25 and those of D26 to D36 each passed a second-person review, the last in three loops that ended with no finding above the floor. Every item of the survey of 2026-12-18 is decided by D23 to D36.
- Landing: the commit `477150e` carries the revision of the pages and `321a8df` the changes of D26 to D36 and the split of `localized-key-procedure.md`; `321a8df` was observed on `origin/master` at 2026-12-19T20:08Z (2026-12-19 12:08 PST) after a fetch (`git rev-parse HEAD origin/master` printed the same commit for both).

## Backlog

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Security | M7 | Localized keys with the stronger algorithm sets | Milestone | Conditional | No | D4 | The stronger sets (SHA-256, AES-256) are recorded as accepted or rejected through the worker on each unit whose card offers them; [detail](#m7---localized-keys-with-the-stronger-algorithm-sets) |
| Records | M8 | Reply time stamp on records | Milestone | Deferred | No | D3 | Record TIME equals the worker receive time with `TSE=-2`, when an exactly equal time stamp for the values of one reply is asked for; [detail](#m8---reply-time-stamp-on-records) |
| Performance | M9 | Predictable acquisition performance and second-client impact | Carry-forward | Deferred | No | D2 | Existing performance criteria met on their identified scope or changed by an explicit decision; [detail](#m9---predictable-acquisition-performance-and-second-client-impact) |
| Documents | M16 | Checks of the documentation book build | Milestone | Complete | No | D26, D52 | The workflow that builds and publishes the book also fails on a build warning and on a broken internal link or anchor, and the same check runs locally; [detail](#m16---checks-of-the-documentation-book-build) |
| Performance | M17 | Lost requests counted by the module database tool | Milestone | Complete | No | D34 | A `--once` run with one request left without a reply reports it as lost, and without the change it does not; [detail](#m17---lost-requests-counted-by-the-module-database-tool) |
| Configuration | M18 | Result record size in the group frame check of the configuration | Milestone | Complete | No | D34 | A group whose response exceeds the frame when a member counts 52 bytes before its value, and not when it counts 48, is rejected at load, and without the change it loads; [detail](#m18---result-record-size-in-the-group-frame-check-of-the-configuration) |
| Performance | G2 | Legacy IOC for the comparison on the laboratory units | External gate | Complete | No | D38 | The IOC of the earlier comparison, linked to the installed legacy module `snmp-1.1.0.4ja`, runs on the two laboratory units with the record set and the settings of the comparison |
| Performance | M20 | Definitions of a lost request in the performance reference | Milestone | Complete | No | D41 | `docs/snmp-performance/test-reference.md` states for each tool which requests it counts as lost, and each statement agrees with the code of that tool; [detail](#m20---definitions-of-a-lost-request-in-the-performance-reference) |
| Performance | M21 | Pass of the direct tool that does not end on a refused authentication | Milestone | Complete | No | D42 | `device_sweep` with a wrong authentication key ends by its stop rule and counts each request as lost, and without the change it does not end; [detail](#m21---pass-of-the-direct-tool-that-does-not-end-on-a-refused-authentication) |
| Performance | M22 | Immediate second request after a reply that cannot be parsed | Milestone | Complete | No | D43 | A GET whose reply cannot be parsed is sent again without the wait for its timeout, once, a SET is not, and without the change the GET waits for the timeout; [detail](#m22---immediate-second-request-after-a-reply-that-cannot-be-parsed) |
| Performance | M23 | Wait for the timeout after a reply to the read at the open of a session | Milestone | Complete | No | D44 | The read of `snmpEngineMaxMessageSize.0` whose reply cannot be parsed is sent again without the wait for its timeout, once, and without the change it waits; [detail](#m23---wait-for-the-timeout-after-a-reply-to-the-read-at-the-open-of-a-session) |
| Performance | M24 | Session kept when the deadline of a GET passes | Milestone | Complete | No | D45, D46 | After the deadline of a GET that a unit answers late, the next request uses the same session, and the library sends nothing for the ended request; [detail](#m24---session-kept-when-the-deadline-of-a-get-passes) |
| Performance | M25 | First values of a unit that answers again | Milestone | Complete | No | D46 | After a silence the first valid value of each subscription needs one small request, the values of a reply are on their records without the wait for the other replies, and without the change they wait; [detail](#m25---first-values-of-a-unit-that-answers-again) |
| Performance | M19 | Comparison of 0.2.0 with the legacy module in numbers | Milestone | Complete | No | G2, D38, D39 | The recorded numbers of both modules are collected in one table, and the numbers of a new session of both modules for the steady state, the start of the IOC and one link cut are recorded beside the comparison criteria that the owner fixed beforehand, each marked met or not met, and C7 and C8 also by their revision D39; [detail](#m19---comparison-of-020-with-the-legacy-module-in-numbers) |
| Performance | M26 | Programs of the comparison session as tools of the repository | Milestone | Complete | No | G2, D40, D50, D51 | The switches of the relay, the measures of a start, of a return and of a time window, and the programs of the comparison with the legacy module are tracked tools, each gives on the retained runs the numbers that the register records, and without each tool's rule its check fails; [detail](#m26---programs-of-the-comparison-session-as-tools-of-the-repository) |
| Performance | M27 | Fixture proxy that damages the PDU of a reply of SNMPv1 and SNMPv2c | Milestone | Not started | Yes | M22, M23, D51 | The cases of M22 and M23 for SNMPv1 and SNMPv2c run from the tree with the tracked fixture proxy, pass on the tree and fail on the builds before each change; [detail](#m27---fixture-proxy-that-damages-the-pdu-of-a-reply-of-snmpv1-and-snmpv2c) |

### Backlog Details

#### M7 - Localized keys with the stronger algorithm sets

Origin: 0.2.0 / M3
Identity History: M3 -> M7 (rows numbered from the smallest work to the largest, 2026-12-11)
GitHub Issue: none
Status: Conditional

##### Summary

The localized key work of `0.1.0` verified the localized key form with the algorithm set each laboratory unit is configured with, SHA and AES-128, and changed no setting on the units (D4). Whether each card generation accepts SHA-256 and AES-256 with localized keys is not known; a test needs a user with those algorithms on the unit, which the owner adds, and a card that offers them.

##### Scope

- On each unit whose card offers SHA-256 or AES-256, the owner adds a user with those algorithms; keys made by the key tool `snmp3LocalizedKey.pl` for that user are used through the worker, with a wrong key as control.
- The accepted sets per card generation are recorded in `docs/localized-key-procedure.md`.

Out of scope: a card that does not offer the stronger algorithms, and changes of the module beyond what the test shows to be needed.

##### Completion Criteria

- For each card generation that offers them, the stronger sets are recorded as accepted or rejected through the worker, without addresses, user names or secrets.

##### Dependencies And Decisions

- Condition: a card of the laboratory units offers SHA-256 or AES-256 in its SNMPv3 user settings, observed by the owner on the unit; when observed, the row moves to Not started.
- The localized key form and the key tool exist since `0.1.0`. D9 places this work here; D4 states when the stronger sets are tested.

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

#### M8 - Reply time stamp on records

Origin: 0.2.0 / M4
Identity History: M4 -> M8 (rows numbered from the smallest work to the largest, 2026-12-11)
GitHub Issue: #6 - https://github.com/jeonghanlee/snmp3/issues/6
Status: Deferred

##### Summary

Problems 4 and 5, cause C. A record's TIME is its processing time, so a client cannot tell when the value was read from the device. Base 7.0.10 lets device support set the time stamp when `TSE=-2`. This unit carries the worker's receive time of each reply through the IPC result and writes it into the record when `TSE=-2`; `TSE=0` records keep Base behavior.

Deferred by D3 on 2026-11-16 after the delay was measured on the product of commit `37008cb`, with `TSE=0`: the time from the arrival of a reply at the IOC host to the TIME of the record that takes its value, the TIME read through a Channel Access monitor.

| Where | Case | Updates | Min | p50 | p95 | Max |
| --- | --- | --- | --- | --- | --- | --- |
| Fixture agent, 40 s | Record with its own request | 41 | 31 us | 132 us | 397 us | 441 us |
| Fixture agent, 40 s | Eight records of one group, all | 328 | 78 us | 257 us | 586 us | 685 us |
| Fixture agent, 40 s | First and last record of the group | 41 each | 78 and 87 us | 238 and 271 us | 504 and 599 us | 590 and 685 us |
| NMC2 unit, 60 s | Record with its own request | 61 | 112 us | 227 us | 398 us | 556 us |
| NMC2 unit, 60 s | Eight records of one group, all | 488 | 159 us | 334 us | 627 us | 773 us |
| NMC3 unit, 60 s | Record with its own request | 61 | 40 us | 121 us | 269 us | 495 us |
| NMC3 unit, 60 s | Eight records of one group, all | 488 | 92 us | 209 us | 468 us | 588 us |

How it was measured, for a later look: on the fixture the arrival is the instant the fault proxy in `pass` mode logs the reply before it forwards it, converted from the monotonic to the wall clock with an offset read before and after the run (drift 0 us); on the units (2026-11-16T16:06Z to 16:07Z, read only) it is the wall time a loopback relay logs right after it forwarded the reply, so the true delay is longer than the figure by the time of that forward. Each record is paired with the latest reply of its kind before its TIME; the one-value and the eight-value reply differ in length (140 and 299 bytes on the units, 63 each). Both runs use a small IOC of 9 and 18 records processed once a second; the delay under a burst of some hundred records was not measured. The scripts, the monitor output and the relay and proxy logs are in `work/m6-evidence/` (`observe.sh` and `analyze.pl` with `run-1/` for the fixture, `units.sh` and `analyze_units.pl` with `units-1/` for the units); that directory is local and untracked, and its `private/` part holds the unit addresses.

##### Scope

- Receive time (monotonic and wall clock) in the native result and the IPC result frame.
- Device support writes `prec->time` from the wall-clock receive time when `TSE=-2`.
- Documentation of the field in `snmp-record-behavior.md` and `snmp-native-reference.md`.

Out of scope: `I/O Intr`, UTAG, and time synchronization of the IOC host.

##### Completion Criteria

- With `TSE=-2`, record TIME equals the worker receive time recorded in the result within the IPC transfer latency, for every input record type.
- With `TSE=0`, TIME is unchanged from `0.0.1` behavior.

##### Dependencies And Decisions

- D3 defers this unit. Its issue #6 stays open: under the owner's Issue authority of 2026-11-16 its body was given a section on the current state with the deferral and the measurements, and the issue was taken out of the GitHub milestone `1.0.0`.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Add the receive time to the native result and the result frame; bump the frame layout version.
2. Write `prec->time` in the completion when `TSE=-2`.
3. Add `RecordTest` cases and an `IpcTest` case for the frame field.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | IPC | `IpcTest` round trip of the receive time | Linux host | Field preserved |
| T2 | Record | `RecordTest` with `TSE=-2` and `TSE=0` per input record type against the fixture agent | Linux host, ordinary product | TIME as specified |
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
Last Compared: 2026-11-16T17:12Z; issue updatedAt 2026-11-16T17:12:08Z; state open, label and assignee jeonghanlee unchanged, no milestone; body carries the current state with the deferral and the measurements.

#### M9 - Predictable acquisition performance and second-client impact

Origin: 0.2.0 / M2
Identity History: M2 -> M9 (rows numbered from the smallest work to the largest, 2026-12-11)
GitHub Issue: none
Status: Deferred

##### Summary

Remove avoidable software delay and serial-request cost while preserving request ownership and avoiding unnecessary delay to another client. Readiness wakeups and declared-group dispatch are implemented. The once result passed, the sustained normalized second-client ratio failed (1.98 against 1.25), and the baseline variation, lost probe and historical 103 ms difference remain unresolved. The committed criteria, test definitions and receipts are in the [prior register](https://github.com/jeonghanlee/snmp3/blob/ba6c558a1118c792e769aed79ded7581538c3888/docs/milestone-6f015f8.md#m3---predictable-acquisition-performance-and-second-client-impact).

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
Plan Acceptance: 2026-10-10, accepted readiness and grouping plan at `131842c`, with the later scope and execution decisions preserved in the committed performance evidence of the prior register
Implementation Authorization: historical 2026-10-10 authority is suspended by D2; new bounded direction and separate equipment authority are required before resumption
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
| T1 | 2026-10-13 | Ordinary `e812d4c`, grouped K28, loopback fixture | Passed at judged delays | Ratios 1.11 at 20 ms and 1.03 at 100 ms; detail in the prior register |
| T2 | 2026-11-06 | Ordinary `fff3ab4`, generated358 K28 | Passed on the measured unit | Detail in the prior register |
| T3 | 2026-11-06 | Ordinary `fff3ab4`, generated358 K28 | Failed | Ratio 1.98 against 1.25; detail in the prior register |

##### Closure Evidence

- none; D2 is a deferral, not completion or a performance exception.

#### M16 - Checks of the documentation book build

Origin: 0.2.0 / M16
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`.github/workflows/docs.yml` builds the documentation book at a push to `master` that changes `docs`, `book.toml`, `tests/book` or the workflow, with the image `jeonghanlee/mdbook:0.5.4`, removes the files that no page links to, fails on a leftover file and on a change of `docs` by the build, and publishes the result on GitHub Pages. Before this unit it did not fail on a warning or an error that mdBook prints, and it did not check the internal links and anchors. mdBook 0.5.4 of that image ends with status 0 when a configuration key of `[output.html]` is unknown or an include fails, both with an `ERROR` line, and when an HTML tag is not closed, with `WARN` lines; a missing chapter of `SUMMARY.md` ends it with status 101, and it says nothing about a link to a missing page or anchor. Read on 2026-12-26 with books made for this. The book of `master` builds with no such line. The text of the proposal, `docs/book-automation-proposal.md`, was moved into this detail by D26; its last committed state is `477150e`.

##### Scope

- A Perl program, `tests/book/check_book.pl`, that reads every rendered page of an output directory, resolves each internal link against the tree and compares each anchor with the `id` attributes of the target page. It names each broken link and ends with a non-zero status when it finds one.
- A test of the program on pages that the test writes, `tests/book/test_check_book.bash`, its table of changed copies and the program that runs them, under `tests/book`.
- In `docs.yml`: fail the build step when the output of `mdbook build` holds a `WARN` or an `ERROR` line, and run the program on `public` after the cleanup.
- `docs/book-build.md` gives the same two checks as steps of the local build.

Out of scope: a change of the hosting target or of its permissions, checks of links that leave the book, and a change of the content of a page beyond the correction of a broken link that the program finds.

##### Completion Criteria

- The program names a missing target page, a missing anchor and a missing file, and passes links that resolve: to a page beside and above, to an anchor of the same page, and to another site, which it does not follow.
- The program prints the number of pages and of links that it read, and fails when it read none.
- Each check of the test fails on a changed copy of the program with its rule taken out.
- The workflow on a commit of `master` passes with both checks and publishes the book.
- A book with a failed include and a book with a broken link each make the command of the workflow step fail, shown in the image of the workflow on a copy of the repository with the fault; the same command passes on the copy without the fault.

##### Dependencies And Decisions

- D26 (2026-12-18) places this work here and removes the proposal page.
- D52 (2026-12-26) records that the workflow and the publication exist and that the checker is a tracked Perl program.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-26
Implementation Authorization: 2026-12-26, implementation of this plan; 2026-12-26, a failed include in place of the missing chapter of T4
Superseded Plan Artifacts: the plan of 2026-12-18, which waited for three open questions and was never accepted

1. Write `tests/book/check_book.pl`, its test and its table of changed copies. Closed by T1 and T2.
2. Build the book locally in the image and run the program on it; correct each broken link that it finds. Closed by T3.
3. Add the check of the build output and the program to `.github/workflows/docs.yml`, and both to `docs/book-build.md`. Closed by T4 and T5.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Tool | `tests/book/test_check_book.bash`, eight checks: a missing page, a missing anchor and a missing file are each named; a link beside and above, an anchor of the same page and a link to another site pass; the counts are printed; a tree with no page fails | Linux host | The eight checks pass |
| T2 | Failure of a check | One series: eight changed copies of the program, one for each check, each with its rule taken out, under the test | Linux host | Each copy fails the check of its row and the program unchanged passes |
| T3 | Build | The local build of `docs/book-build.md` with both checks, once | Linux host, image `jeonghanlee/mdbook:0.5.4` | No `WARN` or `ERROR` line, no broken link, and counts above 0 |
| T4 | Failure conditions | The commands of the two workflow steps on a copy of the repository with a failed include and on one with a broken link, each beside the same command on the copy without the fault: four runs | Same | The commands with the fault end with a non-zero status and name it; the two without it end with status 0 |
| T5 | Delivery | The workflow on the commit of `master` that holds the change, once | GitHub Actions | Both jobs pass |

A run is repeated only when the environment made it Incomplete, when a changed copy was run against a corrected prediction, or after the bytes of the test or of the program changed.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-26T18:40Z (2026-12-26 10:40 PST) | Linux host, Debian 13, Perl 5.40.1 | Passed | `tests/book/test_check_book.bash`: 8 checks passed and 0 failed. First 16 digits of the SHA-256 of the files of this run and of T2 to T4: `check_book.pl` 9ba776870e049ce5, `test_check_book.bash` 64842a29475e62ed, `run_mutations.pl` 53dfaeea7613b966, `mutations/check_book.json` 192904c71606340e |
| T2 | 2026-12-26T18:40Z (2026-12-26 10:40 PST) | The same host; `tests/book/run_mutations.pl` with the eight rows of its table | Passed | The unchanged program passed the 8 checks, and each of the eight copies failed the checks that its row names, written before the series, and no other. The row of a link of an anchor alone names `missing-anchor` beside `same-page-anchor`, added before the series from the tree of that check, which has such a link |
| T3 | 2026-12-26T18:41Z (2026-12-26 10:41 PST) | The same host, image `jeonghanlee/mdbook:0.5.4`, on a copy of the files of the working tree | Passed | `mdbook build` ended with 0 and printed no `WARN` or `ERROR` line; after the cleanup `check_book.pl public` read 22 pages and 1030 links, 0 broken, and ended with 0; no non-HTML file was left below the two directories |
| T4 | 2026-12-26T18:41Z and 18:42Z (2026-12-26 10:41 and 10:42 PST) | The text of the run steps of `docs.yml`, run with `sh -e` in the image on four copies | Passed | On each of the two copies without a fault the three steps ended with 0 and the check read 1030 links, 0 broken. On the copy with a link to `no-such-page.md` in `introduction.md` the build and cleanup steps ended with 0 and the check step ended with 1, naming the link; 3 broken links, one on each page that holds the text. On the copy with an include of a missing file in `introduction.md` the build step ended with 1 on the `ERROR` and `WARN` lines, although mdBook ends such a build with status 0. The fault of this pair was a missing chapter in the accepted plan; the owner replaced it on 2026-12-26, because mdBook itself fails that build with status 101 and the run would not show the new check |
| T5 | 2026-12-26T18:46Z (2026-12-26 10:46 PST) | GitHub Actions, run 51992053203 of `Deploy Docs` on the commit `13c4bd8` | Passed | Both jobs ended with success; the step of the new check printed 22 pages, 1030 links, 0 broken, as T3 |

##### Closure Evidence

- The second-person pass of 2026-12-26 returned no finding above its severity floor after its findings were applied.
- Landing: the commit `13c4bd8` holds the change. On 2026-12-26T18:46Z (2026-12-26 10:46 PST), after a fetch, `origin/master` was at `13c4bd8`, with the 7 paths of the commit.

#### Summary

A continuous integration job builds the documentation book with the same tool as the local build of `docs/book-build.md`, and fails on a build warning, on a leftover file and on a broken internal link or anchor. The repository holds no workflow file, and nothing publishes the book. The text of the proposal, `docs/book-automation-proposal.md`, was moved into this detail by D26; its last committed state is `477150e`.

##### Scope

- The build and check steps of an automated job and the inputs it needs:
  1. Check out the repository at the commit under test.
  2. Run the build command of the local procedure in the container.
  3. Remove the non-Markdown files that no page links to, as in the local procedure.
  4. Fail the job when the build prints a warning, when a non-HTML file remains below `public/snmp-performance` or `public/powernet-460-review`, or when a checker finds a broken internal link or anchor in the rendered pages.
  5. Store `public` as a job artifact for inspection.
- Toolchain: the container image `jeonghanlee/mdbook:0.5.4` (mdBook 0.5.4, no plugin), the same tag as `docs/book-build.md`. The tag selects the tool version; a registry tag can be replaced, so an immutable image identity requires a digest recorded for the build.
- Link checker: the local check reads every rendered page, resolves each internal link against the output tree, and compares each anchor with the `id` attributes of the target page. The repository does not ship this checker.

Out of scope: the hosting target, the publication step, and the credentials for either. Each needs a separate decision and its own observed result.

##### Completion Criteria

- The three open questions under Dependencies And Decisions are decided, each with its date.
- The job runs on a commit of `master`, builds the book, and stores `public` as an artifact.
- The job fails on each of the three conditions of step 4, shown by one run for each.

##### Dependencies And Decisions

- D26 (2026-12-18) places this work here and removes the proposal page.
- Open, and the reason for the status: whether the repository ships the link checker as a tracked tool; which continuous integration system runs the job; whether and where the book is published, and who authorizes it. After a dated decision on these, the row moves to Not started, Deferred, or a retirement.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Record the decisions on the three open questions.
2. Write the job from the steps under Scope, and the checker in the place the decision names.
3. Run the job on a clean commit, then once for each failure condition.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Build | The job on a commit of `master` | The continuous integration system the decision names, image `jeonghanlee/mdbook:0.5.4` | The job passes and stores `public` |
| T2 | Failure conditions | One run for each: a page that makes the build warn, a non-HTML file left below one of the two directories, a broken internal link or anchor | Same | The job fails each time, for the condition introduced |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | none | Pending | none |
| T2 | Not run | none | Pending | none |

##### Closure Evidence

- none

#### M17 - Lost requests counted by the module database tool

Origin: 0.2.0 / M17
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`classify()` of `docs/snmp-performance/tools/run_module_database.py` counts as lost a record with status `COMM` and an empty message. A record of a unit that does not answer carries the message `no reply` (`snmp3App/src/DeviceSupport.cpp`), so such a record is counted under `other_alarms` and the `lost` of its pass stays 0. `docs/snmp-performance/test-reference.md` defines a lost request as a processing of a record with status `COMM`, other than an unsent record, and leaves a pass with a lost record out of the valid passes. The stop rule on lost requests is not affected: in a `--once` run the monitor path of the tool (`Watch`) applies it during the pass and counts by the term of the page. A rehearsal on the fixture on 2026-12-22 (2026-12-21 PST) showed both with the unchanged `classify()`: with the response of one group request of a pass dropped, the pass reported `lost` 0 and `other_alarms` 28 and was counted among the valid passes (two of two), while `Watch` counted one lost request; with the responses of two dropped, the run stopped with `loss-above-0.5-percent`.

##### Scope

- The count of lost requests of `classify()` agrees with the term `lost` of `docs/snmp-performance/test-reference.md`: a processing of a record with status `COMM`, other than an unsent record. With it, a pass of a `--once` run that lost a request is left out of the valid passes (`valid_passes`, `pass_p50_ms`). The monitor path of the tool (`Watch`) already counts by that term and is not changed.
- The page and the tool state one definition: the description at the head of the tool is corrected, and a difference between the metric `Lost requests` and the term `lost` of the page is reported to the owner.
- The test leaves requests without a reply at the proxy of the fixture, `tests/rewrite/helpers/udp_fault.py`, which already drops responses. Its controlled mode gets a word that drops the responses of a stated number of requests, and the tool gets the option `--drop-responses` that starts it so for the first pass; both are for the test only.
- The pages that describe the proxy and the tool name the new word and option: the section Fault Helper And Interpretation of `docs/snmp-performance/tools/README.md` and the section Module tool options of `docs/snmp-performance/test-reference.md`.
- The suites that use the controlled mode of the proxy run again unchanged with the changed `udp_fault.py`: the cases `alarm-flow`, `chain-flow` and `numeric` of `tests/rewrite/test_records.py`, the case `retirement-flow` of `tests/rewrite/test_records.bash`, and the phase `adapter` of `tests/rewrite/test_native.py`.

Out of scope: the other counts of the tool (a record with a status other than `COMM` is not checked), the criteria of the performance tests, and new measurements on a unit.

##### Completion Criteria

- In a `--once` run against the fixture agent in which one request of a pass gets no reply, that pass reports one lost request and is left out of the valid passes.
- With the change removed, the same run reports no lost request for that pass and counts it among the valid passes.
- The behavior that the change must keep holds: a run with every reply reports no lost request and counts every pass as valid, a run in which two requests of a pass get no reply stops with `loss-above-0.5-percent` as before the change, one group request without a reply counts once, and without groups a record without a reply counts as one request.
- Each check that the change makes pass was seen to fail on the unchanged tool, and the mutation was seen to fail the checks the plan names.
- The two pages name `drop-count` and `--drop-responses`, and the suites of Scope pass with the changed proxy.

##### Dependencies And Decisions

- D34 (2026-12-19) places this work here.
- D49 (2026-12-25) opens the unit again for the record state of an invalid pass.
- The owner fixed the way of the test on 2026-12-21: the loss is made at the proxy of the fixture, the definition is the term `lost` of the page, and a status other than `COMM` is not checked.
- The owner added the two pages and the run of the suites that use the controlled mode on 2026-12-22 (2026-12-21 PST), and placed the difference between the metric `Lost requests` and the term `lost` of the page in M20 by D41.
- The owner had the plan revised after a rehearsal on 2026-12-22 (2026-12-21 PST), because the reading of the code showed that the stop rule of a `--once` run does not use `classify()`.
- The owner removed the control check of an unsent record on 2026-12-22 (2026-12-21 PST): no record of the rehearsal carried the message `deadline before send`, with `--groups on` and deadlines of 20, 3 and 1 ms or with `--groups off` and deadlines of 200 and 50 ms. The group requests that expired did not reach the proxy (27 application requests for 28 group requests at 20 ms, none at 3 and 1 ms). Their records carried an empty message, which the module gives to a request already handed to the worker, or `no reply`, which it gives to every expired request of an endpoint that has not answered since a timeout, and the tool counts both as lost.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-22 (2026-12-21 PST), as revised after the rehearsal and with the control check of an unsent record removed; the two pages and the run of the suites (T4) added by the owner on the same day
Implementation Authorization: authorized by the owner on 2026-12-22 (2026-12-21 PST); step 9 and T5 added and authorized on 2026-12-25 (D49)
Superseded Plan Artifacts: none

1. Give the controlled mode of `udp_fault.py` a word that drops the responses of a stated number of application requests and logs each one, and give `run_module_database.py` the option `--drop-responses` that starts the proxy so for the first pass.
2. Rehearse on the unchanged `classify()`: one run with one response dropped and one with two, and read from their output the counts of the pass, `requests_per_pass`, and the events of the proxy with the number of application requests of one pass. The runs are not counted.
3. Run the checks A, B, C and E on the unchanged `classify()` (T1): B and E fail because the `lost` of the pass is 0 and the pass is counted as valid.
4. Change the condition of `classify()` to the term of the page and correct the description at the head of the tool.
5. Run the checks A, B, C and E on the changed tool (T2), and the mutation M1 on a scratch copy of it (T3).
6. Record how a request that ends when the tool closes the IOC appears in the counts, and report to the owner whether the metric `Lost requests` and the term `lost` of the page agree.
7. Name the word `drop-count` and the option `--drop-responses` in the two pages of Scope.
8. Run the suites of Scope that use the controlled mode of the proxy (T4).
9. On the decision D49: let a pass that ends the run as invalid keep the result of `classify()` on the record state at the stop, say so in `docs/snmp-performance/test-reference.md`, and run T5.

##### Checks and mutations (T1 to T3)

Every check is one `--once` run of `run_module_database.py` with `--passes 2` against the fixture agent through the proxy, on the real path: the tool starts the IOC, the IOC reads the agent, and the tool reads the state back from the records. The proxy drops responses in the first pass only. The tool counts a group request as one request with `--groups on` and a record as one request with `--groups off` (`requests_per_pass` of its result). The checks A to C run with `--groups on`: the rehearsal showed `requests_per_pass` 14 for the default object list of 358 objects and 14 application requests of a pass at the proxy, so one request on the wire is one group request. Check E runs with `--groups off` and `--max-varbinds 1`, where one request on the wire is one record; its run reads `requests_per_pass` and the application requests of a pass at the proxy, and when they differ the expected values of E are settled with the owner before it is judged. The expected `lost` is the number of requests, in that unit, whose responses the proxy dropped in the pass. Before a check is judged, the events of the proxy show how many responses it dropped; without them the check is Incomplete. Each run records the SHA-256 of the tool.

| Check | Mode | Responses dropped in the first pass | Expected | It shows | On the unchanged `classify()` |
| --- | --- | --- | --- | --- | --- |
| A | `--groups on` | none | `lost` 0 in both passes, `valid_passes` 2 | Kept: a run with every reply | passes |
| B | `--groups on` | of one group request | first pass `lost` 1 and `other_alarms` 0, `valid_passes` 1, no stop | The defect is gone; a group request counts once | fails: `lost` 0, `other_alarms` 28, `valid_passes` 2 |
| C | `--groups on` | of two group requests | the run stops with `loss-above-0.5-percent` | Kept: the stop by the monitor path | passes |
| E | `--groups off`, `--max-varbinds 1` | of one request | first pass `lost` 1, `valid_passes` 1, no stop | The defect is gone without groups: a record counts as a request | fails: `lost` 0, `valid_passes` 2 |

Rule 6 stops at two or more lost requests above 0.5 percent of the requests of the pass. In check C two of the 14 group requests are about 14 percent, far above it; in checks B and E one lost request is below the count of two.

| Mutation | Change in a scratch copy of the changed tool | Checks that must fail |
| --- | --- | --- |
| M1 | The condition of `classify()` as it is before the change | B, E |

The checks A and C fail under no mutation of this table, because `classify()` does not decide them: a run that stops ends before `classify()` is called. They are listed as controls of the harness and not as proven checks. That `classify()` still counts an unsent record as unsent and not as lost is not proven by a `--once` run.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Tool | The checks A, B, C and E on the unchanged `classify()` | Linux host, fixture agent and proxy | B and E fail because the `lost` of the first pass is 0 and the pass is counted as valid; A and C pass |
| T2 | Tool | The checks A, B, C and E on the changed tool | Linux host, fixture agent and proxy | All four pass, and the events of the proxy show the dropped responses of each |
| T3 | Tool | The mutation M1 on a scratch copy of the changed tool, after a copy with no mutation passes the four checks | Linux host, fixture agent and proxy | M1 makes B and E fail, each with the counts the table names |
| T4 | Tool | The suites of Scope, each run once as `tests/rewrite/README.md` gives it, with the changed `udp_fault.py` | Linux host, the built products, loopback agents and proxies | Each suite reports its own pass |
| T5 | Tool | One pass with `--once` in which requests expire unsent (one object in each request, replies 100 ms late, a deadline of 1000 ms): on the tool before the change of D49, on the changed tool, and on a copy whose `classify()` leaves out the test for the unsent message | Linux host, fixture agent and proxy | Each run ends as invalid with exit 12. Before the change the pass keeps no record state; the changed tool keeps `unsent` and `lost` as its watch counts them; the copy counts the unsent records as lost |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-22T00:50Z to 00:51Z (2026-12-21 16:50 to 16:51 PST) | Linux host of the laboratory, fixture agent `snmp3NativeAgent` and the proxy `tests/rewrite/helpers/udp_fault.py` in its controlled mode, EPICS Base 7.0.10, SNMPv3, `--once --delays 0 --passes 2`, the default object list of 358 objects, the products of the build tree, not rebuilt for this unit, which `make -q` reported up to date with the source of the commit `2ade6dd` (SHA-256 `snmp3Ioc` `9a662193d61555674ac371f95f59f5df6e511784ac02e32abd3219ed55020086`, `snmp3Worker` `0bdb54073cea6d76a5cd3fa9a6e5e60970f766fd9bd4b339f2c096ee0c08ec36`, `libsnmp3.so.1` `679d9023d93293700b6bf4559bca1ad66785afc03cfde90cbe9f23cd171b2821`, `snmp3NativeAgent` `95bffcd1ac7adc6c54d2168b0bee35986c3e5452e8332286c804291e0cc3a798`, unchanged in T1 to T3); checks A to C with `--groups on`, check E with `--groups off --max-varbinds 1`. `run_module_database.py` with `--drop-responses` and the unchanged condition of `classify()`, SHA-256 `e786f694f512135fc7e105e179ce98d70bd2e742aa5dfd43c09eea861bc03a77` | Passed: B and E fail and A and C pass, as predicted | A: no response dropped, `lost` 0 in the first pass, `valid_passes` 2. B: the proxy dropped one response; `Watch` counted one lost request, `classify()` reported `lost` 0 and `other_alarms` 28, `valid_passes` 2, no stop. C: the proxy dropped two responses; the run stopped with `loss-above-0.5-percent` in the first pass, exit 10. E: the proxy dropped one response; `requests_per_pass` 358 and 716 application requests at the proxy for two passes, so one request on the wire is one record; `classify()` reported `lost` 0 and `other_alarms` 1, `valid_passes` 2. The run directories are kept outside the repository |
| T2 | 2026-12-22T00:52Z to 00:53Z (2026-12-21 16:52 to 16:53 PST) | Linux host of the laboratory, fixture agent `snmp3NativeAgent` and the proxy `tests/rewrite/helpers/udp_fault.py` in its controlled mode, EPICS Base 7.0.10, SNMPv3, `--once --delays 0 --passes 2`, the default object list of 358 objects, the products of the build tree, not rebuilt for this unit, which `make -q` reported up to date with the source of the commit `2ade6dd` (SHA-256 `snmp3Ioc` `9a662193d61555674ac371f95f59f5df6e511784ac02e32abd3219ed55020086`, `snmp3Worker` `0bdb54073cea6d76a5cd3fa9a6e5e60970f766fd9bd4b339f2c096ee0c08ec36`, `libsnmp3.so.1` `679d9023d93293700b6bf4559bca1ad66785afc03cfde90cbe9f23cd171b2821`, `snmp3NativeAgent` `95bffcd1ac7adc6c54d2168b0bee35986c3e5452e8332286c804291e0cc3a798`, unchanged in T1 to T3); checks A to C with `--groups on`, check E with `--groups off --max-varbinds 1`. `run_module_database.py` with the changed condition of `classify()`, SHA-256 `e9301c922943accbdaabe29df8eb74f24c8f57b2079d6571eda4c790d83bc7da`; `fixture_harness.py` `9284d49991954a1c8b786c33f8889eaccab83c9b7093f5944b6fd5934d9fe06f` and `udp_fault.py` `5cd2d5c9a3f4f9c41b4d3dac6984a09f89872463d8b2971ce7e31b5b94c4dd09` in T1 to T3 | Passed: all four checks give the expected values | A: `lost` 0, `valid_passes` 2. B: one response dropped; first pass `lost` 1 and `other_alarms` 0, `valid_passes` 1, no stop. C: two responses dropped; stop `loss-above-0.5-percent`, exit 10. E: one response dropped; first pass `lost` 1 and `other_alarms` 0, `valid_passes` 1, no stop. Step 6, read from the code and not run: `DeviceSupport.cpp` gives the status `COMM` to a request that ends in a timeout (message `no reply`), a failure to open or to send, a cancellation, a deadline after it was sent (or before, with the message `no reply`, while its endpoint has not answered since a timeout), a loss of the worker or the stop of the IOC (`Stopping`), and to a record of a unit whose engine ID changed or is unverified, whether or not a request was sent or answered, so the term `lost` of the page covers more than the metric `Lost requests` ("a timeout or send failure"); a request answered with `Stopping` is not counted by the tool, because the numbers of a stopped run are taken before the IOC is closed and `classify()` is not called after a stop. The run directories are kept outside the repository |
| T3 | 2026-12-22T00:52Z to 00:54Z (2026-12-21 16:52 to 16:54 PST) | Linux host of the laboratory, fixture agent `snmp3NativeAgent` and the proxy `tests/rewrite/helpers/udp_fault.py` in its controlled mode, EPICS Base 7.0.10, SNMPv3, `--once --delays 0 --passes 2`, the default object list of 358 objects, the products of the build tree, not rebuilt for this unit, which `make -q` reported up to date with the source of the commit `2ade6dd` (SHA-256 `snmp3Ioc` `9a662193d61555674ac371f95f59f5df6e511784ac02e32abd3219ed55020086`, `snmp3Worker` `0bdb54073cea6d76a5cd3fa9a6e5e60970f766fd9bd4b339f2c096ee0c08ec36`, `libsnmp3.so.1` `679d9023d93293700b6bf4559bca1ad66785afc03cfde90cbe9f23cd171b2821`, `snmp3NativeAgent` `95bffcd1ac7adc6c54d2168b0bee35986c3e5452e8332286c804291e0cc3a798`, unchanged in T1 to T3); checks A to C with `--groups on`, check E with `--groups off --max-varbinds 1`. Two scratch copies of the changed tool directory, run with `SNMP3_ROOT` naming the repository: one with no mutation (SHA-256 of `run_module_database.py` `e9301c922943accb...`, equal to T2) and one with M1 (`88c23a4d9905bf29e6faf07e21510c8c3d52539bc3d34996388280b6fc23e764`, the condition `not msg` restored, applied once and the copy differing) | Passed: M1 makes B and E fail, as predicted | The copy with no mutation gave the values of T2 in the four checks. With M1: B reported `lost` 0, `other_alarms` 28 and `valid_passes` 2; E reported `lost` 0, `other_alarms` 1 and `valid_passes` 2; A and C gave the values of T2, so they stay controls of the harness. The run directories are kept outside the repository |
| T4 | 2026-12-22T01:00Z to 01:02Z (2026-12-21 17:00 to 17:02 PST) | Linux host of the laboratory, the products of T1 to T3, `udp_fault.py` with SHA-256 `5cd2d5c9a3f4f9c41b4d3dac6984a09f89872463d8b2971ce7e31b5b94c4dd09` (the changed proxy), each suite once as `tests/rewrite/README.md` and `docs/snmp-native-verification.md` give it | Passed: all five suites pass | `test_records.py --case alarm-flow` 110 checks, `--case chain-flow` 104, `--case numeric` 26, `test_records.bash --case retirement-flow` 101, and `test_native.py --phase adapter` 937, each with `passed` true, `aborted` false, no failed check and exit 0. Each run logged events `fault_controlled` of the proxy (105, 110, 1100, 102 and 1), so the controlled mode was exercised. The run directories are kept outside the repository |
| T5 | 2026-12-25T19:38Z (2026-12-25 11:38 PST) | Linux host of the laboratory, the fixture agent and proxy of the build of `0d92751`, the 38 objects of the tier `state`; `run_module_database.py` with SHA-256 `e9301c922943accbdaabe29df8eb74f24c8f57b2079d6571eda4c790d83bc7da` before the change (the file of the commit `83fbce1`) and `dde60cdb5c997aa10349645341f84a60a3cf106efb19ee9f400b158a5e011586` changed | Passed | The three runs ended with exit 12 and `ended_early` `unsent`, their watch counting `unsent` 18 and `lost` 1. Before the change the pass had no `alarms`. The changed tool kept `unsent` 18, `lost` 1, `read` 0, `other_alarms` 1 and `invalid` true. The copy kept `lost` 19. The outputs are kept outside the repository |

##### Closure Evidence

- T1 to T4 passed on 2026-12-22 (2026-12-21 PST) (Verification Results), and the change and this record passed a second-person review before the commit.
- Opened again by D49 (2026-12-25). Before the change of that day the tool did not call `classify()` with an unsent record, because `Watch` ended the run first. `run_module_database.py` now reads the record state of a pass that ends the run as invalid, before the IOC is closed, and keeps the result of `classify()` in `passes[].alarms`; `docs/snmp-performance/test-reference.md` says so. Shown at 2026-12-25T19:38Z (2026-12-25 11:38 PST) on the fixture, with one pass of the 38 objects of the tier `state`, one object in each request, replies 100 ms late and a deadline of 1000 ms, each run ending with exit 12: the tool before the change kept no record state; the changed tool kept `unsent` 18 and `lost` 1, the numbers of its watch, and `other_alarms` 1; a copy whose `classify()` leaves out the test for the unsent message kept `lost` 19 (T5). Two more runs, with a copy that prints the record states, showed where `other_alarms` 1 comes from: at the stop 35 of the 38 records had processed, two were still undefined, and one was read with the severity `INVALID` and the status `NO_ALARM`; the tool reads the severity, the status and the message of all records one after the other, and the pass was still running.
- Landing of the change of D49: the commit `130d4cf` carries the tool and its page and `1bd574a` the record; both were observed on `origin/master` at 2026-12-25T20:20Z (2026-12-25 12:20 PST) after a fetch (`git rev-parse HEAD '@{upstream}'` printed the same commit twice). The tool on `origin/master` has the SHA-256 of the changed file of T5. The change passed two second-person reviews on 2026-12-25; the four findings of the first were corrected, and the second had none.
- The difference between the metric `Lost requests` and the term `lost` of the page is not resolved here; it is M20 (D41).
- A third-person review on 2026-12-22 (2026-12-21 PST), after the landing below, repeated the checks A, B, C and E on the landed tool with the results of T2. It corrected the statements of this record on the expired requests of the rehearsal and on the ends with status `COMM`. By the owner's word the page `docs/snmp-performance/test-reference.md` also states how a deadline that is too short appears; that correction is no completion criterion of this unit and is in the commit that carries this closure.
- Landing: the commit `83fbce1` carries the change of the tool, the proxy and the two pages, and `35ed278` the record of the checks; `35ed278` was observed on `origin/master` at 2026-12-22T03:51Z (2026-12-21 19:51 PST) after a fetch (`git rev-parse HEAD @{upstream}` printed the same commit for both). The SHA-256 of `run_module_database.py`, `fixture_harness.py` and `udp_fault.py` on `origin/master` equal those of T2.

#### M18 - Result record size in the group frame check of the configuration

Origin: 0.2.0 / M18
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

In the code of `0.2.0`, the check of a declared group at the load of a configuration (`validateGroups` of `snmp3App/src/Config.cpp`, the rejection `group exceeds the request frame`) adds 48 bytes for each member to the response total. A result record is 52 bytes before its value (`ResultRecordBytes` of `snmp3App/src/Ipc.h`), and the scheduler, the supervisor and the channel use 52; `docs/snmp-worker-reference.md` gives the result maximum as `8 + sum(52 + R)`. The check at load of `0.2.0` is therefore looser than the account at run time by 4 bytes for each member, at most 4096 bytes for 1024 members against the limit of 2097152 bytes.

The same function runs when a record that names its object in its own link (`@<session> <object> group=<label>`) is initialized. There the record that takes the group above the limit is rejected alone with `record initialization rejected`, and the IOC starts without it. With the change this also happens to a record that takes its group between the two totals; the unchanged code registers it.

By the code, a group between the two totals does not fail at run time: `Scheduler::dispatch` ends the batch at the member that would exceed the limit, and that member leaves in a next request, so the group is read in two requests and no message says so. T2 showed it on 2026-12-22 (2026-12-21 PST) (Verification Results). Only a group with octets members can come near the limit: 1024 members of any other type need at most 1118216 bytes. The capacities add up to nearly 2097152 bytes with two members and to about 1.5 MB with 1024 members of 128 arcs. By the charge formulas of `docs/snmp-worker-reference.md`, the records of such a group need about 25 MB or more of the queue of the address, above its default limit of 16777216 bytes, so the split needs a limit raised with `snmp3QueueLimit`.

##### Scope

- The check at load uses the size of a result record that the channel uses. The change is in the one function that checks a configuration file and a record that names its object in its own link.
- The configuration cell `tests/rewrite/test_config.bash` gets one case on each side of the limit, and its mutation table `tests/rewrite/mutations/config.json` one row for each of the two cases.
- The behavior at run time of a group that passes the present check and exceeds the frame is observed and recorded.

Out of scope: the limits themselves, the request total of the same check, groups away from the limit, the mutations C1 to C8 of the table, a run on a unit, and a test of the changed check on a record that names its object in its own link: both paths call the same function, and T1 tests it through a configuration file. `docs/snmp-rewrite-config.md` already states the rule that the change implements and is not changed.

##### Completion Criteria

- A configuration whose group exceeds the response frame by the account of 52 bytes, and not by the account of 48, is rejected at load with `group exceeds the request frame`.
- With the change removed, the same configuration loads.
- The behavior that the change must keep holds: a configuration whose group equals the limit by the account of 52 bytes loads, and the other checks of the configuration cell pass.
- Each of the two new cases was seen to fail under the mutation that the plan names for it.
- What the code of `0.2.0` does at run time with a group between the two totals is recorded in this detail.

##### Dependencies And Decisions

- D34 (2026-12-19) places this work here.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-22 (2026-12-21 PST)
Implementation Authorization: authorized by the owner on 2026-12-22 (2026-12-21 PST)
Superseded Plan Artifacts: none

1. Observe the run time on the unchanged code (T2).
2. Use `ipc::ResultRecordBytes` in the response total of `validateGroups` (`snmp3App/src/Config.cpp`).
3. Add the two cases of the table below to `tests/rewrite/config_fixtures.pl`, and the rows C9 and C10 to `tests/rewrite/mutations/config.json`.
4. Build the products, and build the two mutants in scratch copies of the tree.
5. Run the configuration cell on C9, on the changed tree, and on C10 (T1).

##### Cases and mutations (T1)

Both cases are a group of two octets bindings with the nine-arc object identifier of the binding `Text` of the seed configuration, so one member needs `52 + 4 + 36 + 8` bytes and its capacity. The expected result comes from the result maximum and the limit of `docs/snmp-worker-reference.md`, not from the code under test. The present case `group-over-frame` exceeds the limit by 200 bytes with the account of 48, so it does not show the defect.

| Case | Capacities | Total with 48 | Total with 52 | Unchanged code | Changed code |
| --- | --- | --- | --- | --- | --- |
| `group-over-result-maximum` | 1048576 and 1048376 | 2097152 | 2097160 | loads | rejected with `group exceeds the request frame` |
| `group-at-result-maximum` | 1048576 and 1048368 | 2097144 | 2097152 | loads | loads |

| Mutation | Change in a scratch copy of the changed tree | Check that must fail |
| --- | --- | --- |
| C9 | The 48 of the unchanged code | `group-over-result-maximum_exit` |
| C10 | One byte more for each member (`ipc::ResultRecordBytes + 1`) | `group-at-result-maximum_exit` |

C9 is the unchanged code with the new cases, so its run also shows that the case reproduces the defect. The cell stops at the first stage with a failed check; a mutant counts only when the failed check is the one the table names. The judge of the cell names a mutant run by the SHA-256 of `Config.cpp` and of the products it used.

##### Observation at run time (T2)

The IOC of the unchanged code reads the two octets objects `1.3.6.1.4.1.53864.4.6.0` and `1.3.6.1.4.1.53864.4.27.0` of the fixture agent through the proxy `tests/rewrite/helpers/udp_fault.py` with SNMPv2c, so the log of the proxy names the number of values of each request. Two waveform records of one group are processed together ten times, each time after both records have ended the time before, with `snmp3QueueLimit` raised to 67108864 bytes. The two runs differ only in the capacity of the second binding. The objects have ten arcs and not nine, so the second capacity is 8 bytes smaller than in T1 for the same totals.

A throwaway script makes the two runs and is not added to the repository. It starts the agent, the proxy and the IOC as `tests/rewrite/test_request_sizing.bash` does, and processes the two records through one fanout record as `tests/rewrite/db/request-sizing.db` does.

| Run | Capacities | Total with 48 | Total with 52 | Expected by the code |
| --- | --- | --- | --- | --- |
| Group at the limit | 1048576 and 1048360 | 2097144 | 2097152 | 10 requests with two values each |
| Group between the totals | 1048576 and 1048368 | 2097152 | 2097160 | 20 requests with one value each |

The run of the group at the limit is the control: the scheduler also splits a group whose second record arrives more than 500 microseconds after the first, so the observation is Incomplete unless each of its ten requests has two values. The run between the totals has no pass or fail; what it shows is recorded.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Configuration | `tests/rewrite/test_config.bash`, once on C9, once on the changed tree, once on C10 | Linux host, products built from each tree | C9 fails `group-over-result-maximum_exit`, the changed tree passes every check, C10 fails `group-at-result-maximum_exit` |
| T2 | Run time | The two runs of the table above on the unchanged code, by a throwaway script | Linux host, shipped products, fixture agent and proxy | The control shows ten requests with two values each; the number of requests and of values of each request of the other run is recorded |

Size: two new cases, two mutations, three runs of the configuration cell and two runs of an IOC. A run that is Incomplete because of the environment is repeated once; a result that differs from the expected one stops the work and is reported. Each run keeps its output, its exit status and the SHA-256 of the files it used. No comparison of times and no large volume of evidence is part of these tests.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-22T05:43Z to 05:46Z (2026-12-21 21:43 to 21:46 PST) | Linux host of the laboratory, EPICS Base 7.0.10, the products built from each tree; `config_fixtures.pl` with SHA-256 `2e17405b83b581b6b3306cb81d3c7a9bc3269017e9b71dbf8db5fc06135a4a75` and `snmp3ConfigTest` with `7f84a5089bbffcb8883a9bf6504d9046449fe1e07e487eeb5f53aef88719a8a8` in the three runs; `Config.cpp` with SHA-256 `a9865198d38ac2d401d3d67f4ec0ea53fee6533411eadc3ac6cbfe10c0574500` in C9 (the bytes of the commit `5ed864f`), `b1b6210252969b61915bb83bfd557352b0e50864f58e30d2eb762e9e513f63fb` in the changed tree and `ee06731f574cdb8d28e3f4cb4f71f5ecc6788f6606ee7c956aed6146e142ee41` in C10 | Passed: each run ends as the plan names | C9: exit 1, the only failed check is `group-over-result-maximum_exit`, because the configuration was accepted (`candidate rejected` is the assertion that failed). Changed tree: exit 0, 727 checks, all passed; `group-over-result-maximum` is rejected with `group exceeds the request frame` and `group-at-result-maximum` loads. C10: exit 1, the only failed check is `group-at-result-maximum_exit`, with `group exceeds the request frame`. In each run the case `V3.3_wrong_owner` is listed under `not_run`, because the user of the run cannot create a file of another owner. The run directories are kept outside the repository |
| T2 | 2026-12-22T05:42Z (2026-12-21 21:42 PST) | Linux host of the laboratory, EPICS Base 7.0.10, fixture agent and proxy in the mode `pass`, SNMPv2c; the products of the commit `5ed864f`, whose `snmp3App` equals that of the tag `0.2.0` (SHA-256 `snmp3Ioc` `9a662193d61555674ac371f95f59f5df6e511784ac02e32abd3219ed55020086`, `snmp3Worker` `0bdb54073cea6d76a5cd3fa9a6e5e60970f766fd9bd4b339f2c096ee0c08ec36`, `libsnmp3.so.1` `679d9023d93293700b6bf4559bca1ad66785afc03cfde90cbe9f23cd171b2821`), equal in the two runs | Observed: a group between the two totals is read in two requests | Control, the group at the limit: 10 requests at the proxy, each with two values. Group between the totals: 20 requests, each with one value, two in each of the ten rounds. In both runs every record ended each round with severity `NO_ALARM` and its five bytes, and the IOC printed no line on the split; `splits` of the runtime report stayed 0, because it counts the reductions after a rejection of the unit. The two records of a round reached the scheduler within 22 microseconds in the control and 20 in the other run (`burstSpanMaxUs`), below the 500 microseconds after which it splits a group for time. The run directories are kept outside the repository |

##### Closure Evidence

- T1 passed and T2 was observed on 2026-12-22 (2026-12-21 PST) (Verification Results), and the change and this record passed a second-person review before the commit.
- Shown on 2026-12-25T10:35Z to 10:53Z (2026-12-25 02:35 to 02:53 PST) by the initialization of an IOC on the Linux host, with the records added to a copy of the case `wrong-records` of `tests/rewrite/test_reply_driven.bash` that is kept outside the repository: two `waveform` records that name one object of 10 arcs in their own links and share a group, the first with 1048576 elements. With 1048360 elements in the second, which brings the group to the limit, the changed code and the code of `0.2.0` both accept the two records. With 1048364, between the two totals, and with 1048368, at the total of the code of `0.2.0`, the changed code rejects the second record alone with `record initialization rejected` and the IOC completes its initialization; the code of `0.2.0`, the source of the commit `0354849`, accepts it.
- `CHANGELOG.md` has no section for a release after `0.2.0` and does not state yet that a group between the two totals is now rejected.
- Landing: the commit `6f324be` carries the change, the two cases, the two mutations and the record of the checks; it was observed on `origin/master` at 2026-12-22T06:20Z (2026-12-21 22:20 PST) after a fetch (`git rev-parse HEAD` and `git rev-parse origin/master` printed the same commit). The SHA-256 of `Config.cpp` and `config_fixtures.pl` on `origin/master` equal those of the changed tree of T1.

#### G2 - Legacy IOC for the comparison on the laboratory units

Origin: 0.2.0 / G2
GitHub Issue: none
Status: Complete

##### Summary

The runs of M19 use the installed legacy module `snmp-1.1.0.4ja` and the module `0.2.0` on the same two laboratory units. The legacy IOC of the comparison of the tag `0.1.0` (M2 and M20 of its register) was built against the distribution Base and linked to that module; it runs on the laboratory host with the record set and the settings of the comparison (Verification Results).

##### Completion Criteria

- An IOC linked to the installed legacy module `snmp-1.1.0.4ja` runs on the laboratory host with a record set whose objects equal those of the record set of the module `0.2.0` in the comparison, and with the settings of the deployed IOC (timeout 2 s, one retry, `MAXOIDS` per host).

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-21T04:19Z (2026-12-20 20:19 PST) | Passed: the legacy IOC loads with 326 `Snmp` input records and exits with no process left; started on the two units for 20 s with `measure_run.pl --check-only --check-seconds 20`, it read both units with GET only, the values of both advanced (9 on PDU1, 15 on PDU2), and no record was in alarm; its list of input records equals the list of the candidate in Release Verification 7 (328 lines, no difference after sorting); its startup file sets `SessionTimeout` 2000000 microseconds, `SessionRetries` 1 and `MAXOIDS` 20 for PDU1 and 50 for PDU2 with `WRITE_EN=#`, so it holds no outlet command record | the load check `st.check` of the legacy IOC (exit 0, no `iocInit`), the run of `measure_run.pl --check-only` (exit 0, `check` of both units `ok` and `advancing`), `sort` and `diff` of the two input lists, and the startup file of the legacy IOC |

##### Closure Evidence

- The legacy IOC of the comparison of the tag `0.1.0`, linked to the installed module `snmp-1.1.0.4ja`, runs on the two laboratory units with the record set and the settings of the comparison (Verification Results, 2026-12-21 (2026-12-20 PST)).

#### M19 - Comparison of 0.2.0 with the legacy module in numbers

Origin: 0.2.0 / M19
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`docs/why-snmp3.md` states five operating problems of the legacy module and what the module `0.2.0` guarantees against each. The review of the legacy source (`docs/legacy-review.md`) is a reading of source with no measurement on a unit. The legacy module was measured against the candidate on the same two units in the register of the tag `0.1.0` (M2 and M20, with the installed module `snmp-1.1.0.4ja`) and in Release Verification 7 of this document, but those numbers are spread over several records, were taken in different sessions, and do not cover the start of the IOC. This unit collects them in one table and then measures both modules again in one session.

##### Scope

- The collection (T1): the numbers recorded for the legacy module and for `0.2.0` (the steady-state interval, the error lines of the IOC log, the effect of a link cut on the other unit, and the time of the SET of outlet 8) are taken from Release Verification 7 and from the register of the tag `0.1.0`, and are put in one table with the record that each number comes from. No unit is run for it, and a metric with no record is named in the table.
- The new session: the installed legacy module `snmp-1.1.0.4ja` and the module `0.2.0` run in turn on the two laboratory units (PDU1 with a card of the first generation, PDU2 with a card of the second) with one record set of the same objects, and one IOC at a time.
- The steady state (T2): three matched pairs of 300 s per module with `docs/snmp-performance/tools/measure_run.pl`; the alarm events and the records not read of each unit, the lines `error parsing ScopedPDU` and `tooBig` of the IOC log, and the median, the 95th percentile and the maximum of the interval between new values of a record.
- The start of the IOC (T3): five starts per module; the time from `iocInit` to the first valid value of every input record, and the number of `LO read error` lines before it.
- The link cut (T4): two cuts of the link of PDU2 per module, as in Release Verification 6, with `docs/snmp-performance/tools/link_check.pl` (its four checks and the records in alarm); on PDU1 the longest interval between new values of the `EngineTime` record in the cut window, from `docs/snmp-performance/tools/interval_stats.pl` with the cut as `--start` and the restore as `--end` on the `camonitor.log` of the run directory of `measure_run.pl`, and on PDU2 the time from the restore of the link to the first line of the `EngineTime` record without an alarm status, read from that `camonitor.log`.
- The repeat of the link cut (T5), ordered by the owner on 2026-12-21 after T4: four more cuts of the link of PDU2 per module, by the method of T4, to measure the spread of the two times that C7 and C8 judge. The wording of C7 and C8 was not changed for these cuts; each new cut is judged by C7, and C8 is read with the four cuts of each module in place of the two.
- The loss of PDU1 (T6), a trial ordered by the owner on 2026-12-21: one hold per module in which the relay of PDU1 does not forward the requests for about 300 s, with no cable and no unit touched. It records the interval between new values of the `EngineTime` record of PDU2 before, during and after the loss, the records of PDU2 in alarm, and the time from the end of the loss to the first line of the `EngineTime` record of PDU1 without an alarm status. No criterion applies to it.
- The link cut of PDU1 (T7), ordered by the owner on 2026-12-22 after the owner swapped the network cables of the two units, so that PDU1 is behind the switch that is cut: six cuts of the link of PDU1 per module, legacy and `0.2.0` in turn, by the method, the tools and the builds of T4, with the parts of the two units exchanged. The criteria C7 and C8 are applied with PDU1 and PDU2 exchanged, by their wording in this plan and by D39; each mark is recorded for T7 apart from the marks of T4 and T5.
- The repeat of the link cut of PDU1 (T8), placed here by D46: six cuts with the module that has the changes of M22 to M25, by the method of T7, without the legacy module. By D47 each `EngineTime` record has a subscription of its own of 1 s; the other records, the units, the cut and the measurement are those of T7. T8 therefore shows the module and this arrangement together, and not the module alone.
- The link cut of PDU1 with the mark `first` (T9), placed here by D48: six cuts per module, legacy and the changed module in turn, by the method of T7, with the shared subscriptions of T7 and the mark `first` on the two `EngineTime` records of the changed module. C7 and C8 are marked by the wording of the plan, against the legacy module of the same session, and by D39.
- The comparison criteria, fixed by the owner on 2026-12-21 (2026-12-20 PST) before the first run. The test is to show whether `0.2.0` is not worse than the legacy module in errors, update interval, start, and the effect of the loss of one link on the other unit, and by how much. Each criterion is judged for `0.2.0` against the legacy module of the same session, and is marked met or not met on its own:
  - C1 (T1): every number of the table has its source, and a metric with no record is named.
  - C2 (T2): in each pair, the alarm events of the input records and the error lines of the IOC log of `0.2.0`, counted as D62 of `0.1.0` counts them, are not more than those of the legacy module.
  - C3 (T2): for each unit, the median over the three pairs of the median interval of new `EngineTime` values of `0.2.0` is not above that of the legacy module. The 95th percentile and the maximum are recorded and not judged.
  - C4 (T2): every input record that the legacy module fills is filled by `0.2.0` with no alarm.
  - C5 (T3): in each of the five starts of `0.2.0` every input record is valid within 60 s of `iocInit` (the settle time of `measure_run.pl`), and for each unit the median over the five starts of the time to the first valid value of every input is not above that of the legacy module.
  - C6 (T3): in each of the five pairs of starts, the error lines of the IOC log of `0.2.0` from `iocInit` to the first valid value of every input, counted as D62 counts them, are not more than those of the legacy module.
  - C7 (T4): in each cut of PDU2, the input records of PDU1 show no alarm with `0.2.0`, the longest interval between new values of the `EngineTime` record of PDU1 (the maximum of `interval_stats.pl` in the cut window) is not above the longest interval of that record in T2 of `0.2.0`, and it is not above the same interval of the legacy module in the same cut.
  - C8 (T4): after the restore, every input of PDU2 is normal within 30 s (the `--back` default of `link_check.pl`) with `0.2.0`, and the larger of its two times from the restore to the first line of the `EngineTime` record of PDU2 without an alarm status is not above the larger of the two of the legacy module.
  - A run counts only when the tool reports it complete with no incomplete reason. A run that did not finish for a cause of the environment is Incomplete and is run again once, alone. No criterion is changed after the first run, with one exception: D39 (2026-12-21) revised one clause of C7 and one of C8 after T5. C7 and C8 above keep the wording of the plan, and D39 holds the revised clauses.
  - Correction of a measurement in C7 (2026-12-24 (2026-12-23 PST)), with no change of a requirement or a limit. C7 is to show that the loss of one unit does not slow the updates of the other. Original wording: the interval between new values of the `EngineTime` record. Corrected wording: the interval between consecutive replies of the unit that carry `EngineTime`, from the relay log of the same run. Reason: a unit that returns the same value at one read and a value higher by 2 at the next makes one interval of 2 s out of two reads 1 s apart. The limits stay: 1119 ms for the longest interval and 1100 ms for the median of PDU2. In the three runs of T2 and in the cuts where every read brought a new value, both measurements agree within 1 ms.

Out of scope: the second-client probe, a new measurement of the time of a SET (T1 collects the recorded times only), the production IOC, and any change of either module.

##### Completion Criteria

- The table of T1 holds every recorded number with its source, and every run of T2 to T7 is complete for both modules, with the numbers recorded in the Verification Results.
- Each comparison criterion fixed in the plan is marked met or not met against those numbers. C7 and C8, of which D39 revised one clause each after the runs, are marked by the wording of the plan and by D39, and C7 of T7 also with the corrected measurement of Scope; no other criterion was changed after the first run.

##### Dependencies And Decisions

- D38 (2026-12-20) places this work here and sets its scope and its verdict rule.
- D39 (2026-12-21) revises one clause of C7 and one of C8 after the runs; the marks by both wordings are recorded.
- D48 (2026-12-24) opens the unit again and places T9 here.
- D46 (2026-12-24 (2026-12-23 PST)) places T8 here and keeps the limit of 1 s; D47 (same day) gives `EngineTime` a subscription of its own in T8.
- D40 (2026-12-21) moves the programs of the session into the tools of the repository as a work unit of their own, after the run with the moved cable.
- G2 is Complete on 2026-12-21 (2026-12-20 PST): the legacy IOC runs on the laboratory host, so this work returned from Blocked to Not started, and it was In progress from the run of T1 on 2026-12-21 (2026-12-20 PST) until its completion on 2026-12-24, and again from D48 until 2026-12-25.
- The runs use the laboratory units under the authority of their owner; the units are read with GET only, each SET of outlet 8 is confirmed by the owner, the link cut is done by the owner, and the power of PDU1 is never cut.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-21 (2026-12-20 PST); the comparison criteria C1 to C8 of Scope were fixed by the owner on 2026-12-21 (2026-12-20 PST), before the first run
Implementation Authorization: authorized by the owner on 2026-12-21 (2026-12-20 PST); the standing rules of Dependencies And Decisions apply to every run on a unit
Superseded Plan Artifacts: none

T7 was added to the accepted plan, and its run authorized, by the owner on 2026-12-22; the rest of the plan is unchanged.

1. Collect the recorded numbers of both modules in one table with their sources (T1).
2. With the owner, fix the record set of the comparison (the same objects for both modules), the settings of each module (legacy: timeout 2 s, one retry, `MAXOIDS` per host as deployed; `0.2.0`: its default profile), in this plan; the comparison criteria are in Scope.
3. Rehearse the whole path with each tool once on each module, so that the log lines, the update intervals and the first valid value can be read from the real output; the rehearsal runs are not counted.
4. Run T2, T3 and T4 alternately between the two modules, one IOC at a time, each run at a start time of its own: 20 counted runs (six of T2, ten starts of T3, four cuts of T4), about two hours on the units.
5. Record the numbers and mark each criterion met or not met.
6. On the owner's word of 2026-12-21, after T4: run T5 (eight cuts, four per module) and T6 (one hold per module, after a rehearsal that is not counted), and record their numbers.
7. On the owner's word of 2026-12-22, after the cables were swapped: run T7 (twelve cuts, six per module), and record its numbers and marks.
8. On the decision D46: after T4 of M25, run T8 (six cuts, the new module only), and mark C8 by its result. On the decision D47: before the six cuts, read at the relay which request carries `EngineTime`, and pass the 40 cuts of T4 of M25 with this arrangement.
9. On the decision D48: after T5 to T7 of M25, run T9 (twelve cuts, six per module), and mark C7 and C8 by its result.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Document | Collect the recorded numbers of both modules from Release Verification 7 and the register of the tag `0.1.0` into one table | The register at the tag `0.1.0` and this document | One table holds each number with its source, and a metric with no record is named (C1) |
| T2 | Device | Three matched pairs of 300 s per module, run in turn, with `measure_run.pl` | Laboratory IOC with both units, GET only | The numbers of both modules for each metric of the Scope are recorded, and C2, C3 and C4 are marked met or not met |
| T3 | Device | Five starts of the IOC per module, the time to the first valid value of every input record and the `LO read error` lines before it | Laboratory IOC with both units | The numbers of both modules are recorded, and C5 and C6 are marked met or not met |
| T4 | Device | Two cuts of the link of PDU2 per module, by the owner, with `link_check.pl` and, for the intervals, `interval_stats.pl` on the `camonitor.log` of the run directory of `measure_run.pl` | Laboratory IOC with both units | The gap on PDU1, the records in alarm and the time to the first valid value on PDU2 are recorded for both modules, and C7 and C8 are marked met or not met |
| T5 | Device | Four more cuts of the link of PDU2 per module, by the method of T4 | Laboratory IOC with both units | The numbers of T4 are recorded for each cut, with their smallest, median and largest value over the six cuts of each module, and C7 and C8 are marked met or not met |
| T6 | Device | One hold of 660 s per module in which the relay of PDU1 forwards no request for about 300 s; `link_check.pl` with PDU1 as the cut unit and `interval_stats.pl` on the `EngineTime` record of PDU2 | Laboratory IOC with both units | The interval of PDU2 before, during and after the loss, the records of PDU2 in alarm and the time to the first valid value on PDU1 are recorded for both modules; no criterion |
| T7 | Device | Six cuts of the link of PDU1 per module, by the method of T4, the outlet of the switch switched by the session that owns it | Laboratory IOC with both units, GET only | The numbers of T4 are recorded for each cut with the two units exchanged, and C7 and C8 and their D39 clauses, with the units exchanged, are marked met or not met |
| T8 | Device | Six cuts of the link of PDU1 with the module that has the changes of M22 to M25, by the method of T7, with each `EngineTime` record in a subscription of its own (D47); the legacy module is not run again and its numbers are those of T7 | Laboratory IOC with both units, GET only, after T4 of M25 on the Linux host has passed | The time from the first reply of PDU1 to its first valid `EngineTime` is recorded for each cut, and the clause of C8 in D39 is met only when it is within 1 s in all six |
| T9 | Device | Six cuts of the link of PDU1 per module, legacy and the module with the changes of M22 to M25 and the mark `first`, in turn, by the method of T7, with the subscriptions of T7 and `first` on the `EngineTime` records | Laboratory IOC with both units, GET only, after T5 to T7 of M25 have passed | The numbers of T7 are recorded for each cut. The clause of C8 in D39 is met only when the first valid `EngineTime` of PDU1 is within 1 s of its first reply in all six cuts of the changed module, and C7 and C8 are marked by the wording of the plan against the legacy module of the same session |

##### Collected numbers (T1)

The sources are the register of the tag `0.1.0` (the file `docs/milestone-0.1.0.md` as it is at that tag, read with `git show 0.1.0:docs/milestone-0.1.0.md`; "0.1.0 register"), Release Verification 6 and 7 of this document, and `docs/why-snmp3.md`. Phase A is the phase with both units connected, 300 s. The legacy module is the installed `snmp-1.1.0.4ja`. "No record" means that the sources above hold no number for that cell.

| Metric | Unit | Legacy | snmp3 `0.1.0` | snmp3 `0.2.0` | Source |
| --- | --- | --- | --- | --- | --- |
| Alarm events of the 164 input records, phase A; records not read | each | 0 and none in every run (2026-12-04 and 2026-12-17) | 0 and none in every run | 0 and none in every run | 0.1.0 register M20 T1; Release Verification 7 |
| Error lines of the IOC log per run (D62 of `0.1.0`) | both | 0, 0, 0 (2026-12-04); 0, 0, 1, `error parsing ScopedPDU` (2026-12-17) | 0, 0, 0 | 0, 0, 0 | 0.1.0 register M20 T1; Release Verification 7 |
| Median interval of new `EngineTime` values, three runs (median), ms | PDU1 | 1886, 1915, 1898 (1898); 1955, 1970, 2013 (1970) | 1481, 1486, 1477 (1481); 1472 in the run of its release | 1487, 1486, 1496 (1487) | 0.1.0 register M20 T2; Release Verification 7 |
| Median interval of new `EngineTime` values, three runs (median), ms | PDU2 | 1188, 1194, 1144 (1188); 1248, 1247, 1286 (1248) | 1000, 1000, 1000 (1000) | 1000, 1000, 1000 (1000) | 0.1.0 register M20 T2; Release Verification 7 |
| New `EngineTime` values in 300 s | PDU1 | 142 to 145 | 157 to 159 | no record | 0.1.0 register M20 T2 |
| New `EngineTime` values in 300 s | PDU2 | 225 to 239 | 300 | no record | 0.1.0 register M20 T2 |
| Median response time of one request, ms (recorded, not judged) | PDU1 | 43 to 52 | 663 to 673 | no record | 0.1.0 register M20 T2 |
| Median response time of one request, ms (recorded, not judged) | PDU2 | 9 to 10 | 19 | no record | 0.1.0 register M20 T2 |
| Records whose value did not change, equal to the legacy value (D67 of `0.1.0`) | both | - | 316, of which 300 as shown, 10 without the quotes, 6 with `ESLO` applied | 315, of which 300 as shown, 10 without the quotes, 5 with `ESLO` applied | 0.1.0 register M20 T3; Release Verification 7 |
| SET of outlet 8, off then on, ms | PDU1 | 3209, 1959 | 4206, 2785 | 1935, 1695 | Release Verification 7 |
| SET of outlet 8, off then on, ms | PDU2 | not run | 162, 447 | 502, 406 | Release Verification 7 |
| Link of PDU2 cut: records of PDU1 | PDU1 | module defaults: longest time toward PDU1 without a request 60.6 s; laboratory values: 5.4 s, 9 new `EngineTime` values, alarm 0 % (not a gap between new values) | the four checks of `link_check.pl` passed; no gap recorded | PDU1 records stayed without alarm; the four checks passed; no gap recorded | 0.1.0 register M2 T3 and T4; 0.1.0 register Release Verification 6; Release Verification 6 |
| Link of PDU1 cut: records of PDU2 | PDU2 | module defaults: 60.1 s; laboratory values: 4.1 s, 28 new `EngineTime` values, alarm 0 % (not a gap between new values) | not run | not run | 0.1.0 register M2 T3 and T4 |
| Time after the restore of the link of PDU2 until its records are without alarm, s | PDU2 | no record | 22 | 21 | Release Verification 6 |
| Start of the IOC: `LO read error` lines | both | 19 lines one second after initialization (deployed IOC) | no record | no record | `docs/why-snmp3.md` problem 5 |
| Start of the IOC: first value of the `EngineTime` records | both | 2 to 4 s after phase A began, which began about 1.5 s after the start of the IOC | no record (`0.0.1`: the same figure) | no record | 0.1.0 register D63 |

Four metrics have no record for `0.2.0`. The new values in 300 s and the response time of one request are recorded by the runs of T2 in `run.json` and used by no criterion. The gap between new values during a cut is measured by T4 (C7), and the start of the IOC by T3 (C5 and C6).

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-21T05:23Z (2026-12-20 21:23 PST) | The register of the tag `0.1.0` and this document, no unit run | Passed: C1 is met; every number of the table has its source, and the metrics with no record for `0.2.0` are named | the table in Collected numbers (T1) of this detail |
| T2 | 2026-12-21T05:42Z to 06:12Z (2026-12-20 21:42 to 22:12 PST) | Laboratory IOC with both units through the relays, GET only. The legacy IOC is linked to the installed `snmp-1.1.0.4ja`; the module `0.2.0` is the build of the commit `0354849`, whose code is that of the release `0.2.0` (the release commit differs by `CHANGELOG.md` and this register). The two IOCs ran in turn, one at a time, legacy first. Three matched pairs of phase A of 300 s with `measure_run.pl`, judged as in Release Verification 7 | C2 met, C3 met, C4 met | All six runs were complete with a valid phase A of 300.4 s. Alarm events of the 164 input records of each unit: 0, and none not read, in every run of both modules. Error lines of the IOC log per run (D62), legacy 0, 1, 0 (the one is `error parsing ScopedPDU`) and `0.2.0` 0, 0, 0. Median interval of new `EngineTime` values, the three runs and their median: PDU1 legacy 1975, 1943, 2022 ms (1975), `0.2.0` 1488, 1488, 1489 ms (1488); PDU2 legacy 1164, 1159, 1149 ms (1159), `0.2.0` 1000, 1000, 1000 ms (1000). Of the 315 records whose value did not change in any run, 300 are equal as shown, 10 without the quotes and 5 with the `ESLO` applied, none different. Recorded and not judged: 95th percentile and maximum of the PDU1 interval, legacy 3058, 3060, 3010 ms and 4370, 4107, 3449 ms, `0.2.0` 3268, 3273, 3271 ms and 3347, 3396, 3357 ms; of the PDU2 interval, legacy 2247, 2448, 2370 ms and 3308, 3406, 4617 ms, `0.2.0` 1015, 1027, 1032 ms and 1080, 1067, 1119 ms; new values in 300 s, PDU1 legacy 138, 139, 141 and `0.2.0` 157 in all three, PDU2 legacy 240, 235, 236 and `0.2.0` 300 in all three; median response time of one request, PDU1 legacy 54, 53, 51 ms and `0.2.0` 669, 668, 669 ms, PDU2 legacy 10 ms and `0.2.0` 19 ms in all three, with 1407 to 1416 requests to PDU1 against 564 and 1066 to 1106 to PDU2 against 998. The tools are `measure_run.pl`, `count_errors.pl`, `interval_stats.pl` and the comparison of D67 of `0.1.0`; the run records are kept outside the repository |
| T3 | 2026-12-21T06:13Z to 06:26Z (2026-12-20 22:13 to 22:26 PST) | Laboratory IOC with both units through the relays, GET only. The legacy IOC is linked to the installed `snmp-1.1.0.4ja`; the module `0.2.0` is the build of the commit `0354849`, whose code is that of the release `0.2.0` (the release commit differs by `CHANGELOG.md` and this register). The two IOCs ran in turn, one at a time, legacy first. Five pairs of starts, each a run of 75 s with `measure_run.pl --check-only`, GET only | C5 met, C6 met | Every one of the 164 input records of each unit was valid in all ten starts. Time from the event `ioc started` of the run to the first line of the last input record without an alarm, per start in the order of the pairs: PDU1 legacy 4.207, 4.064, 3.878, 3.503, 3.531 s (median 3.878 s), `0.2.0` 3.174, 3.181, 4.054, 4.199, 3.761 s (median 3.761 s); PDU2 legacy 1.130, 1.034, 1.553, 1.038, 1.199 s (median 1.130 s), `0.2.0` 1.035, 1.036, 1.034, 1.035, 1.034 s (median 1.035 s). The longest is 4.2 s, well inside the 60 s of C5. Error lines of the IOC log (D62) per start: 0 in all ten. Two differences from the wording: the log of the IOC holds no time for `iocInit`, so the time is taken from the event `ioc started`, the same for both modules, and the error lines are counted over the whole run of 75 s, as D61 of `0.1.0` counts them; the lines `LO read error` that the deployed legacy IOC showed (`docs/why-snmp3.md`) did not appear in this legacy IOC. The analysis of the logs is a Perl program of the session that is kept outside the repository |
| T4 | 2026-12-21T06:30Z to 07:16Z (2026-12-20 22:30 to 23:16 PST) | Laboratory IOC with both units through the relays, GET only. The legacy IOC is linked to the installed `snmp-1.1.0.4ja`; the module `0.2.0` is the build of the commit `0354849`, whose code is that of the release `0.2.0` (the release commit differs by `CHANGELOG.md` and this register). The two IOCs ran in turn, one at a time, legacy first. Two cuts of the link of PDU2 per module in the order legacy, `0.2.0`, legacy, `0.2.0`, each a hold of 660 s with `measure_run.pl --check-only` and a `camonitor` of the `AMSG` of every input record. The cut was the outlet that feeds the switch in front of PDU2, switched off and on by the session that owns it, as in Release Verification 6 | By the wording of the plan C7 not met, C8 not met; by D39 C7 met, C8 met | Off and on commands (UTC, from the replies of that session): cut 1 legacy 06:31:12.218Z and 06:36:16.733Z; cut 2 `0.2.0` 06:42:40.402Z and 06:47:50.736Z; cut 3 legacy 06:54:13.868Z and 06:59:16.259Z; cut 4 `0.2.0` 07:05:39.928Z and 07:10:34.763Z; 304.5, 310.3, 302.4 and 294.8 s off. `link_check.pl` (settle 60 s, back 60 s and back 30 s) for `0.2.0`: all four checks passed in both cuts. For the legacy IOC `cut-unit-no-reply` failed in both cuts, because it does not set the message `no reply`; the other three passed. C7: the input records of PDU1 showed no alarm in the cut window with either module; the longest interval between new `EngineTime` values of PDU1 in the cut window (`interval_stats.pl`) was 39490 ms and 38646 ms for the legacy IOC (median 30346 and 29972 ms) and 3347 ms and 3704 ms for `0.2.0` (median 1488 and 1489 ms), so the interval of `0.2.0` is far below the legacy one, but the second cut of `0.2.0` (3704 ms) is above the longest interval of PDU1 in T2 of `0.2.0` (3396 ms), by 308 ms, so the clause is not met in that cut. C8: every input of PDU2 was normal within 30 s of the restore in both cuts of `0.2.0` (`back-normal` with `--back 30`); the time from the on command to the first line of the `EngineTime` record of PDU2 without an alarm status was 19.2 s and 19.8 s for the legacy IOC and 18.9 s and 20.7 s for `0.2.0`, so the larger of the two of `0.2.0` (20.7 s) is above that of the legacy IOC (19.8 s), by 0.9 s, and the clause is not met. During the cut the `EngineTime` record of PDU2 of the legacy IOC showed no alarm in either cut (check of `measure_run.pl`: no invalid event), while that of `0.2.0` went to `COMM INVALID` with the message `no reply` on all 164 records. By D39: the median PDU1 interval in the cut window of `0.2.0`, 1488 and 1489 ms, is not more than 10 percent above the median of T2 (1488 ms, so 1637 ms), and the time from the first reply of PDU2 at the relay to the first valid line was 0.09 and 0.08 s for `0.2.0` (0.04 and 0.03 s for the legacy IOC), not above 1 s. The tools are `link_check.pl`, `interval_stats.pl` and `measure_run.pl`; the run records are kept outside the repository |
| T5 | 2026-12-21T19:10Z to 20:40Z (2026-12-21 11:10 to 12:40 PST) | Laboratory IOC with both units through the relays, GET only. The legacy IOC is linked to the installed `snmp-1.1.0.4ja`; the module `0.2.0` is the build of the commit `0354849`, whose code is that of the release `0.2.0` (the release commit differs by `CHANGELOG.md` and this register). The two IOCs ran in turn, one at a time, legacy first. Four cuts of the link of PDU2 per module in the order legacy, `0.2.0`, alternately, each a hold of 660 s as in T4, the outlet switched by the session that owns it | By the wording of the plan C7 not met, C8 not met; by D39 C7 met, C8 met | Off and on commands (UTC, from the replies of that session), cuts 1 to 8, legacy the odd ones: 19:11:19.034Z and 19:16:06.564Z; 19:22:19.874Z and 19:27:14.511Z; 19:33:33.656Z and 19:38:30.055Z; 19:44:36.838Z and 19:49:34.331Z; 19:55:46.078Z and 20:00:49.019Z; 20:06:56.571Z and 20:11:56.055Z; 20:18:07.185Z and 20:23:06.879Z; 20:29:17.796Z and 20:34:18.918Z; 287.5, 294.6, 296.4, 297.5, 302.9, 299.5, 299.7 and 301.1 s off. `link_check.pl` (settle 60 s, back 60 s and back 30 s) for `0.2.0`: all four checks passed in its four cuts. For the legacy IOC `cut-unit-no-reply` failed in its four cuts, and `other-units-normal` failed in cuts 1 and 7, where 27 and 17 input records of PDU1 went to `SCAN INVALID` with the message `Async in progress`; its other checks passed. C7: the input records of PDU1 showed no alarm with `0.2.0` in any cut; the longest interval between new `EngineTime` values of PDU1 in the cut window was 34549, 34703, 34306 and 43952 ms for the legacy IOC (median 27167, 30276, 30606 and 35708 ms) and 3424, 3361, 3487 and 3355 ms for `0.2.0` (median 1489, 1491, 1501 and 1489 ms); cuts 2 and 6 of `0.2.0` are above the longest interval of PDU1 in T2 of `0.2.0` (3396 ms), by 28 and 91 ms, and cuts 4 and 8 are not, so the clause is not met in two of the four cuts. C8: every input of PDU2 was normal within 30 s of the restore in the four cuts of `0.2.0`; the time from the on command to the first line of the `EngineTime` record of PDU2 without an alarm status was 19.6, 19.2, 19.2 and 20.1 s for the legacy IOC and 20.8, 18.8, 20.3 and 19.3 s for `0.2.0`, so the largest of `0.2.0` (20.8 s) is above that of the legacy IOC (20.1 s), by 0.7 s, and the clause is not met. Over the six cuts of each module (T4 and T5): longest PDU1 interval, smallest, median and largest, 3347, 3393 and 3704 ms for `0.2.0` and 34306, 36675 and 43952 ms for the legacy IOC; time to the first valid value of PDU2, 18.8, 19.8 and 20.8 s for `0.2.0` and 19.2, 19.4 and 20.1 s for the legacy IOC. Recorded and not judged: in the 260 s that start 30 s after the on command, with no cut, the longest PDU1 interval of `0.2.0` in its six cuts was 3342, 3503, 3340, 3480, 3354 and 3356 ms, two of them above the 3396 ms of T2; in the two cuts of `0.2.0` of T4 the first reply of PDU2 reached the relay 18.8 and 20.6 s after the on command, and in those of the legacy IOC 19.2 and 19.8 s, each less than 0.1 s before the first valid line; the interval of 3704 ms of T4 held three consecutive replies of PDU1 of 0.81, 1.25 and 1.01 s. By D39: the median PDU1 interval in the cut window of `0.2.0`, 1489, 1491, 1501 and 1489 ms, is not more than 10 percent above the median of T2 (1488 ms, so 1637 ms), and the time from the first reply of PDU2 at the relay to the first valid line was 0.11, 0.03, 0.21 and 0.08 s for `0.2.0` (0.06, 0.03, 0.06 and 0.03 s for the legacy IOC), not above 1 s. The tools are those of T4; the run records are kept outside the repository |
| T6 | 2026-12-21T20:49Z to 21:12Z (2026-12-21 12:49 to 13:12 PST) | Laboratory IOC with both units through the relays, GET only. The legacy IOC is linked to the installed `snmp-1.1.0.4ja`; the module `0.2.0` is the build of the commit `0354849`, whose code is that of the release `0.2.0` (the release commit differs by `CHANGELOG.md` and this register). The two IOCs ran in turn, one at a time, legacy first. One hold of 660 s per module with `measure_run.pl --check-only`. The relay of PDU1 was a copy of `udp_relay.pl`, kept outside the repository, that logs a request and does not forward it while a switch file exists; no cable and no unit was touched. A trial with no criterion; a rehearsal of 90 s with a loss of 20 s is not counted | Recorded; no criterion applies | Loss of PDU1 (UTC, clock of the host): legacy 20:50:20.487Z to 20:55:22.930Z, `0.2.0` 21:01:32.679Z to 21:06:35.265Z, 302 s each; 150 and 165 requests to PDU1 were logged as not forwarded, and none to PDU2. `link_check.pl` with PDU1 as the cut unit (settle 60 s, back 60 s and back 30 s): all four checks passed for `0.2.0`, whose 164 input records of PDU1 went to `COMM INVALID` with the message `no reply`; for the legacy IOC `cut-unit-no-reply` failed and the other three passed. Interval between new `EngineTime` values of PDU2, median and longest: `0.2.0` 1000 and 1043 ms in the 37 s before the loss, 1000 and 1088 ms during it, 1000 and 1086 ms in the 260 s that start 30 s after it; legacy IOC 1322 and 2370 ms before, 12.1 and 12.2 s during, 1296 and 4513 ms after. No input record of PDU2 showed an alarm with either module. Time from the end of the loss to the first line of the `EngineTime` record of PDU1 without an alarm status: 4.0 s for `0.2.0` and 1.9 s for the legacy IOC, one run each. Limits: the loss is made at the relay and is not a cut of the link, the unit keeps answering and replies as soon as the requests pass again, and one run per module shows no spread. The tools are `measure_run.pl`, `link_check.pl` and `interval_stats.pl`; the run records are kept outside the repository |
| T7 | 2026-12-22T20:38Z to 22:52Z (2026-12-22 12:38 to 14:52 PST) | Laboratory IOC with both units through the relays, GET only, with the network cables of the two units exchanged so that PDU1 is behind the switch that is cut; the first cut showed that the records of PDU1 stopped and those of PDU2 did not. The IOCs, the builds and the tools are those of T4. Six cuts of the link of PDU1 per module in the order legacy, `0.2.0`, alternately, each a hold of 660 s, the outlet switched by the session that owns it | With the two units exchanged: by the wording of the plan C7 not met, C8 not met; by D39 C7 not met, C8 not met. With the corrected measurement of Scope, C7 is met by both; C8 stays not met | Off and on commands (UTC, from the replies of that session), cuts 1 to 12, legacy the odd ones: 20:39:27.30Z and 20:44:30.73Z; 20:50:34.09Z and 20:55:24.54Z; 21:01:48.96Z and 21:06:50.95Z; 21:12:44.77Z and 21:17:44.12Z; 21:23:51.84Z and 21:28:50.95Z; 21:35:02.95Z and 21:39:56.07Z; 21:46:03.24Z and 21:51:02.34Z; 21:57:13.52Z and 22:02:08.35Z; 22:08:15.21Z and 22:13:14.39Z; 22:19:21.55Z and 22:24:20.59Z; 22:30:28.63Z and 22:35:26.91Z; 22:41:34.11Z and 22:46:34.23Z; 290.4 to 303.4 s from the off to the on command. All twelve holds ended with no incomplete reason. `link_check.pl` with PDU1 as the cut unit (settle 60 s, back 60 s and back 30 s): all four checks passed in the six cuts of `0.2.0`; for the legacy IOC `cut-unit-no-reply` failed in its six cuts and the other three passed. No input record of PDU2 showed an alarm in a cut window with either module. Interval between new `EngineTime` values of PDU2 in the cut window (`interval_stats.pl`), median per cut: legacy 8070, 8071, 8067, 10095, 8108 and 12094 ms; `0.2.0` 1487, 1000, 1000, 1025, 1061 and 1000 ms. Longest per cut: legacy 12159, 12152, 12134, 16175, 12189 and 16117 ms; `0.2.0` 2078, 1059, 1069, 2042, 2062 and 1073 ms. C7 by the wording: the longest of `0.2.0` is below that of the legacy IOC in each pair and is above the longest interval of PDU2 in T2 of `0.2.0` (1119 ms) in cuts 2, 8 and 10. C7 by D39: the median of cut 2 (1487 ms) is above 1100 ms, 10 percent above the median of PDU2 in T2. Intervals of about 2 s also occurred before the cut in cuts 2, 8 and 10 (longest before the cut 2035, 2004 and 2024 ms), which T2 did not show. They do not come from the cut: in a run of 180 s with no cut on 2026-12-23 (2026-12-22 PST), in which the record posted every read, PDU2 returned an unchanged value 24 times and a value higher by 2 25 times at reads 1 s apart; two other such runs showed neither. C7 with the corrected measurement: in the cut window PDU2 answered every read, and the interval between its replies that carry `EngineTime` had a median of 1000 ms in all six cuts and a longest value of 1080, 1059, 1069, 1073, 1072 and 1072 ms, below the 1119 ms of T2, the 1100 ms of D39 and the longest interval of the legacy IOC in each pair, whose values rose with the elapsed time within about 1 s, so that its intervals hold no repeated value. C8 by the wording: every input of PDU1 was normal within 30 s of the restore in the six cuts of `0.2.0`; the time from the on command to the first line of the `EngineTime` record of PDU1 without an alarm status was 8.5, 9.1, 7.7, 8.6, 9.0 and 6.5 s for the legacy IOC and 6.0, 9.6, 11.3, 8.8, 7.7 and 10.6 s for `0.2.0`, so the largest of `0.2.0` is above that of the legacy IOC, by 2.2 s. C8 by D39: the time from the first reply of PDU1 at the relay after the restore to that line was 0.7, 2.6, 3.9, 2.9, 1.9 and 3.2 s for `0.2.0`, above 1 s in five cuts (legacy 1.9, 2.6, 0.8, 3.3, 2.7 and 0.6 s). In that time PDU1 answered 1, 3, 3, 4, 3 and 6 requests of many objects, each in 0.3 to 1.6 s, before the line of the `EngineTime` record. In cut 6 it also holds a wait of 2 s for the timeout of a request that PDU1 had answered after 23 ms: the read of `snmpEngineMaxMessageSize.0` at the open of a session, which M22 leaves out and M23 takes up. The relay logs and the record monitors of the six cuts, joined by time on 2026-12-23, show three causes in the module `0.2.0`; the paragraph after this table gives them. The run records are kept outside the repository |
| T8 | 2026-12-24T05:31Z to 06:38Z (2026-12-23 21:31 to 22:38 PST) | Laboratory IOC with both units through the relays, GET only, PDU1 behind the switch that is cut (its records stopped in every cut and those of PDU2 did not). The module is the build of `d277304` with the uncommitted change of M24 and M25. Each `EngineTime` record has a subscription of its own of 1 s (D47). Six cuts, each in a hold of 660 s, the outlet switched by the session that owns it | C8 by D39 met: within 1 s in all six cuts, and every input of PDU1 normal within 30 s. C7 not met by the wording of the plan, in cut 6; met by D39 and with the corrected measurement | Time from the first reply of PDU1 at the relay after the on command to the first line of its `EngineTime` record without an alarm status, cuts 1 to 6: 0.070, 0.053, 0.043, 0.069, 0.042 and 0.098 s. The same time to the last of the 164 inputs of PDU1: 2.40, 2.98, 2.41, 3.28, 2.40 and 2.48 s. From the on command to the first valid `EngineTime`: 6.6, 6.9, 8.6, 6.7, 7.0 and 5.5 s; the legacy IOC took 6.5 to 9.1 s in T7, and no mark by the wording of the plan is given, because the legacy module did not run in this session. Off and on commands (UTC, from the replies of the other session): 05:32:39.48Z and 05:37:28.89Z; 05:43:53.68Z and 05:48:44.43Z; 05:55:01.92Z and 05:59:49.16Z; 06:06:02.12Z and 06:10:51.36Z; 06:17:03.94Z and 06:21:53.89Z; 06:28:05.56Z and 06:32:57.40Z; 287.2 to 291.8 s from off to on. PDU1 sent no reply in a cut. All holds ended with no incomplete reason, and the four checks of `link_check.pl` passed in each cut (settle 60 s, back 60 s and back 30 s). No input of PDU2 showed an alarm in a cut window. Interval between new `EngineTime` values of PDU2 in the cut window, median: 1000 ms in cuts 1 to 5 and 1015 ms in cut 6; longest: 1063, 1026, 1007, 1030, 1051 and 2024 ms, so that cut 6 is above the 1119 ms of T2; the comparison with the legacy IOC in the same cut was not made. In cut 6 PDU2 answered all 292 reads, and its value rose by 2 in 97 of the 193 steps between new values. Interval between its replies that carry `EngineTime`: median 1000 ms in each cut, longest 1063, 1026, 1007, 1030, 1051 and 1026 ms. The subscription of its own did not make the update of PDU1 slower before the cuts: median interval of its `EngineTime` 1501 to 1530 ms in five cuts and 1897 ms in one, against 1441 to 1618 ms in T7. In a run of 120 s before the cuts the 63 values of PDU1 each followed the reply to the request of `EngineTime` alone. A cut at 05:06Z (2026-12-23 21:06 PST) with the shared subscription of T7 is not one of the six: it took 3.26 s from the first reply, not within 1 s, because `EngineTime` was in the second request of 32 values, while the first small requests were answered within 0.1 s |
| T9 | 2026-12-25T00:47Z to 03:00Z (2026-12-24 16:47 to 19:00 PST); the repeat of one pair at 07:39Z to 08:02Z (2026-12-24 23:39 to 2026-12-25 00:02 PST) | Laboratory IOC with both units through the relays, GET only, PDU1 behind the switch that is cut (its records stopped in every cut and those of PDU2 did not). The legacy IOC is that of T4; the module is the build of `2ed705d` with the uncommitted change of the mark `first`. The subscriptions are those of T7, with `first` on the two `EngineTime` records of the module. Six cuts per module in the order legacy, module, alternately, each in a hold of 660 s, the outlet switched by the session that owns it | By the wording of the plan: C7 met, with cut 4 incomplete for a cause of the unit and repeated once; C8 met. By D39: C7 met, C8 met. With the corrected measurement of Scope C7 is met | Off and on commands (UTC, from the replies of that session), cuts 1 to 12, legacy the odd ones: 00:49:12.31Z and 00:53:57.67Z; 01:00:14.43Z and 01:04:55.45Z; 01:11:10.84Z and 01:15:54.95Z; 01:22:14.91Z and 01:26:57.24Z; 01:33:25.15Z and 01:38:05.38Z; 01:44:21.78Z and 01:49:03.93Z; 01:55:33.81Z and 02:00:12.88Z; 02:06:26.73Z and 02:11:09.67Z; 02:17:29.56Z and 02:22:10.68Z; 02:28:31.84Z and 02:33:15.45Z; 02:39:34.25Z and 02:44:17.60Z; 02:50:39.37Z and 02:55:23.16Z; 279.1 to 285.4 s from off to on. All twelve holds ended with no incomplete reason, and PDU1 sent no reply in a cut. `link_check.pl` with PDU1 as the cut unit (settle 60 s, back 60 s and back 30 s): all four checks passed in the six cuts of the module; for the legacy IOC `cut-unit-no-reply` failed in its six cuts and the other three passed. No input record of PDU2 showed an alarm in a cut window with either module. C8 by D39: the time from the first reply of PDU1 at the relay after the on command to the first line of its `EngineTime` record without an alarm status was 0.096, 0.042, 0.092, 0.093, 0.047 and 0.100 s for the module, and 1.7, 1.2, 2.6, 2.4, 3.5 and 3.5 s for the legacy IOC. C8 by the wording: every input of PDU1 was normal within 30 s in the six cuts of the module, the last of the 164 inputs 2.35 to 2.57 s after the first reply; the time from the on command to that `EngineTime` line was 6.9, 7.1, 7.3, 7.8, 7.1 and 7.7 s for the module and 8.0, 7.7, 9.4, 7.6, 10.2 and 9.4 s for the legacy IOC, so the largest of the module, 7.8 s, is below the largest of the legacy IOC, 10.2 s. Interval between new `EngineTime` values of PDU2 in the cut window, median per cut: legacy 8098, 10104, 12090, 10115, 10102 and 10095 ms; module 1000, 1001, 1000, 1000, 1000 and 1000 ms. Longest per cut: legacy 12141, 12182, 12180, 16118, 12158 and 12182 ms; module 1097, 2043, 1038, 1053, 1053 and 1098 ms. C7 by the wording: the longest of the module is below that of the legacy IOC in each pair, and above the 1119 ms of T2 in cut 4, in which PDU2 answered all 282 reads and its value rose by 2 in 82 of the 198 steps between new values. That interval of 2043 ms holds a repeated value of the unit and no late reply, so cut 4 is incomplete for this clause and its pair was run again once, alone, by the owner's word of 2026-12-25 (2026-12-24 PST): off and on commands 07:40:51.27Z and 07:45:32.03Z for the legacy IOC and 07:51:55.79Z and 07:56:35.93Z for the module, 280.8 and 280.1 s. In the repeat PDU2 answered all 280 reads with a new value each; the longest interval of the module was 1057 ms, below 1119 ms and below the 16118 ms of the legacy IOC, the median 1000 ms against 10105 ms, no input of PDU2 showed an alarm, the four checks of `link_check.pl` passed for the module, and the first valid `EngineTime` of PDU1 came 0.092 s after its first reply (legacy 1.0 s). C7 by D39: every median is below 1100 ms. C7 with the corrected measurement: the interval between the replies of PDU2 that carry `EngineTime` had a median of 1000 ms in each cut and a longest value of 1097, 1067, 1038, 1053, 1053 and 1098 ms, below 1119 ms. The mark did not slow the reads of PDU1 before the cuts: median interval of its `EngineTime` 1486 to 1499 ms, against 1441 to 1618 ms in T7. The run records are kept outside the repository |

Causes of the late first valid value of PDU1 in T7, from the records of its six cuts of `0.2.0`:

| Cut | To the first reply | Open again after a deadline | Other subscription first | Own subscription | On command to the first valid value |
| --- | --- | --- | --- | --- | --- |
| 2 | 5.3 s | 0 s | 0 s | 0.7 s | 6.0 s |
| 4 | 7.0 s | 0.3 s | 0 s | 2.3 s | 9.6 s |
| 6 | 7.5 s | 2.4 s | 0 s | 1.5 s | 11.3 s |
| 8 | 5.9 s | 0 s | 0.6 s | 2.3 s | 8.8 s |
| 10 | 5.8 s | 0 s | 0.3 s | 1.6 s | 7.7 s |
| 12 | 7.4 s | 0.8 s | 0.9 s | 1.4 s | 10.6 s |

- A request of a subscription has a deadline of 11 s from its admission (twice the timeout of 2 s for two sends, and 1 s). During the cut the deadlines of the two subscriptions of PDU1 expire in turn. In cuts 4, 6 and 12 one expired 0.04 to 0.3 s after PDU1 had answered again. The worker then discarded the replies it had received and closed the session, and the next request opened a new one.
- In cut 6 the read of `snmpEngineMaxMessageSize.0` at that open was answered after 23 ms and sent again after 2.0 s. The reply was not decrypted, so that it could not be parsed is inferred and not observed. Without the time of the open again, cut 6 would have taken about 9.0 s by calculation, below the 9.1 s of the legacy IOC, and cut 12 about 9.8 s.
- `0.2.0` delivers the values of a request when all its replies have arrived, 68 records with `EngineTime` and 96 others. The legacy IOC delivers about 20 records with each reply.

The time from the on command to the last of all input records of PDU1 was 9.3, 10.6, 12.3, 9.8, 9.4 and 10.6 s for `0.2.0`, and 9.2, 30.2, 10.3, 9.1, 10.4 and 11.3 s for the 162 records of the legacy IOC that showed a line; the cause of its 30.2 s was not examined.

##### Closure Evidence

- Opened again by D48 (2026-12-24) and complete again on 2026-12-25; the entries with `400cfb0` describe the state before the checks that D48 added.
- T1 to T8 are recorded in Verification Results, and each comparison criterion is marked there, C7 and C8 by the wording of the plan and by D39, and C7 of T7 and T8 also by the corrected measurement. C8 by D39 is met in the six cuts of T8, which ran with the changes of M22 to M25 and with `EngineTime` in a subscription of its own (D47).
- T9 ran after D48 with the shared subscriptions of T7 and with the legacy module in the same session: C7 and C8 are met by the wording of the plan and by D39, and C7 by the corrected measurement as well. One cut was incomplete for C7 by the wording, because PDU2 returned repeated values, and its pair was run again once.
- Landing after D48: the commit `0d92751` carries the mark `first` and `ea1db1f` the record of the checks; both were observed on `origin/master` at 2026-12-25T09:44Z (2026-12-25 01:44 PST) after a fetch (`git rev-parse HEAD '@{upstream}'` printed the same commit twice). The source and the test files on `origin/master` are byte for byte those of the last build on the Linux host, whose code and data sections equal those of the build that ran on the laboratory units, the comments being the only difference.
- Landing: the commit `400cfb0` carries the change and `a325879` the record of the checks; both were observed on `origin/master` at 2026-12-24T22:25Z (2026-12-24 14:25 PST) after a fetch (`git rev-parse HEAD '@{upstream}'` printed the same commit twice). The source of the change and the test files on `origin/master` are byte for byte those of the last build on the Linux host, whose code and data sections equal those of the build that ran T8 of M19, the comments being the only difference.

#### M20 - Definitions of a lost request in the performance reference

Origin: 0.2.0 / M20
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`docs/snmp-performance/test-reference.md` defines a lost request twice: the metric `Lost requests` of the measurements (a request that ended in a timeout or send failure) and the term `lost` of the module tool (a processing of a record with status `COMM`, other than an unsent record). Three programs count lost requests, and each counts by its own rule:

| End of a request | `device_sweep` | `device_monitor` (phase 4) | `run_module_database.py` |
| --- | --- | --- | --- |
| Timeout or send failure | `lost` | `pdus_lost` | `lost` |
| Reply with an SNMP error status | `error_status` only | `pdus_lost` and `error_status` | not lost: status `READ`, which stops the run |
| Authentication refused by the unit | `lost`, since M21 | `pdus_lost` only | not lost: status `READ`, which stops the run |
| Deadline after the request was sent, loss of the worker, stop of the IOC, cancellation | does not occur | does not occur | `lost` |
| Engine ID of the unit changed or unverified | does not occur | does not occur | `lost`, whether or not a request was sent or answered |

The metric therefore does not describe `device_monitor`, which also counts a reply with an error status and a refused authentication, and does not name the refused authentication that `device_sweep` counts. The term does not describe the unit of the count: with `--groups on` the module tool counts a group request and not each record of it. While a run goes on (`Watch`), it takes the records of one group whose time stamps lie in the same interval of 2 s as one request, so a group request whose records lie on both sides of the limit of an interval counts twice, and one such loss can fire the stop rule; the count after a pass of `--once` (`classify()`) has no such interval. A request that expires before it is sent carries the status `COMM` too; with the message `deadline before send` it is unsent, and with `no reply`, while its endpoint has not answered since a timeout, it is lost. A request answered at the stop of the IOC is not counted by `run_module_database.py`, because the numbers of a stopped run are taken before the IOC is closed. The table was read from the code of the programs and of `snmp3App/src/DeviceSupport.cpp`; M17 found the difference by reading the code. Probes on the fixture on 2026-12-22 (2026-12-21 PST), with a wrong authentication key, showed the row of the refused authentication: `device_monitor` counted its 10 requests under `pdus_lost` with `error_status` 0, and `device_sweep` did not end within 120 s. M21 corrected that defect, and its T1 observed `lost` 4 of 4 requests for `device_sweep`. No run had checked the counts for every kind of end.

##### Scope

- The page states for `device_sweep`, `device_monitor` and `run_module_database.py` which ends of a request each counts as lost, and each statement agrees with the program.
- The page states what one lost request is with `--groups on`, the interval of 2 s included, and with `--groups off`.
- Each limit of 0.5 percent and each result field on the page that uses a lost request names or links the definition it uses.

Out of scope: a change of the programs, of the stop rules or of the alarm status that the module gives to a request, a correction of recorded measurements, and new measurements on a unit.

##### Completion Criteria

- Each definition of a lost request on the page names the program it applies to and the ends of a request it counts.
- The definition of `device_sweep` and that of `device_monitor` give the counts that T1 observed in each of its six runs.
- The definition of `run_module_database.py` agrees with the recorded runs of M17 for the unit of the count and with the code for the ends that give the status `COMM`; the ends that no run made are named in Closure Evidence.

##### Dependencies And Decisions

- D41 (2026-12-22) places this work here.
- The owner decided on 2026-12-22 (2026-12-21 PST) that the page keeps one definition for each program. One definition for all would need a change of `device_monitor` at least, and later results of phase 4 would then not count as the recorded ones do.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-22
Implementation Authorization: authorized by the owner on 2026-12-22
Superseded Plan Artifacts: none

1. Run T1 on the unchanged programs.
2. Correct `docs/snmp-performance/test-reference.md`: the metric `Lost requests` for `device_sweep` and for `device_monitor`, the term `lost` for `run_module_database.py`, and the places that use them.
3. Check the corrected page (T2).

##### Runs of the direct programs (T1)

`device_sweep` (mode `sweep`) and `device_monitor`, built by `docs/snmp-performance/tools/build.sh` from the unchanged source, read integer objects of the fixture agent `snmp3NativeAgent` through the proxy `tests/rewrite/helpers/udp_fault.py` in its controlled mode, with SNMPv3 `authPriv`, one object in each request, one request in flight, a timeout of 1000 ms and no retry. Each program runs once for each case:

| Case | Fault | `device_sweep`: `lost` / `error_status` | `device_monitor`: `pdus_lost` / `error_status` | Lost by the present page |
| --- | --- | --- | --- | --- |
| N | none | 0 / 0, exit 0 | 0 / 0, exit 0 | 0 |
| L | the proxy drops one response (`drop-count 1`) | 1 / 0, exit 0 | 1 / 0, exit 0 | 1 |
| E | one object of the list, `1.3.6.1.4.1.53864.4.12.0`, is answered with `genErr` | 0 / 1, exit 10 | 1 / 1, exit 10 | 0 |

The counts of `device_sweep` are those of the line that follows its line `repeat`: the result line before it belongs to a warm-up request for the first object of the list. The counts of `device_monitor` are those of its line `summary`, because the line of a tier has no `error_status`. The object of E is not the first of the list, because `device_sweep` would then end at the warm-up request.

The expected counts of N and L come from the definition of the page. Those of E for `device_monitor` come from its code and contradict the page: this run shows the defect. The page does not say how a reply with an error status is counted, so the `error_status` of E also comes from the code, and rule 5 of the page gives the stop.

Exposure is read before the counts: in L the proxy logs one event `fault_dropped`, in E the agent logs the read of the object with index 12, and in N neither occurs. A run without its exposure is Incomplete. Both numbers take the value 0 and the value 1 across the cases, so no check passes for every outcome; the programs are not changed, so no mutation is made.

A throwaway script makes the six runs with `docs/snmp-performance/tools/fixture_harness.py` and is not added to the repository. Each run keeps its output, exit status and logs, and the SHA-256 of the programs, the agent and the proxy.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Tool | The six runs of the table above on the unchanged programs | Linux host, fixture agent and proxy | Each run shows its exposure and the counts and the exit status of the table |
| T2 | Document | Apply each corrected definition to its source: the metric to the six runs of T1, the refused authentication to the code of `device_monitor` and to T1 of M21, the term `lost` to the checks B and E of M17 for the unit of the count and to `run_module_database.py` and `DeviceSupport.cpp` for the interval of 2 s and the ends with status `COMM` | The repository and the results of T1 | Every definition gives the observed count, and names no end that the code does not count and omits none that it counts |

The checks of M17 are not repeated while `run_module_database.py` has the SHA-256 of its T2. Size: six runs of a few seconds each. A run that is Incomplete because of the environment is repeated once; a result that differs from the expected one stops the work and is reported. A comparison of times, a large volume of evidence and an installation are not part of these tests.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-22T20:06Z (2026-12-22 12:06 PST) | Linux host of the laboratory, fixture agent `snmp3NativeAgent` (SHA-256 `95bffcd1ac7adc6c54d2168b0bee35986c3e5452e8332286c804291e0cc3a798`) and the proxy `udp_fault.py` (`5cd2d5c9a3f4f9c41b4d3dac6984a09f89872463d8b2971ce7e31b5b94c4dd09`); `device_sweep.c` (`c2850af99654afb36b72c06ac86515e86937c34cd3f4d4f33d552b5fd8c7ea4b`, the file of the commit `540f6d8`) and `device_monitor.c` (`a4e9fafc48d148500855ca38d8163cd6725c5d68204676a9d4d98040f8f3419f`), built by `build.sh` without a warning | Passed: each of the six runs gives the counts and the exit status of the table | N: 0 / 0 and exit 0 for both programs. L: 1 / 0 and exit 0 for both, with one `fault_dropped` event of the proxy in each run. E: `device_sweep` 0 / 1 and `device_monitor` 1 / 1, exit 10 for both, with one read of the object of index 12 in the agent log in each run. The run directory is kept outside the repository |
| T2 | 2026-12-22T20:07Z (2026-12-22 12:07 PST), the list of the ends with COMM compared again at 2026-12-22T20:11Z (2026-12-22 12:11 PST) | The corrected page (SHA-256 `7bf86fb7db6fbb917f06f5b6472fcfeefe3c84ccb2f5bfe750a3a9a6c728bc4c`), the sources at the commit `b4650ed`, the results of T1, and the record of M17 | Passed: each definition agrees with its source | `device_sweep`: lost 0, 1, 0 in N, L, E and `error_status` 1 in E, as T1. `device_monitor`: `pdus_lost` 0, 1, 1 and `error_status` 1 in E, as T1; its callback and its send path count the other ends. A refused authentication: T1 of M21 and the code of both programs. Unit of the count: check B of M17 counted one dropped group request once with `--groups on`, and check E one record as one request with `--groups off`. The 2 s interval is in `Watch`; the ends with status `COMM` are the three places of `DeviceSupport.cpp` that set it |

##### Closure Evidence

- T1 and T2 passed on 2026-12-22 (Verification Results), and the change passed a second-person review before the commit.
- No run of this unit or of M17 checked the count of `run_module_database.py` for these ends: a send failure, a failure to open, a cancellation, an expired deadline, a failure of the worker or of its channel, the stop of the IOC, and a changed or unverified engine ID. The page states them from the code.
- Landing: the commit `ae0e8e6` carries the corrected page and the record of the checks; it was observed on `origin/master` at 2026-12-22T20:20Z (2026-12-22 12:20 PST) after a fetch (`git rev-parse HEAD` and `git rev-parse origin/master` printed the same commit). The SHA-256 of `docs/snmp-performance/test-reference.md` on `origin/master` equals that of the page of T2.

#### M21 - Pass of the direct tool that does not end on a refused authentication

Origin: 0.2.0 / M21
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`docs/snmp-performance/tools/device_sweep.c` does not end when the unit refuses the authentication of its requests, for example with a wrong authentication key. On the fixture it was still running after 120 s, where a pass of four requests without a reply takes about 4 s with its timeout of 1000 ms, and its result line of the warm-up request gave `ok` 1 and `lost` 0. A run of the tool under a debugger on 2026-12-22 showed the cause: Net-SNMP 5.9.4 calls the callback of the tool twice for one refused request, first with the operation 7 (`NETSNMP_CALLBACK_OP_SEC_ERROR`) and then with the operation 1 (`NETSNMP_CALLBACK_OP_RECEIVED_MESSAGE`). `callback()` ends the request at each call: the second call replaces the outcome of the first with a success, and lowers `outstanding`, an unsigned count, below 0, so `pass()` sends no further request and waits without end.

`run_device_phases.py` starts the tool with a limit of 7200 s in the phases that use the mode `sweep`, so a wrong key there costs up to two hours instead of an error at once.

##### Scope

- A request of `device_sweep` ends once, at its first callback that ends it.
- A refused authentication counts as `lost`, as `device_monitor` counts it, and the stop rule of the tool then applies.
- `docs/snmp-performance/test-reference.md` states how `device_sweep` counts a refused authentication, when the page already describes that end (M20).

Out of scope: a change of `device_monitor` and of `run_module_database.py`, a change of the stop rules, a message of the tool that names the cause, and a run on a unit.

##### Completion Criteria

- With a wrong authentication key the tool ends by its stop rule, and its result line counts every request of the list as `lost` and none as `ok`.
- With the change removed, the same run does not end.
- A pass with every reply, a pass with one dropped response and a pass with one reply with an SNMP error status give the same counts and exit status as before the change.

##### Dependencies And Decisions

- D42 (2026-12-22) places this work here.
- M20 is no dependency: each unit can be done first. The one that is done later brings the page into agreement with the tool.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: accepted by the owner on 2026-12-22 (2026-12-22 PST)
Implementation Authorization: authorized by the owner on 2026-12-22 (2026-12-22 PST)
Superseded Plan Artifacts: none

1. Run case A of T1 on the unchanged tool.
2. Change `callback()` of `docs/snmp-performance/tools/device_sweep.c` so that a request that has ended is not ended again.
3. Build the tool with `docs/snmp-performance/tools/build.sh` and run T1 and T2 on it.
4. Correct the page when it describes the refused authentication.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Tool | Case A: `device_sweep sweep` reads a list of four objects with a wrong authentication key, one object in each request, one request in flight, a timeout of 1000 ms, under a limit of 30 s; once on the unchanged tool and once on the changed tool | Linux host, fixture agent and proxy | Unchanged: the limit ends the run. Changed: the line of the list gives `lost` 4 and `ok` 0, the tool prints the stop `loss` and exits with 10. In both runs the proxy logs responses that report cause 5 (wrong digest) |
| T2 | Tool | The cases N, L and E of M20 for `device_sweep` on the changed tool | Linux host, fixture agent and proxy | The counts and the exit status that M20 names for each case |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-22T18:10Z to 18:11Z (2026-12-22 10:10 to 10:11 PST) | Linux host of the laboratory, Net-SNMP 5.9.4, fixture agent `snmp3NativeAgent` (SHA-256 `95bffcd1ac7adc6c54d2168b0bee35986c3e5452e8332286c804291e0cc3a798`) and the proxy `udp_fault.py` (`5cd2d5c9a3f4f9c41b4d3dac6984a09f89872463d8b2971ce7e31b5b94c4dd09`) in both runs; `device_sweep.c` with SHA-256 `a64e2ab82f5f7cdd0bd1af160d8e1c3dfd7b06e9461c35b99e09e8a264560200` unchanged (the file of the commit `6ea85bd`) and `c2850af99654afb36b72c06ac86515e86937c34cd3f4d4f33d552b5fd8c7ea4b` changed, each built by `build.sh` without a warning | Passed | Unchanged: the limit of 30 s ended the run (exit 124) after the result line of the warm-up request, with `ok` 1 and `lost` 0; the proxy logged 3 responses with report cause 5. Changed: exit 10 after 2.0 s, the warm-up line `lost` 1, the line of the list `lost` 4 and `ok` 0, then the stop `loss`; 9 responses with report cause 5. The run directories are kept outside the repository |
| T2 | 2026-12-22T18:10Z to 18:11Z (2026-12-22 10:10 to 10:11 PST) | The changed tool, agent and proxy of T1 | Passed: each case gives the counts and the exit status of M20 | N: `lost` 0, `error_status` 0, exit 0. L: `lost` 1, `error_status` 0, exit 0, with one dropped response in the proxy log. E: `lost` 0, `error_status` 1, exit 10, with one read of the object of index 12 in the agent log. No run of N, L or E logged a response with report cause 5 |

##### Closure Evidence

- T1 and T2 passed on 2026-12-22 (Verification Results), and the change passed a third-person and a second-person review before the commit.
- Plan step 4 changed nothing: `docs/snmp-performance/test-reference.md` does not describe a refused authentication; M20 adds that description.
- The change could not be shown on a laboratory unit, because the units do not send the refusal that it handles; runs of 2026-12-25T10:52Z to 19:37Z (2026-12-25 02:52 to 11:37 PST), GET only, by D49. The changed `device_sweep`, built by `build.sh` without a warning, read a list of four objects from PDU2 with one object in each request and a timeout of 1000 ms: `ok` 4 and exit 0 with the key of the unit, before and after the other runs. With a wrong authentication key it gave `lost` 4, the stop `loss` and exit 10 after 7.0 s on PDU2 and after 7.1 s on PDU1, each request ending at its timeout. Sent through the relays, the five requests with the wrong key got no reply from either unit, while the reads of an IOC through the same relay were answered; a wrong privacy key got no reply from PDU2 either. To a user that it does not know, PDU2 replied to each request within 7 ms, and the changed tool and the tool of the commit `6ea85bd`, before the change, both ended with `lost` 4, the stop `loss` and exit 10 after 7.0 s. The report for a wrong digest, on which the unchanged tool does not end and which the fixture agent of T1 sends, was therefore not obtained from PDU1 or PDU2. The relays were copies of `udp_relay.pl` started by `measure_run.pl`; the run records are kept outside the repository.
- Not changed: the modes `probe` and `probefor` of `device_sweep` end with exit 0 when requests are lost. With a wrong authentication key, runs of both modes on the fixture printed a result line with `lost` 1 for each request, and their last line counted `stops` 0.
- Landing: the commit `540f6d8` carries the change and `cb766e4` the record of the checks; both were observed on `origin/master` at 2026-12-22T18:40Z (2026-12-22 10:40 PST) after a fetch (`git rev-parse HEAD` and `git rev-parse origin/master` printed the same commit). The SHA-256 of `device_sweep.c` on `origin/master` equals that of the changed tool of T1.

#### M22 - Immediate second request after a reply that cannot be parsed

Origin: 0.2.0 / M22
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

A unit can send an SNMPv3 reply that cannot be decrypted. AES takes the engine time of the message header as a part of its initialization vector, and PDU1 sometimes writes an engine time 1 s later than the one it encrypted with. Net-SNMP drops such a reply without a callback, so the module waits for the timeout of the request (2 s with the profile of the units) and then sends it again.

This was observed on 2026-12-23 from 03:01Z to 03:40Z (2026-12-22 19:01 to 19:40 PST) with the module `0.2.0` on both units, GET only and with no link cut. A debugger on the worker decrypted each reply that failed again with the engine time changed by -2 to +2 s. Five replies of PDU1 failed, and all five decrypted with the engine time 1 s earlier and with no other; a reply that did not fail decrypted only with the engine time of its header. Each of the five matches a request in the relay log that was answered and sent again after 2.0 s. No reply of PDU2 failed in that run.

In all relay logs of `0.2.0` in the session of M19 and its follow-up runs, 18 of 21274 answered requests to PDU1 and 2 of 40271 to PDU2 were sent again in this way, with and without a link cut. The cause for the two of PDU2 was not observed directly.

##### Scope

- When a reply arrives that Net-SNMP cannot parse while a GET or GETBULK is in flight, the module sends that request again at once.
- It does so once for a request. When the second reply cannot be parsed either, the request goes on as it does without the change: a retry that is left can still complete it, and without a reply that can be parsed it ends as `Unreadable`, which halves the request size of the address.
- The second request stays inside the deadline of the request.

Out of scope: a second SET, which the unit could carry out twice; the decryption of a reply with a corrected engine time (D43); the read of `snmpEngineMaxMessageSize.0` and the discovery when a session opens, which use the synchronous calls of the library; and a change of the timeout or of the retries.

##### Completion Criteria

- A GET whose first reply cannot be parsed and whose second can completes with its values and no alarm, and the second request leaves before the timeout. Without the change it leaves after the timeout.
- A GET whose replies all cannot be parsed ends as `Unreadable` with the message `unreadable rejection`, and is sent at once a second time only once.
- A SET whose reply cannot be parsed is not sent again before its timeout.
- The existing tests of the native layer, the scheduler and the request size pass.

##### Dependencies And Decisions

- D43 (2026-12-23) adopts the method and places this work here.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-23 (2026-12-22 PST)
Implementation Authorization: 2026-12-23 (2026-12-22 PST), implementation of this plan
Superseded Plan Artifacts: none

1. Settle how the second request is sent. Net-SNMP keeps the first request until its timeout and then calls its callback, and its public interface offers no immediate second send, so the state that this callback uses must outlive the first request.
2. In `snmp3App/native`, compare the count `STAT_SNMPINASNPARSEERRS` before and after a read of the session; the callback already uses this count at the timeout. Send the GET again when the count rose and the request has not ended.
3. Add the cases of T1 to T3 to the tests and run them with and without the change.
4. Describe the behavior in `docs/snmp-native-reference.md` and `CHANGELOG.md`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Module | A GET whose first reply the proxy makes unparsable (the mode `malformed` that `tests/rewrite/request_sizing.pl` uses) and whose second it passes, with and without the change | Linux host, fixture agent and proxy | With the change the second request leaves before the timeout and the record has its value and no alarm; without it the second request leaves after the timeout |
| T2 | Module | A GET whose replies are all unparsable | As T1 | `unreadable rejection`, the request size halved, and one immediate second request |
| T3 | Module | A SET whose reply is unparsable | As T1 | No second SET before the timeout |
| T4 | Regression | The existing tests of the native layer, the scheduler and the request size | Linux host | All pass |
| T5 | Device | A run of 40 min on both units with the relays, GET only | Laboratory IOC with both units | Every answered request whose reply cannot be parsed is followed by its second request before 2 s; the number of such replies is recorded, and a run with none is not a pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-23T05:52Z (2026-12-22 21:52 PST); without the change 05:41Z (21:41 PST) | Debian 13 host with Net-SNMP 5.9.4, fixture agent and proxy; one build with the change and one without | Passed: with the change the second request left 0.5 ms after the first and the eight records had their values and no alarm; without it, 300.9 ms after the first with a timeout of 300 ms. The first send was not repeated within 1 s after the last round | Run outputs kept outside the repository; repeated with `tests/rewrite/test_request_sizing.bash`, case `unreadable-once` |
| T2 | 2026-12-23T05:52Z (2026-12-22 21:52 PST); without the change 05:41Z (21:41 PST) | Debian 13 host with Net-SNMP 5.9.4, fixture agent and proxy; one build with the change and one without | Passed: `unreadable rejection` on all eight records, the limit halved from 8 to 4, and three requests: the first, the immediate second at 0.7 ms, and the retry of the library at 300.8 ms. Without the change there were two, the second at 301.0 ms | Run outputs kept outside the repository; repeated with the same script, case `unreadable-always` |
| T3 | 2026-12-23T05:49Z (2026-12-22 21:49 PST); without the change 05:44Z (21:44 PST) | Debian 13 host with Net-SNMP 5.9.4, fixture agent and proxy; one build with the change and one without; SNMPv3 over IPv4 and IPv6, timeout 100 ms | Passed: two SETs, the second not before the timeout. The build without the change passes as well; a build that also sends a SET again at once fails this check on both address families | Run outputs kept outside the repository; repeated with `tests/rewrite/test_native.py --phase adapter`, check `set-unreadable` |
| T4 | 2026-12-23T05:49Z to 06:00Z (2026-12-22 21:49 to 22:00 PST) | Debian 13 host, build with the change | Passed: the native adapter cell (945 checks), the scheduler program (2117 checks), and the cells request-sizing, getbulk, message-size, recovery, set-contract, reply-driven and qualification. The native adapter and request-sizing cells also passed with ASan and UBSan without a report. The case `unreadable` of request-sizing was changed: its proxy damages two replies in place of one, because one is now recovered at once; its expected values are unchanged | Run outputs kept outside the repository; repeated with the cells of `tests/rewrite/run_matrix.py` |
| T5 | 2026-12-23T06:01Z to 06:41Z (2026-12-22 22:01 to 22:41 PST) | Laboratory IOC with both units through the relays, GET only, a debugger on each worker | Passed: two replies of PDU1 could not be parsed, and both decrypted with the engine time 1 s earlier and with no other. The second request left 9.2 ms and 16.7 ms after the reply, 691.6 ms and 758.5 ms after the first request, and was answered. PDU2 had none. PDU1 answered 4487 of 4488 requests and PDU2 7928 of 7928; no record showed an alarm after its first value. One request of PDU1 was sent again after 2.0 s because its reply took 2221 ms. The same judgment of the run of 2026-12-23T03:00Z without the change finds five such replies, each sent again after 2.0 s | Relay logs, debugger logs and record monitors kept outside the repository |

Each new check was seen to fail on a changed copy of the code: without the limit of one second send, `unreadable-always` counted 4501 requests; with the retries of the session left unchanged, `unreadable-once` and `unreadable-always` each counted one request too many.

For SNMPv1 and SNMPv2c the change acts only on a part of the damaged replies. Net-SNMP counts a reply whose PDU it cannot parse, but not one that is damaged outside its PDU. On 2026-12-23 an SNMPv2c GET with a timeout of 300 ms was sent again after 0.3 ms when the PDU of its reply was damaged, and after 300.8 ms when the last byte of the reply was cut off. In the same way an SNMPv3 GET with one retry whose first two replies were damaged completed with its values, and the request size was not halved.

##### Closure Evidence

- T1 to T5 passed on 2026-12-23 (Verification Results), and the change passed two second-person reviews; the findings of the first that had to be corrected were corrected before the second. Three sentences were changed after the second review and were not reviewed: the source of D43 in `docs/decisions/snmp-native-transport.md`, the count of SNMPv2c replies in `docs/snmp-record-behavior.md`, and the entry of M18 in `CHANGELOG.md`.
- Shown on 2026-12-25T10:35Z to 10:53Z (2026-12-25 02:35 to 02:53 PST): the case `unreadable-once` with a session of SNMPv1 and a copy of the fixture proxy, kept outside the repository, that damages the PDU of the first reply. With the change the second request left 0.4 ms after the first and the eight records had their values; a build of the source of `8864cf3`, the commit before the change, sent it after 300.7 ms, at the timeout of 300 ms. With SNMPv2c the two times were 0.5 and 300.4 ms.
- Shown on the same day on PDU1 at the return from a loss of 60 s made at its relay, with no cable touched: the relay, a copy of `udp_relay.pl` kept outside the repository, cut the last byte off the reply to the first read of `EngineTime`, the module sent the request again 1.0 ms later, and the first valid value came 0.101 s after the first reply of the unit.
- A link cut with the change ran on 2026-12-25 (2026-12-24 PST): the seven cuts of PDU1 with the module in T9 of M19 used a build that holds this change. All seven holds ended with no incomplete reason, the four checks of `link_check.pl` passed in each, and every input of PDU1 was normal within 30 s of the restore. No record showed the message `unreadable rejection` in these holds. Whether a second send occurred in them cannot be read from their records: at the relay a second send looks like the next request, and the IOC keeps no count of it. The cuts therefore show that the module with the change passes a link cut; the second send itself at a return is shown by the loss made at the relay, above.
- Landing: the commit `4e871e3` carries the change and `fa09b62` the record of the checks; both were observed on `origin/master` at 2026-12-23T18:36Z (2026-12-23 10:36 PST) after a fetch (`git rev-parse HEAD` and `git rev-parse origin/master` printed the same commit). The three source files of the change on `origin/master` are byte for byte those of the tested build.

#### M23 - Wait for the timeout after a reply to the read at the open of a session

Origin: 0.2.0 / M23
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

When the module opens a session it reads `snmpEngineMaxMessageSize.0` of the unit with one synchronous call of the library. When the reply to this read cannot be parsed, the library drops it and the open waits for the timeout of the profile, 2 s for the units. M22 sends a GET of a batch again at once in this case and leaves this read out.

In cut 6 of T7 of M19, PDU1 answered this read after 23 ms and the read was sent again after 2.0 s. The first valid value came 11.3 s after the on command, the longest of the six cuts. In the relay logs of `0.2.0` and of the build of M22 in the session of M19 and its follow-up runs, this happened in 1 of 66 opens to PDU1 and in none of 38 to PDU2. That the reply could not be parsed is inferred from M22 and not observed.

##### Scope

- When the reply to the read of `snmpEngineMaxMessageSize.0` cannot be parsed, the module sends the read again at once, once for an open. The timeout, the retries and the bound of the open stay as they are.

Out of scope: a session that is kept when the deadline of a GET passes (D45, M24); the engine discovery at the open, whose messages are not encrypted; the deadline of a request; and the delivery of the values of a subscription after its last reply (D44).

##### Completion Criteria

- An open whose first reply to the read cannot be parsed and whose second can sends the second read before the timeout, and the session has the message size of the unit. Without the change the second read leaves after the timeout.
- An open whose replies to the read all cannot be parsed ends the read within the time it takes without the change, and the session uses the configured size.
- The existing tests of the native layer, the worker, the message size and the recovery pass.

##### Dependencies And Decisions

- D44 (2026-12-23) places this work here.
- D45 (2026-12-23) leaves the kept session to M24.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-23
Implementation Authorization: 2026-12-23, implementation of this plan
Superseded Plan Artifacts: none

1. Add the cases of T1 and T2 to the tests and see T1 fail on the present code, which shows the wait on the fixture.
2. In `readUnitMessageSize` of `snmp3App/native/Native.cpp`, replace the synchronous call, which gives no way to send again, by an asynchronous send and a loop over the socket and the timer of the session, and send the read a second time when the count `STAT_SNMPINASNPARSEERRS` rises.
3. Change the sentence on this read in `docs/snmp-native-reference.md` and add the entry of `CHANGELOG.md`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Module | An open whose first reply to the read the proxy makes unparsable and whose second it passes, with and without the change | Linux host, fixture agent and proxy, SNMPv3 | With the change the second read leaves before the timeout and the size of the unit is used; without it the second read leaves after the timeout |
| T2 | Module | An open whose replies to the read are all unparsable, with and without the change | As T1 | The read ends within the same time with and without the change, with one more send with it, and the configured size is used |
| T3 | Regression | The existing tests of the native layer, the worker, the message size and the recovery, and the native adapter with the sanitizers | Linux host | All pass, with no report of a sanitizer |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-23T20:25Z (2026-12-23 12:25 PST); without the change 20:24Z (12:24 PST) | Debian 13 host with Net-SNMP 5.9.4, fixture agent and proxy; one build with the change and one without; SNMPv3 over IPv4, timeout 100 ms, one retry | Passed: the second read left 0.5 ms after the first, and the session had the size of the unit (700). Nothing of the read was sent again in the 400 ms after the answer to the next request. Without the change the second read left after 100.6 ms | Run outputs kept outside the repository; repeated with `tests/rewrite/test_native.py --phase adapter`, case `size-unreadable-once` |
| T2 | 2026-12-23T20:25Z (2026-12-23 12:25 PST); without the change 20:24Z (12:24 PST) | Debian 13 host with Net-SNMP 5.9.4, fixture agent and proxy; one build with the change and one without; SNMPv3 over IPv4, timeout 100 ms, one retry | Passed: three reads, at 0, 0.5 and 100.6 ms, and the next request at 201.3 ms, with the configured size (1472). Without the change there were two reads, at 0 and 100.7 ms, and the next request at 201.4 ms | Run outputs kept outside the repository; repeated with the same program, case `size-unreadable-always` |
| T3 | 2026-12-23T20:25Z to 20:44Z (2026-12-23 12:25 to 12:44 PST) | Debian 13 host, build with the change | Passed: the native adapter cell (971 checks, 969 after the removal below), the scheduler program (2117 checks), and the cells message-size, recovery, request-sizing, getbulk, set-contract, reply-driven, localized-key, module-state, supervisor-ioc and qualification. The native adapter cell also passed with ASan and UBSan without a report | Run outputs kept outside the repository; repeated with the cells of `tests/rewrite/run_matrix.py` |

The new checks of the send times, of one request with its answer, and, in T2, of the value read and the size used were seen to fail, on the code without the change or on one of three changed copies: without the limit of one second send, with a second send that ends the read at its own timeout, and with the retries of the session left unchanged.

A check of the number of reads failed in none of these runs, because the proxy counts the next request as a read when one is missing, and it was removed. The native adapter cell then ran again on 2026-12-24T01:27Z (2026-12-23 17:27 PST): it passed with the change (969 checks), and without it only the checks of the time of the second read and of the retry failed. The three changed copies, the sanitizers and the other cells ran before the removal.

An open that was made to fail after the read, while the library still held its first send, ended without a report of ASan or UBSan.

##### Closure Evidence

- T1 to T3 passed (Verification Results), and the change passed two second-person reviews on 2026-12-24 (2026-12-23 PST): the one finding of the first, a check that could not fail, was corrected before the second, and the second had none.
- Shown on 2026-12-25T10:35Z to 10:53Z (2026-12-25 02:35 to 02:53 PST) on PDU1, GET only, with no cable touched: the relay of PDU1, a copy of `udp_relay.pl` kept outside the repository, cut the last byte off the first reply to the read of the message size. With the change the second read left 0.2 ms after that reply and was answered 18 ms later; a build of the source of `fa09b62`, the commit before the change, sent it 2002 ms after the first one, at the timeout of 2000 ms. At the return from a loss of 60 s made at the relay, the second read left 1.1 ms after the damaged reply, and the first valid `EngineTime` came 0.064 s after the first reply of the unit.
- Shown on the same day for SNMPv1 and SNMPv2c: the cases `size-unreadable-once` and `size-unreadable-always` with a copy of the fixture proxy, kept outside the repository, that damages the PDU of the reply. With the change the second read left 0.4 ms (SNMPv1) and 0.5 ms (SNMPv2c) after the first one; the build of `fa09b62` sent it after 100.2 ms, at the timeout of 100 ms, and fails the check of the second read in both cases.
- A link cut with the change ran on 2026-12-25 (2026-12-24 PST): the seven cuts of PDU1 with the module in T9 of M19 used a build that holds this change. All seven holds ended with no incomplete reason, the four checks of `link_check.pl` passed in each, and every input of PDU1 was normal within 30 s of the restore. No reply that could not be parsed occurred in these holds: none of the 21 opens of a session held two reads of the message size. The cuts therefore show that the module with the change passes a link cut; the second read itself at a return is shown by the loss made at the relay, above.
- Landing: the commit `8bdba9d` carries the change and `d277304` the record of the checks; both were observed on `origin/master` at 2026-12-24T01:39Z (2026-12-23 17:39 PST) after a fetch (`git rev-parse HEAD '@{upstream}'` printed the same commit twice). The source of the change and the two test files on `origin/master` are byte for byte those of the last run of the native adapter cell.

#### M24 - Session kept when the deadline of a GET passes

Origin: 0.2.0 / M24
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

When the deadline of a transmitted batch passes, the worker closes its sessions, and the next batch opens a new one. A unit that has just come back can answer while this happens. In T7 of M19 this occurred in three of six restores.

A new session took 0.03 s in cuts 4 and 12, from the last reply to the abandoned session to the first data request of the new one. In cut 6 it took 2.03 s, of which 2.0 s are the wait that M23 takes up. The replies that the worker discards at the deadline are read again with a kept session as well.

##### Scope

- When the deadline of a GET or GETBULK passes and the unit has answered in the session since the batch was sent, the worker keeps the session for the next batch.

Out of scope: a SET, whose session is closed as now, because the library could send it again after its record has ended; the deadline of a request; and the use of the replies that arrived before the deadline.

##### Completion Criteria

- After such a deadline the next batch leaves in the same session, with no engine discovery and no read of `snmpEngineMaxMessageSize.0`.
- The library sends nothing for the request whose deadline passed, and a late reply to it changes no record.
- After the deadline of a SET, and of a GET that the unit did not answer, the session is closed as now.

##### Dependencies And Decisions

- D45 (2026-12-23) defers this work. For: 0.03 s and two requests less for each such deadline. Against: Net-SNMP has no public call that withdraws one request, GET and SET would behave differently, and a kept session does not learn the engine ID and the time of a unit that restarted. A unit whose open takes much longer than 0.03 s is a reason to decide again.
- D48 (2026-12-24) opens the unit again for T4, a check on a laboratory unit.
- D46 (2026-12-24 (2026-12-23 PST)) takes the work up again. The first reason against it no longer holds: since M22 the module sets the retries of a session to none when what expires next is a request that has ended.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-24 (2026-12-23 PST)
Implementation Authorization: 2026-12-24 (2026-12-23 PST), implementation of this plan; T4 added and authorized on 2026-12-24 (D48)
Superseded Plan Artifacts: none

1. In `snmp3App/native/WorkerMain.cpp`, end the batch at its deadline without `closeNative` when the condition of the Scope holds.
2. In `snmp3App/native`, detach the ended request from what the library holds, so that it is not sent again and its late reply is dropped.
3. Change `docs/snmp-worker-supervision.md`, the decision record and `CHANGELOG.md`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Module | A GET whose reply the proxy delays past its deadline, followed by a second GET, with and without the change | Linux host, fixture agent and proxy | With the change the second GET leaves in the same session and the first is not sent again; without it a new session opens |
| T2 | Module | A SET delayed past its deadline, and a GET with no reply | As T1 | The session is closed, and no SET leaves after the deadline |
| T3 | Regression | The existing tests of the native layer, the worker and the recovery | Linux host | All pass |
| T4 | Device | A GET with a deadline that passes while PDU1 answers late: the relay of PDU1 delays its replies, with no cable and no unit touched, and the requests at the relay show whether the next one opens a session | Laboratory IOC with PDU1 through a delaying relay, GET only | After such a deadline the next request leaves with no engine discovery, and the record takes a value |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-24T04:19Z to 04:36Z (2026-12-23 20:19 to 20:36 PST) | Linux host, build of `d277304` with the uncommitted change of M24 and M25; the comparison build is `d277304` | Passed. A GET with a deadline of 1000 ms, on a unit whose open takes 800 ms and whose reply 400 ms, gives its value at the next request in the same session. Without the change every request opens a session and none gives a value. The agent received no request twice. This last check also passes without the change and was not seen to fail | cases `deadline-late` and `deadline-silent` of `tests/rewrite/test_reply_driven.bash` |
| T2 | 2026-12-24T04:19Z to 04:36Z (2026-12-23 20:19 to 20:36 PST) | Linux host, build of `d277304` with the uncommitted change of M24 and M25; the comparison build is `d277304` | Passed. After the deadline of a SET the next one opens a session, and the agent received each of three SETs once. After a GET without a reply the next one opens a session. A copy of the code that keeps the session in every case fails both checks of the session. The count of the SETs was not seen to fail | cases `deadline-set` and `deadline-silent` |
| T3 | 2026-12-24T04:19Z to 04:36Z (2026-12-23 20:19 to 20:36 PST) | Linux host, build of `d277304` with the uncommitted change of M24 and M25; the comparison build is `d277304` | Passed: the tests named in T3 of M25, the native adapter with 969 checks, and the same with the address and undefined behavior sanitizers | `tests/rewrite/test_native.py`, `test_recovery.bash`, `test_supervisor_ioc.bash` |
| T4 | 2026-12-25T00:35Z to 00:39Z (2026-12-24 16:35 to 16:39 PST) | Laboratory IOC with both units through the relays, GET only; one `EngineTime` record for each unit with a deadline of 3000 ms; the relay of PDU1 a copy of `udp_relay.pl`, kept outside the repository, that passes each reply on 1.2 s late, so that the open of a session takes 2.4 s and the reply to the first GET arrives after its deadline. One hold of 90 s with the build of `2ed705d` and the uncommitted change, and one with the build of `d277304`, which is the code before M24 | Passed. With the change the first GET ended at its deadline, the next request left in the same session 0.6 s later, and the record showed 71 valid values; PDU1 received one engine discovery and one read of the message size among 74 requests, the other 72 being reads of `EngineTime`. Without the change every request opened a session: 31 engine discoveries and 30 reads of the message size among 91 requests, and the record showed no valid value. A first arrangement, with replies 3.5 s late, is not counted: the engine discovery did not complete with either build | relay logs and record monitors of the two holds, kept outside the repository |

##### Closure Evidence

- Opened again by D48 (2026-12-24) and complete again on 2026-12-25; the entries with `400cfb0` describe the state before the checks that D48 added.
- T1 to T3 passed (Verification Results), and the change passed second-person reviews with the change of M25 on 2026-12-24; their findings were corrected, and the last passes had none.
- T4 passed after D48: the kept session was seen on PDU1 through a relay that delays its replies, and the build before the change opened a session for every request.
- Landing after D48: the commit `ea1db1f` carries the record of T4, observed on `origin/master` at 2026-12-25T09:44Z (2026-12-25 01:44 PST) after a fetch; the code of this unit is unchanged since `400cfb0`.
- Landing: the commit `400cfb0` carries the change and `a325879` the record of the checks; both were observed on `origin/master` at 2026-12-24T22:25Z (2026-12-24 14:25 PST) after a fetch (`git rev-parse HEAD '@{upstream}'` printed the same commit twice). The source of the change and the test files on `origin/master` are byte for byte those of the last build on the Linux host, whose code and data sections equal those of the build that ran T8 of M19, the comments being the only difference.

#### M25 - First values of a unit that answers again

Origin: 0.2.0 / M25
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

In T7 of M19 the first valid `EngineTime` of PDU1 came 0.72, 2.65, 3.88, 2.93, 1.89 and 3.20 s after the first reply of the unit, above the 1 s of the clause of C8 in D39 in five of six cuts. Two parts of this time are the way the module orders and delivers the requests of a subscription.

- Order: when the unit answers again, the request in flight can be any request of any subscription, and the others follow in the order of their admission. In cuts 8, 10 and 12 requests of the other subscription took 0.31 to 0.93 s before the first one of the subscription of `EngineTime`.
- Delivery: the values of a subscription are given to its records when the last of its requests has ended. The three requests of the subscription of `EngineTime` took 0.72 to 2.33 s together, and the smallest of them about 0.03 s. `EngineTime` was in one of the two requests of 32 values and not in the smallest one, as the first cut of T8 of M19 showed; the plan of this unit had taken it to be in the smallest one.

##### Scope

- Delivery: when one request of a subscription ends, its records take their outcomes and process, in the order of `PHAS` within one `PRIO`, without the wait for the other requests of the round. Each record processes once in a round, and the next round begins as now, when every record of the round has processed and the period has passed.
- Order after a silence: when two requests of an endpoint in a row have ended with a timeout (a request that ends at its deadline does not count), a subscription of which no request has been answered since then sends its smallest request before the other requests of the queue, the smallest one of all these subscriptions first and those of one size in the order of their admission. The first form of this rule took the subscriptions in the order of their admission; in T4 one of 40 cuts was then above 1 s, because a request of 32 values of the other subscription left first and took 1.15 s. A subscription of which a request was answered is served as now. No request goes before a SET that was admitted earlier.
- Size in a silence: the first request of a subscription after a silence holds at most 4 values, and the others of the round follow in the order of the queue. Two subscriptions ask in turn while a unit is silent, and the one of 10 s has requests of 32 values only; when it was its turn at the return of the unit, 2 of 40 cuts of T4 were above 1 s.
- End of a round in a silence: when a request of a subscription ends with a timeout and the request of the endpoint before it did as well, the requests of the same round that were not sent end with the same outcome, `no reply`. Without this, the smallest request of the round would be gone when the unit answers again. These records show `no reply` earlier than now, where they wait for their own attempt or their deadline.
- Requests out of the order of their admission: the worker rejects a request that it has already taken. It compared the admission of a request with the last one of the address, and so dropped without a message a request that waited while a later one left. It now rejects a request whose admission number it has already taken, whatever its binding. This follows from the order after a silence and was found by the first run of T4 on the changed code. A comparison with the last admission of the same binding was tried first; it accepted a forged request with a number that another binding had used, which the case `ipc-stale` of the qualification test found.
- Marked records (D48): a record of a subscription whose link holds the word `first` stands at the front of its round, before the unmarked ones and in the order of loading among the marked ones. After a silence, a subscription with marked records asks first with a request of its marked records alone, in place of its smallest request, and such a request goes before the smallest requests of subscriptions without a mark. A subscription holds at most 4 marked records, and not more than the `maxVarbinds` of its session; a record beyond that, and a marked record that is not on a subscription, is rejected at initialization.

The gain of the first small request holds for the records in it: the objects of a subscription that do not fill a request. The other records of the subscription follow with their own replies. A value that must return early therefore needs a subscription of its own, or one whose objects fit in one request, as T8 of M19 has it for `EngineTime` (D47).

Out of scope: how the requests of a subscription are divided, except the first one after a silence; the rate at which a silent unit is asked; the timeout, the retries and the deadline of a request; and records that read through a session.

##### Completion Criteria

- The records of a reply process before the next request of the same subscription is answered. Without the change they wait for the last one.
- After a silence the first request that an endpoint answers for a subscription is the smallest one and holds at most 4 values, also when another subscription was admitted earlier. Without the change it is the first in the queue.
- A subscription whose unit answers sends the same requests in the same order as before, and one request without a reply does not end the others of its round.
- On the Linux host, with the reply times of PDU1, two subscriptions of the sizes of T7 and cuts of the link, the time from the first reply to the first valid value of the record of the small request is not above 1 s in any cut, and without the changes of M24 and M25 it is above 1 s in some.
- The existing tests of the scheduler, the records and the recovery pass.
- A marked record is in the first request of its subscription that a unit answers after a silence, also when it was loaded last, and a subscription without a mark sends what it sent before. On the Linux host, with the subscriptions of T7 and the measured record at the place of `EngineTime`, no cut is above 1 s with the mark, and some are without it.
- After a return every input of the unit is normal within 30 s, as before.

##### Dependencies And Decisions

- D48 (2026-12-24) opens the unit again and adds the mark `first`.
- D46 (2026-12-24 (2026-12-23 PST)) places this work here and revises D44 on the delivery.
- M24 is a change of its own; the fourth criterion and the run on the unit are judged with both.
- The run on the unit is T8 of M19, after the checks on the Linux host.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-24 (2026-12-23 PST)
Implementation Authorization: 2026-12-24 (2026-12-23 PST), implementation of this plan, with the size in a silence and the check of the worker added and authorized on the same day; the mark `first` (steps 6 and 7, T5 to T7) added, accepted and authorized on 2026-12-24 (D48)
Superseded Plan Artifacts: none

1. Build the arrangement of T4 and run it on the present code. It must show the late first value before anything is changed.
2. In `snmp3App/src/Request.cpp`, give the outcomes of a subscription to its records for each request that has ended, and end the round when all of them have processed.
3. In `snmp3App/src/Scheduler.cpp`, keep for each endpoint the count of requests without a reply and the subscriptions answered since, choose the request to send by the rules of the Scope, and end the rest of a round in a silence.
4. In `snmp3App/src/Ipc.cpp` and `snmp3App/native/WorkerMain.cpp`, reject only a request whose admission number was taken already (added on 2026-12-24 (2026-12-23 PST) after the first run of T4 on the changed code).
5. Change `docs/snmp-record-behavior.md`, `docs/snmp-worker-supervision.md`, `docs/glossary.md`, the decision record `docs/decisions/snmp-worker-supervision.md`, `docs/CLOSED_DOORS.md` and `CHANGELOG.md`.
6. In `snmp3App/src/Conversion.cpp` and `snmp3App/src/DeviceSupport.cpp`, read the word `first` of a link and reject it where the Scope says; in `snmp3App/src/Request.cpp`, keep the marked records at the front of a round and tell the scheduler their number; in `snmp3App/src/Scheduler.cpp`, choose the request of the marked records first after a silence.
7. Change `docs/snmp-record-behavior.md`, `docs/snmp-rewrite-config.md`, `docs/snmp-rewrite-contract.md`, `docs/snmp-worker-supervision.md`, the decision record and `CHANGELOG.md`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Module | A subscription of more than one request, whose unit answers each request after a delay, with and without the change | Linux host, IOC, fixture agent and proxy | With the change the records of the first reply process before the second reply; without it all process after the last. `PHAS` orders the records of one reply, and each record processes once in a round |
| T2 | Module | The order of the requests after a silence, with two subscriptions, with a SET in the queue, and with one request without a reply, on the scheduler with a set clock, with and without the change; and the requests that follow the first answered one after a silence, from an IOC through the worker | Linux host | The rules of the Scope hold; without the change the order is that of the queue |
| T3 | Regression | The existing tests of the scheduler, the records, the subscriptions, the recovery, the request sizing, GETBULK, the SET contract and the worker, and changed copies of the code, one for each rule | Linux host | All pass; each changed copy fails the check of its rule |
| T4 | Module | Cuts of the link between an IOC and the fixture agent through a proxy with the reply times of PDU1, the subscriptions of T7, at least 20 cuts for each build | Linux host | With M24 and M25 no cut is above 1 s from the first reply to the first valid value of the record of the small request; without them some are |
| T5 | Module | The mark `first`: the order after a silence on the scheduler with a set clock (marked request first, limit of 4, a SET in the queue, a subscription without a mark), a marked record that returns first from an IOC through the worker, the rejected marks, the existing tests, and two changed copies of the code | Linux host | The rules of the Scope hold, the existing tests pass, and each changed copy fails the check of its rule |
| T6 | Module | The cuts of T4 with the subscriptions of T7 and the measured record at the place of `EngineTime`, 40 cuts with the mark and 40 without | Linux host, reply times read on PDU1 | No cut is above 1 s with the mark, and some are without it; all records are valid within 30 s |
| T7 | Device | The relay of PDU1 does not forward its requests for about 300 s, with no cable and no unit touched; the subscriptions of T7 with `first` on `EngineTime`; the order of the requests at the relay after the return, among them requests of equal size | Laboratory IOC with both units, GET only, two holds | The first request that PDU1 answers for the subscription of `EngineTime` holds `EngineTime` alone, the order of the others is that of the Scope, and its first valid value is within 1 s of the first reply. A third hold, with three subscriptions of one object each, was added on 2026-12-25 (2026-12-24 PST) for the requests of equal size |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-24T04:19Z to 04:36Z (2026-12-23 20:19 to 20:36 PST) | Linux host, build of `d277304` with the uncommitted change of M24 and M25; the comparison build is `d277304` | Passed. The record of the second reply processed 0.40 s after the record of the first one, the time between the replies; without the change all records processed together after the last reply. `PHAS` ordered the records of one reply in every round; a copy of the code with the reverse order fails. Each record processed once in a round; this check also passes without the change and was not seen to fail | case `each-reply` of `tests/rewrite/test_reply_driven.bash` |
| T2 | 2026-12-24T04:19Z to 04:36Z (2026-12-23 20:19 to 20:36 PST) | Linux host, build of `d277304` with the uncommitted change of M24 and M25; the comparison build is `d277304` | Passed: the order after a silence with two subscriptions, the limit of 4 values, a SET in the queue, a single record, and one request without a reply. Through the worker, the request after the first answered one left within 0.5 s; with the former check of the worker it did not leave before its deadline | cells `silence-order`, `silence-smallest`, `silence-limit`, `silence-late-round`, `silence-single`, `silence-write`, `silence-ends` of `tests/rewrite/SchedulerTest.cpp`; case `silence-return` of `tests/rewrite/test_reply_driven.bash` |
| T3 | 2026-12-24T04:19Z to 04:36Z (2026-12-23 20:19 to 20:36 PST) | Linux host, build of `d277304` with the uncommitted change of M24 and M25; the comparison build is `d277304` | Passed: components, records, record shutdown, Channel Access, subscriptions, recovery, request sizing, GETBULK, SET contract, message size, localized key, module state, supervisor and 41 qualification cases; and components, supervisor, records and subscriptions with the sanitizers. Four changed copies, for the order within a reply, the smallest request, the end of a round and the kept session, each failed the check of its rule; the delivery with each reply is shown by the comparison build | the test programs under `tests/rewrite` |
| T4 | 2026-12-24T04:19Z (2026-12-23 20:19 PST); the comparison build at 02:06Z (18:06 PST) | Linux host, build of `d277304` with the uncommitted change of M24 and M25; the comparison build is `d277304` | Passed. Time from the first reply to the first valid value of the record of the small request, 40 cuts for each build: with the change median 0.10 s, longest 0.58 s, none above 1 s; without it median 2.25 s, longest 4.90 s, 30 above 1 s. All records were valid after a median of 2.75 s with the change and 3.26 s without it. Limit: a request of 4 values of the 10 s subscription was given the reply times that PDU1 had for 4 values of the 1 s subscription, because it was never sent to the unit; in T8 of M19 PDU1 answered it in 22 to 25 ms after each cut. The record measured here was one of the smallest request and did not stand for `EngineTime` of T7. Repeated for D47 at 05:23Z to 05:31Z (2026-12-23 21:23 to 21:31 PST) with a subscription of 1 s for one record, the one measured, beside those of 67 and 96 records, and the reply times read on PDU1: 40 cuts, median 0.09 s, longest 0.50 s, none above 1 s. The comparison build with the same arrangement, at 06:38Z to 06:46Z (22:38 to 22:46 PST): median 2.11 s, longest 4.38 s, 27 of 40 above 1 s, so the subscription of its own is not enough without the change | 40 cuts for each build with the reply times of PDU1 from T7 of M19; the arrangement is not part of the repository |
| T5 | 2026-12-24T23:45Z to 2026-12-25T00:06Z (2026-12-24 15:45 to 16:06 PST) | Linux host, build of `2ed705d` with the uncommitted change of the mark `first`; the comparison builds are that build with one place changed each | Passed. On the scheduler: the marked values of a round leave alone after a silence, before the smallest request of a subscription without a mark that was admitted earlier; a unit that answers gets the usual requests; a request of marked values without a reply ends the rest of its round; a mark without a subscription and more than 4 marked values are rejected; no marked request goes before a SET; of two requests of marked values the one with fewer values is the first. From an IOC through the worker, the first request answered after a silence held the marked object alone, although its record was loaded last, and the next request left within 0.5 s. A mark on a record of a session, a fifth mark on one subscription, and a third mark on a subscription of a session with `maxVarbinds=2` were rejected at initialization; the last of these checks was added on 2026-12-25 after the run of the other tests, passed with the 53 checks of the subscription cell, and fails on a copy of the code whose limit leaves `maxVarbinds` out. The existing tests passed: components, records, record shutdown, Channel Access, subscriptions with 53 checks, recovery, request sizing, GETBULK, SET contract, message size, localized key, module state, supervisor, 41 qualification cases, the native adapter, and components, supervisor, records and subscriptions with the sanitizers; the check of two marked subscriptions was added after the run with the sanitizers and ran without them. A copy of the code in which the scheduler ignores the mark fails the cells of the scheduler and the order of the IOC case; a copy that puts a marked record at the end of its round fails the check of the object. That check first compared the numbers of objects only and passed on the second copy; it now compares the length of the requests, which differs by one byte for the marked object | cells `silence-marked` and `silence-marked-limits` of `tests/rewrite/SchedulerTest.cpp`; cases `first-return` and `wrong-records` of `tests/rewrite/test_reply_driven.bash`; the test programs under `tests/rewrite` |
| T6 | 2026-12-25T00:06Z to 00:21Z (2026-12-24 16:06 to 16:21 PST) | Linux host, build of `2ed705d` with the uncommitted change of the mark `first`; subscriptions of 68 and 96 records with periods of 1 s and 10 s, the measured record the 63rd of the first one, the reply times read on PDU1 | Passed. Time from the first reply to the first valid value of the measured record, 40 cuts each: with the mark median 0.08 s, longest 0.50 s, none above 1 s; without the mark, on the same build, median 2.35 s, least 1.42 s, longest 4.19 s, all 40 above 1 s. All 164 records were valid after 8.33 s at most with the mark and 6.97 s without it | 40 cuts for each arrangement; the arrangement is not part of the repository |
| T7 | 2026-12-25T00:21Z to 00:47Z (2026-12-24 16:21 to 16:47 PST); the hold for requests of equal size at 07:30Z to 07:38Z (2026-12-24 23:30 to 23:38 PST) | Laboratory IOC with both units through the relays, GET only, build of `2ed705d` with the uncommitted change; the subscriptions of T7 of M19 with `first` on the `EngineTime` records; the relay of PDU1 a copy of `udp_relay.pl`, kept outside the repository, that does not forward requests while a switch file exists. Two holds of 480 s with a loss of 300.0 s each; no cable and no unit touched | Passed. In the first two holds the first data request that PDU1 answered held `EngineTime` alone, and its first valid value came 0.045 and 0.414 s after the first reply; in the second hold the two replies before it took 262 and 148 ms. All 164 inputs of PDU1 were valid 3.35 and 6.92 s after the first reply. In the second hold a record of the 10 s subscription was marked as well; its round was not waiting when PDU1 returned, and its marked request left 4.2 s later, when the round was due. The order of two waiting requests of equal size was therefore not seen in these two holds. A third hold of 480 s showed it, by the owner's word of 2026-12-25 (2026-12-24 PST): PDU1 with three subscriptions of 1 s and one object each, without a mark, a counter record behind each of the three records, and six losses of 31 to 61 s made at the relay. While PDU1 was silent only engine discoveries left, and the counters showed the rounds ending in turn. After each return the three requests left in the order in which their rounds had been admitted: the two that waited went in the order of their admission, and a round that was in flight at the return and ended without a reply went last. In four of the six losses this order was the third, the first, the second subscription, which is not the order of their definition | 150 requests were logged as not forwarded in the first hold; both holds ended with no incomplete reason. The run records are kept outside the repository |

##### Closure Evidence

- Opened again by D48 (2026-12-24) and complete again on 2026-12-25; the entries with `400cfb0` describe the state before the checks that D48 added.
- T1 to T4 passed (Verification Results), and the change and its guidance passed second-person reviews on 2026-12-24; their findings were corrected, among them the cases of a deadline below the timeout and of a `maxVarbinds` below 4, and the last passes had none.
- T5 to T7 passed after D48. With the mark `first` the first valid `EngineTime` is within 1 s in the shared subscription of T7: 40 of 40 cuts on the Linux host, two losses made at the relay of PDU1, and the six cuts of T9 of M19. The order of two requests of equal size is checked on the scheduler with a set clock and was seen on PDU1 in six losses made at its relay (T7).
- The mark `first` passed two second-person reviews on 2026-12-25 (2026-12-24 PST); the two findings of the first were corrected, and the second had none.
- Landing after D48: the commit `0d92751` carries the mark `first` and `ea1db1f` the record of the checks; both were observed on `origin/master` at 2026-12-25T09:44Z (2026-12-25 01:44 PST) after a fetch (`git rev-parse HEAD '@{upstream}'` printed the same commit twice). The source and the test files on `origin/master` are byte for byte those of the last build on the Linux host, whose code and data sections equal those of the build that ran on the laboratory units, the comments being the only difference.
- Landing: the commit `400cfb0` carries the change and `a325879` the record of the checks; both were observed on `origin/master` at 2026-12-24T22:25Z (2026-12-24 14:25 PST) after a fetch (`git rev-parse HEAD '@{upstream}'` printed the same commit twice). The source of the change and the test files on `origin/master` are byte for byte those of the last build on the Linux host, whose code and data sections equal those of the build that ran T8 of M19, the comments being the only difference.

#### M26 - Programs of the comparison session as tools of the repository

Origin: 0.2.0 / M26
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The runs of M19, M22, M23, M24 and M25 on the laboratory units used programs that the repository does not hold: copies of `udp_relay.pl` with switches, and short programs that read a run directory of `measure_run.pl`. The register records their results and names the programs as kept outside the repository, so a later reader cannot repeat a run. D40 decided that they become tools under `docs/snmp-performance/tools`.

##### Scope

- The relay: `udp_relay.pl` takes a control directory, by its option `--control` or, without the option, from the environment variable `UDP_RELAY_CONTROL`, which a relay that `measure_run.pl` starts inherits; `measure_run.pl` is not changed for it. The files of the directory carry the label of the relay, as the copies of the session had them:
  - `drop-<label>`: while the file exists, a request is logged with `"dropped": true` and is not forwarded (D40).
  - `delay-<label>`: the file holds a number of seconds; while it exists, each reply is logged with `"delayed": <seconds>` and passed on that much later (D50).
  - `damage-<label>`: the file holds a count and a length in bytes; while the count is above 0, a reply of that length loses its last byte, is logged with `"damaged": true`, and the count in the file goes down by one (D50).
  - Without a control directory the relay logs and forwards as now.
- The start of an IOC (D40), `start_times.pl`: from a run directory, the time from the event `ioc started` of its `events.log` to the first line without an alarm status of every input record of each unit, as T3 of M19 measured it, and the error lines of the IOC log of that run by the rule of `count_errors.pl`, which rejects a run without a phase; the owner added the count on 2026-12-26 (2026-12-25 PST).
- The return of a unit (D40), `return_times.pl`: from a run directory and the times of the cut and of the restore, the time from the restore and from the first reply of the unit at the relay to the first line without an alarm status of a named record, and to the last of all input records of the unit.
- A time window (D40), an option of `link_check.pl`: the number of records of a unit with an alarm line in a window.
- The replies that carry a record, `reply_intervals.pl`: the interval between the replies of a unit to the request that holds a named record, in a window. The correction of C7 in M19 uses this measure.
- The comparison with the legacy module, kept by D50: `compare_hold.bash` holds the legacy IOC or the module once on the two units, and `compare_judge.bash` judges a cut, a start or a steady run of one hold; the seven programs of the session, four that hold and three that judge, become these two. The file `ver3.txt` of the legacy module, which `measure_run.pl` writes below a base in memory and removes, and every other credential file stay outside the repository. The programs take what belongs to one site as arguments and track none of it: the targets file, the directory of the built module, the startup file of the module with its secret files, the directory and the startup file of the legacy IOC, the directory of the Channel Access programs of EPICS Base, the two lists of input record names, the two listings of the records of each IOC, and the base of the credentials. The procedure page says how each is made.
- The pages `docs/snmp-performance/tools/README.md` and `docs/snmp-performance/test-procedure.md` name the tools and give the hold of an IOC with a loss made at the relay, and the comparison with the legacy module, as procedures. By the owner's word of 2026-12-26 (2026-12-25 PST) the two procedures are pages of their own, `docs/snmp-performance/comparison-procedure.md` and `docs/snmp-performance/relay-loss-procedure.md`, and `test-procedure.md` is not changed.

Out of scope: the legacy IOC application itself and its build (G2); a recorded run directory of a unit as a tracked file, because its logs hold paths of the host; the cut of a link by an outlet, which another session owns; a change of `measure_run.pl`, `link_check.pl` or `interval_stats.pl` beyond what a new tool needs from them; and runs on a unit beyond those of T4 and T5.

##### Completion Criteria

- Each switch of the relay does what the Scope says on the fixture, and the relay without a control directory logs and forwards as before.
- Each measure gives, on the retained run directories of M19 and M25, the numbers that their Verification Results record; the numbers are written into the Verification Results of this unit, because the retained runs are not tracked.
- The tracked test of the tools makes its own relay and monitor logs and needs no unit and no recorded run.
- A changed copy of each tool, with its rule taken out, fails the check of that rule.
- One hold on the laboratory units with a loss made by the tracked relay ends complete, and its numbers come from the tracked tools alone.
- The tracked programs of the comparison hold the legacy IOC and the module once each on the two units, and no credential file and no path of the host is in a file that this unit adds or changes.
- The Closure Evidence names, for each program that the Verification Results of M19 and of M22 to M25 call kept outside the repository, the tracked tool that takes its place. Those earlier records stay as they were written.

##### Dependencies And Decisions

- D40 (2026-12-21) places this work here and names its four parts.
- G2, the legacy IOC on the laboratory host, is Complete; T5 needs it, and it is not part of the repository.
- The unit was Open until D50 decided its questions on 2026-12-25.
- D50 (2026-12-25) keeps the programs of the comparison with the legacy module in the repository and leaves the file `ver3.txt` out, takes into this unit the parts of the Scope that D40 does not name, and has the Python programs of the session written again in Perl.
- D51 (2026-12-26) leaves the copy of the fixture proxy of M22 and M23 to M27 and has the table of changed copies name every check.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-25; on 2026-12-26 (2026-12-25 PST) the count of error lines in `start_times.pl`, the two procedure pages, and one run of the modes `start` and `steady` on the units, and the rows of D51
Implementation Authorization: 2026-12-25, implementation of this plan; 2026-12-26 (2026-12-25 PST), the three additions and the rows of D51
Superseded Plan Artifacts: none

1. In `docs/snmp-performance/tools/udp_relay.pl`, add the control directory and the switches of the Scope, with the log fields that the session's copies wrote. Closed by T1 and, for the stop of requests, by T4.
2. Under `docs/snmp-performance/tools`, write `start_times.pl`, `return_times.pl` and `reply_intervals.pl` and the option of `link_check.pl`, in Perl, from the programs of the session; each reads a run directory of `measure_run.pl`. Closed by T2 and T4.
3. Under `docs/snmp-performance/tools`, add `compare_hold.bash` and `compare_judge.bash`, with what belongs to one site as arguments. Closed by T5.
4. Under `tests/performance/`, add a test of the relay and of the measures that runs the relay against the fixture agent and makes the logs for the measures itself; no recorded run of a unit is tracked. Closed by T1; its changed copies are T3.
5. Change `docs/snmp-performance/tools/README.md`, `docs/snmp-performance/tools/ORIGINS.json` and `docs/snmp-performance/test-procedure.md`. Closed by the holds of T4 and T5, which follow the procedure as the page gives it.
6. Run T1 to T5.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Tool | The tracked test of step 4: the relay between a client and the fixture agent, with no control directory and then with each switch once, and each measure on the logs that the test makes | Linux host, fixture agent, no unit and no recorded run | Without a control directory the log and the forwarding are those of the unchanged relay; each switch does what the Scope says and logs it; each measure gives the numbers that the test wrote into its logs |
| T2 | Tool | Each measure on the run directories of T3, T7 and T9 of M19 and of T7 of M25, which the laboratory host retains outside the repository | Linux host of the laboratory | The numbers that the Verification Results of those checks record, written into the result of this check |
| T3 | Tool | One changed copy for each switch and each measure, with its rule taken out, under the tracked test | Linux host | Each copy fails the check of its rule in T1 |
| T4 | Device | One hold of the module on both units with a loss of 300 s made by the tracked relay, judged by the tracked tools | Laboratory IOC with both units, GET only, no cable touched | The hold ends with no incomplete reason, and the times of the return are read by the tracked tools |
| T5 | Device | The tracked programs of the comparison: one hold of the legacy IOC and one of the module, with no cut, and a search of the files that this unit adds or changes, this register left out: for the text `/home/`, for a file named `ver3.txt` or placed in a directory `private`, and for the addresses and the user name of the targets file, which a program reads from that file and counts without printing them | Laboratory IOC with both units, GET only | Both holds end with no incomplete reason, the credential file of the legacy module is gone after each, and each of the three searches counts 0 |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-26T03:23Z (2026-12-25 19:23 PST); the relay of `513c427` at 01:23Z (17:23 PST) | Linux host of the laboratory, Perl 5.40.1, `snmpget` of Net-SNMP 5.9.4.pre2 and the fixture agent `snmp3NativeAgent` of the tree; no unit and no recorded run | Passed | `tests/performance/test_tools.bash`: 33 checks passed and 0 failed. Without a control directory one GET gave its value, and the log held one request line and one reply line with no switch field; the same exchange through the relay of `513c427` gave the same fields, the same lengths of 64 and 65 bytes and the same counts of the summary. With `drop` the GET got no value and the log held one line with `"dropped": true`, and the next GET gave its value. With `delay` of 0.4 s the value came that much later and the line held `"delayed": 0.4`. With `damage` the GET got no value, the count in the file went from 1 to 0, and the next GET gave its value. The directory of `UDP_RELAY_CONTROL` acted as that of the option. On the logs that the test writes: start of the two units 1.25 s and 0.75 s, 2 error lines among the 5 lines of the IOC log; first reply 1.2 s after the restore, the record valid 1.3 s after the restore and 0.1 s after that reply, all inputs 1.5 s after that reply, 0 replies in the cut; request length 100, 10 replies, 8 lines, median 1000 ms and longest 1200 ms; alarm window 2 records of the cut unit and 0 of the other, no field without the option, the same checks and exit status. First 16 digits of the SHA-256 of the files of this run and of T2 and T3: `udp_relay.pl` daf5fe019956e9a5, `start_times.pl` 5e79a4942e427220, `return_times.pl` 52786fbc02641a97, `reply_intervals.pl` 6d5532e2801643ba, `link_check.pl` 5934b6a763124107, `compare_hold.bash` 97ff298249cde57a, `compare_judge.bash` 5192b9a7d2cfb194, `test_tools.bash` ad29ad626fbaa37e, `run_mutations.pl` 02ec71aca150c2fa, `mutations/tools.json` 0f456111fca30a17, and 44c34ef7ff333311 with the rows of D51, which change no tool and not the test. T4 and T5 ran before `start_times.pl` received its count of error lines; they do not call it, and the tools they call have the SHA-256 given here |
| T2 | 2026-12-26T01:20Z (2026-12-25 17:20 PST); the starts again at 03:24Z (19:24 PST) | Linux host of the laboratory, Perl 5.40.1; the run directories of T3, T7 and T9 of M19 and of T7 of M25, retained on that host outside the repository, with the cut times that those results record | Passed: every number below is the one that the earlier result records | `start_times.pl` on the ten starts of T3 of M19, all 164 inputs of each unit valid: PDU1 legacy 4.207, 4.064, 3.878, 3.503 and 3.531 s, module 3.174, 3.181, 4.054, 4.199 and 3.761 s; PDU2 legacy 1.130, 1.034, 1.553, 1.038 and 1.199 s, module 1.035, 1.036, 1.034, 1.035 and 1.034 s; 0 error lines in each of the ten IOC logs. `return_times.pl` on the twelve cuts of T7 of M19, restore to the first valid `EngineTime` of PDU1: legacy 8.498, 9.099, 7.735, 8.562, 9.028 and 6.512 s, module 5.987, 9.646, 11.347, 8.781, 7.667 and 10.636 s; first reply to that line: legacy 1.904, 2.572, 0.806, 3.258, 2.688 and 0.552 s, module 0.722, 2.644, 3.880, 2.930, 1.885 and 3.193 s. On the twelve cuts of T9 and its repeated pair, restore to that line: legacy 7.964, 7.713, 9.448, 7.606, 10.173 and 9.436 s and 8.332 s in the repeat, module 6.936, 7.064, 7.341, 7.753, 7.075 and 7.743 s and 7.312 s; first reply to that line: legacy 1.728, 1.208, 2.586, 2.384, 3.463 and 3.532 s and 1.040 s, module 0.096, 0.042, 0.092, 0.093, 0.047 and 0.100 s and 0.092 s; first reply to the last of the 164 inputs of the module 2.417, 2.408, 2.567, 2.352, 2.405 and 2.439 s and 2.561 s. PDU1 sent no reply in any of the 26 cuts. `reply_intervals.pl` for `EngineTime` of PDU2 in the cut window of the module, longest interval: T7 1080, 1059, 1069, 1073, 1072 and 1072 ms; T9 1097, 1067, 1038, 1053, 1053 and 1098 ms and 1057 ms in the repeat; the median 1000 ms in each. `link_check.pl` with the window of the cut: 0 records of PDU2 in alarm in each of the 26 cuts; exit status 0 for the 13 cuts of the module and 1 for the 13 of the legacy IOC, as recorded. `return_times.pl` on the two holds of T7 of M25: 0.045 and 0.414 s from the first reply to the first valid `EngineTime`, 3.347 and 6.916 s to the last input, 150 requests not forwarded in each. `compare_judge.bash` on one retained start and one retained steady run of each IOC ended with 0: the start gave the first pair of times above, and the steady run 0 alarm events and 0 error lines for both, with a median interval of new values of 1975 and 1164 ms for the legacy IOC and 1488 and 1000 ms for the module. The other programs were called by a script of the session; every number comes from a tracked tool. |
| T3 | 2026-12-26T06:22Z to 06:24Z (2026-12-25 22:22 to 22:24 PST) | Linux host of the laboratory, Perl 5.40.1; `tests/performance/run_mutations.pl` with the 26 rows of `tests/performance/mutations/tools.json`, each on its own copy of the tools | Passed | The unchanged tools passed the 33 checks. Each of the 26 copies failed the checks that its row names, written before the series, and no other, and the changed file had the same SHA-256 after its run. The rows of the plan, one for each switch and each measure: T1, requests forwarded while the drop file exists: `relay-drop-no-value`, with `relay-drop-log` and `relay-environment-no-value`. T2, a reply held for no time: `relay-delay-time`. T3, the reply keeps its last byte: `relay-damage-no-value`. T4, a line with an alarm status counts as valid in `start_times.pl`: `start-unit-after-alarm`. T5, the first reply of `return_times.pl` taken from the whole log: `return-first-reply`, with `return-record` and `return-all-inputs`. T6, the replies to every request in `reply_intervals.pl`: `replies-interval`, with `replies-request`. T7, an alarm line outside the window counts in `link_check.pl`: `window-records`. T8, an echoed command counts as an error line in `start_times.pl`: `start-error-lines`. The rows of D51, T9 to T26, are aimed at the other 20 checks: the value, the log lines and the absent switch field of the plain relay, the value after a drop and after a damaged reply, the value and the log field of a delayed reply, the count and the log field of the damage, the control directory of the environment, the exit status of the three measures, the second unit and the counts of a start, the replies of the settle time, the lines of the window, and for the window of `link_check.pl` the same exit status, the absent field and the same checks. Every one of the 33 checks is named by a row, and the list of unproven checks of the table is empty |
| T4 | 2026-12-26T01:24Z to 01:32Z (2026-12-25 17:24 to 17:32 PST) | Laboratory IOC with both units through the relays, GET only, no cable and no unit touched. The module is a build of the tree whose `snmp3App` is that of `0d92751`; the subscriptions are those of T7 of M25, with `first` on the two `EngineTime` records. One hold of 480 s by `compare_hold.bash`, the control directory given by the site file; the file `drop-PDU1` existed from 01:25:20.18Z to 01:30:20.19Z, 300.0 s | Passed | The hold ended with no incomplete reason; its exit status was 1 because the freshness record of PDU1 showed one alarm, and that of PDU2 none. The relay of PDU1 logged 150 requests with `"dropped": true`, and PDU1 sent no reply in the loss. `compare_judge.bash` with the two times ended with 0: the four checks of `link_check.pl` passed, 164 records of PDU1 and 0 of PDU2 were in alarm in the window; the first reply of PDU1 came 0.503 s after the restore, its `EngineTime` was valid 0.043 s after that reply and the last of its 164 inputs 4.628 s after it; the replies of PDU2 that carry `EngineTime` had a median interval of 1000 ms and a longest of 1071 ms, 300 replies to 300 requests. The procedure, now the page `docs/snmp-performance/relay-loss-procedure.md`, was followed with the two switch commands started by a script 58 s after the ready line; the text then named the exit status 0 for this hold and was corrected to 1 |
| T5 | 2026-12-26T01:32Z to 01:38Z (2026-12-25 17:32 to 17:38 PST) | Laboratory IOC with both units through the relays, GET only. `compare_hold.bash` with the site file: one hold of 120 s of the legacy IOC, linked to the installed `snmp-1.1.0.4ja`, then one of the module build of T4, with no cut | Passed | Both holds ended with exit status 0 and no incomplete reason; both freshness records advanced with no alarm, 56 and 91 values with the legacy IOC and 65 and 120 with the module. In the legacy hold the directory below the credential base held `ver3.txt` in 9 of 400 readings 0.05 s apart, taken by name only, and the base was empty after each hold. The search over the 13 files that this unit adds or changes, this register left out: 0 lines with `/home/`, 0 files named `ver3.txt` or placed in a directory `private`, and 0 occurrences of the 2 addresses and of the 1 user name of the targets file, which the program read and did not print. A file made for the control, with each of these in it, counted 1, 1, 2 and 1. The search on the 15 files as they are after the change of `start_times.pl`, the move of the procedures and the sentence added to `test-reference.md`, at 06:18Z (22:18 PST), gave the same counts. By the owner's word of 2026-12-26 (2026-12-25 PST) the modes `start` and `steady` of `compare_hold.bash` also ran once for each IOC, legacy first, from 03:41Z to 03:54Z (19:41 to 19:54 PST), GET only: the four runs ended with exit status 0 and no incomplete reason, and `compare_judge.bash` ended with 0 for each. Start, time to the last valid input of PDU1 and PDU2: legacy 4.392 and 1.035 s, module 3.035 and 1.032 s, all 164 inputs of each unit valid and 0 error lines. Steady run of 300 s: 0 alarm events and 0 error lines for both, median interval of new values of PDU1 and PDU2 1892 and 1148 ms for the legacy IOC and 1480 and 1000 ms for the module. The credential base was empty after the runs |

##### Closure Evidence

- Tracked tool in place of each program that the Verification Results of M19 and of M22 to M25 call kept outside the repository: the analysis program of T3 of M19 is `start_times.pl`, for its times and for its count of error lines; the copy of `udp_relay.pl` that does not forward requests, of T6 of M19 and T7 of M25, is `udp_relay.pl` with `drop-<label>`; the copy that passes replies on late, of T4 of M24, is `udp_relay.pl` with `delay-<label>`. Those records stay as they were written.
- The Closure Evidence of M22 and of M23 names two more: the copy of `udp_relay.pl` that cuts the last byte off a reply is `udp_relay.pl` with `damage-<label>`; the copy of the fixture proxy that damages the PDU of a reply of SNMPv1 or SNMPv2c is not a program of the Scope of this unit; by D51 it gets its tracked form in M27.
- Landing: the commit `f8a99e6` holds the change. On 2026-12-26T09:16Z (2026-12-26 01:16 PST), after a fetch, `origin/master` was at `f8a99e6`, with the 16 paths of the commit.

#### M27 - Fixture proxy that damages the PDU of a reply of SNMPv1 and SNMPv2c

Origin: 0.2.0 / M27
Identity History: none
GitHub Issue: none
Status: Not started

##### Summary

The Closure Evidence of M22 and of M23 shows the second request after an unreadable reply for SNMPv1 and SNMPv2c with a copy of `tests/rewrite/helpers/udp_fault.py` that the repository does not hold. The tracked proxy cuts the last byte off a reply; for a message of SNMPv1 or SNMPv2c the copy changed the tag of the request identifier inside the PDU, so that the message is read and its PDU is not. A later reader cannot repeat those two showings. D51 gives the change of the proxy a unit of its own.

##### Scope

- `tests/rewrite/helpers/udp_fault.py`: in the modes that make a reply unreadable, a reply of SNMPv1 or SNMPv2c gets a damaged PDU in place of the cut, as the copy of the session did; a reply of SNMPv3 is cut as now.
- The cases of M22 and M23 for SNMPv1 and SNMPv2c, in the test programs that hold their SNMPv3 cases: the second request after one unreadable reply, and the second read of the message size after one unreadable reply.

Out of scope: a change of the module, the relay `udp_relay.pl` and its switch `damage`, and a run on a unit.

##### Completion Criteria

- The cases run from the tree with no file outside the repository.
- On the tree the second request leaves without waiting for the timeout, for SNMPv1 and for SNMPv2c.
- On a build of the commit before the change of M22, and of the commit before the change of M23, the case of that change fails.
- The tests that use `udp_fault.py` pass as before the change.

##### Dependencies And Decisions

- M22 and M23 are Complete; their changes are what the cases show.
- D51 (2026-12-26) places this work here.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. In `tests/rewrite/helpers/udp_fault.py`, damage the PDU of a reply of SNMPv1 or SNMPv2c in the modes that cut a reply. Closed by T1 and T3.
2. Add the cases of SNMPv1 and SNMPv2c beside the SNMPv3 cases of M22 and M23. Closed by T1 and T2.
3. Run T1 to T3.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture | The added cases on the tree | Linux host, fixture agent | Each case passes: the second request leaves at once and the records have their values |
| T2 | Fixture | The added cases on a build of the commit before the change of M22 and on one of the commit before the change of M23 | Linux host, fixture agent | The case of each change fails on the build before it |
| T3 | Fixture | The existing tests of `tests/rewrite` that use `udp_fault.py` | Linux host, fixture agent | They pass as on the tree before the change |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | pending | pending | pending | pending |
| T2 | pending | pending | pending | pending |
| T3 | pending | pending | pending | pending |

##### Closure Evidence

- none

## History

| Reset Date | Prior State Commit |
| --- | --- |
| 2026-12-11 | a349ba3fb5779dbe8adc291510b2634fb0ae98ac |
