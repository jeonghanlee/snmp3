# Work Register

Release line: 0.1.0
Milestone index: 0.1.0
Canonical path: `docs/milestone-0.1.0.md`
Canonical branch or ref: master
Git upstream: origin/master
Remote tracker: jeonghanlee/snmp3, GitHub milestone 0.1.0
Recorded date: 2026-11-09
Source baseline: tag `0.0.1` at `8c5bd199f3137bb3c5756c7a2c7d1640122ed788`; register reset from `ba6c558a1118c792e769aed79ded7581538c3888`

Next session entry point: Two units are in progress in `docs/milestone-0.1.0.md`. M16 is In progress: its change is on `origin/master`, T1, T2, T3 and T6 are recorded, and item 7 on the units remains, T4 (link cut and restore) and T5 (power loss and return, with engine ID and boots read before and after), which wait until the owner can cut the link and the power (start `work/m16-units/run_units.sh` before the cut, as its Dependencies And Decisions describe); then its `CHANGELOG.md` entry, the tag with the next free number (D31) and the closure, each under its own authority. The release line is named `0.1.0` (D37) and holds M8, M9, M16, M17, M19, M20, M21 and M22. M9 is In progress: its plan was rewritten after the first pass of its review (D58), accepted and its implementation authorized on 2026-12-02, and item 1 (configuration and message, with the key fields in the profile by D59) is implemented and its part of T4 passes; item 2 (worker open path) is next and completes T4 with the engine ID mismatch at session open; no row is Ready; the stronger algorithm sets wait in Backlog M23. M20, the comparison with the earlier module on the two units, starts when M8, M9, M21 and M22 are Complete (D38, D42, D44); M22 and M21 follow M8 in that order (D44, D42), and M11 releases `0.1.0` when every row above is Complete. M6 was deferred to the Backlog by D28 with its measurements. M1 (tag `0.0.2`), M2, M3 (retired by D13), M4 (tag `0.0.3`), M5 (tag `0.0.4`), M10 (tag `0.0.5`), M18 (tag `0.0.6`), M7 (tag `0.0.7`), M19 (tag `0.0.8`), M8 (tag `0.0.9`), M22 (no tag, no product code changed), M21 (tag `0.0.10`), M17 (retired by D57, no tag; the rest of the Python tests stay as they are) and G1 are complete; issue #8 of M8 is closed (its Closure Evidence). Commits, pushes, tags and issue actions each need their own authority.

## Scope

The release line `0.1.0` (named `1.0.0` until 2026-11-20, D37) delivers a module that runs as the earlier SNMP module does: it reads the same signals with a response that is not slower and with no more errors, reads every input that the earlier module fills and sets an output as it does (shown by the SET of outlet 8 on both units), and offers errors shown on the records, recovery of a unit that returns after a loss without a restart of the IOC, the state of the module as records, and configuration by shell command with objects named by MIB. The guarantees in [What snmp3 guarantees against each cause](why-snmp3.md#what-snmp3-guarantees-against-each-cause) read Implemented, and the product is verified on one NMC2 unit and one NMC3 unit sharing one IOC. The five causes and the 23 items behind them are recorded in [The operating problems behind snmp3](why-snmp3.md) and the [Review record](legacy-review.md). The line includes the table-read request (GETBULK, M8), localized keys (M9), the SET outcome contract, shared-library SONAME versioning, the MIB tools (M19), the matrix cells in bash and Perl (M17) and a comparison with the earlier module on the two units (M20) and the message size of a unit read at session start (M21) and a review of the module for races and locks (M22) (D1, D3, D35, D37, D38, D42, D44).

Work is ordered by the code surface each unit shares with the next; the row order is the execution order. Each completed M row that changes the product adds a `CHANGELOG.md` entry and an annotated tag with the version named in its detail; a row that changes no product code (M2, M17 and M20) adds neither; the final release is `0.1.0`. The tags `0.0.1` to `0.0.7` were made while the line was named `1.0.0` and stay as they are.

Out of scope: performance criteria and acceptance beyond the comparison of M20 (Backlog M13), the deferred record verification cells (Backlog M14), the negative-control harness classification (Backlog M12), the time stamp of records (Backlog M6), a new measurement tool before an existing one is shown insufficient (D4), and any deployment to the operations network before `0.1.0`.

## Milestone

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Gate | G1 | Laboratory NMC2 and NMC3 units reachable through snmp3 | External gate | Complete | No | D12 | Both units answer a GET through the laboratory IOC with snmp3 `0.0.1`; [detail](#g1---laboratory-nmc2-and-nmc3-units-reachable-through-snmp3) |
| E | M1 | Probe spawn environment equal to the worker environment | Milestone | Complete | No | D14, D15 | Probe and worker receive the same environment list built from the worker's libraries; the changed tests and the ordinary matrix stage pass; tag `0.0.2`; [detail](#m1---probe-spawn-environment-equal-to-the-worker-environment) |
| Baseline | M2 | Baseline measurement on the two laboratory units | Milestone | Complete | No | D8, D9, D11 | Net-SNMP 5.9.4 read directly and the installed legacy module measured on both units, with the response time of a request and the interval of new values recorded; no product change; [detail](#m2---baseline-measurement-on-the-two-laboratory-units) |
| A | M3 | Two-device isolation measurement on the current product | Milestone | Complete | No | G1, D4, M2, D13 | Measured cadence of the healthy unit with the other unit disconnected; [detail](#m3---two-device-isolation-measurement-on-the-current-product) |
| B | M4 | Request sizing with advertised message size and tooBig split | Milestone | Complete | No | G1, D16 | At `maxVarbinds=61` the records of both units fill without manual tuning; a rejection, read or unreadable, halves the batch and shows on the record; tag `0.0.3`; [detail](#m4---request-sizing-with-advertised-message-size-and-toobig-split) |
| Recovery | M16 | Recovery when a unit returns after a power or network loss | Milestone | In progress | No | G1, D18, D22, D23, D24, D25, D31 | With the IOC left running, the records of a unit return to normal by themselves when the unit comes back with its engine ID unchanged; a changed engine ID is shown and recorded, and until the IOC is restarted no SET is sent and no value is taken except system information; tag: the next free number at its closing; [detail](#m16---recovery-when-a-unit-returns-after-a-power-or-network-loss) |
| B | M5 | SET outcome contract | Milestone | Complete | No | M4, D26, D27 | Output records complete only on the SET result; a refused SET and a SET without a reply are alarms with a message; consecutive writes follow Base; tag `0.0.4`; [detail](#m5---set-outcome-contract) |
| C | M7 | Shell-command configuration, MIB names and reply-driven processing | Milestone | Complete | No | M4, D28, D30, D32, D34, D36 | An IOC is configured by shell commands and record links without a file, objects are given by MIB name, and `SCAN=I/O Intr` records process on the reply of a subscription; tag `0.0.7`; [detail](#m7---shell-command-configuration-mib-names-and-reply-driven-processing) |
| Performance | M8 | GETBULK table reads | Milestone | Complete | No | M4, D41, D43 | Consecutive instances of one column are read with one GETBULK request where the profile allows it, counted in the report (D41); tag `0.0.9`; [detail](#m8---getbulk-table-reads) |
| Thread safety | M22 | Race and lock review of the module | Milestone | Complete | No | M8, D44, D45, D46 | Every lock, atomic and shared structure of the module is listed with its guard and reviewed for races, lock order and object lifetime; each confirmed defect is fixed with a check that failed before; the cell `tsan` of the matrix runs the tests of the module under the thread sanitizer on the hosts where the instrumented products run, checked here on Debian 13, and reports nothing inside the code of the module (D45); no tag, because no product code changed (D46); [detail](#m22---race-and-lock-review-of-the-module) |
| Sizing | M21 | Message size read from the unit at session start | Milestone | Complete | No | M8, D42, D47, D48, D49 | The module reads the maximum message size of a unit when a session starts and the message size of the session is the lower of it and the configured `maxMessageSize` (D47), so that no setting has to be matched to each unit by hand; the value read is shown in the report and in a state record; tag `0.0.10`; [detail](#m21---message-size-read-from-the-unit-at-session-start) |
| D | M9 | SNMPv3 localized keys and secret procedure | Carry-forward | In progress | No | G1, D10, D58, D59 | The configuration carries a localized key pair per endpoint, so that no passphrase reaches the IOC host, and a documented procedure creates the files that reach both units; tag: the next free number at its closing; [detail](#m9---snmpv3-localized-keys-and-secret-procedure) |
| Release | M10 | Shared-library SONAME and symbolic-link versioning | Carry-forward | Complete | No | D3, D29, D31 | Installed libraries carry SONAMEs and links per policy; consumers load them; tag `0.0.5`; [detail](#m10---shared-library-soname-and-symbolic-link-versioning) |
| Records | M18 | Module state as records | Milestone | Complete | No | D30, D32, D33 | The runtime state and, per endpoint, the engine ID state and the request size are readable as records of databases the module installs, and the runtime report names each endpoint; [detail](#m18---module-state-as-records) |
| Tools | M19 | MIB tools: database check and database draft | Milestone | Complete | No | M7, D35 | A standalone program checks a database against MIB files for names, types and access before an IOC starts, and one writes a draft of records from MIB files for the author to finish; tag `0.0.8`; [detail](#m19---mib-tools-database-check-and-database-draft) |
| Comparison | M20 | Comparison with the earlier module on the two units | Milestone | Not started | No | M2, M7, M8, M9, M21, M22, D37, D38, D42, D44 | On the same signals of both units the errors are not more and the response is not slower than those of the earlier module, every input it fills is filled and the SET of outlet 8 succeeds on both units, and the state records and the recovery are shown by the results of their units; [detail](#m20---comparison-with-the-earlier-module-on-the-two-units) |
| Tools | M17 | Matrix cells moved from Python to bash and Perl | Milestone | Complete | No | D19, D38, D50, D51, D52, D53, D54, D55, D56, D57 | Each moved cell kills the same mutations as the Python cell it replaces, and the matrix gives the same cell names and statuses; [detail](#m17---matrix-cells-moved-from-python-to-bash-and-perl) |
| Release | M11 | Release 0.1.0 | Milestone | Not started | No | M1, M2, M3, M4, M5, M7, M8, M9, M10, M16, M17, M18, M19, M20, M21, M22 | Integrated re-runs and the two-unit acceptance pass; tag `0.1.0` and GitHub release exist; [detail](#m11---release-010) |

Current work tally: 13 Complete, 2 In progress, 2 Not started, 0 Blocked; G1 Complete. Ready rows: none. Backlog contains 1 Open, 3 Deferred and 1 Conditional rows and is excluded from this tally.

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | Open release line 1.0.0 with one goal: every guarantee of the five causes implemented and verified on one NMC2 and one NMC3 unit on one IOC. Include GETBULK table reads, the SET outcome contract and reply-driven record processing. Reset the register so local IDs follow the execution order. | 2026-11-09 |
| D2 | Move the negative-control harness classification, the performance criteria and the deferred record verification cells to Backlog. None of them is among the 23 recorded items; they do not gate `1.0.0`. | 2026-11-09 |
| D3 | Include shared-library SONAME and symbolic-link versioning in `1.0.0`, because `1.0.0` asserts a stable library interface. This supersedes the 2026-10-24 retention of that work as long-term Backlog. | 2026-11-09 |
| D4 | The two-device measurement uses the existing `docs/snmp-performance` tools and `tests/rewrite` runners first. The diagnostic files kept under `work/` since 2026-11-09 remain reference and are used only when an existing tool is shown insufficient for one named judgment. | 2026-11-09 |
| D5 | Defer performance execution without an acceptance exception. Retain the once result, failed sustained criterion, baseline variation, lost probe and historical delay question. Resumption requires a bounded product question, acceptance criterion and stop condition; tool changes and new equipment runs are not automatic. | 2026-11-06 |
| D6 | Defer the unexecuted Channel Access, long active client-write, delayed output-simulation and isolated rebuild/reuse cells. They do not qualify the accepted record scope and resume only by a new decision. | 2026-10-05 |
| D7 | Publish `0.0.1` as the baseline tag of the accepted GET-only monitoring scope and its recorded limits. The tag fixes a reference point for later versions; it is not a completion claim, a performance acceptance or a change to any work row. | 2026-11-09 |
| D8 | Measure the baseline before any product change: Net-SNMP 5.9.4 read directly, and the installed legacy module `snmp-1.1.0.4ja`, on one NMC2 unit that carries a load and one NMC3 unit without load. Reads on both units, writes only on the unit without load. The two-unit measurement of the current product compares against these results. The baseline carries no verdict; the criteria are those of the rows that use its numbers. | 2026-11-10 |
| D9 | Allow writes to outlet 8 of PDU1 (NMC2, loaded) only: immediate off, immediate on and immediate reboot. No other object of PDU1 is written. This amends D8, which allowed writes only on the unit without load. Each run restores the original state. | 2026-11-10 |
| D10 | Configure snmp3 with localized keys. Both unit models, the NMC2 unit and the NMC3 unit, accept access with the localized keys computed from the existing passphrases and the unit's engine ID (SHA and AES-128), with no change on the unit, and a wrong key is rejected. The configuration carries localized keys instead of passphrase files, one pair (an authentication key and a privacy key) for each unit because the keys depend on the engine ID of the unit, and the tool and the procedure that produce and install them are developed in the SNMPv3 key work. Existing legacy deployments keep passphrase files. | 2026-11-11 |
| D11 | Create the credential file `ver3.txt` of the legacy module only for the duration of the baseline runs: the run tool writes it from the existing secret files with mode 600 in a new mode-700 directory on tmpfs, and removes it as soon as the IOC has read it, when the run stops or when the tool is terminated; nothing is written under the repository, and each creation needs the owner's permission. | 2026-11-11 |
| D12 | Accept the baseline run of the snmp3 `0.0.1` measurement IOC on both units (every request answered, the `EngineTime` records advancing) as the observation of G1, in place of a separate `caget` on the laboratory IOC of the application repository. | 2026-11-13 |
| D13 | Retire the two-device isolation measurement on the current product: the baseline run of the snmp3 `0.0.1` measurement IOC on both units already records the cadence of the healthy unit while the other is cut, and a further run on the laboratory IOC would not change the reference. The three phases and criteria of that row stay the acceptance check of the release row. | 2026-11-13 |
| D14 | Give the probe and the worker one environment list built by one function from the libraries of the worker executable: the worker path must be set before `snmp3Load`, the probe runs with that list, a load without a worker path or with a worker whose `ldd` fails is rejected, and a change of the worker path after a successful load is rejected. The sanitizer entries are not passed to the probe, which has no qualification, and stay unproven. | 2026-11-13 |
| D15 | Accept the differences between the accepted plan of M1 and the work as run, as listed in its detail: the order of test writing and code change, the helper design, the scope of the startup-order search, the construction of the four preflight cases of `record-startup`, and the verification Base (the public 1.5.0 tree, after the earlier Base tree was removed). The ordinary-stage criterion is met by 40 PASS and 1 NOT APPLICABLE (`tsan`) cells whose names and statuses are equal on the unchanged and the changed tree. The plan text stays as accepted. Add the `0.0.2` entry of `CHANGELOG.md` to the commit that carries the change, so that tag `0.0.2` names it. | 2026-11-13 |
| D16 | Plan of M4 within its scope: the batch is halved rounded down with a minimum of 1; NMC3 is judged unchanged by a split count of 0 and no `tooBig` message on its records at `maxVarbinds=50`, and the interval of its `snmpEngineTime` record is recorded next to the T8 figures of M2 (PDU2, phase A: p50 4936, p95 10432, maximum 11403 ms) with no acceptance threshold, because performance criteria are out of the release scope (M13); the split count is the cumulative number since the IOC started and `snmp3RuntimeReport` shows it; the advertised size is checked on the wire for an SNMPv3 profile; T3 runs through the measurement IOC of the baseline rebuilt against the new module with the two startup lines swapped, and its worker-log check is replaced by the record state because production redirects the worker log to `/dev/null`. | 2026-11-14 |
| D17 | M4 also adjusts on a timeout, after the diagnosis of both units on 2026-11-14: a timed-out request during which the library counted an unparsable reply (`snmpInASNParseErrs`) is a rejection that could not be read and halves the batch like a tooBig reply; a timed-out request with no such count is no reply from the unit and leaves the batch unchanged. The record message names which of the three it was. T3 runs both units with the bindings of the measurement IOC (164 read bindings per unit) at `maxVarbinds=61`. This revises the plan accepted under D16, whose rounding, split count and NMC3 comparison stay. | 2026-11-14 |
| D18 | Add the recovery of a unit that returns as work of release 1.0.0 (M16): an IOC that stays up while a unit loses power or its network link must return to normal by itself when the unit answers again. The first step is to observe whether the current product already does. | 2026-11-14 |
| D19 | New tests are written in bash, which starts and stops the processes, and Perl, which reads the records and judges; they join the matrix as new cells beside the existing Python cells, and T1 of M4 is the first. Moving the existing cells to bash and Perl is separate work (M17) in Backlog and starts by the owner's decision. | 2026-11-14 |
| D20 | M4: the `tooBig` message is set on the records of every request that the unit rejects with tooBig, not only on a batch that has reached the floor, and `unreadable rejection` and `no reply` are set the same way. The record did fail for that reason in that round, and a message at the floor only would need the batch limit passed to the record side. This accepts difference 2 of M4; the Scope line of M4 keeps its earlier wording. | 2026-11-14 |
| D21 | M4: differences 1, 3, 4, 5 and 6 between the accepted plan and the work as run are accepted as listed in the detail of M4. Difference 7, the batch limit shared by endpoints of one host address, is left as it is; the units in use have different addresses. | 2026-11-14 |
| D22 | M16 runs next, before M5. Its tag becomes `0.0.4`, and the tags of M5, M6, M7, M8, M9 and M10 each move up by one, to `0.0.5` through `0.0.10`, so that tags rise in the order of execution; the M16 row moves to follow M4. The IDs do not change. | 2026-11-14 |
| D23 | M16, the owner's policy for a unit that returns: the IOC is never left dead, and it tells apart what came back. A unit whose engine ID is unchanged is recovered fully, also when its engine time went back. A changed engine ID at the same address is suspicious, because the network gives an address only to a registered MAC address: the IOC keeps basic communication, asks whether it is the same unit, never returns to normal operation by itself, shows the change on the records and records it so that the user can restart the IOC and trace what happened. In that state a SET is never sent, values read from the unit are not put into records, and only bindings marked as system information (firmware, name, MAC address, status) are read and shown, with an alarm. A responder that fails authentication is reported as well. A profile with a passphrase and a profile with localized keys only must both work; with localized keys only the changed unit cannot be authenticated and is reported as unverified. | 2026-11-14 |
| D24 | M16, rules the policy of D23 left open, filled in at the owner's instruction and open to change in the plan review. (1) An SNMPv3 endpoint asks the address for its engine ID again after 2 consecutive failed requests; the least interval between two questions follows the beacon of the Channel Access server of EPICS Base (`rsrv/online_notify.c`): it starts at 0.02 s, doubles after each question and stays at 15 s, the default of `EPICS_CAS_BEACON_PERIOD`, and it starts again after a recovery. (2) In the fixture, recovery and the entry into a changed state are due within 30 s of the agent's return. (3) In a changed state every record of the endpoint is COMM/INVALID: the records whose values are withheld keep the value they had, and the system information records take their values. (4) The messages are `no reply`, `engine ID changed: restart IOC` and `engine ID unverified: restart IOC`. (5) One log line is written when a state is entered, none per failed request. (6) A changed state lasts until the IOC is restarted, also when the earlier engine ID answers again. (7) A profile that cannot authenticate the new engine ID, because it holds localized keys only, has no authentication, or names its engine ID in the configuration, is unverified; with the engine ID named in the configuration a restart does not accept another engine ID, the configuration must be changed. (8) The tests of this unit are limited to what the purpose needs; what is left out is listed with its reason in the detail. | 2026-11-14 |
| D25 | M16: the seven differences between the accepted plan and the work as run are accepted as listed in the detail of M16. With difference 2 an endpoint that has no system information binding is unverified at once, which adds a case to D24 (7). | 2026-11-15 |
| D26 | M5: consecutive writes to one output record follow EPICS Base as it is. A put that waits for completion is sent on its own, in order; plain puts that arrive while a request of the record is pending are merged by Base into one further processing with the latest value. The module does not queue values of its own, so that no old value reaches a unit late. The criterion of issue #5 that every consecutive put is sent is replaced by this. | 2026-11-15 |
| D27 | M5: differences 1 and 2 between its accepted plan and the work as run are accepted as listed in its detail. Tags follow the order of closing: M5 closes first and takes `0.0.4`, and M16, which waits for the runs on the units, takes `0.0.5`; the tags of M6 to M10 stay as D22 set them. | 2026-11-16 |
| D28 | M6 is deferred and moved to the Backlog: measured on 2026-11-16 with the fixture agent and on both units, the TIME of a record with `TSE=0` already lies within 1 ms of the arrival of its reply, so the fault that M6 answered is absent and what remains is an exactly equal time stamp for the values of one reply. M7 no longer depends on M6, because a record that processes on the arrival of a reply takes its time there. The measurements are kept in the detail of M6 for a later look. The tags of the units that follow are taken in the order of closing; with M6 out, M7, M8, M9 and M10 are planned as `0.0.6` to `0.0.9`. | 2026-11-16 |
| D29 | M10: the shared libraries are versioned the way EPICS Base does it, with `SHRLIB_VERSION` in the Makefiles: the real file is `lib<name>.so.<ABI>`, its SONAME is the same name, and `lib<name>.so` is a link to it, two levels and not the three of the earlier wording. One ABI number serves the three libraries and starts at 1. It is independent of the release number and is raised only for an incompatible change of an interface that a release has promised; until `1.0.0` no interface is promised, so it stays 1 through the units that still change the worker protocol. | 2026-11-16 |
| D30 | An IOC application uses snmp3 the way it uses the other support modules: it adds the database definition file and the library, runs the registered shell commands, and reads the state of the module from records. It includes no header of the module and reads no C++ object of it. The module therefore offers its state as records (M18), and what `1.0.0` promises to an application is the database definition file, the shell commands and those records. The application `apcpdu`, whose main reads `snmp3::Runtime` through a header taken from the module's source directory, is written again in its own repository with the IOC template generator. | 2026-11-16 |
| D31 | Tags follow the order of closing (D27, D28): M10 closes before M16 and takes `0.0.5`. Only the next number is fixed: every other open unit, M16, M7, M8, M9 and M18, takes the next free number when it closes, and the numbers that D22 and D28 planned for them no longer hold. | 2026-11-16 |
| D32 | M18: the module offers four values as records, the runtime state, and per endpoint the state after a change of engine ID and the two values of the request size of its address. A record names an endpoint by its `id` in the configuration. The records are scanned periodically with `PINI=YES` and read the state the IOC process holds; `SCAN=I/O Intr` comes with M7. The states are `mbbi` records whose severities the database sets, the numbers are `longin` records, and the databases are installed into `db/` and loaded with `dbLoadRecords`. Records for the worker, an archive tag and a PVA group are left to the application. `snmp3RuntimeReport` gains one line per endpoint with its `id`, its address number, its state and the time of a change, chosen by the implementer on the owner's word; the lines that exist keep their text. | 2026-11-16 |
| D33 | M18: differences 1 to 5 between its accepted plan and the work as run are accepted as listed in its detail. | 2026-11-16 |
| D34 | M7 is widened to the whole configuration of the module by shell command and is finished as one unit: sessions, options and subscriptions by command in the form of the `opcua` module of the site distribution (not of the earlier `snmp` module), the object in the record link, object names resolved through MIB files by a function of the module, and processing on the arrival of a reply. The JSON file stays as the form that gives the same definitions at once. A MIB is looked for in the place of the IOC, then of the module, then of the system, and the report names where each came from. The period of acquisition belongs to a subscription, not to a binding of the file and not to the record link. | 2026-11-17 |
| D35 | A unit of its own, M19, makes two standalone programs out of the owner's experience with SNMP IOC databases, where the type, the access and the name of every object were copied from the MIB by hand: one checks a database against MIB files for names, types and read or write access, before an IOC is started, and one writes a draft of database records from MIB files. The draft is a starting text that the author of the database finishes, not a finished database; the check is the main program of the two. It is independent of M7 in purpose and uses the link form and the MIB resolution that M7 makes. Inside the IOC the type of an object given by name comes from the MIB with no entry by hand, and the record is checked against the MIB at initialization (M7). | 2026-11-17 |
| D36 | M7, six points of its plan: (1) the repository of the module carries no standard MIB file at first; its `mibs` directory is installed empty with a note, and a MIB the IOC and the module do not hold is looked for in the system; files can be added by a later decision. (2) The period of a subscription is 100 to 3600000 ms; the lower end is the fastest periodic scan of Base. (3) The first request of a subscription leaves at once when its first record joins the `I/O Intr` list. (4) An object given by number is shown with its number and the type of its link, with no MIB name, so that an IOC that uses numbers reads no MIB. (5) An IOC without a file names the probe with the command `snmp3ProbePath`, in the form of `snmp3WorkerPath`. (6) A name may carry `type=`, which then decides the type in place of the MIB, for a unit that does not follow its MIB; `snmp3Show` marks the object as overridden. | 2026-11-17 |
| D37 | The release line is named `0.1.0` in place of `1.0.0`: the number in D1, D3, D18, D29, D30 and in every earlier mention in this table and in the details means this line, and the path of this document, the milestone index and the Origin of every row follow the name. `0.1.0` promises a module that runs as the earlier SNMP module does, with a response that is not slower and no more errors, and that offers errors shown on records, recovery of a unit that returns without a restart of the IOC, the state of the module as records and configuration by shell command and MIB name. It promises no stable interface and no large gain in speed. The tags `0.0.1` to `0.0.7` stay as they are. No run of the threaded runtime under a thread sanitizer is recorded in this register; the release notes state this as a known limit. | 2026-11-20 |
| D38 | M17 returns from the Backlog to the milestone table and takes part in `0.1.0`; M8, M9, M16 and M19 stay in it; a new unit M20 compares the module with the earlier one on the two units after M8 and M9 and before M11. Its criteria are the owner's: no more errors than the earlier module, a response that is not slower, every input filled and the SET of outlet 8 succeeding on both units, with the state records and the recovery shown by the results of their own units. Backlog M6, M12, M13 and M14 stay in the Backlog. | 2026-11-20 |
| D39 | M19, six points of its plan: (1) the description, the units and the enumeration of an object come from a new mode `--describe` of the native probe; the output of `--resolve`, which the IOC reads, stays as it is. (2) The draft program takes the index values of a table column as a range given by the caller and writes one record for each. (3) A read-write object becomes an input record and an output record in the draft. (4) The two programs are written in Perl and read the MIB through the probe. (5) The unit changes the product, so it adds a `CHANGELOG.md` entry and takes the next free tag at its closing (D31). (6) The programs are `snmp3MibCheck.pl` and `snmp3MibDraft.pl` in the new directory `snmp3App/tools/`, installed into `bin/<arch>` with `PERL_SCRIPTS` the way Base installs its own Perl scripts, and each finds the probe installed beside it. | 2026-11-20 |
| D40 | M19, two points after the observation of step 1 of its plan: (1) neither the fixture MIB nor the PowerNet MIB states units, and the TRIPPLITE-PRODUCTS MIB does and resolves with the probe as it is, so the draft is tried on objects of three MIBs and the units are shown by TRIPPLITE-PRODUCTS. (2) The agreement criterion is limited: the IOC also rejects records for rules of record fields, link grammar, `SCAN` and subscriptions, which the checker does not take over; the checker names the seven faults, a record it names for one of them is one the IOC rejects, and a database that the draft program writes and the checker passes loads in the IOC without a rejected record. The plan of commit 47112e7 is revised accordingly and needs its own acceptance and authorization. | 2026-11-20 |
| D41 | M8, five points of its plan: (1) the worker, not the configuration, chooses GETBULK: when a batch holds consecutive instances of one column (same base OID, index rising by one) it sends one GETBULK for them and maps the rows onto the bindings by the OID of each row (the base OID and the index), never by position; the records, the database and `group=` do not change, and no table binding kind is added; (2) an irregular reply is judged per binding: a row that is missing between present rows gives noSuchInstance for that binding, a reply with fewer rows than asked is taken as tooBig and uses the halving of M4, and a row beyond the column (another column or endOfMibView) gives noSuchInstance for the bindings left; (3) the report and the state records of M18 gain a counter `bulks` (requests sent as GETBULK per endpoint), so that the use of GETBULK is visible without a wire capture; (4) a SNMPv1 profile never sends GETBULK and reads with GET as before; (5) the criterion on the units is a `bulks` count above zero with the records filled and no alarm. | 2026-11-21 |
| D42 | M21 is added to `0.1.0`, after M8 and before M20 (the owner's order; it is not a Backlog row): the module reads the maximum message size of a unit when a session starts and sets the message size of the session from it, so that the profile setting `maxMessageSize` (default 1472) no longer has to be matched to each unit by hand. Observed on 2026-11-21 by read-only reads: both laboratory units report 2000 for `snmpEngineMaxMessageSize.0` (SNMP-FRAMEWORK-MIB) over SNMPv3, and both cut a reply to a GETBULK for 61 rows to 52 rows. The comparison M20 and the release M11 depend on M21. The rule that combines the value read with the configured one, the case of a value that cannot be read, and the reading again after a restart of a worker are for the plan review; this decision fixes the scope and the order only. | 2026-11-21 |
| D43 | M8: differences 1 to 11 between its accepted plan and the work as run are accepted as listed in the detail of M8. The annotated tag `0.0.9` names `e6a0e3f`, the last commit of the change. | 2026-11-22 |
| D44 | M22 is added to `0.1.0`, after M8 and before M21, as a short unit (the owner's order): the whole module is reviewed once for races, lock order, shared state and object lifetime, what the review confirms is fixed at once, and the thread sanitizer is run on the tests of the module where the tool builds and runs. The cell `tsan` of the matrix is NOT APPLICABLE today ("no thread sanitizer build tool exists") and D37 names the missing run as a known limit of the release; the host holds `libtsan.a` (observed 2026-11-22), and the owner installs a tool whenever one is needed. The unit changes the product code only through the fixes it makes, and takes a `CHANGELOG.md` entry and a tag only then. | 2026-11-22 |
| D45 | M22, four points of its plan after the first pass of the plan review: (1) the thread sanitizer works on this host (a probe of two threads that write one variable was reported as a data race on 2026-11-22), so the cell `tsan` becomes a real cell and the owner has nothing to install; (2) the tests run under it are the C++ test programs of the module, the Scheduler, Supervisor, Qualification, Runtime, Lifecycle, Shutdown, Startup and Record tests, built with `-fsanitize=thread` the way the address sanitizer products are built, and the cells that run the production IOC follow only when these are clean; (3) the cell runs where the instrumented products run, on Debian 13 and Rocky Linux 8.10, and is NOT APPLICABLE elsewhere; (4) EPICS Base and Net-SNMP are not instrumented, so a report whose frames are all inside them is listed in a suppression file with its reason and every report with a frame in `snmp3App` fails the cell. The ASan and UBSan stage of the matrix, which the checks of M8 did not run, is run with the final sources of this unit; its builder `build_r5_sanitizers.py` does not build today (it compiles with `-std=c++11` where `Config.cpp` needs the standard of the product, and its source list lacks `Peer.cpp` and `StateSupport.cpp`, observed 2026-11-22), and it is repaired in this unit. The sentence of D37 that names the missing run as a known limit of the release is replaced by what the cell `tsan` covers and its limits. | 2026-11-22 |
| D46 | M22: differences 1 to 10 between its accepted plan and the work as run are accepted as listed in the detail of M22, among them the replacement of the case `wake-loop` by `stop-queued`, the unmodified fixture agent, the judge that reads the list of known reports itself, and the change of the case `ambiguous` of `QualificationTest.cpp`. The unit changes no code of the product, so it takes no `CHANGELOG.md` entry and no tag. | 2026-11-23 |
| D47 | M21, the four points of its plan review, decided by the owner: (1) the message size of a session is the lower of the value read and the configured `maxMessageSize` (default 1472), so the configured size stays the upper limit; (2) when the value cannot be read, the session keeps the configured size and the report and the state record show that it was not read; (3) the value is read each time a session starts, and a new attempt at a fixed interval after a failed read is not part of this unit; (4) the value is read with SNMPv1, SNMPv2c and SNMPv3. The first pass of the plan review of 2026-11-23, recorded in the detail of M21, checked in the code when a session start happens again; it found the units' file without a community, so D48 limits the units to SNMPv3. | 2026-11-23 |
| D48 | M21, three points of its plan after the first pass of the plan review: (1) the value is read by one synchronous GET inside the open of the session in the worker, the place where the discovery of an SNMPv3 session already waits, and not as a first request through the scheduler; (2) the scope stays as D42 and D47 set it: the value read is shown and the message size of the session follows it, and the number of rows of a request is not limited from it (the halving of M4 and M8 is unchanged); (3) the units are read with SNMPv3 only, because the recorded file of the units holds no community, so SNMPv1 and SNMPv2c are shown by the fixture agent alone. | 2026-11-23 |
| D49 | M21: differences 1 to 7 between its accepted plan and the work as run are accepted as listed in the detail of M21, among them the widening of T1 to thirteen cases and of T5 to six mutants, the result record of 52 bytes, and the change of the fault proxy so that it tells the read of a session from the application requests. | 2026-11-23 |
| D50 | M17, four points of its plan after the first pass of the plan review: (1) the first batch is four cells, moved one at a time in this order: `r5-components`, `spawn-descriptors`, `lifecycle`, `config`; `r5-operator` and `supervisor-ioc`, which import `Runner` of `test_native.py`, and every later cell follow by a revision of the plan, with the effort that the batch measured; (2) the fault proxy `helpers/udp_fault.py` and the matrix runner `run_matrix.py` stay Python tools that every cell shares, and are not moved; (3) the mutation table of each moved cell is kept in the repository as `tests/rewrite/mutations/<cell>.json`, in the format of `build-mutants.py`; (4) the 167 controls of the record cells (`test_record_controls.py`) are moved in the last batch. | 2026-11-23 |
| D51 | M17, the second batch after the first pass of the revision of its plan: (1) the second batch is five cells, moved one at a time in this order: `r5-operator`, `supervisor-ioc`, `record-startup`, `record-shutdown`, `record-ca`, each with its `san-` twin where the matrix has one; (2) the record cells keep one mutation table for each harness, not one for each case, and the 29 cells `rec-*` of `test_records.py` follow in a later batch, with a first measurement on `rec-baseline`; (3) the runners of the application `test_apcpdu*.py` and `build_apcpdu.py` are not cells of the matrix and are outside this unit; (4) the helpers `ipc_fault.py`, `probe_fault.py`, `retired_hold.py` and `runtime_thread_limit.py` stay Python test tools that the cells run as processes, as `udp_fault.py` does (D50); (5) the two places that call the harnesses of this batch are changed in the same batch: `test_record_controls.py` calls the new cells and keeps its own copy of `phase_inventory`, and `test_tsan.bash` calls the new cells, and the old files are removed. | 2026-11-26 |
| D52 | M17, the third batch after the first pass of the revision of its plan: (1) the third batch is the cell `rec-baseline` with its twin `san-rec-baseline`, the first measurement of the cases of `test_records.py` (H2), and the other 28 cells follow by a further revision of the plan with the effort that this batch measured; (2) the cases are moved into one bash driver `test_records.bash` and one Perl judge `records.pl`, each with `--case`, and one mutation table `mutations/records.json` whose rows name their case; (3) the old `test_records.py` is kept without change until every case is moved and the controls call the new cell (D50), and each moved case changes only its command in `run_matrix.py`. | 2026-11-27 |
| D53 | M17, the fourth batch after the first pass of its plan revision: (1) the fourth batch is the three cells `shutdown`, `queued-shutdown` and `edges` with their twins, moved one at a time in that order into the driver `test_records.bash` and the judge `records.pl` of D52, the cases that need no fault proxy and no helper; (2) the 20 cells that run a fault proxy follow by a further revision of the plan, and the five cells that use `retired_hold.py` (`accounting`, `deadline-queue`, `near-deadline`, `queued-simm`, `retirement-flow`) follow in a batch of their own, because `retired_hold.py` first needs a command line entry, as `runtime_thread_limit.py` got one (T8); (3) `test_records.py` is not changed and not removed, because `test_tsan.bash` runs 7 of its cases and `test_record_controls.py` runs the cases that its control groups name, `edges` among them. | 2026-11-27 |
| D54 | M17, the fifth batch after the first pass of its plan revision: (1) the fifth batch is the five cells `accounting`, `near-deadline`, `deadline-queue`, `queued-simm` and `retirement-flow` with their twins, moved one at a time in that order into the driver `test_records.bash` and the judge `records.pl`; (2) `retired_hold.py` gets a command line entry that starts the program `snmp3RecordTest` itself, as `runtime_thread_limit.py` does, so that the tracer is an ancestor of the worker whatever the value of `kernel.yama.ptrace_scope` is; the function `hold` is not changed and `test_records.py` keeps calling it; (3) the table of mutations gets 2 rows for each cell, 10 in all, one for the check `<tag>:retired-hold` and one for a check of the case; (4) one commit of code for each cell, with the entry point in the commit of `accounting`, and one commit of the register for the batch; (5) the one failure of `rec-retirement-flow` in the first full run of T16 is not investigated in this batch. | 2026-11-27 |
| D55 | M17, the sixth batch after the first pass of its plan revision: (1) the sixth batch is the five cells `stop-inflight`, `stop-downstream`, `alarms`, `stop-enqueue-failed` and `policy` with their twins, moved one at a time in that order (the order of their checks, 14, 14, 18, 19 and 24) into the driver `test_records.bash` and the judge `records.pl`; the other 15 cells that run a fault proxy follow by further revisions of the plan; (2) the driver gets a branch of `start_proxies` for these five cases (one fixture agent and the proxy `record-response-drop`, mode `drop-all`), and a case that is not moved is still refused with exit status 2; (3) the judge keeps for each case the checks of the old harness under their names and in their order, among them `record-response-drop:ready` and `record-response-drop:normal-stop`, and judges the log of the proxy only where the old harness reads it (`alarms`, `policy`); (4) the table of mutations gets 2 rows for each cell, 10 in all: for `alarms` and `policy` one row aims at a check that reads the log of the proxy and one at a check of the case, for the other three cells both rows aim at checks of the case; (5) `test_records.py`, `test_tsan.bash` and `test_record_controls.py` are not changed; (6) seven commits: one of the register for the plan (D55, item 14, the plan paragraph and the entry point), one of code for each cell, and one of the register for the batch with the results of T19 and T20; (7) the one failure of `rec-retirement-flow` in the first full run of T16 is still not investigated in this batch. | 2026-11-29 |
| D56 | M17, the seventh batch after the first pass of its plan revision: (1) the seventh batch is the five cells `live-detach`, `stop-queued`, `rebuild`, `wake-loop` and `repeat-detach` with their twins, moved one at a time in that order (the order of their checks, 14, 14, 16, 17 and 55) into the driver `test_records.bash` and the judge `records.pl`; the other 10 cells that run a fault proxy follow by further revisions of the plan; (2) the table of mutations gets 11 rows, 2 for each cell (R33 to R42) and R43 for `repeat-detach`; for `rebuild` the two rows aim at its two own checks; the checks that no row aims at are listed as unproven; (3) the judge treats a malformed line of `repeat-detach` as the old harness does, which R43 shows, the abort of `stop-queued` and `rebuild` stays as in the old harness and is listed as unproven, and the integer test of `repeat-detach` is shown on Perl 5.26.3 by five runs of the judge; (4) `test_records.py`, `test_tsan.bash` and `test_record_controls.py` are not changed; (5) seven commits: one of the register for the plan (D56, item 15, the plan paragraph and the entry point, with its count of the cells that are not moved corrected from 25 to 15), one of code for each cell, and one of the register for the batch with the results of T21 and T22. | 2026-12-01 |
| D57 | M17 is retired: the move of the matrix cells from Python to bash and Perl ends after the seventh batch, and the tests stay as they are: the 10 cells `rec-*` that `test_records.py` still runs, the 167 controls of `test_record_controls.py` and the other Python programs of the matrix are not moved; new code is not written in Python, except where it must stay compatible with an existing Python file. | 2026-12-01 |
| D58 | M9, after the first pass of its plan review: (1) the passphrase-file form stays as it is, and its passphrase bytes are not zeroed in the IOC or in the worker; an endpoint that must hold no passphrase on the IOC host uses the localized key form; (2) the key tool takes the authentication passphrase and the privacy passphrase separately, and accepts the same value for both; (3) M9 is verified on the units with the algorithm set each unit is configured with now (SHA and AES-128) and changes no setting on the units; the stronger sets (SHA-256, AES-256) are tested after M9 closes, by the owner adding a user with those algorithms on a unit, and only on a unit whose card offers them (Backlog M23); (4) the engine ID recorded with a localized key pair is a new field of the endpoint, compared with the engine ID that discovery returns; the field `securityEngineId` keeps its present meaning; (5) the key tool is written in Perl or Bash (D57). | 2026-12-02 |
| D59 | M9, at the start of item 1: the localized key files and their engine ID are fields of the profile (`authKeyFile`, `privKeyFile`, `keyEngineId`), beside the passphrase files, in the configuration file and as options of `snmp3Session` and `snmp3Options`, and a profile of this form serves one endpoint only; this replaces the endpoint fields of D58 item 4 and of the first plan, because the passphrase files, the algorithms and `securityEngineId` are already fields of the profile, the session of `snmp3Session` has a profile of its own, and the worker opens a session from the profile. The check of item 1 (T4) has 10 cases: four, each run in the configuration file and as shell options (both forms in one profile, a key file with group or other permission bits, a key pair with one key absent, and a key profile without `keyEngineId`), and two in the configuration file only (a second endpoint on a key profile, and a valid key profile that is accepted). A key file of another owner is not a case: a user without root cannot make a fixture file of another owner, as the existing case `V3.3_wrong_owner` of the configuration cell records, and the key files pass through the same owner and mode check as the passphrase files. | 2026-12-02 |

### ID Migration

A baseline row, created as M15 and placed as M2 on 2026-11-10 so the row order stays the execution order, moved every later row down by one. No GitHub issue carries a row number.

| Old ID | Current ID | Reason | Updated References |
| --- | --- | --- | --- |
| M2 | M3 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M3 | M4 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M4 | M5 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M5 | M6 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M6 | M7 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M7 | M8 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M8 | M9 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M9 | M10 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M10 | M11 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M11 | M12 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M12 | M13 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |
| M13 | M14 | Baseline row inserted before it | Work table, Deps, details, anchors, Integrated Verification sources |

### Assignment History

| Work Identity | From Canonical | To Canonical | Target Commit | Authority Moved At |
| --- | --- | --- | --- | --- |
| 1.0.0 / M5, current ID M6 | `docs/milestone-1.0.0.md`, Milestone | `docs/milestone-1.0.0.md`, Backlog | this synchronization commit | this synchronization commit |
| 0.1.0 / M17 | `docs/milestone-0.1.0.md`, Backlog | `docs/milestone-0.1.0.md`, Milestone | this synchronization commit | this synchronization commit |

### Milestone Details

#### G1 - Laboratory NMC2 and NMC3 units reachable through snmp3

Origin: 0.1.0 / G1
GitHub Issue: none
Status: Complete

##### Summary

M3, M4 and M9 need one AP8932 unit with an NMC2 card and one with an NMC3 card, both reachable from the laboratory IOC host and both answering snmp3 `0.0.1` requests with the laboratory IOC's existing SNMPv3 secret files. The laboratory IOC of the apcpdu repository (commit `3314b1e`) is the known startup. The owner confirms the units are powered, on the laboratory network and configured.

##### Completion Criteria

- One GET per unit completes through the laboratory IOC with `0.0.1`, observed with `caget` on one input record of each unit, and the observation time, unit card generation and module tag are recorded here. No address, host name or credential is recorded.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-11-12 | Pass | Observed in the complete run of the snmp3 `0.0.1` measurement IOC of the baseline (the T8 run of the baseline measurement, started 2026-11-13T00:49Z): both units answered every request, 6895 to the NMC2 unit and 4498 to the NMC3 unit in the connected phase, and the `EngineTime` record of each unit advanced. The observation was made on the measurement IOC with `camonitor`, not with `caget` on the laboratory IOC; D12 accepts it in place of that observation. Unit cards: NMC2 and NMC3; module tag `0.0.1` |

##### Closure Evidence

- Decision of 2026-11-13 (D12): the baseline run of the measurement IOC is the observation of this gate. The owner chose it over a separate `caget` on the laboratory IOC.

#### M1 - Probe spawn environment equal to the worker environment

Origin: 0.1.0 / M1
Identity History: none
GitHub Issue: #2 - https://github.com/jeonghanlee/snmp3/issues/2
Status: Complete

##### Summary

`snmp3Load` launches `snmp3NativeProbe --capabilities` with the IOC process environment (`Config.cpp`, `posix_spawn` with `environ`), while the supervisor launches the worker with a fixed list (`PATH`, `LANG`, `LC_ALL`, `LD_LIBRARY_PATH`). A catalogue produced under the IOC environment can name a library set the worker never loads. This unit gives both spawns the same environment list.

##### Scope

- One function builds the environment list from the worker executable path and a sanitizer flag: `PATH=/usr/bin:/bin`, `LANG=C`, `LC_ALL=C`, `LD_LIBRARY_PATH` (the sorted, unique directories of the worker's libraries as `ldd` reports them, joined by `:`, the rule of `Supervisor.cpp` today) and the two sanitizer entries when the flag is set. The probe spawn in `Config.cpp` and the worker spawn in `Supervisor.cpp` both use it.
- `snmp3WorkerPath` is called before `snmp3Load`. `Config::load` rejects a load while the worker path is unset, and rejects it when `ldd` of the worker fails, before any probe starts. A change of the worker path after a successful load is rejected, so the list that the probe received is the list of the worker that starts (setting the same path again stays accepted). The probe gets the list with the sanitizer flag off, because the load has no qualification.
- Every tracked startup script, document, tool and test that calls `snmp3Load` sets the worker path first (20 tracked files by `grep` on 2026-11-13, calls and mentions together: `Register.cpp`, the C++ tests under `tests/rewrite`, the Python tests and `config/startup.cmd`, `docs/snmp-performance/tools`, and the documents that show the startup order), and `docs/legacy-review.md`, whose open finding about the probe environment (the rows at lines 101 and 122) is updated to the resolved behavior.
- Tests: the environment of a real probe process and of a real worker process compared, and the two rejections.

Out of scope: the catalogue format, the capability comparison in the supervisor, any change to what the worker loads, the `ldd` spawn of `Supervisor.cpp`, which keeps its own three-entry list, and the startup scripts of other repositories.

##### Completion Criteria

- With the sanitizer flag off, the probe and the worker are spawned with byte-identical environment lists built by one function from the worker executable; the test compares the two environments observed from the running processes, not the return value of that function.
- A load with the worker path unset, or with a worker for which `ldd` fails, is rejected with a clear error and starts no probe, and a change of the worker path after a successful load is rejected.
- Every tracked file that calls `snmp3Load` sets the worker path first, the startup examples run as written, and the open finding about the probe environment in `docs/legacy-review.md` states the resolved behavior.
- The checks of the changed tests were seen failing on the unchanged code and on each mutation of the table in the Test Plan, for the intended assertion.
- The ordinary matrix stage passes on the changed product with the same cells as on the unchanged tree.
- Tag `0.0.2` names the commit that carries the change; it is created and pushed only under separate tag authority.
- Unproven by these checks: the sanitizer entries (the probe never receives them and the worker receives them only in a qualification run), and termination of the helper by a signal during the probe.
- Compatibility fact recorded at closure: the startup of the application repository (`snmp3.iocsh` of its laboratory IOC, commit `3314b1e`) calls `snmp3Load` before `snmp3WorkerPath` and is rejected after this change until the two lines are swapped; that change is outside this repository. `tests/rewrite/test_apcpdu_startup.py` and `test_apcpdu_startup.pl` run that application startup, are not cells of the ordinary stage, and fail against an application whose startup keeps the old order; they stay unrun until the swap.

##### Dependencies And Decisions

- D14 fixes one list from one function built from the worker's libraries, the worker path before the load, the three rejections (unset path, failing `ldd`, path change after a load), and the sanitizer entries left unproven.
- Not part of this unit: the swap of the two startup lines in the application repository; the owner decides whether it becomes work of its own.
- The body of issue #2 states the earlier acceptance criteria (a `ConfigTest` case, one function); it is updated at closure under separate issue authority.
- D15 accepts the differences between the accepted plan and the work as run, which are listed here and recorded 2026-11-13; the plan text below is unchanged:
  1. Order: the product code was edited before T1, T2 and the search of T4 were written (items 3 and 4 of the plan). The observation on the unchanged code was made afterwards, on a clone of the commit with only the new test files added, and it gives the same failing checks on the two Bases that were used.
  2. Helper: the plan asked for an extra test library in a separate directory; the probe role of `snmp3EnvHelper` links Base `Com` instead (`tests/rewrite/Makefile`), and the earlier session observed directly that its set of `ldd` directories then differs from the worker's, which is the purpose of that library. The worker environment is read from `/proc/<pid>/environ` of the real `snmp3Worker` (the fallback the plan names), and the supervisor was not run once with the helper as the worker.
  3. Search scope of T4: a Markdown file is searched per code block, any other file by a worker-path call earlier in the file; several scripts inside one code file are not told apart, and scripts generated at run time are covered by the cells of T3.
  4. Wording of T3: the plan says all cells PASS, and both trees give 40 PASS and 1 NOT APPLICABLE (`tsan`, by design on every environment); D15 accepts that count as meeting the criterion.
  5. Test change outside the listed scope: the four preflight cases of `tests/rewrite/test_record_startup.py` (`production-break`, `production-continue`, `failure-break`, `failure-continue`) gave `snmp3WorkerPath` a path that does not exist so that Supervisor construction fails. After this unit `Config::load` rejects such a path at load (`ldd` fails), so the Runtime preflight failure was no longer reached and the cell failed. The cases now give a link to the real worker and the runner removes it after `snmp3Load` returns, while the startup script waits on a FIFO; every check and expected value is unchanged. The ten cases of the cell pass, and a mutation of the new code (the removal left out) fails six checks, among them `startup-real-preflight-failure`, as predicted before the run. `tests/rewrite/README.md` describes the new construction in the paragraph on missing-worker cases.
  6. Verification Base: the baseline of item 1 and the first run of T3 used the Base of the internal 1.3.0 tree, which the owner has since removed from this host. All results recorded here were produced again against the Base of the public `EPICS-env-distribution` 1.5.0 tree for Debian 13 (EPICS Base 7.0.10, the version the product requires); `configure/RELEASE.local`, which git ignores, names it. The products built against the earlier Base are kept under `work/products-alsu-1.3.0-base/`.
  7. Unproven by these checks, unchanged from the criteria above: the sanitizer entries, and termination of the helper by a signal during the probe. The ordinary stage does not run the instrumented product.
  8. Second-person pass on the changed documents (item 8 of the plan), run 2026-11-13 over the changed text of `docs/snmp-rewrite-config.md`, `docs/snmp-worker-reference.md`, `docs/configure-procedure.md`, `docs/legacy-review.md` and `tests/rewrite/README.md`: the first pass found one minor finding, that the sentence on the helper environment did not say that a sanitizer qualification run adds two options to the worker only; the owner had it applied, and the second pass, from the seat of a reader of the configuration reference alone, found nothing above the severity floor. The record is the report of that session. The SHA-256 manifest of the evidence directory was taken before that added sentence, so `docs/snmp-rewrite-config.md` is the one entry of it that differs from the file.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-13, accepted by the owner after the second-person and third-person passes of this detail converged
Implementation Authorization: 2026-11-13, by the owner: items 1 to 9 of the accepted plan, that is edits and test runs in this repository; every commit, push, tag and issue action needs its own authority
Superseded Plan Artifacts: none

1. On the unchanged tree run `python3 tests/rewrite/run_matrix.py --stages environment,ordinary --output work/matrix-m1-baseline` from the repository root (the output directory must not exist) and keep the result as the baseline; the series below starts only when every cell passes.
2. Write a helper `snmp3EnvHelper` (source `tests/rewrite/EnvHelper.cpp`, target in `tests/rewrite/Makefile`) that writes its environment, one entry per line in order, to a file named from its own executable path and its mode (`--capabilities` or `--ipc-fd`). As the probe it also prints capability output that the load accepts, and it is linked to one extra test library in a separate directory so that the library directories of the probe helper and of the worker differ. Before writing T1, run the real supervisor once with the helper as the worker; if the supervisor refuses it for lack of the IPC start, T1 reads the environment of the real `snmp3Worker` from `/proc/<pid>/environ` instead, with the pid taken from `WorkerSnapshot::pid` of the supervisor.
3. Write T1, T2 and the search of T4 before any code change. T1 runs the shipped load and launch paths from a test process whose environment holds a marker variable and a different `LD_LIBRARY_PATH`, with the worker path set first; the expected list is the three fixed entries as literals and the library path from the directories of the worker's `ldd` under the rule above (decided rule; source: the existing worker behavior in `Supervisor.cpp`). T2 loads with the worker path unset, loads with a worker that `ldd` rejects (a script), and changes the worker path after a successful load.
4. Run T1, T2 and T4 on the unchanged code and require T1 to fail on the assertion that the probe environment holds no variable outside the list, T2 to fail because no rejection happens, and the search of T4 to fail because it finds the calls in the old order. Record the failing output.
5. Implement the shared function, use it for both spawns, make `Config::load` require the worker path and reject a failing `ldd`, make `Config::setWorkerPath` reject a different path once a load has succeeded, keep the phrase `nativeProbe is absolute` in the help text of `snmp3Load` (`test_config.py` expects it), and update every file of the scope that calls `snmp3Load`.
6. Run T1, T2 and T4 until all pass, then run each mutation of the table in the Test Plan on a scratch copy and require the predicted failing assertion.
7. Run the ordinary stage again on the changed tree (T3), with `--output work/matrix-m1-changed`, and compare the name and status columns of its `cells.tsv` with those of the baseline of item 1.
8. The documents that show the startup order changed, and the open finding in `docs/legacy-review.md` is updated: run a second-person pass on the changed text before the commit.
9. Keep the helper, the test outputs and the SHA-256 of every test and product file the runs used under `work/`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Configuration and launch | Observe the environment of the real probe process and of the real worker process started through the shipped load and launch paths, with a marker variable and a different library path in the test process | Linux host, ordinary product | The two lists are byte-identical, hold no variable outside the list, and the library path equals the sorted unique directories from the worker's `ldd` |
| T2 | Configuration failure | Load with the worker path unset, load with a worker for which `ldd` fails, and change the worker path after a successful load | Linux host, ordinary product | Each of the first two loads is rejected with an error and starts no probe, and the path change is rejected with the earlier path kept |
| T3 | Regression | `python3 tests/rewrite/run_matrix.py --stages environment,ordinary --output <new directory>` from the repository root, once on the unchanged tree and once on the changed tree, each with its own output directory | Linux host, ordinary product | All cells PASS on both trees and the name and status columns of `cells.tsv` equal |
| T4 | Documents and startup scripts | Run the startup example of `docs/snmp-rewrite-config.md` and of `docs/configure-procedure.md` as written against the shipped IOC with the configuration that the document prepares, and search the files of the scope for a `snmp3Load` call that is not preceded by `snmp3WorkerPath` in the same script or example | Linux host, ordinary product | Both examples reach `iocInit` without an error, and the search finds no call without the worker path before it |

The search of T4 reads static text; the startup scripts that the Python and C++ tests generate are exercised by the cells of T3, where a missing worker path rejects the load.

The mutations below are applied one at a time to scratch copies of the changed tree; the exact old and new text of each is written when the code exists, the failing assertion of each is fixed before the series, and the series starts only when the changed tree passes T1, T2 and T4:

- V1: the probe spawn passes `environ` again; expected failing assertion: the probe environment holds no variable outside the list.
- V2: the shared function leaves out `LD_LIBRARY_PATH`; expected failing assertion: the library path equals the directories from the worker's `ldd`.
- V3: the probe path appends one extra entry; expected failing assertion: the two lists are byte-identical.
- V4: the probe path reorders two entries; expected failing assertion: the two lists are byte-identical, order included.
- V5: an `ldd` failure is ignored and an empty library path is used; expected failing assertion: the load with a failing `ldd` is rejected.
- V6: the probe list is built from the probe's own `ldd`; expected failing assertion: the library path equals the directories from the worker's `ldd`.
- V7: the load no longer rejects an unset worker path; expected failing assertion: the load with the worker path unset is rejected.
- V8: the rejection of a worker path change after a successful load is removed; expected failing assertion: the path change after a load is rejected.
- V9: the two startup lines of one example are put back in the old order; expected failing assertion: the search finds no call without the worker path before it.

Not covered and listed as unproven: the sanitizer entries, because the probe never receives them and the planned stages do not run the instrumented product, and termination of the helper by a signal during the probe.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-14T01:44Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The 6 checks of `snmp3EnvTest` that belong to T1 pass (probe and worker observed, no variable outside the list, fixed entries equal the literals, probe and worker library paths equal the directories of the worker's `ldd`, probe and worker environments byte-identical); the worker environment is read from `/proc/<pid>/environ` of the real `snmp3Worker`. The same binary on the unchanged tree with the same test files (observed 2026-11-14T01:57Z) fails 4 of these 6; mutations V1 to V4 and V6 each fail the predicted checks. Evidence: `work/m1-evidence-base150/envtest.out`, `work/tmp/unchanged-base150/envtest.out`, `work/tmp/mutation-base150/` |
| T2 | 2026-11-14T01:44Z | Same | Pass | The 7 checks of `snmp3EnvTest` that belong to T2 pass (load without a worker path, load with a worker whose `ldd` fails, each rejected with its reason and starting no probe; path change after a load rejected with the earlier path kept; the same path accepted again). On the unchanged tree 6 of these 7 fail (observed 2026-11-14T01:57Z); mutations V5 to V8 each fail the predicted checks. Evidence: same files as T1 |
| T3 | 2026-11-14T01:26Z on the unchanged tree, 2026-11-14T01:17Z on the changed tree | Same host, one build per tree against the same public 1.5.0 Base | Pass, with a wording difference | Both runs end `PASS=40, NOT APPLICABLE=1`; the 41 rows of the two `cells.tsv` are equal in name and status (`diff` of the first two columns is empty); the only NOT APPLICABLE cell is `tsan`, which the matrix writes NOT APPLICABLE on every environment. The plan text says "all cells PASS"; the wording is listed under Dependencies And Decisions for the owner. Earlier run on the changed tree against the Base of the internal 1.3.0 tree (2026-11-13T21:28Z) ended with one FAIL, `record-startup`, for the reason recorded under Dependencies And Decisions; that Base tree is gone from this host, so both runs were redone on the public tree. Evidence: `work/matrix-m1-baseline-base150/`, `work/matrix-m1-changed-base150/`, `work/matrix-m1-changed/` (the earlier FAIL run) |
| T4 | 2026-11-14T01:44Z to 2026-11-14T01:45Z | Same as T1 | Pass | The search checked 17 `snmp3Load` calls and found 0 without a worker path before it; on the unchanged tree it finds 11 of 17 (2026-11-14T01:57Z); mutation V9 makes it fail with exit 1. The block of `docs/snmp-rewrite-config.md` is identical to the shipped `tests/rewrite/config/startup.cmd`; run as written through the steps of `docs/configure-procedure.md` it reaches `iocInit`, prints the three `snmp3 config:` lines and exits 0. The block of `docs/snmp-worker-reference.md` also runs, from `Running` to `Stopped` with the worker reaped and not forced. Evidence: `work/m1-evidence-base150/order.out`, `example1.out`, `example2.out` |

Mutation series V1 to V9 (rerun on the public 1.5.0 Base, observed 2026-11-14T01:57Z to 2026-11-14T01:59Z): each copy builds, the library the run loads is the copy's own, the SHA-256 of the mutated file equals the recorded `mutated_sha256`, and the set of failing checks equals the predicted `intended` plus `also` set in every row; V9 fails its search with exit 1. Evidence: `work/tmp/mutation-base150/` (table, copies, results). SHA-256 of the test and product files that the runs used: `work/m1-evidence-base150/SHA256SUMS` (23 files; the six product hashes equal those in `environment.json` of the changed matrix run).

##### Closure Evidence

- Completion Criteria checked on 2026-11-13 against the Verification Results: byte-identical environment lists of the probe and the worker (T1), the three rejections (T2), every tracked `snmp3Load` call preceded by the worker path and the startup examples run as written (T4), the checks seen failing on the unchanged code and on each of V1 to V9, and the ordinary stage with the same 41 cells on both trees (T3, accepted wording D15). The differences from the plan are accepted by D15.
- Landing: the change and its `CHANGELOG.md` entry `0.0.2` are commit `6b89552f028542f06b5198b3fee0df3f275edb16`, and the register record of the plan, decisions and results is commit `c3f9dcac5fc9e616861704d3ed4a6fa4e984790e`; both were pushed to `origin/master`. After the push, `git rev-parse HEAD '@{upstream}'` printed `c3f9dca` twice and `git diff --name-only 513929d origin/master` listed the 29 paths of the two commits (observed 2026-11-14T04:57Z); `git fetch` and `git status -sb` showed no difference again at 2026-11-14T05:08Z.
- Tag: the annotated tag `0.0.2` (object `9db6471d0337273b72ad0514c7c5ef69c14d233b`) names `6b89552`, created and pushed under the owner's tag authority of 2026-11-13. Recheck with `git ls-remote --tags origin refs/tags/0.0.2 'refs/tags/0.0.2^{}'`, which printed that object and the peeled commit at 2026-11-14T05:08Z.
- Issue #2: under the owner's Issue authority of 2026-11-13 its body was rewritten to the final behavior with the five acceptance items checked, a closing comment was posted and the issue was closed as completed. Recheck with `gh issue view 2 --json state,stateReason,closedAt`, which printed CLOSED, COMPLETED and 2026-11-14T05:03:27Z at 2026-11-14T05:08Z.
- Unproven and left listed: the sanitizer entries, termination of the helper by a signal during the probe, and the application repository, whose startup keeps the old order of the two lines until the owner decides whether the swap becomes work of its own.

##### GitHub Projection

Title: Spawn the native probe with the worker environment
Labels: bug
GitHub Milestone: 0.1.0
Observed State: closed (completed)
Observed Labels: bug
Observed Milestone: 0.1.0
Last Compared: 2026-11-14T05:08Z; issue updatedAt 2026-11-14T05:03:28Z; title, label, assignee jeonghanlee and milestone unchanged; body carries the final behavior and the checked acceptance criteria. The milestone, renamed 0.1.0, was read at 2026-11-20T17:24Z.

#### M2 - Baseline measurement on the two laboratory units

Origin: 0.1.0 / M15
Identity History: M15 -> M2 (created as the next free ID, then placed second so the row order is the execution order, 2026-11-10)
GitHub Issue: #11 - https://github.com/jeonghanlee/snmp3/issues/11
Status: Complete

##### Summary

The release goal compares snmp3 with the module it replaces, so the starting point is measured first, with no product change. Two layers are measured on one NMC2 unit that carries a load and one NMC3 unit without load: Net-SNMP 5.9.4 read directly with the tools of `docs/snmp-performance`, and the installed legacy module `snmp-1.1.0.4ja` (library string `devSnmp 1.1.0.3`) running in the laboratory IOC of the application repository. The legacy module is used as installed in the Debian 13 distribution tree on Base 7.0.10; EPICS Base and the module are not modified. The slower response of the NMC2 unit is attributed to the card by the owner; load and card are not separated.

##### Scope

- Units: PDU1 (NMC2, loaded, reads, and writes on outlet 8 only under D9) and PDU2 (NMC3, no load, reads and writes). Addresses, user names and secrets appear only in files under an ignored `work/` directory.
- Step 1, Net-SNMP directly: `run_device_phases.py` phases 1 and 2 on the 358 objects of `docs/snmp-performance/inputs/ap8932-oids.tsv` (5 repeats, tool stop rules), after the read-only phase 0 probe. The `sysLocation` write is on PDU2 only, through a sender that refuses any label other than PDU2, on `sysLocation` with the original value restored.
- Step 1, outlet 8 of PDU1 (D9): `outlet_probe` switches outlet 8 off and on in cycles and reboots it once, times each SET and the time until the state reads as set, and restores the original state. The object identifiers are constants of the program, a label other than PDU1 or a missing write flag is refused before a session opens, and `CYCLES 0` reads only. Every write run needs the owner's confirmation; the first write run is one cycle without a reboot.
- Step 2, legacy IOC: the legacy laboratory IOC of the application repository branch `refactor/snmp-db-processing`, exported with `git archive` and built against the distribution Base. Loader switches: no outlet command records (`WRITE_EN=#`) and no limit enforcement (`LIMIT_EN` unset) on either unit. The load template still loads the master control command records (`MasterControlCmd_` and `MasterControlCmd`), the only records of the loaded templates with an SNMP output link, so they are removed from the exported copy and the difference to the branch is recorded with the results; the read population is unchanged. Each unit also gets one `snmpEngineTime` read record, and PDU2 one `stringout` on `sysLocation`. Two runs: the module defaults (10 s timeout, 5 retries, and 32 objects per request, passed as `MAXOIDS=32` because the loader's own default is 24) and the laboratory IOC operations values (2 s, 1 retry, 20 objects for PDU1 and 50 for PDU2). Phases per run: both units connected 300 s, PDU1 cut 300 s, PDU2 cut 300 s, reconnect. The owner cuts and restores a unit on a typed handshake. The defaults run holds the cut phases for 600 s instead of 300 s. The legacy module reads its SNMPv3 credentials from a file `ver3.txt` (keys `SecurityName`, `AuthType`, `PrivType`, `AuthPassphrase`, `PrivPassphrase` and `SecurityLevel`, one file for both hosts), which holds the passphrases in plain text; the module reads it once when its configuration call runs and keeps the credentials in memory. The run tool therefore (D11) creates the file only with the owner's permission, from the existing secret files of the targets file (both units hold the same user, algorithms and secrets, which the tool checks), with mode 600 in a new mode-700 directory on tmpfs, and removes it as soon as the IOC log shows `iocInit`, when the freshness records are connected, when the run stops or when the tool is terminated; nothing is written under the repository. Its values are not written in this register.
- Step 2, outlet 8 of PDU1 (D9): of the outlet command records of the legacy write template, only the one of outlet 8 loads on PDU1; it is the write template loaded for channel 8 alone, and the load check lists exactly one SNMP output record, `OutletCmd8_` of PDU1, where the unchanged export lists none. Its SET is timed from the put to the changed device state (T7), and the original state is restored after each run. Every write run needs the owner's confirmation.
- Step 3, snmp3 `0.0.1`: the measurement IOC described in the paragraph on the preparation of step 3 (one snmp3 input per legacy SNMP input, plus one `snmpEngineTime` read record per unit), on the same two units, with the laboratory IOC values (`timeoutMs` 2000, `retries` 1), run through the same phases, relay recorder and interval script as the operations run of step 2 and under the same PDU1 cut handshake. Outlet 8 of PDU1 also gets one `longout` record on its command object (D9), so that step 3 measures the SET of outlet 8 as step 2 does (T9); that record is built, and every write run needs the owner's confirmation.
- Two quantities in every step: the response time of one request (p50, p95, maximum) and the interval between new values of the `snmpEngineTime` record (p50, p95, maximum, from `camonitor -tsc`). The request time of steps 2 and 3 is read at the wire with a small user-space UDP relay recorder; the interval is analyzed with a short script. Twelve scratch tools are written because no existing tool does these jobs: the relay recorder (`udp_relay.py`), the interval script (`interval_stats.py`), the direct SET senders (`set_probe` and `outlet_probe`), the run tools (`phase_runner.py`, `make_run_scripts.py` and `snmp3_run_config.py`), the timers of a SET through an IOC record (`outlet_watch` with `outlet_set_time.py`, and `location_set_time.py`), `gen_measure.py`, which generates the database and configuration of the measurement IOC, and `make_tables.py`, which builds the results tables from the run records. They are under `work/baseline-direct-20261109-01/`, `work/baseline-legacy-20261110-01/run/` and `work/baseline-snmp3-20261110-01/` (`measure/` and `run/`). The interval is the time between the `camonitor` server times of two new values of a counter that advances in whole seconds, so it follows the module's request timing and is not fixed by the poll period: in the first check run on the units the gaps between new values ran from 0.57 s to 3.41 s. The request time of step 1 is taken by the tool itself and that of steps 2 and 3 at the wire through the relay; in two loopback tests against the repository test agent (300 alternating pairs of direct and relayed calls each) the relay added a mean of 0.57 ms per call of two exchanges with a standard error of 0.34 ms (the retained run, `work/baseline-direct-20261109-01/test-runner/relay-overhead-result.txt`) and 0.02 ms with 0.39 ms (an earlier run whose output was not kept), so neither differs from zero by two standard errors; the larger bound, about 1.2 ms per call, is not small against the 2.3 ms median of a single-object GET on PDU2 (T1).
- Stop rules: the tool's own rules in step 1; in the IOC steps the tool stops on a decrease of a unit's `snmpEngineTime` (card restart), no answer from a unit for 120 s outside an owner cut and outside the recovery after its restore (which lasts until the first fresh value or the limit `--recover-seconds`), an exit of the IOC or of a relay, or the owner's request. The loaded record list is checked by hand before the runs (item 5), and no run starts when it shows an output record on PDU1 other than the outlet 8 command record. The run of step 3 uses a silence limit of 700 s instead of 120 s: in a first attempt snmp3 sent no request to PDU2 from the moment PDU1 was cut, and the 120 s limit stopped the run 110 s into the cut, so the attempt is not used.

Out of scope: any change to the product or to Base, a verdict on improvement (the rows that use these numbers carry the criteria), separating load from card, writes to PDU1 other than outlet 8, performance acceptance.

##### Completion Criteria

- Step 1 produced `phase1.json`, `kstar.json`, `phase2.json` and the SET sender's result for PDU2, each stating its repeat count and the Net-SNMP version.
- Step 1 also produced the outlet 8 result of `outlet_probe` on PDU1 (T6): the time of each SET and of each state change, and the original state restored.
- Step 2 produced both run files with the four phases (the recovery phase is recorded after each cut, so `run.json` lists five phases; or a recorded reason for stopping a phase), the printed module defaults, the loaded record list showing no output record on PDU1 other than the outlet 8 command record, and the PDU2 SET result.
- The defaults run of step 2 records the stall of the module on a cut unit, so the 60 s derived in `docs/why-snmp3.md` is confirmed or corrected.
- The response time and the interval are stated for each phase in one table that names the populations (the 358-object set for step 1, and the 163 legacy signals per unit for steps 2 and 3) and, for each row, whether the request time was taken by the tool (step 1) or at the wire through the relay (steps 2 and 3).
- A run of step 2 or 3 is complete only when its phases ran in the order A (both units connected), B (PDU1 cut), D (recovery), C (PDU2 cut) and D (recovery), the names `run.json` gives them, `stopped_by` is empty and every phase check in `run.json` is valid: in phase A both units answered, in a cut phase the cut unit answered no request later than 20 s after the typed cut while the other unit answered, and in a recovery phase a fresh value was seen. Any other run is reported as incomplete with the reasons from `run.json`.
- Each run directory holds `inputs.json` with the SHA-256 of the files the run used; before a result is written into this register, the list is compared with the files on disk, and a result of a changed file is rerun or the difference is stated.
- Step 3 produced the same phases and run files as the operations run of step 2 on the measurement IOC, the loaded record list showing no output record on PDU1 other than the outlet 8 command record, and the check of the Passive-to-2-second assumption against the request interval observed at the wire in step 2.
- The outlet 8 SET results of the legacy IOC (T7) and of the measurement IOC (T9) state the time from the put to the changed device state, and the original state of the outlet is restored after each run.

##### Dependencies And Decisions

- D8 defines the baseline, D9 amends it for outlet 8 of PDU1, and D11 fixes how the legacy credential file is created and removed. The owner's confirmation that no other client reads the two units is needed before step 1.
- The two-unit measurement of the current product (M3, retired 2026-11-13 by D13) was to repeat the phases of step 2 on the product as it stands when M3 runs and compares with the results of steps 2 and 3; M3 measures the isolation of one unit with the other disconnected, and step 3 of this row measures `0.0.1` as the baseline.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-10, accepted by the owner after the second-person and third-person passes of this register converged; item 3 gained its run-log sentence afterwards, and the owner accepted the revised plan again on 2026-11-10; item 5 gained its freshness check after that, and the owner accepted the revised plan again on 2026-11-10; items 2 and 5 to 8 were revised for the built run tools after that (item 9 only renumbered), and the owner accepted the revised plan again on 2026-11-10; item 8 gained its handshake and result paragraph after that, and the owner accepted the revised plan again on 2026-11-11; the plan was revised again on 2026-11-11 after reviews against the test framework: Scope (the meaning of the interval and of the request time, and the stop rules, which now leave a unit outside the silence limit during its recovery and stop on an exit of the IOC or of a relay), Dependencies (the new decision D11 on the legacy credential file), Completion Criteria (complete and incomplete runs, `inputs.json`, and the stall of the module on a cut unit, which the owner added on 2026-11-11 to match the linked issue), item 8 (hash flags, the `WARNING` line, signal handling and the exit codes 3, 4 and 5), item 9 (the `inputs.json` comparison) and the Test Plan note; on 2026-11-11 the owner moved the SET timings T5 and T7 ahead of the read phases of step 2 (item 7), because the cut phases cannot be run yet; the owner accepted this revision on 2026-11-11 after the second-person passes converged and the third-person passes of the run tool converged, while the document itself had no third-person pass after its last corrections
Implementation Authorization: step 1 only (reads on both units, writes on PDU2, and writes on outlet 8 of PDU1 under D9 after the owner's confirmation of each write run), by the owner instruction of 2026-11-10; step 2 (legacy IOC) is authorized by the owner instruction of 2026-11-11, starting with T5 and T7, one write run each after the owner's confirmation; the owner confirmed on 2026-11-12 that the units can be cut, and the cut phases run on the typed handshake; step 3 (snmp3 `0.0.1`) is authorized by the owner instruction of 2026-11-12: the T8 run on the typed handshake, and the T9 write run after the owner's confirmation
Superseded Plan Artifacts: none

1. Owner confirms that no other client reads the units and that PDU1 may be cut from its network for step 2.
2. Run step 1 phases 1 and 2 (T1); write and test the SET sender on PDU2 (T2). The targets file keeps addresses and secret file paths outside the repository in the format of `docs/snmp-performance/test-reference.md` (Format of the targets file), with PDU1 and PDU2 as labels. After building the tools with `docs/snmp-performance/tools/build.sh <bin_dir>`, from the repository root:

    ```bash
    PH=(python3 docs/snmp-performance/tools/run_device_phases.py --targets <targets_file> --oids docs/snmp-performance/inputs/ap8932-oids.tsv --out <results_dir> --tools <bin_dir>)
    "${PH[@]}" phase1
    "${PH[@]}" phase2 --kstar <results_dir>/kstar.json
    ```

3. Run `outlet_probe` on outlet 8 of PDU1 (T6) from the repository root with `python3 -I work/baseline-direct-20261109-01/outlet_probe.py <cycles> <reboot>`, cycles 0 to 5 and reboot 0 or 1. Run the read-only form (`0 0`) first, then one cycle without a reboot (`1 0`), then more cycles and one reboot (`3 1`); every write run needs the owner's confirmation. `outlet_probe.py` passes the write argument only while `private/outlet8.json` holds `{"write": true}`; set it for a run and back to false afterwards. Every run appends its printed line to `work/baseline-direct-20261109-01/outlet_probe.log` with a UTC time, the arguments and the exit code. A run succeeded when the printed line has `"failed":0` and `"restored":1` and the exit code is 0. Exit code 5 means the program refused (no write flag, or another label), 6 an initial state that is neither on nor off with no SET sent, and 2, 3 or 4 a usage, key or session error with no SET sent. Exit code 7 means a failed step or a state that was not restored: do not retry, read the state with `outlet_probe.py 0 0` and tell the owner.
4. Without contacting a device, add the outlet 8 command record to the legacy copy (loaded on PDU1 only) and the outlet 8 `longout` to the measurement IOC (`measure/gen_measure.py` and `st.measure` under `work/baseline-snmp3-20261110-01/`), and load-check both without `iocInit`.
5. Build the legacy IOC from the exported tree, confirm that the loaded record list has no output record on PDU1 other than the outlet 8 command record, and run the two runs of step 2 (T3, T4) through `phase_runner.py` with the startup scripts `st.operations` and `st.defaults` (item 8); the tool starts the relay recorder and runs the interval script. The exported tree names a Base under `/usr/local/epics` in `configure/RELEASE`; a `configure/RELEASE.local` in the export sets `EPICS_BASE` to the distribution Base (`<distribution>/1.5.0/debian-13/7.0.10/base`), which holds the eight modules the application needs. Before the two runs, start the legacy IOC once on the units for a short check with the same command and `--check-only`: `EngineTime` must read without a read alarm on both units and its value must advance (the printed result has `"ok": true` for both units); on a read alarm, stop, and the owner decides the substitute object. The defaults run uses `--cut-seconds 600 --recover-seconds 600`.
6. Run step 3 after step 2, with the owner's authorization and the same cut handshake: create the run configuration with `snmp3_run_config.py` and run `phase_runner.py` with the startup script `st.measure-run` (item 8), which records the same phases as step 2 (T8).
7. Run the SET timings after the read phases of steps 2 and 3 (T5 and T7 ran first, by the owner's decision of 2026-11-11, because the cut phases could not be run yet), each write run after the owner's confirmation: the outlet 8 SET of the legacy IOC (T7) and of the measurement IOC (T9) with `outlet_set_time.py`, and the `sysLocation` SET of the legacy IOC on the unit without load (T5) with `location_set_time.py`. Keep the IOC and the relays up with `phase_runner.py --check-only --check-seconds 600` and run the timer in a second terminal. `private/outlet8.json` is handled as in item 3, `private/writeflags.json` already allows the unit without load, and each tool prints the put-to-change time and the alarm state of the record, restores the original value and appends its line to its own `.log` file.
8. The commands of items 5 to 7, from the repository root, with `<targets_file>`, `<run_dir>` (a new directory per run), `<repository_root>` and `<run_config>` replaced. Add `--check-only` for the short check, or `--a-seconds 300 --cut-seconds 300 --recover-seconds 300` for a run; the defaults run uses `st.defaults`, `--label legacy-defaults`, `--cut-seconds 600` and `--recover-seconds 600`:

    ```bash
    RUN=(python3 -I work/baseline-direct-20261109-01/phase_runner.py --targets <targets_file> --record PDU1=ALSUCL:PDU1:EngineTime --record PDU2=ALSUCL:PDU106:EngineTime)
    LEG=work/baseline-legacy-20261110-01
    S3=work/baseline-snmp3-20261110-01
    "${RUN[@]}" --run-dir <run_dir> --label legacy-operations --ioc-cwd $LEG/apcpdu-legacy/iocBoot/iocalsucl-pdus --ioc-cmd "../../bin/linux-x86_64/apcpdu <repository_root>/$LEG/run/st.operations" --ioc-env PDU1_ADDR=127.0.0.1:16101 --ioc-env PDU106_ADDR=127.0.0.1:16106 --legacy-credentials --hash-path $LEG/apcpdu-legacy/db --hash-path $LEG/apcpdu-legacy/iocsh
    python3 -I $S3/run/snmp3_run_config.py $S3/private/configuration-measure.json 16101 16106 <run_config>
    "${RUN[@]}" --run-dir <run_dir> --label snmp3 --ioc-cwd $S3/apcpdu-snmp3/iocBoot/ioctestlab-ap8932 --ioc-cmd "../../bin/linux-x86_64/apcpdu <repository_root>/$S3/run/st.measure-run" --ioc-env SNMP_CONFIG=<run_config> --hash-path $S3/apcpdu-snmp3/iocsh --hash-path $S3/snmp3-0.0.1/bin/linux-x86_64/snmp3Worker --hash-path <run_config>
    python3 -I work/baseline-direct-20261109-01/outlet_set_time.py --record ALSUCL:PDU1:OutletCmd8_ --repeat 1
    python3 -I work/baseline-direct-20261109-01/location_set_time.py --record ALSUCL:PDU106:sysLocation_ --repeat 1
    ```

    A run prints one line per phase. For each unit it prints `CUT <unit> NOW`: cut that unit's network link (not the IOC and not the unit's power), then type `cut done`. After the cut phase it prints `RESTORE <unit> NOW`: restore the link, then type `restore done`; the tool then waits for the first fresh value of that unit before it asks for the next unit. The word `stop` at either prompt ends the run. The result is in `<run_dir>`: `run.json` (phases with request time, update interval and a validity check per phase, recovery times, `stopped_by`, `complete` with `incomplete_reasons`, and `credential_file_left`) with `camonitor.log`, `ioc.log` and the relay logs. The tool prints `WARNING` 30 s into a cut when the cut unit still answered after the 20 s grace; Ctrl-C ends the run and still writes the result; further signals during that stop are ignored. The exit code is 0 for a complete run, 3 when a stop rule, `stop`, Ctrl-C or a termination signal ended it (also for `--check-only`), 4 when the run ended but a phase check is invalid (`run.json` has `complete: false` and the reasons), 5 when the credential file could not be removed (the tool prints the directory to remove by hand and records it in `run.json`), and 1 for a failed `--check-only` or for an uncaught error such as a failed write of `run.json` (a traceback and no `run.json`).
9. Compare the `inputs.json` of each run with the files on disk, then write the comparison tables and record the results here, with the complete or incomplete verdict of each run. From the repository root, for each `<run_dir>`, no output means every listed file matches, and a changed or missing file is printed as `FAILED`:

    ```bash
    python3 -I -c "import json,sys;[print(h+'  '+p) for p,h in json.load(open(sys.argv[1]))['files'].items()]" <run_dir>/inputs.json | sha256sum -c --quiet
    ```

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Net-SNMP direct read | `run_device_phases.py` phase 0, 1 and 2 | Both laboratory units, Net-SNMP 5.9.4 | Result files with response times per group size and requests in flight |
| T2 | Net-SNMP direct write | SET sender on `sysLocation` | PDU2 only | SET request times; original value restored; PDU1 refused |
| T3 | Legacy IOC, defaults | Four phases with the module defaults | Both units, installed legacy module | Request time and interval per phase; observed stall of the module on a cut unit |
| T4 | Legacy IOC, operations values | Four phases with the laboratory IOC values | Both units, installed legacy module | Request time and interval per phase |
| T5 | Legacy SET | `stringout` on `sysLocation` of PDU2 | PDU2 only | Time from the put to the changed device value; alarm state on a SET timeout |
| T6 | Net-SNMP direct write | `outlet_probe` on outlet 8: cycles of off and on, then one reboot | PDU1 outlet 8 only | Time of each SET and of each state change; original state restored; any other label refused |
| T7 | Legacy outlet 8 SET | Put to the outlet 8 command record of PDU1, then restore | PDU1 outlet 8 only, installed legacy module | Time from the put to the changed device state; alarm state on a SET timeout; original state restored |
| T8 | snmp3 `0.0.1`, operations values | Four phases with the measurement IOC | Both units, `0.0.1` | Request time and interval per phase |
| T9 | snmp3 outlet 8 SET | Put to the `longout` on the outlet 8 command object of PDU1, then restore | PDU1 outlet 8 only, `0.0.1` | Time from the put to the changed device state; alarm state on a SET timeout; original state restored |

T3, T4 and T8 each end with a run that is complete or incomplete as defined in the Completion Criteria. Not exercised and therefore unresolved: termination of the tool by SIGKILL or loss of the host (`run.json` would then be absent while the incremental logs and `inputs.json` remain, and the run would be incomplete). A run holds on the order of ten thousand relay lines per unit (estimated from 195 lines in the 21 s check run of PDU1), so no evidence-volume rehearsal is planned.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-10 | Both units, Net-SNMP 5.9.4, 358 objects, 5 repeats, tool stop rules | Pass | Phase 0: PDU1 p50 18.4 ms, PDU2 p50 2.3 ms. Phase 1, per-object time at the best K: PDU1 9.46 ms (K 48, K* 16), PDU2 0.344 ms (K 40, K* 40); request p50 at K 48: PDU1 403 ms, PDU2 21.4 ms; no stop and no error status up to K 48; isolated lost requests: PDU1 K 8 and K 12, PDU2 K 20. Phase 2: one pass of 358 objects takes about 3.4 s on PDU1 at K 48 independent of requests in flight (request time 407, 810, 1207 ms for 1, 2, 3 in flight) and 117 to 177 ms on PDU2 (K 40: 161 ms with 1 in flight, 117 ms with 2); no stop; one lost request on PDU1 (2 in flight, K 8). Results under `work/baseline-direct-20261109-01/` |
| T2 | 2026-11-10 | PDU2 only | Pass | `set_probe` refused PDU1 before opening a session (exit 5). On PDU2, 10 SETs on `sysLocation` all succeeded with no error status, every readback matched, and the original value (5 bytes) was restored and verified. SET request times in ms: 150, 469, 735, 737, 732, 732, 733, 725, 800, 793 (about 732 ms after the first two), against 2.3 ms (phase 0 p50) to 6.0 ms (largest phase 1 K 1 p50) for a single-object GET on PDU2. Result in `work/baseline-direct-20261109-01/set_probe.json` |
| T3 | 2026-11-12 | Both units, installed legacy module, `st.defaults` | Pass | Complete run, `work/baseline-legacy-20261110-01/results/defaults-20261112T204054Z/` (tool SHA-256 beginning `4e56357c`; the 51 input files match); the module defaults printed by the installed binary are `SessionRetries 5`, `SessionTimeout 10000000` and `PassivePollMSec 2000`. The phases A, B, D, C and D are valid and the summary line reports `complete: true`. Request time in A: PDU1 p50 35.4 ms, p95 900.1 ms, maximum 1789.0 ms (1002 requests, all answered); PDU2 p50 5.5 ms, p95 36.1 ms, maximum 122.1 ms (1418 requests, all answered). The cut unit answered no request after the 20 s grace (PDU1 cut: 60 requests, none answered; PDU2 cut: 60 requests, none answered) while the other unit answered (92 and 20 requests). Stall of the module on a cut unit: it sent one request to the cut unit every 10 s, and its requests to the other unit paused in nine gaps of 50 s or more in each 600 s cut, the largest being 60.1 s (PDU1 cut) and 60.6 s (PDU2 cut), which confirms the 60 s derived in `docs/why-snmp3.md`. Recoveries: PDU1 1.617 s, PDU2 11.536 s. Interval of new `EngineTime` values in A: PDU1 p50 1835 ms (150 values), PDU2 p50 1442 ms (204 values); during the PDU1 cut the PDU2 p50 was 10048 ms and the p95 120207 ms (11 values); during the PDU2 cut the PDU1 had one interval, 361702 ms. The IOC log holds 19 `session send failed: Timeout` lines. The phase tables follow in item 9 |
| T4 | 2026-11-12 | Both units, installed legacy module, `st.operations` | Pass | Complete run, `work/baseline-legacy-20261110-01/results/operations-20261112T193800Z/` (tool SHA-256 beginning `4e56357c`; the 51 input files match): the phases A, B, D, C and D are valid and the summary line reports `complete: true`. Request time in A: PDU1 p50 36.4 ms, p95 587.7 ms, maximum 1623.8 ms (1464 requests, all answered); PDU2 p50 9.4 ms, p95 45.1 ms, maximum 94.6 ms (1060 requests, all answered). The cut unit answered no request after the 20 s grace (PDU1 cut: 148 requests, none answered; PDU2 cut: 138 requests, none answered) while the other unit answered (148 and 138 requests). Recoveries: PDU1 1.656 s, PDU2 4.443 s. Interval of new `EngineTime` values in A: PDU1 p50 1889 ms (142 values), PDU2 p50 1212 ms (223 values); during the PDU1 cut the PDU2 p50 was 12090 ms (28 values); during the PDU2 cut the PDU1 p50 was 30205 ms (9 values). The IOC log holds 172 `session send failed: Timeout` lines and 2 `error parsing ScopedPDU` lines. The phase tables follow in item 9 |
| T5 | 2026-11-11 | PDU2, installed legacy module, `st.operations` | Pass | One run through `ALSUCL:PDU106:sysLocation_`: the probe SET returned from `caput` in 40.5 ms and the device value changed 361.4 ms after the put, with no alarm; the restoring SET (original value, 5 bytes) changed it after 751.4 ms, with `INVALID` `READ` at that sample and `NO_ALARM` when read afterwards; the original value was restored and verified; no SET timed out. Logged as 2026-11-12T07:23:32Z in `work/baseline-direct-20261109-01/location_set_time.log`; run record `work/baseline-legacy-20261110-01/results/sets-1/` |
| T6 | 2026-11-10 (read-only form, one cycle, then three cycles and one reboot) | PDU1 outlet 8 | Pass | Read-only run: initial state on, reboot duration 5 s. First run, one cycle without a reboot: off SET 90.7 ms, state read as off after 865.7 ms, on SET 87.2 ms, state read as on after 1324.5 ms, original state restored, exit 0; its printed line was not saved. Second run, three cycles and one reboot (logged as 2026-11-11T06:18:03Z in `work/baseline-direct-20261109-01/outlet_probe.log`): off SET 85.9, 88.9 and 89.1 ms, state read as off after 1367.4, 497.8 and 1252.5 ms, on SET 92.5, 89.5 and 92.6 ms, state read as on after 467.2, 502.4 and 747.2 ms; reboot SET 89.6 ms, state read as off after 496.9 ms and as on again after 5460.8 ms; original state restored, exit 0. A label other than PDU1 and a missing write flag were refused without a datagram when the sender was tested. Each further write run awaits the owner's confirmation |
| T7 | 2026-11-11 | PDU1 outlet 8, installed legacy module, `st.operations` | Pass | One run through `ALSUCL:PDU1:OutletCmd8_`, initial state on: the off SET returned from `caput` in 39.5 ms and the state read as off 2740.6 ms after the put; the restoring on SET returned in 41.4 ms and the state read as on 9987.4 ms after the put; no alarm at either sample; the original state was restored and read again as on, and `private/outlet8.json` was set back to false. Logged as 2026-11-12T07:24:29Z in `work/baseline-direct-20261109-01/outlet_set_time.log`; run record `work/baseline-legacy-20261110-01/results/sets-1/` |
| T8 | 2026-11-12 | Both units, `0.0.1` measurement IOC, `st.measure-run`, silence limit 700 s | Pass | Complete run, `work/baseline-snmp3-20261110-01/results/snmp3-run-20261113T004952Z/` (tool SHA-256 beginning `4e56357c`; the 17 input files match): the phases A, B, D, C and D are valid and the summary line reports `complete: true`. Request time in A: PDU1 p50 40.4 ms, p95 47.8 ms, maximum 901.6 ms (6895 requests, all answered); PDU2 p50 1.9 ms, p95 7.9 ms, maximum 69.9 ms (4498 requests, all answered). The cut unit answered no request after the 20 s grace (PDU1 cut: 111 requests; PDU2 cut: 40 requests; none answered). The other unit received 18 requests in the PDU1 cut, all 270.0 s after the typed cut, and 271 requests in the PDU2 cut with four gaps of 30 s or more (largest 43.8 s); all were answered. Both `EngineTime` records were in alarm (`READ INVALID` or `COMM INVALID`) for the whole of each cut and had no new value; in A they were in `READ INVALID` for 29 % (PDU1) and 31 % (PDU2) of the time. Interval of new `EngineTime` values in A: p50 4866 ms (PDU1) and 4936 ms (PDU2), p95 10424 ms and 10432 ms (54 values each). Recoveries: PDU1 3.212 s, PDU2 6.364 s. Three earlier attempts are not used: one interrupted by a network failure at the first cut prompt, one stopped by the 120 s silence limit 110 s into the PDU1 cut (no request to PDU2 after the cut), and one started with the 120 s limit and stopped before the cut. The phase tables follow in item 9 |
| T9 | 2026-11-12 | PDU1 outlet 8, `0.0.1` measurement IOC | Pass | One run through `ALSUCL:PDU1:OutletCmd8_` (`longout`, `snmp3`), initial state on: the off SET returned from `caput` in 35.9 ms and the state read as off 10330.9 ms after the put; the restoring on SET returned in 35.6 ms and the state read as on 7181.6 ms after the put; no alarm at either sample; the original state was restored and read again as on, and `private/outlet8.json` was set back to false. Logged as 2026-11-13T02:38:34Z in `work/baseline-direct-20261109-01/outlet_set_time.log`; IOC run record `work/baseline-snmp3-20261110-01/results/snmp3-check-20261113T023804Z/` |

Results tables (item 9), built by `work/baseline-direct-20261109-01/make_tables.py` from the run records, the step 1 result files and the SET logs. The request time of steps 2 and 3 is read at the wire through the relay; that of step 1 is taken by the tool itself. The populations are the 358 objects of step 1 and the 163 legacy signals per unit plus the `EngineTime` record of steps 2 and 3.

Units measured (reported by the owner on 2026-11-12; serial numbers, board numbers and names are not recorded here): PDU1 is an AP8932 with an NMC2 card (hardware revision 05; application and AOS 7.0.8, boot monitor 4.1.0); PDU2 is an AP8932 with an NMC3 card (hardware revision 21; application 2.5.2.5, AOS 2.5.3.2, boot monitor 4.2.9). The two units differ in card generation and firmware, so a difference between them is not attributed to the card alone.

Verdict of each run (the `inputs.json` column compares the recorded SHA-256 with the files on disk):

| Run | Settings | Phases | Verdict | `inputs.json` | Tool SHA-256 | Record directory |
| --- | --- | --- | --- | --- | --- | --- |
| T4 legacy, operations values | 300 s cuts | A, B, D, C, D | Complete | 51 of 51 match | `4e56357c` | `work/baseline-legacy-20261110-01/results/operations-20261112T193800Z/` |
| T3 legacy, module defaults | 600 s cuts | A, B, D, C, D | Complete | 51 of 51 match | `4e56357c` | `work/baseline-legacy-20261110-01/results/defaults-20261112T204054Z/` |
| T8 snmp3 0.0.1 | 300 s cuts, silence limit 700 s | A, B, D, C, D | Complete | 17 of 17 match | `4e56357c` | `work/baseline-snmp3-20261110-01/results/snmp3-run-20261113T004952Z/` |

Step 1, Net-SNMP read directly (358 objects, request time taken by the tool; a phase 1 entry holds 8 or 9 requests, so its p95 equals its maximum and is not listed separately). The step 1 result files carry the repeat counts (phase 0: 30 requests; phases 1 and 2: runs 0 to 4; SET sender: 10 SETs) but not the Net-SNMP version; the installed `snmpget --version` reports 5.9.4.pre2 (read on 2026-11-12), and the owner accepted this separate record of the version on 2026-11-12.

| Unit | Measurement | Requests | p50 (ms) | p95 (ms) | Maximum (ms) |
| --- | --- | --- | --- | --- | --- |
| PDU1 | Phase 0, one object per request | 30 | 18.4 | 253.7 | 416.7 |
| PDU2 | Phase 0, one object per request | 30 | 2.3 | 15.9 | 26.5 |
| PDU1 | Phase 1, 48 objects per request, one request in flight (median of the p50 of 5 repeats, maximum of their maxima) | 40 | 403.0 | - | 1756.9 |
| PDU2 | Phase 1, 48 objects per request, one request in flight (median of the p50 of 5 repeats, maximum of their maxima) | 40 | 21.4 | - | 86.9 |
| PDU2 | Phase 1, 40 objects per request, one request in flight (median of the p50 of 5 repeats, maximum of their maxima) | 45 | 11.5 | - | 52.3 |

Steps 2 and 3, per phase and unit (requests as counted at the wire in the phase window, with the number answered in parentheses; request time over the answered requests; interval between new values of the `EngineTime` record from `camonitor -tsc`, with the number of new values):

| Run | Phase | Unit | Requests (answered) | Request time p50 / p95 / maximum (ms) | New values | Interval p50 / p95 / maximum (ms) |
| --- | --- | --- | --- | --- | --- | --- |
| T4 | A | PDU1 | 1464 (1464) | 36.4 / 587.7 / 1623.8 | 142 | 1889 / 2942 / 4249 |
| T4 | A | PDU2 | 1060 (1060) | 9.4 / 45.1 / 94.6 | 223 | 1212 / 2206 / 3353 |
| T4 | B (PDU1 cut) | PDU1 | 148 (0) | - | 0 | - |
| T4 | B (PDU1 cut) | PDU2 | 148 (148) | 14.6 / 42.0 / 87.7 | 28 | 12090 / 12182 / 16121 |
| T4 | D (PDU1 restored) | PDU1 | 8 (8) | 60.1 / 528.4 / 528.4 | 0 | - |
| T4 | D (PDU1 restored) | PDU2 | 6 (6) | 5.0 / 68.7 / 68.7 | 0 | - |
| T4 | C (PDU2 cut) | PDU1 | 138 (138) | 138.2 / 1060.3 / 1467.2 | 9 | 30205 / 35302 / 35302 |
| T4 | C (PDU2 cut) | PDU2 | 138 (0) | - | 0 | - |
| T4 | D (PDU2 restored) | PDU1 | 4 (3) | 42.4 / 527.3 / 527.3 | 0 | - |
| T4 | D (PDU2 restored) | PDU2 | 4 (3) | 51.4 / 2053.3 / 2053.3 | 0 | - |
| T3 | A | PDU1 | 1002 (1002) | 35.4 / 900.1 / 1789.0 | 150 | 1835 / 3007 / 3511 |
| T3 | A | PDU2 | 1418 (1418) | 5.5 / 36.1 / 122.1 | 204 | 1442 / 2471 / 3327 |
| T3 | B (PDU1 cut) | PDU1 | 60 (0) | - | 0 | - |
| T3 | B (PDU1 cut) | PDU2 | 92 (92) | 9.3 / 31.2 / 48.2 | 11 | 10048 / 120207 / 120207 |
| T3 | D (PDU1 restored) | PDU1 | 2 (2) | 261.3 / 517.8 / 517.8 | 0 | - |
| T3 | D (PDU1 restored) | PDU2 | 6 (6) | 5.1 / 29.7 / 29.7 | 0 | - |
| T3 | C (PDU2 cut) | PDU1 | 20 (20) | 36.5 / 784.0 / 784.0 | 1 | 361702 / 361702 / 361702 |
| T3 | C (PDU2 cut) | PDU2 | 60 (0) | - | 0 | - |
| T3 | D (PDU2 restored) | PDU1 | 0 (0) | - | 0 | - |
| T3 | D (PDU2 restored) | PDU2 | 3 (2) | 10.4 / 19.1 / 19.1 | 0 | - |
| T8 | A | PDU1 | 6895 (6895) | 40.4 / 47.8 / 901.6 | 54 | 4866 / 10424 / 11403 |
| T8 | A | PDU2 | 4498 (4498) | 1.9 / 7.9 / 69.9 | 54 | 4936 / 10432 / 11403 |
| T8 | B (PDU1 cut) | PDU1 | 111 (0) | - | 0 | - |
| T8 | B (PDU1 cut) | PDU2 | 18 (18) | 1.9 / 3.4 / 3.4 | 0 | - |
| T8 | D (PDU1 restored) | PDU1 | 55 (55) | 41.8 / 200.7 / 337.2 | 0 | - |
| T8 | D (PDU1 restored) | PDU2 | 63 (63) | 1.9 / 2.2 / 23.6 | 0 | - |
| T8 | C (PDU2 cut) | PDU1 | 271 (271) | 41.5 / 104.8 / 464.2 | 0 | - |
| T8 | C (PDU2 cut) | PDU2 | 40 (0) | - | 0 | - |
| T8 | D (PDU2 restored) | PDU1 | 73 (73) | 41.0 / 49.2 / 103.2 | 0 | - |
| T8 | D (PDU2 restored) | PDU2 | 19 (19) | 1.9 / 17.3 / 17.3 | 0 | - |

Effect of a cut on the other unit (the cut window runs from the typed cut to the end of the cut phase; the longest silence is the longest time in the window without a request to the other unit):

| Run | Cut unit | Requests to the cut unit (answered) | Requests to the other unit (answered) | Longest silence toward the other unit (s) | New `EngineTime` values of the other unit | `EngineTime` alarm time of the other unit (%) |
| --- | --- | --- | --- | --- | --- | --- |
| T4 | PDU1 | 148 (0) | 148 (148) | 4.1 | 28 | 0 |
| T4 | PDU2 | 138 (0) | 138 (138) | 5.4 | 9 | 0 |
| T3 | PDU1 | 60 (0) | 92 (92) | 60.1 | 11 | 0 |
| T3 | PDU2 | 60 (0) | 20 (20) | 60.6 | 1 | 0 |
| T8 | PDU1 | 111 (0) | 18 (18) | 270.0 | 0 | 100 |
| T8 | PDU2 | 40 (0) | 271 (271) | 43.8 | 0 | 100 |

SET timings (the direct rows give the time of the SET request and the time until the state read as set; the IOC rows give the time the `caput` took to return and the time from the put to the changed device value or state; times in ms):

| Layer | Object and transition | Calls | Call returned | Device changed after | Alarm at the sample |
| --- | --- | --- | --- | --- | --- |
| Net-SNMP direct (T2) | PDU2 `sysLocation`, ten SETs | 10 | p50 732.6, 150.2 to 799.6 | readback matched every SET, not timed | - |
| Net-SNMP direct (T6) | PDU1 outlet 8 off | 3 | 85.9 to 89.1 | 497.8 to 1367.4 | - |
| Net-SNMP direct (T6) | PDU1 outlet 8 on | 3 | 89.5 to 92.6 | 467.2 to 747.2 | - |
| Net-SNMP direct (T6) | PDU1 outlet 8 reboot | 1 | 89.6 | off after 496.9, on again after 5460.8 | - |
| Legacy IOC (T5) | PDU2 `sysLocation`, probe value | 1 | 40.5 | 361.4 | NO_ALARM / NO_ALARM |
| Legacy IOC (T5) | PDU2 `sysLocation`, restore | 1 | 46.9 | 751.4 | INVALID / READ |
| Legacy IOC (T7) | PDU1 outlet 8 off | 1 | 39.5 | 2740.6 | NO_ALARM / NO_ALARM |
| Legacy IOC (T7) | PDU1 outlet 8 on | 1 | 41.4 | 9987.4 | NO_ALARM / NO_ALARM |
| snmp3 0.0.1 IOC (T9) | PDU1 outlet 8 off | 1 | 35.9 | 10330.9 | NO_ALARM / NO_ALARM |
| snmp3 0.0.1 IOC (T9) | PDU1 outlet 8 on | 1 | 35.6 | 7181.6 | NO_ALARM / NO_ALARM |

Check of the Passive-to-2-second assumption against the wire of step 2 (phase A of the two legacy runs; requests grouped into bursts separated by more than 0.5 s): T4: the requests come in bursts that start every 1.29 s on PDU1 and 1.07 s on PDU2 (p50), 4.9 and 3.5 requests per second, and the Passive `EngineTime` record gets a new value every 1.89 s and 1.21 s (p50); T3: the requests come in bursts that start every 0.95 s on PDU1 and 1.06 s on PDU2 (p50), 3.3 and 4.7 requests per second, and the Passive `EngineTime` record gets a new value every 1.83 s and 1.44 s (p50). The legacy module therefore reads its Passive records every 1.2 to 1.9 s, not every 2.0 s as `PassivePollMSec` suggests (the bursts start every 0.95 to 1.29 s), so the 2 s assumption holds only approximately and the `2 second` scan of the measurement IOC reads the equivalent records slightly less often than the legacy module.

Preparation observed on 2026-11-10 (no device contacted, no `iocInit`): the legacy IOC exported from the application repository branch `refactor/snmp-db-processing`, built against the distribution Base and linked to `libdevSnmp.so` of `snmp-1.1.0.4ja` and the system `libnetsnmp.so.40`, was started with the planned loader switches and its loaded records listed with `dbl`. Each unit loads 255 records: 148 `longin`, 10 `ai` and 5 `stringin` use the SNMP device support (163 inputs), 27 `bo` use `Soft Channel`, and no output-type record uses the SNMP device support. Before the change to the export, the load template carried one record with an SNMP output link (the master control command), which is why it is removed from the exported copy; the removal is 23 lines of the template and is saved with the results.

Preparation of step 3 observed on 2026-11-10 (no device contacted, no `iocInit`): the tag `0.0.1` of this repository and the application IOC of the application repository commit `3314b1e` were exported with `git archive` and built against the same distribution Base as the legacy IOC, so both steps run on one Base build and the system Net-SNMP 5.9.4. The application snmp3 IOC groups its inputs into polling tiers and group counters: 366 bindings per unit and 396 inputs per unit, of which 133 objects per unit have the same OID as a legacy input; 30 legacy inputs (24 outlet control command values, 5 identity strings of the older MIB, the master control switch value) have no binding in it. Reducing that IOC to the legacy objects would require changing its generator, so it is not used for the baseline. By owner decision of 2026-11-10, step 3 runs a measurement IOC built in this milestone: one snmp3 input per legacy SNMP input, with the same record name and the same OID (163 per unit, 326 in all). Under `work/baseline-snmp3-20261110-01/`, `measure/gen_measure.py` generates `measure/measure.db` and `private/configuration-measure.json` from the loaded legacy record list, the startup script is `apcpdu-snmp3/iocBoot/ioctestlab-ap8932/st.measure`, and the load check output is `measure/check.out`. A legacy record scanned every 10 seconds keeps that scan; a legacy `Passive` record, which the legacy driver polls every `PassivePollMSec` (2000 ms), gets `SCAN` `2 second`; a legacy `ai` conversion is not applied, so values are read as integers. The load check without `iocInit` shows 329 records, all with the snmp3 device support and one of them an output record: the 326 inputs, `longin` (316) or `lsi` (10), with the legacy record names, one `EngineTime` record per unit of type `longin` on `snmpEngineTime` with `SCAN` `2 second` for the interval measurement, and one `longout` named `OutletCmd8_` on the outlet 8 command object of PDU1 through a `set` binding. The configuration uses `timeoutMs` 2000 and `retries` 1 as the laboratory IOC of step 2. The two steps then read the same signals; the polling tiers of the application IOC are not part of the baseline. The Passive-to-2-second equivalence is an assumption to be checked against the request interval observed at the wire in step 2.

Preparation of the outlet 8 write observed on 2026-11-10: `work/baseline-direct-20261109-01/outlet_probe.c` is built to `bin/outlet_probe` and run through `outlet_probe.py`, which passes the write argument as yes for a read-only run (`CYCLES 0`) and otherwise only when `private/outlet8.json` holds `{"write": true}`. Run against the repository test agent `snmp3NativeAgent`, with the object identifiers of the program replaced at build time by a writable object of the agent (the agent registers device identifiers read only), it completed three cycles and restored the original state, ignored a reboot request from an outlet that starts off, refused to write from an unknown initial state, and after a reboot that never settled reported failure and restored the original state. Refusals (another label, no write flag, out-of-range arguments) sent no datagram, counted with a local UDP listener. The reboot of a device that goes off and on is not covered by this agent. A read-only run on PDU1 returned outlet 8 initial state on and a reboot duration of 5 s; no SET was sent.

Preparation of the outlet 8 records observed on 2026-11-10 (no device contacted, no `iocInit`): the legacy copy loads `db/pdu_outlet_write.template` with `CHAN=8` for PDU1 in `iocBoot/iocalsucl-pdus/st.check8` under `work/baseline-legacy-20261110-01/apcpdu-legacy/`, and the load check in `work/baseline-legacy-20261110-01/check8.out` lists 515 records, the 510 of the unchanged export and the 5 of the template, with exactly one SNMP output-type record, the `longout` `OutletCmd8_` of PDU1 on the outlet 8 command object. The snmp3 measurement IOC gets its `longout` from `gen_measure.py`, and `measure/check.out` under `work/baseline-snmp3-20261110-01/` lists 329 records with one output record, the same `OutletCmd8_`. The first write run of `outlet_probe` on outlet 8 of PDU1 on 2026-11-10 was one off and on cycle without a reboot: the initial state on was read again at the end, the off SET took 90.7 ms and the state read as off after 865.7 ms, the on SET took 87.2 ms and the state read as on after 1324.5 ms.

Observation of the legacy read formats on 2026-11-10: the installed legacy module was started with `iocInit` over SNMPv3 against the repository test agent `snmp3NativeAgent`, with test credentials and a test object of the agent in place of a unit object, under `work/baseline-legacy-20261110-01/formatcheck/`, where `run_format_check.bash` starts both, runs the checks and writes `results.txt`. An `INTEGER` input and a `Gauge32` input (value 4294967295) read without alarm, the integer output format `( 40 i` and the string output format `( 40 s` changed the agent objects to the put values (7 and `hello`), and a `Timeticks` object left the value 0 with a read alarm for the `longin` and for the `ai` record under every declared type (`Timeticks`, `TimeTicks`, `Gauge32`, `INTEGER`, `Counter32`, `Unsigned32`). The legacy module therefore cannot read `sysUpTime`. `snmpEngineTime` (`1.3.6.1.6.3.10.2.1.3.0`, `INTEGER` seconds) answers on both units and advances between reads (PDU1 3541906 and 3541908 s, PDU2 3451181 and 3451184 s, in `work/baseline-direct-20261109-01/engine-time.txt`), so both measurement IOCs use it as the freshness record and the stop rule reads it. The legacy read of `snmpEngineTime` itself ran against both units on 2026-11-11 (the short check of item 5, below).

Preparation of the legacy freshness and write records observed on 2026-11-10 (no device contacted, no `iocInit`): `measure-engine.db` (`EngineTime` on both units) and `measure-location.db` (`sysLocation_` `stringout` on the unit without load, record prefix `PDU106`) under `work/baseline-legacy-20261110-01/` are loaded by `st.check9` next to the outlet 8 records, and `check9.out` lists 518 records with exactly two SNMP output-type records, `OutletCmd8_` of PDU1 and `sysLocation_` of the unit without load. The snmp3 measurement IOC loads its `EngineTime` records and lists 329 records in all.

Preparation of the run tools observed from 2026-11-10 to 2026-11-11 (no unit written; the units were read only for `snmpEngineTime` and `sysUpTime`). The tools run against two repository test agents standing for the units, with test credentials. The tests are in `work/baseline-direct-20261109-01/test-runner/`, run from that directory with `python3 -I`: `test_phase_runner.py <scenario>` (the scenarios are listed in its header), `credfail_test.py`, `savefail_test.py`, `doublesignal_test.py`, `mutation_check.py` (the mutation table with the assertion of each row; `mutation_check.py M1 B1` runs rows by id), `doc_command_check.bash`, `doc_command_check_snmp3.bash` and `relay_overhead.py`. Results on the final bytes of the tool (SHA-256 beginning `4e56357c`), with the exit code; each run's record is `run-<scenario>-<time>/` in that directory, and the runs of the final bytes are those whose `inputs.json` lists that hash for `phase_runner.py`:

| Scenario | Outcome | Exit |
| --- | --- | --- |
| `full` | Complete run, phases A, B, D, C, D; recoveries 3.48 s and 3.93 s; update intervals about 1000 ms; interval count 0 on the cut unit; every relayed request answered | 0 |
| `check` | Both records advancing | 0 |
| `nocut` | `cut done` typed without any cut: `complete: false`, both cut phases invalid, warning during each cut | 4 |
| `late`, `slowrec` | Unit answers 2 s and 12 s after the typed restore, silence limit 10 s shorter than the cut: complete runs, recoveries 13.5 s and 12.9 s in `slowrec` | 0 |
| `decrease`, `stop`, `silence`, `term`, `int` | Stop with its reason and a written `run.json`; a phase ended early is marked so, not judged by its replies | 3 |
| `relaydeath`, `relaycut` | Relay of PDU1 killed during phase A or instead of a cut: stop `relay of PDU1 exited` | 3 |
| `doublesignal` | Second signal while the tool stops an IOC that ignores SIGTERM is ignored; `run.json` written (also for an interrupted `--check-only`) | 3 |
| `credfail` | Credential directory not removable: processes stopped, `run.json` written, directory printed | 5 |
| `savefail` | `run.json` not writable: the error, no `run.json`, every process stopped | 1 |

Thirteen mutations of scratch copies, each aimed at one check of the tool, each failed the assertion named for it before the run, while the unchanged copy satisfied it in the same scenario; the 14 baseline rows and 13 mutation rows are in `test-runner/mutation-result.txt`. The exit code 4, the `WARNING` line and the contents of `inputs.json` beyond the relay script have no mutation row.

- The tool writes `inputs.json`, checks each phase and writes `run.json` on a termination signal. The interval script gives 1000.001 ms as the median interval of the test output.
- The startup scripts `st.defaults`, `st.operations` and `st.measure-run`, generated by `make_run_scripts.py`, reach `iocInit` under the tool with their traffic passing the relays; the snmp3 script states loopback isolation of Channel Access and PVA.
- The timers refuse a missing flag, a record name outside the outlet 8 or `sysLocation` pattern and a repeat count above 5 without sending a datagram; against the legacy format-check IOC and the test agent they measured four transitions of 50 to 76 ms (outlet 8) and three of 66 to 71 ms (`sysLocation`), including the 40 ms start of `caput`, and restored the original value (`work/baseline-direct-20261109-01/test-outlet/set_time.log` and `loc_time.log`).
- The credential file, tested with the real tool, the installed legacy module and the test agents, was created with mode 600 in a mode-700 tmpfs directory and removed 0.5 s later at `iocInit`; both units read an integer object through the relays without an alarm (26 paired requests on each relay), and no directory remained after the run, after an IOC command that fails to start, or after termination while the file existed. The test agent does not serve `snmpEngineTime`, so an integer object stood in.
- The item 8 commands, run as written with the test agents, wrote `inputs.json` (51 files including `libdevSnmp.so` for the legacy command; 17 including `snmp3Worker` and `libsnmp3.so` for the snmp3 command, whose run configuration has 329 bindings and loopback endpoints only) and ended with exit code 1, a failed short check, because the test agent does not serve `snmpEngineTime`.
- The read-only checks of step 3 on the units (`work/baseline-snmp3-20261110-01/results/snmp3-check-*`): both units answered every request (2765 of 2765 on PDU1 and 1721 of 1721 on PDU2 in the 120 s check), the `EngineTime` records advanced, and in the 120 s check both records were in `READ INVALID` at the same moments for about 35 % of the 116 s observed.
- The short check of item 5 ran on the units on 2026-11-11 (`--check-only` with `st.operations`, with the tool as it was before `inputs.json` and the phase checks; results in `work/baseline-legacy-20261110-01/results/check-operations-1/`): both `EngineTime` records read without an alarm and advanced (10 values on PDU1 and 13 on PDU2 in 20 s), the credential file was removed 0.5 s after its creation, and 97 of 98 requests on PDU1 and 74 of 74 on PDU2 were answered; the open request is the last line of the relay log.

##### Closure Evidence

- Completion Criteria checked on 2026-11-12 against the Verification Results: step 1 files and T1, T2, T6; step 2 run files and T3, T4, T5, T7 with the loaded record list showing one output record on PDU1; the stall of the module on a cut unit measured at 60.1 s and 60.6 s (T3); the tables of item 9; T3, T4 and T8 each a complete run with every `inputs.json` matching the files on disk; the Passive-to-2-second check; T7 and T9 with the original state of outlet 8 restored. The owner accepted the record of the Net-SNMP version and asked for the two units' generation and firmware to be recorded (2026-11-12).
- Landing: the results and tables are in commits 7eab1ab to 89842da of `docs/milestone-1.0.0.md`, pushed to `origin/master`; after the push of 89842da, `git rev-parse HEAD origin/master` printed the same commit (observed 2026-11-12). The commit that carries this closure edit is the next commit of the file in `git log`.
- Unproven and left listed: exit code 4, the `WARNING` line and the contents of `inputs.json` beyond the relay script have no mutation row; termination by SIGKILL was not exercised.
- Issue #11: under the owner's Issue authority of 2026-11-12 its body gained a Result section, a closing comment was posted and the issue was closed as completed; `gh issue view 11` read back state CLOSED, reason COMPLETED, at 2026-11-13T03:03Z.

##### GitHub Projection

Title: Measure the baseline on both laboratory units
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: closed (completed)
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-13T03:03Z; issue updatedAt 2026-11-13T03:03:28Z; title, label, assignee jeonghanlee and milestone unchanged; body carries the Result section. The milestone, renamed 0.1.0, was read at 2026-11-20T17:24Z.

#### M3 - Two-device isolation measurement on the current product

Origin: 0.1.0 / M2
Identity History: M2 -> M3 (baseline row inserted before it, 2026-11-10)
GitHub Issue: #3 - https://github.com/jeonghanlee/snmp3/issues/3
Status: Complete

##### Summary

Guarantee A states that one blocked, slow or absent address changes neither the IOC thread nor another address. The qualification record of `0.0.1` holds loss, late-response and healthy-address observations on fixtures; no run with two physical units exists. This unit measures, on the laboratory IOC with the NMC2 and the NMC3 unit, the record cadence of one unit while the other is disconnected and while it is reconnected, with the existing tools. The result is the reference for M11 and for comparison with the legacy observation of problem 2.

##### Scope

- One IOC, both units, the product as it stands when M3 runs, the monitored record population of the laboratory loaders.
- Three phases of at least 300 s each: both units up, NMC2 disconnected, NMC3 disconnected.
- Record per phase: processing interval and value-change interval of one record per unit, worker containment and relaunch counts, and request outcomes.

Out of scope: performance criteria (M13), a product change, a new tool before an existing tool is shown insufficient (D4).

##### Completion Criteria

- For each phase the healthy unit's processing interval median and 95th percentile are recorded and the ratio to the both-up phase is at most 1.1, or the deviation is recorded with its cause.
- The disconnected unit's records show the configured alarm with its message within one deadline of the disconnection.
- The healthy unit's results are tabulated next to the step 2 and step 3 results of M2 for the same phases.

##### Dependencies And Decisions

- G1 complete (2026-11-13); status restored to Not started.
- D4 selects the tools.
- M2 provides the reference values of the legacy module, of Net-SNMP read directly and of `0.0.1` on its measurement IOC (steps 1 to 3); M3 compares its phases with the results of steps 2 and 3.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Select the record per unit and the capture method from `docs/snmp-performance/module-database-procedure.md`.
2. Run the three phases; disconnect by removing the unit's network link, not by stopping the IOC.
3. Record intervals, outcomes and worker counts per phase under `work/` and summarize here. Put the summary in a table next to the step 2 and step 3 results of M2 for the same phases.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Device cadence | Three 300 s phases with the existing capture tools on the laboratory IOC | Laboratory IOC, both units, the product as it stands when M3 runs | Healthy unit ratio at most 1.1 in each phase |
| T2 | Alarm on loss | `camonitor` of the disconnected unit's records during the phase | Laboratory IOC | Alarm with message within one deadline |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Laboratory IOC, both units | Pending | none |
| T2 | Not run | Laboratory IOC | Pending | none |

##### Closure Evidence

- Retired by the owner's decision of 2026-11-13 (D13). Waived checks: T1 (three 300 s phases on the laboratory IOC, ratio of the healthy unit's interval at most 1.1) and T2 (alarm on loss observed on the laboratory IOC); neither was run.
- What replaces them: the baseline run of the snmp3 `0.0.1` measurement IOC (the T8 run of the baseline measurement) shows the records of both units in `COMM INVALID` about 1.2 s after the PDU1 cut and no new value of either unit for the rest of the cut, and no request to the healthy unit for 270.0 s in the PDU1 cut, so the ratio criterion is not met on `0.0.1` and the alarm of the disconnected unit appeared within 1.2 s. These values are the reference for the reply-driven processing work and for the release acceptance, which keeps the three phases and the criteria of this row; the laboratory IOC population has no measurement on the product before those changes.
- Issue #3: under the owner's Issue authority of 2026-11-13 its body gained a Result section and a rewritten first paragraph, a closing comment was posted and the issue was closed as completed; `gh issue view 3` read back state CLOSED, reason COMPLETED, at 2026-11-13T18:14Z.

##### GitHub Projection

Title: Measure one unit while the other unit is disconnected
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: closed (completed)
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-13T18:14Z; issue updatedAt 2026-11-13T18:14:55Z; title, label, assignee jeonghanlee and milestone unchanged; body carries the Result section. The milestone, renamed 0.1.0, was read at 2026-11-20T17:24Z.

#### M4 - Request sizing with advertised message size and tooBig split

Origin: 0.1.0 / M3
Identity History: M3 -> M4 (baseline row inserted before it, 2026-11-10)
GitHub Issue: #4 - https://github.com/jeonghanlee/snmp3/issues/4
Status: Complete

##### Summary

Problem 1 and cause B. In the product as it stands (code read on 2026-11-14) `maxVarbinds` is a fixed per-profile value, the worker session sets no `rcvMsgMaxSize`, a reply with an error status ends every value of its request as a `ProtocolFailure` with an empty record message, and the scheduler builds the next request with the same number of values, so a request the unit rejects is sent again unchanged. The library advertises 65507 when nothing is set, the configured value from 484 to 65507 otherwise, refuses a session below 484 and caps a larger value at 65507 (observed on the wire with the fixture agent, Net-SNMP 5.9.4, `work/tmp/m4-verify/advertised.txt`). This unit advertises a configured size, halves the batch of an address when the unit rejects a request, whether the rejection can be read or not, and reports the cause as the record message.

Diagnosis of both laboratory units on 2026-11-14, read only, with a single-request tool, the baseline relay and the library debug output (`work/tmp/m4-diagnose/`): the limit is the size of the reply, not the number of values. Both cards answer a reply of 1341 bytes on the wire (measured three times on each) and reject, three times of three on each, the request whose reply would be 1342 bytes; that size is calculated from the replies of the single objects, and the same calculation gave 1341 for the request measured at 1341 (`wire-limit2.txt`, `wire-limit3.txt`); 61 short values pass, and the 358-object set passes with 51 or 50 values depending on the order. A rejection is always a 118-byte tooBig reply with an empty binding list. A share of these rejections cannot be decrypted: the card encrypts with a time one second earlier than the engine time it writes in the header, and every captured unreadable message (3 of NMC2, 3 of NMC3) decrypts to the same tooBig reply with that earlier time. The library drops such a message, counts it in `snmpInASNParseErrs`, and the request ends as a timeout. Observed shares: NMC2 10 of 24 and 3 of 8, NMC3 3 of 150; the NMC2 card takes 0.3 to 0.5 s per reply and the NMC3 card about 0.02 s. No reply within the limit was unreadable in about 70 reads. Advertising a size is honored by both cards and does not change the unreadable share. Every statement of this detail about the units rests on these observations; earlier records of other units are not used.

##### Scope

- Profile field `maxMessageSize` (default 1472, range 484 to 65507) set on the worker session.
- On `ProtocolFailure` with status tooBig, the scheduler halves the batch of that address for the retry, rounded down (61, 30, 15, 7, 3, 1), down to one varbind, and keeps the reduced batch until the worker restarts.
- Alarm message `tooBig` on the records of a batch that reaches the floor.
- A timeout is classified by the library count of unparsable replies, read by the worker before and after the request: raised means a rejection arrived that could not be read, which halves the batch like a tooBig reply; unchanged means no reply from the unit, which leaves the batch as it is. Each case has its own record message. The count rises for an unparsable reply on an SNMPv3 session; on SNMPv2c it was observed not to rise, so such a reply is not told apart from no reply; SNMPv1 was not run.
- Documentation of the field and the behavior in `snmp-rewrite-config.md`, `snmp-record-behavior.md` and `snmp-native-reference.md`.

Out of scope: GETBULK (M8), learning the agent limit across restarts, and changes to other error statuses.

Limits stated in the documentation of the field, with no work attached: an SNMPv1 or SNMPv2c message has no size field, so the setting has an effect on SNMPv3 sessions only; a request larger than `maxMessageSize` gets no reply at all, not even a tooBig, so the size must exceed the request of `maxVarbinds` values (observed 2026-11-14 with the fixture agent, `work/tmp/m4-verify/boundary.txt`).

##### Completion Criteria

- With `maxVarbinds=61` and the bindings of the measurement IOC (164 read bindings per unit; a request of their first 61 is rejected by both units and one of 30 or 32 is answered with 809 to 856 bytes, `work/tmp/m4-diagnose/wire-ioc-bindings.txt`) the records of both units fill without manual tuning, no request times out once the batch has settled, and the split count per address (cumulative since the IOC started) is visible in `snmp3RuntimeReport`.
- The fixture agent's tooBig cell produces the split and, at the floor, the `tooBig` message on the record; another error status of the fixture agent changes neither the batch limit nor the message.
- A timed-out request with a raised count of unparsable replies halves the batch like a tooBig reply; a timed-out request without it leaves the batch unchanged; the record message tells tooBig, an unreadable rejection and no reply apart.
- For an SNMPv3 profile the advertised size seen on the wire equals the configured `maxMessageSize`.
- The NMC3 unit's behavior is unchanged at `maxVarbinds=50`: its split count stays 0 and no record shows a `tooBig` message; the interval between new values of its `snmpEngineTime` record is recorded next to the T8 figures of M2, with no threshold.
- The checks were seen failing on the unchanged code and on each mutation of the table in the Test Plan, for the intended assertion.
- The 41 cells of the ordinary matrix stage on the unchanged tree keep their name and status on the changed tree (40 PASS and 1 NOT APPLICABLE, `tsan`, as accepted for M1 in D15), and the cells that M4 adds are PASS.

##### Dependencies And Decisions

- G1 complete (2026-11-13); status restored to Not started.
- D16 fixes the rounding, the NMC3 comparison, the meaning of the split count, the wire check of the advertised size, and the route and expected result of T3.
- T3 needs an IOC built against the new module: the measurement IOC of the baseline (D12) rebuilt with the two startup lines swapped. The swap in the application repository stays the owner's question recorded under M1.
- D17 adds the timeout as a signal and fixes how it is classified, from the diagnosis recorded in the Summary.
- D19 fixes the T1 harness: bash starts and stops the processes, Perl reads the records and judges, and it joins the matrix as a new cell; the existing cells stay as they are.
- D20 fixes where the three record messages are set: on every request that fails for that reason.
- D21 accepts the other differences listed below and leaves difference 7 as it is.
- Differences between the accepted plan and the work as run, recorded 2026-11-14 and accepted by D20 and D21; the plan text is unchanged:
  1. Order: the T2 cells `unreadable-halves`, `no-reply-keeps` and `split-count` and the whole of T1 were written after the product code. T1 was then run on the unchanged code with only the test files added, and mutations V11 (an unreadable rejection does not halve) and V12 (the split is not counted) were added to the table to prove the three cells.
  2. Message (D20): the plan sets the `tooBig` message on the records of a batch that reaches the floor. The code sets it on the records of every request that the unit rejects with tooBig, so the records of a larger rejected request show it for one round as well; `unreadable rejection` and `no reply` are set the same way.
  3. Product fix outside the list of the plan, found by T1: Base keeps `NAMSG` when it equals `AMSG`, so a record that failed twice with the same message kept the message after its request succeeded. A completion without a message now clears `NAMSG` first (`Request.cpp`).
  4. T3: the bindings of the measurement IOC carry no group and its requests hold one value, so at `maxVarbinds` 61 no request is rejected and the split cannot show. The split on the units was observed with 61 integer bindings of each unit in one group through the production `snmp3Ioc`, read only. The runtime report gives a new line `snmp3 batch:` after the queue line, because a check of `test_records.py` fixes the end of the `snmp3 queue:` line.
  5. Test helper: `tests/rewrite/helpers/ipc_fault.py` walks the profile of the Bootstrap frame by fixed offsets and was adjusted by the 4 bytes of `maxMessageSize`.
  6. Wire check (c): the engine discovery request of the Net-SNMP library carries 65507 whatever the session sets; the check covers the requests that ask for objects.
  7. Observed and not acted on: two endpoints with the same host address and different ports share one address in the scheduler, and so one batch limit (seen when both units were reached through loopback relays).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-14, accepted by the owner after the second-person passes of this detail were closed
Implementation Authorization: 2026-11-14, by the owner: items 1 to 6 of the accepted plan, that is edits and test runs in this repository and the read-only run against the two units in item 6; every commit, push, tag and issue action needs its own authority
Superseded Plan Artifacts: the plan accepted on 2026-11-14 under D16, revised by D17 after the diagnosis of both units; its item 1 is partly done (the proxy records the advertised size, and the T2 cells for the tooBig rule were seen failing on the unchanged code, `work/m4-evidence/t2-unchanged.txt`)

1. Write the checks before the code: make the fault proxy of the tests record the `msgMaxSize` of an SNMPv3 request (`header[1]` of the message header, which it parses but does not keep), write T1 and T2 and the table of mutations from D16 and D17, rehearse (d) on the worker path, run them on the unchanged code and record the failing output, and start the mutation series only after the changed tree passes every check.
2. Add `maxMessageSize` to the configuration schema and the worker open path (`rcvMsgMaxSize`).
3. Add the per-address batch reduction in the scheduler on tooBig and on a timeout that the worker reports with a raised count of unparsable replies (`snmp_get_statistic(STAT_SNMPINASNPARSEERRS)`, read before and after the request), and expose the split count in `snmp3RuntimeReport`.
4. Add the three record messages (tooBig, unreadable rejection, no reply) in the request completion, and document the field and its limits.
5. Run T1 and T2 until they pass, then each mutation of the table on a scratch copy against the same Base as the unchanged run.
6. Build the measurement IOC of the baseline against the new module with the two startup lines swapped, run both units with `maxVarbinds=61` (NMC3 with 50) and record the results with T4.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | IOC | A new matrix cell in bash and Perl (D19), with the real IOC, worker and fixture agent behind the fault proxy, in place of `NativeTest`, which includes only `Config.h`, `Capabilities.h` and `Worker.h` and cannot observe the split or the record message. (a) The agent cell that always answers tooBig, on one SNMPv2c and one SNMPv3 profile: the batch limit goes 8, 4, 2, 1 and only that record shows `tooBig`, the others fill. (b) No tooBig, and the agent cell that answers another error status: the batch limit does not change and no `tooBig` message shows. (c) SNMPv3 profile: the advertised size on the wire equals the configured one. (d) SNMPv3 profile with the engine ID set, so that the worker skips the engine discovery at session open: the proxy cuts the last byte of the reply, which the library cannot parse (observed: timeout and the count raised by one on SNMPv3, timeout and no count on SNMPv2c, `work/tmp/m4-verify/malformed.txt`), so the request times out with the count of unparsable replies raised: the batch halves and the records show the message of an unreadable rejection. (e) SNMPv2c profile: the proxy drops every reply (on SNMPv3 the engine discovery fails first, which is not a request timeout): the batch does not change and the records show the message of no reply | Linux host, ordinary product | Expected values from D16, not from the implementation; evidence is the fault proxy record (request length, advertised size, error status of the reply) |
| T2 | Scheduler | `SchedulerTest` cases: the halving rule of D16 (61, 30, 15, 7, 3, 1), the minimum of 1, independence of addresses, reset when the worker restarts, no change on other error statuses, the split counter | Linux host | Behavior as specified in D16 |
| T3 | Device | Both units with the bindings of the measurement IOC at `maxVarbinds=61`, then NMC3 at 50, through the measurement IOC rebuilt against the new module | Measurement IOC, both units | At 61 the records of both units fill with no alarm once the splits settle, and no request times out after that; at 50 NMC3 keeps a split count of 0 and shows no `tooBig` message, and its `snmpEngineTime` interval is recorded next to the T8 figures; the split count shows in `snmp3RuntimeReport`; times in UTC |
| T4 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` on the unchanged and the changed tree against the same Base | Linux host | The 41 cells of the unchanged tree keep their name and status (40 PASS and 1 NOT APPLICABLE, `tsan`), and the cells that M4 adds are PASS |

The mutations below are applied one at a time to scratch copies of the changed tree; the exact old and new text of each is written when the code exists, the failing assertion of each is fixed before the series, and the series starts only when the changed tree passes T1 and T2:

- V1: the session no longer sets `rcvMsgMaxSize`; expected failing assertion: T1 (c).
- V2: a tooBig reply leaves the batch limit unchanged; expected failing assertion: T2 halving rule, and T1 (a) within its bounded wait.
- V3: the halving rounds up; expected failing assertion: T2 halving rule.
- V4: the minimum of 1 is removed; expected failing assertion: T2 minimum.
- V5: the reset when the worker restarts is removed; expected failing assertion: T2 reset.
- V6: the batch limit applies to every address; expected failing assertion: T2 independence of addresses.
- V7: every error status is taken as tooBig; expected failing assertion: T1 (b).
- V8: the `tooBig` message is not set at the floor; expected failing assertion: T1 (a).
- V9: the count of unparsable replies is ignored, so a rejection that could not be read is taken as no reply; expected failing assertion: T1 (d).
- V10: a timeout with no reply halves the batch; expected failing assertion: T1 (e).

Not covered and listed as unproven: SNMPv1 sessions, the default 1472 and the range 484 to 65507 of `maxMessageSize`, a unit whose rejection differs from the two units measured on 2026-11-14, and the production worker log, which is redirected to `/dev/null`.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-14T21:36Z to 2026-11-14T21:45Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The matrix cell `request-sizing` (`tests/rewrite/test_request_sizing.bash` with `request_sizing.pl`) passes its 217 checks in 6 cases, each with its own IOC: tooBig on SNMPv2c and on SNMPv3 (limit 4, 2, 1, 1 and split count 1, 2, 3, 3 over four rounds of an 8-member group; all 8 records show `tooBig` after the first round and only the eighth after the fourth), another error status and plain answers (limit 0, count 0, no `tooBig`), an unreadable reply on SNMPv3 with the engine ID set (limit 4, count 1, message `unreadable rejection`, proxy mutation observed), and dropped replies on SNMPv2c (limit 0, count 0, message `no reply`, drops observed). For (c) every SNMPv3 request for objects carries 2000, the configured value; the engine discovery request of the library carries 65507 and no object. On the unchanged code with only the new test files (2026-11-14T21:36Z) the cell exits 2: five cases fail on the limit, the count and the messages, and the SNMPv3 tooBig case cannot be judged because the loader rejects `maxMessageSize`. Mutations V1, V2, V4, V7, V8, V9, V10, V11 and V12 fail the predicted checks. Evidence: `work/matrix-m4-changed-2/o-request-sizing/`, `work/m4-evidence/t1-unchanged.log`, `work/tmp/m4-mutation/results/`, `work/m4-evidence/mutation-table.json`, `work/m4-evidence/sources.sha256` |
| T2 | 2026-11-14T21:26Z to 2026-11-14T21:36Z | Same as T1 | Pass | The seven cells of `snmp3SchedulerTest` pass on the changed tree (`toobig-halving` with 61, 30, 15, 7, 3, 1, 1; `toobig-per-address`; `toobig-reset`; `toobig-other-status`; `unreadable-halves`; `no-reply-keeps`; `split-count`), and the whole suite passes inside the matrix. On the unchanged code `toobig-halving`, `toobig-per-address` and `toobig-reset` fail on the first expected size (2026-11-14T18:55Z). Mutations V2 to V7 and V10 to V12 fail the predicted cells with the predicted sizes (V3: 31 for 30; V4: 61 for 1; V5: 4 for 8 after the restart; V6: peer 4 for 8). Evidence: `work/m4-evidence/t2-unchanged.txt`, `work/tmp/m4-mutation/results/*/t2-rerun.txt` |
| T3 | 2026-11-14T21:46Z to 2026-11-14T22:02Z | Both units, read only (GET requests; no write); measurement IOC rebuilt against the changed module with the two startup lines swapped, and the production `snmp3Ioc` of the changed tree for the grouped runs | Pass with a changed method (difference 4) | Measurement IOC, 180 s each at `maxVarbinds` 61, 120 and 50: split count 0 and limit 0 on both addresses in all 19 reports of each run, all 328 read records without alarm from the second sample on, no `tooBig` message. A relay on the wire at 120 shows why: the bindings carry no group, so a request holds one value (in 120 s 2778 of 2780 requests to the NMC2 unit and 1795 of 1796 to the NMC3 unit are 140 bytes or less; the others are 160 bytes, and the largest reply is 162 bytes), and `maxVarbinds` has no effect on this IOC. With 61 integer bindings of each unit in one group (6 runs, 3 rounds each): the first request is rejected every time, on the NMC2 unit 4 times as `unreadable rejection` after the 4 s of the two timeouts and 2 times as `tooBig`, on the NMC3 unit 6 times as `tooBig`; the limit of that address becomes 30 with split count 1, the other address is untouched, and in rounds 2 and 3 all 61 records fill without alarm in every run. These 6 runs had no relay and give no sizes. Sizes come from one more run of 4 rounds through loopback relays (`group-61`), in which both units share one address and so one limit: the NMC2 unit got one request of 1460 bytes and answered with 117 bytes (`tooBig`), then per round requests of 778, 787 and 140 bytes answered with 809, 817 and 141 bytes; the NMC3 unit, already under the limit of 30, got no request of 61 values and per round requests of 778, 787 and 140 bytes answered with 808, 817 and 141 bytes. With 50 in one group (1 run): no rejection, limit 0 and count 0 on both units. Interval between new values of the `snmpEngineTime` record at 50: NMC3 unit p50 2000, p95 2191, max 2279 ms (90 intervals); NMC2 unit p50 5847, p95 8700, max 9433 ms (33 intervals); no threshold. Evidence: `work/m4-t3/runs/` |
| T4 | 2026-11-14T21:36Z to 2026-11-14T21:45Z | Same as T1 | Pass | `run_matrix.py --stages environment,ordinary` on the changed tree: 41 PASS and `tsan` NOT APPLICABLE; the 41 cells of the M1 run on the same Base (`work/matrix-m1-changed-base150/cells.tsv`, the product code of commit 746a498) keep name and status, and the added cell `request-sizing` is PASS. A first run before the helper fix of difference 5 had `qualification` FAIL (`work/matrix-m4-changed-1/`). Evidence: `work/matrix-m4-changed-2/cells.tsv` |

##### Closure Evidence

- Completion Criteria checked on 2026-11-14 against the Verification Results: the split and the `tooBig` message with the fixture agent and no change on another error status (T1, T2), the two kinds of timeout told apart with their effect on the batch and their messages (T1, T2), the advertised size on the wire for the requests that ask for objects (T1, difference 6), the checks seen failing on the unchanged code and on each of V1 to V12, and the ordinary stage with the same 41 cells and the added cell (T4). On the units the records fill at `maxVarbinds=61` and the split count shows in the report; the split itself was observed with a group of 61 values and not with the ungrouped bindings of the measurement IOC, and the NMC3 unit at 50 keeps a split count of 0 with no `tooBig` message (T3, difference 4). The differences from the plan are accepted by D20 and D21.
- Landing: the change is commit `1a0ff9b4426967189df68466f134728a5dfa5a9f`, the register record of the plan, decisions and results is commit `62cc494729df97009c3e205e6071280e54112509`, and the `CHANGELOG.md` entry `0.0.3` is commit `d2919b6749bbdce36e5d2ab336095c071ccfb223`; all three were pushed to `origin/master`. After `git fetch`, `git rev-parse HEAD origin/master` printed `d2919b6` twice and `git diff --name-only 746a498 origin/master` listed the 26 paths of the three commits (observed 2026-11-15T01:04Z).
- Tag: the annotated tag `0.0.3` (object `4601368588689c6adfb7ea6e3bb9fc53fb4dff9c`) names `d2919b6`, the commit that holds the `CHANGELOG.md` entry, created and pushed under the owner's tag authority of 2026-11-14. Recheck with `git ls-remote --tags origin refs/tags/0.0.3 'refs/tags/0.0.3^{}'`, which printed that object and the peeled commit at 2026-11-15T01:04Z.
- Issue #4: under the owner's Issue authority of 2026-11-14 its body was rewritten to the final behavior with the three acceptance items checked and the known limits, a closing comment was posted and the issue was closed as completed. Recheck with `gh issue view 4 --json state,stateReason,closedAt`, which printed CLOSED, COMPLETED and 2026-11-15T00:46:22Z at 2026-11-15T00:46Z.
- The `CHANGELOG.md` entry was committed without a second-person pass, by the owner's decision of 2026-11-14.
- Unproven and left listed: SNMPv1 sessions, the default 1472 and the range of `maxMessageSize`, a unit whose rejection differs from the two units measured, and the limit shared by endpoints of one host address (difference 7).

##### GitHub Projection

Title: Advertise a message size and split the batch on tooBig
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: closed (completed)
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-15T00:46Z; issue updatedAt 2026-11-15T00:46:22Z; title, label, assignee jeonghanlee and milestone unchanged; body carries the final behavior, the checked acceptance criteria and the known limits. The milestone, renamed 0.1.0, was read at 2026-11-20T17:24Z.

#### M5 - SET outcome contract

Origin: 0.1.0 / M4
Identity History: M4 -> M5 (baseline row inserted before it, 2026-11-10)
GitHub Issue: #5 - https://github.com/jeonghanlee/snmp3/issues/5
Status: Complete

##### Summary

Item 9 of cause B. The legacy module reported a SET as successful before sending it and dropped a timed-out SET without alarm. snmp3 has output device support for `ao`, `longout`, `int64out`, `stringout` and `lso`, but the accepted scope of `0.0.1` is GET-only. This unit qualifies the SET path.

Observed on 2026-11-15 with the product of commit `5ad4e82`, the production `snmp3Ioc` and worker and the fixture agent (`work/tmp/m5-observe/run-1/`):

| Case | Observed |
| --- | --- |
| One put to each of the five output record types | No alarm; the agent's log holds 5 SET commits; the next GET returns 2.5, 41, 123456789012 and the written text |
| A SET whose reply is delayed by 750 ms | The record stays active (PACT 1) until the reply and completes without alarm after it |
| A SET while the agent is gone | COMM/INVALID with `no reply`; the record keeps the written value in VAL |
| A SET that the agent refuses (an integer written to an octet string object) | WRITE/INVALID with an empty message |
| Three plain puts to one record in one burst (7, 8, 9) | The agent commits 2 values, the next GET returns 9, the record holds 9 |

The two faults of the legacy module are absent. What is missing is the reason on the record when the unit refuses a request, and the merging of plain puts is the behavior of Base that `snmp-record-behavior.md` describes (D26).

##### Scope

- An alarm message on the records of a request that the unit answers with an error status other than tooBig: the name of the status and the error index, as `<name> index <n>`, for the statuses of RFC 3416 (for example `wrongType index 1`). The message of tooBig stays as M4 set it.
- Checks that fix the SET contract as observed: completion on the result, the written value on the next GET for each output record type, the alarm and message of a refused SET and of a SET without a reply, and the two routes of consecutive writes of D26.
- Documentation of the SET contract and the message in `snmp-record-behavior.md`.

Out of scope: a write to a laboratory unit's outlet; values queued by the module (D26); the deferred long active client-write cells (M14).

##### Completion Criteria

- For each of `ao`, `longout`, `int64out`, `stringout` and `lso` a put completes without alarm, the agent's log holds its SET, and the next GET of the same object returns the written value.
- An output record whose reply is delayed stays active until the reply arrives.
- A SET that the agent refuses gives WRITE/INVALID with the status name and index in the message; a SET without a reply gives COMM/INVALID with `no reply`.
- Three puts that each wait for completion give three SETs at the agent in the order written; three plain puts in one burst give the first and the last value at the agent, and the last one on the next GET.
- The checks were seen failing on the unchanged code or on a mutation of the table in the Test Plan, for the intended assertion, and the cells of the ordinary matrix stage keep their name and status.

##### Dependencies And Decisions

- M4 is Complete (tag `0.0.3`): the SET path uses its outcome and message additions.
- D26 fixes the behavior of consecutive writes.
- D22 gave this unit the tag `0.0.5`; D27 changes it to `0.0.4`, because this unit closes before M16.
- New tests are written in bash and Perl as a matrix cell (D19), and are limited to what the purpose needs, as D24 (8) set for M16.
- Differences between the accepted plan and the work as run, recorded 2026-11-16 and decided by D27; the plan text is unchanged:
  1. The message is set for every request that the unit answers with an error status, a GET as well as a SET, because both take one path. The cell of M4 expected an empty message for the object that answers genErr; its expectation is now `genErr index 8`, the eighth value of that request (`tests/rewrite/request_sizing.pl`). The batch limit is still unchanged by such a status.
  2. Under V3 more checks fail than the delayed record: with the record no longer active the result is never applied, so the refused put and the put without an agent show no alarm, and the consecutive writes change. The row of the table named the merged puts and the readings before the result; the rest follows from the same mechanism and was checked in the output.
  3. The closing order of the tags: D22 gave M16 the tag `0.0.4` and this unit `0.0.5`, and M16 waits for the runs on the units. D27 gives this unit `0.0.4` and M16 `0.0.5`.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-15, accepted by the owner
Implementation Authorization: 2026-11-15, by the owner: items 1 to 4 of the accepted plan, that is edits and test runs in this repository; no write to a unit; every commit, push, tag and issue action needs its own authority
Superseded Plan Artifacts: the draft that named `RecordTest` cases and a review of the completion path; the observation of 2026-11-15 replaces the review

1. Write the checks first: a matrix cell in bash and Perl with the real IOC, worker and fixture agent, from one table of checks kept with the cell; puts that wait for completion go through the Channel Access client of Base on private loopback ports, as `test_record_ca.py` does. Run it on the unchanged code and record the failing output: the message of the refused SET is expected to fail, the other checks to pass.
2. Add the message for an error status with its index in `DeviceSupport.cpp`.
3. Document the SET contract and the message in `snmp-record-behavior.md`.
4. Run the cell, the mutations and the ordinary matrix.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture, one write | One put to each of the five output record types, a GET of each object after it; one put through a proxy that delays the reply by 750 ms; one put that the agent refuses; one put after the agent is stopped | Linux host, ordinary product | No alarm and the written value on the GET for each type; the delayed record active before the reply and without alarm after it; WRITE/INVALID with `wrongType index 1` for the refused put; COMM/INVALID with `no reply` for the put without an agent |
| T2 | Fixture, consecutive writes | Three puts that wait for completion (7, 8, 9) to one record; three plain puts in one burst (7, 8, 9) to another | Linux host, ordinary product | The agent's log holds the SETs 7, 8, 9 in that order for the first record, and the SETs 7 and 9 for the second, with 9 on the next GET |
| T3 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` on the unchanged and the changed tree | Linux host | The cells of the unchanged tree keep their name and status, and the added cell is PASS |

The status and index that the fixture agent returns for the refused put are read from its reply in the first run on the unchanged code, with a client other than the module, before the expected text is fixed.

The mutations are applied one at a time to scratch copies of the changed tree; the exact old and new text of each is written when the code exists, and the failing assertion of each is fixed before the series:

- V1: the message of an error status is not set; expected failing assertion: T1, refused put.
- V2: the message carries the wrong index; expected failing assertion: T1, refused put.
- V3: an output record completes when its request is sent; expected failing assertion: T1, delayed reply.
- V4: a SET without a reply raises no alarm; expected failing assertion: T1, put without an agent.
- V5: the value sent is not the value written; expected failing assertion: T1, GET after the put.

Left out, with the reason:

- tooBig on a SET: it takes the path of M4, and the fixture agent has no object that answers a SET with tooBig.
- A mutation for the order of the puts that wait for completion and for the merged plain puts: both are behavior of Base, which this unit does not change; the checks of T2 guard against a later change of the module that would alter it.
- A check on a laboratory unit: no write to a unit is in scope.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-16T03:19Z to 2026-11-16T03:32Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The matrix cell `set-contract` (`tests/rewrite/test_set_contract.bash` with `set_contract.pl`), 21 checks of one write: for `ao`, `longout`, `int64out`, `stringout` and `lso` no alarm, the SET in the agent's log (41 and 123456789012 as logged values) and 2.5, 41, 123456789012, `abc` and `longer text` on the next GET; the delayed record active (PACT 1) right after the put and complete without alarm after the reply; the refused put WRITE/INVALID with `wrongType index 1`; the put without an agent COMM/INVALID with `no reply`. The status 7 and index 1 of the refusal were read from the agent's reply with `snmpset` beforehand (`work/m5-evidence/refused-set.txt`). On the product before the change (2026-11-16T03:17Z) the refused put fails with an empty message and the other checks pass. Mutations V1 and V2 fail the refused put, V3 the delayed record, V4 the put without an agent, V5 the logged value and the GET of `longout`. Evidence: `work/matrix-m5-1/o-set-contract/`, `work/m5-evidence/unchanged-1.log`, `work/tmp/m5-mutation/results/`, `work/m5-evidence/mutation-table.json`, `sources.sha256` |
| T2 | Same run as T1 | Same as T1 | Pass | 4 checks of consecutive writes in the same cell: three `caput -c` to one record end with status 0 each and the agent's log holds 7, 8, 9 in that order; three plain puts in one write to a record behind the delayed reply give 7 and 9 in the agent's log, and the record and the next GET hold 9. The same on the product before the change. V3 and V5 also change these values, as their rows of the table predicted for the merged puts. Same evidence as T1 |
| T3 | 2026-11-16T03:19Z to 2026-11-16T03:32Z | Same as T1 | Pass | `run_matrix.py --stages environment,ordinary` on the changed tree: 43 PASS and `tsan` NOT APPLICABLE; the 43 cells of the M16 run on the same Base (`work/matrix-m16-2/cells.tsv`) keep name and status, and the added cell `set-contract` is PASS with 25 checks. Evidence: `work/matrix-m5-1/cells.tsv` |

##### Closure Evidence

- Completion Criteria checked on 2026-11-16 against the Verification Results: the five output record types with their SET at the agent and the written value on the next GET, the delayed record active until its reply, the refused SET and the SET without a reply with their alarms and messages (T1), the two routes of consecutive writes (T2), the check of the refused SET seen failing on the unchanged code and the checks of T1 on the mutations V1 to V5, and the ordinary stage with the same 43 cells and the added cell (T3). The differences from the plan are decided by D27.
- Landing: the change is commit `4d47b302e3eec291db13336ddf95e6039b81e264`, the register record of the plan, decisions and results is commit `82394731c0f23b77b639fc7af989fd12901b9877`, and the `CHANGELOG.md` entry `0.0.4` is commit `4f4ab5e20455d4994bda72277d195a53e0e5f3ba`; all three were pushed to `origin/master`. After `git fetch`, `git rev-parse HEAD origin/master` printed `4f4ab5e` twice and `git diff --name-only 5ad4e82 origin/master` listed the 10 paths of the three commits (observed 2026-11-16T08:38Z).
- Tag: the annotated tag `0.0.4` (object `7fb67c62988fe5f21db1d338ab328819017e5140`) names `4f4ab5e`, the commit that holds the `CHANGELOG.md` entry, created and pushed under the owner's tag authority of 2026-11-16. Recheck with `git ls-remote --tags origin refs/tags/0.0.4 'refs/tags/0.0.4^{}'`, which printed that object and the peeled commit at 2026-11-16T08:38Z. The tagged tree also holds the code of M16, which is not closed; the `CHANGELOG.md` entry `0.0.4` names it as included and not yet verified on a unit.
- Issue #5: under the owner's Issue authority of 2026-11-16 its body was rewritten to the final behavior with the four acceptance items checked, the criterion on consecutive puts replaced by the behavior of Base (D26) and the known limits; a closing comment was posted and the issue was closed as completed. Recheck with `gh issue view 5 --json state,stateReason,closedAt`, which printed CLOSED, COMPLETED and 2026-11-16T08:37:54Z at 2026-11-16T08:38Z.
- The `CHANGELOG.md` entry was committed without a second-person pass, by the owner's decision of 2026-11-16.
- Unproven and left listed: a SET that a unit answers with tooBig, and any write to a laboratory unit.

##### GitHub Projection

Title: Complete output records on the SET result
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: closed (completed)
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-16T08:38Z; issue updatedAt 2026-11-16T08:37:54Z; title, label, assignee jeonghanlee and milestone unchanged; body carries the final behavior, the checked acceptance criteria and the known limits. The milestone, renamed 0.1.0, was read at 2026-11-20T17:24Z.

#### M7 - Shell-command configuration, MIB names and reply-driven processing

Origin: 0.1.0 / M6
Identity History: M6 -> M7 (baseline row inserted before it, 2026-11-10); title changed from "Reply-driven processing and driver-owned periodic acquisition" when D34 widened the scope (2026-11-17)
GitHub Issue: #7 - https://github.com/jeonghanlee/snmp3/issues/7
Status: Complete

##### Summary

An IOC application uses a support module through its database definition file, its library, its shell commands and its records (D30). snmp3 takes its whole configuration from one JSON file that `snmp3Load` reads: profiles, endpoints and, for every value, a binding with its numeric object identifier and type. A record names a binding of that file and nothing else, so one more value means an edit of the file and of the database, a period of acquisition cannot be set at all, and an object is written as a number. The `opcua` module of the site distribution (0.11.2) shows the form this unit follows: `opcuaSession name URL [options]`, `opcuaSubscription name session interval [options]`, `opcuaOptions pattern [options]`, `opcuaShow pattern verbosity`, and a record link `@<subscription or session> <object> [options]` with `SCAN=I/O Intr`. D34 puts the whole of that into this unit: sessions, options and subscriptions by shell command, the object in the record link, object names resolved through MIB files, and processing on the arrival of a reply. The JSON file stays as the form that gives the same definitions at once.

Observed on 2026-11-17 with the product of commit `e65b032`:

Acquisition, production `snmp3Ioc` and worker with the fixture agent, 20 samples at 1 s each (`work/m7-evidence/observe/`, runs `run-2` and `run-4`; `RUNS.txt` names the two discarded runs and why):

| Record | Reply | Processed in about 22 s | Requests at the agent | Largest LCNT | Alarm |
| --- | --- | --- | --- | --- | --- |
| `SCAN=1 second` | prompt | 22 | 22 | not read | none |
| `SCAN=.5 second` | delayed 750 ms | 21 | 22 | 1 | none |
| `SCAN=.1 second` | delayed 1000 ms | 19 | 20 | 9 | none |
| `SCAN=I/O Intr` | - | 0 | 0 | - | rejected at initialization (`snmp3: record initialization rejected:`), SCAN falls to `Passive`, the record stays UDF |

- A reply that takes longer than the scan period lowers the rate to the next multiple of the scan period, with no sign on the record. Base raises SCAN/INVALID (`Async in progress`) once a record was scanned more than 10 times while active (`MAX_LOCK` in `dbAccess.c` of Base 7.0.10); the fixture proxy delays at most 1000 ms, which reached 9, so that alarm is read from the source and was not seen.
- On the laboratory units (M4, T3) a record of the NMC2 unit took a new value every 5.8 s at the median while the NMC3 unit gave one every 2.0 s.

Configuration, read from the source:

- `snmp3Load` builds one configuration from the file, and the first record that takes a binding fixes it (`Config::bind` sets `frozen`); the runtime and the workers start at the hook `AfterFinishDevSup`, after every record was initialized. A value defined by a record can therefore reach the worker, once the configuration stays open until that hook.
- The module has one command of the form this unit adds, `snmp3QueueLimit(address, count, bytes)`. A command that fails calls `iocshSetError`, so a startup script with `on error break` stops.
- The object identifier parser takes digits and dots only (`Config.cpp`); the module reads no MIB file. The IOC process links no Net-SNMP; the worker and the probe do.

MIB names, a scratch program on the Net-SNMP library with the PowerNet MIB of the application (`work/m7-evidence/mib/`):

- With the standard MIB files of the host in reach, `PowerNet-MIB::rPDULoadStatusLoad.1` resolves to `.1.3.6.1.4.1.318.1.1.12.2.3.1.1.2.1` with the declared type Gauge and read-only access, a serial number object to an octet string, an outlet command object to an integer with read-write access; a name the MIB does not hold, and a name without its module, do not resolve. Six names take 0.02 s.
- Without the standard MIB files no name of the PowerNet MIB resolves: it imports `RFC1155-SMI`, `RFC1213-MIB` and `SNMP-FRAMEWORK-MIB`. On this Debian 13 host those files come from `snmp-mibs-downloader`, not from the base package, which holds 13 MIB files of Net-SNMP itself.
- In the probe of a scratch copy of the tree, run with the environment the module gives the probe (`PATH`, `LANG`, `LC_ALL`, `LD_LIBRARY_PATH` and nothing else), the same names resolve and the file each MIB was read from is known (`work/m7-evidence/verify/`). A MIB without imports parses. When several directories hold one module, the library takes the file of the directory listed last: listed as IOC, module, system it took the system's, listed in reverse it took the IOC's. Its read call returns the same for a module that no directory holds; `which_module` returns -1 for it.
- The license text of that package says that an RFC published before 2008-11-10 may be copied with its notice and its MIB extracted as it is for separate use, and may not be modified; MIB modules of later RFCs are under a BSD license (`debian-snmp-mibs-downloader-copyright.txt`).

Order of processing, a scratch IOC with five records on one `I/O Intr` list, three runs of three passes each (`work/m7-evidence/verify/order/`): the records of one PRIO process in the order of PHAS, and two of equal PHAS in the order they were loaded, in every pass; a record of another PRIO processes before, between or after them. `dbScan.c` of Base 7.0.10 keeps one list per priority and inserts by PHAS.

Record link, Base 7.0.10: the string after `@` is stored at its full length (`dbStaticLib.c`, `malloc(len + 1)`); a database file line of 3000 characters loads and one of 20000 ends the IOC with `scanner input buffer overflow`; `dbgf` and `dbDumpRecord` show at most 275 characters of it. A link stays well below 275 characters when the values that can be long sit in the options of a command.

The review of the earlier module (`docs/legacy-review.md`) names three faults that this unit must not bring back: a value kept by the module and read at any age, with a record processed twice for one reply; a value that depends on MIB files being present, because it was kept as text; and a timeout and a retry count shared by the whole IOC.

##### Scope

- Shell commands in the form of the `opcua` module, each with a usage text for `help`:
  - `snmp3ProbePath path`: the probe executable, as `snmp3WorkerPath` names the worker. Today the probe path is the second argument of `snmp3Load` and nothing else gives it, so an IOC without a file could not run the probe; `snmp3Load` keeps its argument. A probe path given a second time with another value, by either command, is rejected, as a changed worker path is today.
  - `snmp3Session name address [options]`: a unit under a name. `address` is a numeric address, alone or with a port: `192.0.2.1`, `192.0.2.1:161`, `2001:db8::1`, `[2001:db8::1]:161`; without a port it is 161. The options are those of `snmp3Options`, given at once.
  - `snmp3Options pattern [options]`: values of the sessions whose names match, as `name=value`: the sixteen fields a profile has in the file beside its `id` (`version`, `timeoutMs`, `retries`, `maxVarbinds`, `maxMessageSize`, `checkRanges`, `communityFile`, `user`, `securityLevel`, `authAlgorithm`, `authSecretFile`, `privAlgorithm`, `privSecretFile`, `contextName`, `securityEngineId`, `contextEngineId`) with the same names, defaults, ranges and rules. The command acts on the sessions that exist when it runs; a session defined later is not touched by it. A value is per session; none is IOC-wide.
  - `snmp3Subscription name session period`: a set of read objects of one session that the module reads by itself every `period` milliseconds, 100 to 3600000; it has no option; the first request leaves at once when the first record of the subscription joins the `I/O Intr` list.
  - `snmp3Mib path [system]`: a MIB file or directory of the IOC; with the word `system` as second argument, the path replaces the directories of the system for this IOC. Without such a line the directories of the system are the ones the Net-SNMP library has built in; its list begins with a directory under the home of the user, which the probe does not see because its environment holds no `HOME`. No environment variable is read.
  - `snmp3Show pattern verbosity`: for the sessions and subscriptions whose names match, at verbosity 0 one line per name, and at verbosity 1 also the values of each session, without the content of a secret file, the objects of the records with their links, the MIB places in their order and the path of the `mibs` directory of the module. At verbosity 1 it shows what was defined and, per object given by name, the numeric identifier, the type and the file its MIB came from; an object given by number is shown with its number and the type of its link, and no MIB is read for it. It also shows how many times the probe was started for names since the IOC started.
  - The commands that exist (`snmp3WorkerPath`, `snmp3Load`, `snmp3QueueLimit`, `snmp3Stop`, `snmp3Report`, `snmp3ConfigReport`, `snmp3RuntimeReport`) stay as they are.
- A record link that names its object: `@<session or subscription> <object> [options]`, where the object is a numeric identifier or `MODULE::name.index`, for input and output records. With a name, the type comes from the MIB, and an output record on a read-only object is rejected; with a number, the option `type=` gives it. A name may carry `type=` as well, for a unit that answers with another type than its MIB declares: the option then decides, and `snmp3Show` marks the object as overridden. Further options: `deadline_ms`, `group`, `systemInfo`. The size of a value is not an option: it comes from the record, the length of a text record and the number of elements of a waveform, as the device support takes it today. The link `@binding=<id> ...` of a binding of the file keeps working.
- MIB loading as a function of the module, run by the probe so that the IOC process reads no MIB: a module name is looked for in the places the IOC named with `snmp3Mib`, then in the `mibs` directory the module installs, which is empty at first and holds a note, then in the directories of the system. The path of that directory is fixed when the module is built, from its install location, and `snmp3Show` prints it. The first place that holds it is used, and the report names the place and the file; the library takes the directory listed last, so the function gives it the places in reverse, and it tells a missing module by `which_module`, not by the result of the read call. A MIB is used only to turn a name into an identifier, a type and an access at initialization; a value is never kept or read as text. The probe runs for names once for an IOC start, not once per record.
- Reply-driven processing: a record with `SCAN=I/O Intr` whose link names a subscription processes when the result of a request of that subscription has arrived, once per result and with the value, alarm and message a record-driven request gives. The module sends the next request of a subscription when the period has passed and the earlier request has ended and its records have been given to processing (`scanIoSetComplete`); it keeps no value of its own. The objects of a subscription leave in as few requests as the request size rules allow (M4), and the rules of M16 hold for them: the restart after requests without a reply, and no request to an endpoint whose unit shows another engine ID except system information in the state `changed`.
- The rules that keep the two ways apart: a record with `SCAN=I/O Intr` whose link names a session, and a record with another SCAN whose link names a subscription, are rejected at initialization. A subscription holds read objects only: the link of an output record names a session, and an output record whose link names a subscription is rejected.
- The order in which the records of one reply process, stated so that an application can put a group trigger on the last one: by PHAS, then by the order of loading, among records of one PRIO. Records of one reply with different PRIO have no order between them, and the documentation says so.
- `SCAN=I/O Intr` for the state records of M18: they process when the state they read has changed.
- Names: sessions and subscriptions share one set of names, so that the first word of a link means one thing; a command that defines a name that exists, of either kind and from a command or from the file, is rejected.
- The file and the commands together: `snmp3Load` gives the definitions of the file as the commands would, an endpoint of the file being a session under its `id`.
- Documentation: the commands, the link, the MIB search and its report, the table of who schedules a record processing, a request, a value and the completion of a SET, the scope of every setting, and the rule that one processing of an `I/O Intr` record is one result.

Out of scope: SNMP traps; GETBULK (M8); localized keys (M9); a PVA group made by the module; any change to a record with a periodic or passive SCAN on a binding of the file; the application repository.

##### Completion Criteria

- An IOC whose startup script holds only shell commands and whose records name their objects, with no JSON file, reads and writes the fixture agent: the twelve checks of T1, taken from the rules of the cells `set-contract`, `request-sizing` and `recovery`, hold as they do for bindings of the file.
- A session takes its values from `snmp3Options`: two sessions with different `timeoutMs` keep their own, and a pattern sets several sessions at once. A wrong command (an unknown option, a value outside its range, a name defined twice, an unknown session) fails, and a startup script with `on error break` ends there with the message of a failed startup: neither a line after it nor `iocInit` runs, whether the wrong line is the first definition or follows a valid one, and no secret reaches the output.
- A record whose link gives a name through a MIB reads the same value as one whose link gives the number, takes its type from the MIB, and is rejected at initialization with its name when the name does not resolve, when its record type cannot hold the declared type, or when it is an output record on a read-only object.
- A MIB is found in the three places in their order, the nearer place wins when two hold the same module, and `snmp3Show` names the place and file of each; with a MIB missing in all three, the records that need it are rejected and the IOC says which module is missing.
- The start of an IOC with 500 objects by name is measured beside the same IOC with objects by number, and the probe runs once for the names.
- With a prompt agent a record with `SCAN=I/O Intr` on a subscription of 500 ms processes once per reply, and the agent receives one request per period: 40 in 20 s, give or take 1. With a reply delayed 750 ms the next request leaves when the reply has been processed: about 26 in 20 s, where the same record with `SCAN=.5 second` gives about 20; the record never shows SCAN/INVALID.
- When the agent stops, the record carries COMM/INVALID with `no reply` at each attempt; when it returns with the same value, the record is without alarm within 30 s, with no restart of the IOC. While one agent is away, a subscription of another address keeps its period. When it returns with another engine ID, the record carries COMM/INVALID with the message of the state and takes no value, no further request for it reaches the responder, and a system information record of the subscription is still read in the state `changed`.
- The objects of one subscription leave as one request while the request size rules allow, and their records, given one PRIO, process in the order of PHAS.
- The three record cases the rules reject are rejected, and so is a period outside its range.
- A state record with `SCAN=I/O Intr` shows a change of the endpoint state and of the runtime state without a periodic scan.
- A configuration from a file behaves as before: the cells of the ordinary matrix stage keep their name and status. A file and commands in one startup script give one configuration.
- On the two laboratory units, read only, an IOC configured by commands, with objects given by name through the PowerNet MIB, reads the values that the IOC configured by the file reads, and one record per unit with `SCAN=I/O Intr` processes once per reply for 300 s without alarm.
- The documentation states what the Scope lists.

##### Dependencies And Decisions

- M4 (request size rules) is Complete. D28 removes the dependency on M6.
- The code of M16 is on `origin/master`; this unit keeps its rules for a request the module sends by itself and does not wait for its runs on the units.
- D30 sets the rule this unit serves, and D32 leaves `SCAN=I/O Intr` of the state records to it.
- D34 widens the scope to the whole configuration by shell command, with the `opcua` module as the model, the JSON file kept, MIB loading inside the module and the search order IOC, module, system.
- The tag of this unit is the next free number at its closing (D31).
- New tests are written in bash and Perl as matrix cells (D19), and are limited to what the purpose needs.
- D36 decides the six points that were open: no standard MIB file in the repository at first, a period of 100 to 3600000 ms, the first request at once, no MIB name for an object given by number, the command `snmp3ProbePath`, and `type=` beside a name as an override.
- Part A is done (2026-11-17): the cell `shell-config` with 23 checks (T1, the lines of T2 that need no subscription, and the IOC of T9 with both forms), seen failing on the unchanged tree and passing on the changed one, and the ordinary matrix with 46 PASS and `tsan` NOT APPLICABLE, the 46 cells of the M18 run unchanged and `shell-config` added (`work/matrix-m7-a5/cells.tsv`). The pages `docs/snmp-rewrite-config.md`, `docs/snmp-rewrite-contract.md` and `docs/snmp-worker-reference.md` describe the four commands and the second link form. T2 and T9 are recorded later; the part C record says when and how.
- Differences between the accepted plan and the work as run. Items 1 and 2 are decided by the owner, and items 3 to 7 report what was done:
  1. Decided by the owner on 2026-11-18: T2 asked that no output of a wrong IOC holds the address of a session. The IOC shell of Base prints every line of the startup script, so the address is in the standard output by the script itself, and `snmp3Show` prints it by design; the address is no secret. The expected result of T2 now says what the cell checks: no line of the module (`snmp3...` on the standard error) holds the address, and no output holds the content of a secret file.
  2. Decided by the owner on 2026-11-17: `deadline_ms` is optional on both link forms. Without it the budget is `2 x timeoutMs x (retries + 1) + 1000` ms, at most 600000, with the values of the session, or of the profile of the endpoint for a binding of the file. A link `@binding=<id>` without `deadline_ms` was rejected before and is accepted now, so `ConversionTest` and the reject cases of `tests/rewrite/db/record-contract.db` and `record-edges.db` changed: the two database cases now carry `deadline_ms=` without a value, which is still rejected.
  3. A binding now carries its own number of the worker protocol. The scheduler and the worker list each numbered the bindings by the order of their IDs, which holds only while the set of bindings does not grow; a binding that a record defines takes the next number, and the bindings of a file keep the numbers they had (`Binding.h`, `Scheduler.cpp`, `Ipc.cpp`, `Supervisor.cpp`).
  4. The ordinary matrix was run twice during part A, beyond the one run at the end that the size names. The first run found four existing cells failing (`config`, `lifecycle`, `qualification`, `supervisor-ioc`) on two faults of the change: the configuration object was copied at `iocInit` although no session existed, and a binding that was not found fixed the definitions. Both were corrected and the second run passed (`work/matrix-m7-a1/`, `work/matrix-m7-a2/`); item 7 names the run that is recorded.
  5. The first run of the cell on the changed code found a fault of the change: the IOC took a binding by its place, not by its number, where it reserves the size of a result, and the worker was contained on the writes of `int64out` and `lso` (`changed-1.log`).
  6. A third-person review of part A found two faults of the change, each with a check added to the cell that failed before the correction (`before-review-fix-1.log`) and passes after it: `snmp3Options` on an endpoint of the file that left it incomplete ended the IOC with a segmentation fault at `iocInit`, and is now rejected at the command (`wrong-file-option`); a record that was rejected after its link defined a binding left that binding behind, and the binding is now removed (`orphan-object`). The third added check is `default-deadline`. The review also noted that the scheduler did not count the 256 bytes of fixed storage for a binding defined after its construction; `Scheduler::registerBinding` now adds them, and no check observes that sum.
  7. Three more matrix runs followed the review: `work/matrix-m7-a3/` (44 PASS, `rec-contract` and `rec-edges` FAIL on the reject cases of item 2), `work/matrix-m7-a4/` (45 PASS, `rec-edges` FAIL on the second of them) and `work/matrix-m7-a5/`, the one recorded.
- Part B is done (2026-11-17): the cell `mib-names` with 12 checks (T3 and T11), seen failing on the unchanged tree and passing on the changed one, and the ordinary matrix with 47 PASS and `tsan` NOT APPLICABLE, the 47 cells of the part A run unchanged and `mib-names` added (`work/matrix-m7-b6/cells.tsv`, after the review corrections and the rule of item 7). The three pages of part A describe `snmp3Mib`, the object by name, the search order and the `snmp3 mib:` lines.
- Differences between the accepted plan and part B as run. Item 7 is a rule the owner added; the others report what was done:
  1. Of the 12 checks, `none-rejected` passes on the unchanged tree as well: that product rejects every link that carries a name, so the check cannot fail there. It guards the changed code against a name that is taken although no place holds its module.
  2. The case `place-module` copies the fixture MIB into the `mibs` directory of the tree under test for the time of the case and removes it afterwards, because the path of that directory is fixed when the module is built.
  3. A run with the PowerNet MIB of the application repository, in one IOC without an agent, was made beside the cell and found a fault of the change: `snmp3Show` listed all 380 modules the library had found in the system directories, read or not. The number of module lines was added to the three shown checks, and two of them, `ioc-shown` and `module-shown`, failed on that code (`changed-2.log`; the third replaces the system directories by a directory with one module), and the probe now reports only the modules that were read (`observe/powernet/`). The ordinary matrix was started once before that correction and stopped; item 6 names the complete runs and the one that is recorded.
  4. The three pages were written in this part, as in part A, and not in part E.
  5. A third-person review of part B found two gaps of the change in the probe. A name without the index of an instance, a scalar without `.0`, was taken, and its record failed only when it was read; such a name is now rejected at initialization, with a record of that kind added to the case `wrong-records`, which failed before the correction (`before-review-fix-1.log`). The list of directories built into the library begins with an entry under the home of the user, which the probe, having no `HOME`, read as a directory below the working directory of the IOC; only the absolute entries are used now (`observe/review-fix.txt`). A name that is no object with a value, a table, a group, a notification or an identity, is rejected as well, with or without `type=`. The review also had the text of a failed probe run for names separated from the one of the capability query, and the `mibs` directory added to the directories that `make uninstall` removes.
  6. The ordinary matrix was run six times in part B, beyond the one run at the end that the size names: `work/matrix-m7-b1/` before the review and `work/matrix-m7-b2/` after its corrections, each with 47 PASS; `work/matrix-m7-b3/` after the rule for a name that is no object, with `rec-stop-enqueue-failed` FAIL on its check `drain-returns-on-completion-wake`, which allows 5 ms, while a second tree was being built and the cell was running on this host; `work/matrix-m7-b4/` on the same product with nothing else started from this work, with 47 PASS; `work/matrix-m7-b5/` after that rule took in notifications, groups and identities, with 47 PASS; and `work/matrix-m7-b6/` after the rule of item 7, with 47 PASS, the one recorded. The cause of the one failure was not established beyond that.
  7. Decided by the owner on 2026-11-17, beyond the access rule of the plan (an output record on a read-only object is rejected): an input record on an object that the MIB declares not readable, `not-accessible`, `accessible-for-notify` or `write-only`, is rejected at initialization as well. No option overrides it; a unit that does not follow its MIB is read through the numeric identifier. A record of that kind was added to the case `wrong-records`, which failed before the rule (`before-access-rule-1.log`).
- Part C is done (2026-11-18): the cell `reply-driven` with 32 checks (T4, T5, T6, T7, the four lines of T2 that name a subscription, and three added by the review, see item 7), seen failing on the unchanged tree and passing on the changed one, and the ordinary matrix with 48 PASS and `tsan` NOT APPLICABLE, the 48 cells of the part B run unchanged and `reply-driven` added (`work/matrix-m7-c3/cells.tsv`). `docs/snmp-record-behavior.md` describes the records that process on a reply, and the three pages of part A describe `snmp3Subscription`.
- T2 was recorded on 2026-11-18, after the owner decided item 1 of the differences of part A: its lines are eight checks in `shell-config` (the seven wrong IOCs and the two `timeoutMs` of `snmp3Show`) and four in `reply-driven` (the four wrong `snmp3Subscription` lines), where the size named 16. T9 is recorded with the matrix run of part E.
- Differences between the accepted plan and part C as run; all seven report what was done:
  1. T4 names 40 requests in 20 s. The time between the first and the last reading of the cell is about 21 s, because a reading takes time, so the cell compares the requests with the time that passed divided by the period, give or take 1, and scales the counts of the delayed address to 20 s for the range of 24 to 28.
  2. A request is counted in the log of the agent, which writes one line per object of a GET with its request ID; the request datagrams of T6 are counted in the log of the proxy.
  3. In T5 the value record and the system information record read the same object, as the cell `recovery` does, because the fixture agent changes only that object when it is started with another value. That no request for the value leaves is shown by the number of objects per request at the agent, which is 1 in every request after the state settled.
  4. T5 is 14 checks as the size names; two of them are not in the wording of T5: that the counter of the record rises at least 20 times in the 20 s without the agent (an attempt per period), and that both records are without alarm with the first value before the agent is replaced.
  5. The requests of a subscription run only while Base scans, from the hook `AfterIocRunning` to `AtIocPause`: a result that arrived before Base processes `I/O Intr` records would find no record to process. The first request therefore leaves when the first record has joined the list and Base scans.
  6. The ordinary matrix was run three times. The first run, `work/matrix-m7-c1/`, had `config` and `lifecycle` FAIL on a fault of the change: in an IOC without an address the servicing thread waits for the stop only, and the wake that announces that Base scans ended that wait, so the thread left right after `iocInit`. The thread now keeps waiting through other wakes, and the second run, `work/matrix-m7-c2/`, had 48 PASS. The third, `work/matrix-m7-c3/`, after the items of the review, is the one recorded; a run between them was stopped when the owner asked for the two last items.
  7. A third-person review of part C added four rules, three of them with a check that failed before the change. A subscription whose records have all left the `I/O Intr` list sends no request, where it went on asking the unit and dropped the results (`one-request-idle`, `before-review-fix-1.log`, `observe/idle-list/`, `observe/rejoin/`). A record of a subscription whose link carries `group=` is rejected (`reject-group-on-subscription`). A request of a subscription that the queue of its address does not take gives its records READ/INVALID with `request not admitted`, where they carried no message (`refused-admission`; both in `before-info-fix-*.log`). And the cycles of the subscriptions are dropped with the database, because Base frees its `I/O Intr` lists there and a database built again in the same process would have used a freed list; no run reaches that path, which only a test program that builds the database twice takes.
- Part D is done (2026-11-18): the cell `module-state` with 32 checks, four of them new for T8, seen failing before the change they belong to and passing after it, and the ordinary matrix with 48 PASS and `tsan` NOT APPLICABLE, the cells and statuses of the part C run (`work/matrix-m7-d2/cells.tsv`). `docs/snmp-record-behavior.md` and the comments of the two databases describe `SCAN=I/O Intr` of the state records.
- Differences between the accepted plan and part D as run; all three report what was done:
  1. T8 names two checks, the endpoint state and the runtime state. A third reads `$(P)BatchLimit` and `$(P)BatchSplits`, which take `SCAN=I/O Intr` as well: the scheduler counts the changes of the request size of its addresses, and the servicing loop asks for the scan when the count has moved.
  2. The state records share one `I/O Intr` list, so a change of any shown state processes all of them; a record whose state did not change processes with the value it had. The databases keep `1 second` as the default of the macro `SCAN`, and `SCAN=I/O Intr` is given when a database is loaded.
  3. A third-person review of part D found a fault of the change: a state that changed before Base scans, by the reply to a request of the initial processing, was not given to the state records with `SCAN=I/O Intr`, which kept their first values until the next change (`observe/start-window/`: the report with `limit=4 splits=1`, the records with 0 and 0, in three starts). The records now process once when Base begins to scan. A third IOC was added to the cell for it, with the check `intr-start`; on the SNMPv3 endpoint of the file the check passed on the faulty code, because engine discovery delays the first reply, so the IOC uses a session with a community, on which it failed (`before-review-fix-1.log`, `before-review-fix-2.log`). The ordinary matrix was run twice in part D, `work/matrix-m7-d1/` before the review and `work/matrix-m7-d2/` after it, the one recorded.
- Part E is done (2026-11-18): the mutation series, the two additions to the documentation, the ordinary matrix with 48 PASS and `tsan` NOT APPLICABLE (`work/matrix-m7-e1/cells.tsv`), and the read-only run on the two units (T10).
  - Mutations: the table with the exact old and new text of every row and its predicted failing checks is `work/m7-evidence/part-e/mutation-table.json`; the series ran on copies of the tree, each built by itself, after the unchanged copy passed the four cells (`RUNS.txt`, `series-1/`, `series-2/`). All 13 rows fail their intended check for the predicted reason. V1 to V5 and V9 to V11 did so in the first series with no other check failing. V6, V7 and V13 failed their intended checks with one or two other checks off the first prediction; the predictions were corrected from the mechanism and the same copies run again, with every failure as predicted. V8 and V12 were replaced: with V8 the endpoint never settled and the checks after the settled state were not reached, and V12 survived, because the state records share one list and the change of endpoint C processed the record of B. V8b (the refusal is not applied once the state is settled) fails `engine-requests-continue` and `engine-one-object` with no request at the agent: the worker refuses by itself a request that holds more than system information, so the branch of `engine-one-object` that would see two objects in one request cannot be reached by one change. V12b (no call from the endpoint state) fails `intr-peer-changed` with `normal`.
  - Documentation: `docs/configure-procedure.md` has the procedure by shell commands, and its startup file and database were run as written, with the output of `snmp3Show` equal to the example of the page (`observe/procedure/`); `docs/snmp-record-behavior.md` has the table of who sends a request, processes a record and gives its value, and the table of the scope of every setting.
- Differences between the accepted plan and part E as run; all six report what was done:
  1. V6 of the plan, the next request leaving without a wait for the one before it, cannot be made by one change; the row that ran makes the requester wait a period after the records were processed, which the same check catches (the delayed counts scale to 16.2 per 20 s).
  2. V13 changed no check with the cell as it stood: the timeout of the first address in the case `loss`, 300 ms, was shorter than the period, so the second address found a gap in every period. The timeout is 600 ms now; with V13 the second address logs 35 requests where 42 are due, and the prompt address of the case `period` logs 27.
  3. The first run of V8b and V12b used copies that had not been built: the copies of a row are made from a tree that holds the products of the unchanged code. The two were built and run again, and the first run counts for nothing.
  4. The ordinary matrix ran once in this part, as the size names, after the change of the cell; the product is the one of the part D run.
  5. T10 ran twice. The first run read its first sample right after `iocInit`, before the first replies, and redirected `snmp3Show` to a file that stayed empty; the runner was corrected and the second run is the one recorded. The two IOCs are the production `snmp3Ioc` of the module with the records of the application template, not the application IOC, which is built against an earlier module.
  6. The reports of the module (`snmp3Show`, `snmp3RuntimeReport` and the others) print to the standard output of the IOC process, which the output redirection of the IOC shell (`command > file`) does not move. Nothing was changed for it in this unit.
- Issue #7 carried the title and body of the scope before D34 until 2026-11-18, when both were rewritten under Issue authority (see GitHub Projection).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-17, accepted by the owner after five third-person and three second-person passes of this detail
Implementation Authorization: 2026-11-17, by the owner: parts A to E of the accepted plan, that is edits and test runs in this repository and the read-only runs on the units; every commit, push, tag and issue action needs its own authority
Superseded Plan Artifacts: the draft of 2026-11-10, written before M4, M16 and M18; the draft of 2026-11-17 that put a field `periodMs` on a binding of the file, before D34

The work is done in five parts, each closed by its cell before the next begins, so that a fault is found in the part that made it. Every new cell has a check design table in the header of its Perl file, written before its code. A case that changes the state of an IOC or of an agent has its own IOC and its own agents and sets its own first state, and a cell runs one case alone on request, so that no case leans on what an earlier one left.

1. Part A, definitions by command and by record. Check first: a matrix cell `shell-config` in bash and Perl that starts an IOC from commands only and holds the twelve checks of T1, the checks of T2 that need no subscription and the IOC of T9 with both forms, no more; run on the unchanged code and the failing output recorded. Then: the configuration stays open until `AfterFinishDevSup` and takes sessions, options and record-defined objects (`snmp3App/src/Binding.h`, `Config.h`, `Config.cpp`); the commands `snmp3ProbePath`, `snmp3Session`, `snmp3Options`, `snmp3Show` with usage texts (`Register.cpp`); the link grammar and the definition of an object at record initialization (`Request.h`, `DeviceSupport.cpp`); `snmp3Load` through the same path.
2. Part B, MIB names. Check first: a cell `mib-names` with the checks of T3 and T11: a small MIB of the fixture objects written without imports, which the observation showed to parse, the three places, a missing module, the three rejections and the two start times. Then: the resolution in the probe (`snmp3App/native/NativeProbe.cpp`, `Capabilities.cpp` or a new source), the command `snmp3Mib`, the search order and its report, the `mibs` directory of the module (`snmp3App/Makefile`, a new directory), the type and access checks at record initialization.
3. Part C, subscriptions and processing on a reply. Check first: a cell `reply-driven` with the checks of T4, T5, T6 and T7 and the four lines of T2 that name a subscription. Then: `snmp3Subscription`; the periodic requester through the admission path a record uses, with the rules of M4 and M16 (`Request.cpp`, `Scheduler.cpp`, the servicing loop in `Runtime.cpp`); `get_ioint_info`, `scanIoRequest` and `scanIoSetComplete` in the input device supports, the three rejected record cases, and the order of processing of one reply (`DeviceSupport.cpp`).
4. Part D, `SCAN=I/O Intr` of the state records (`StateSupport.cpp`, `Peer.cpp`, `Runtime.cpp`, `Scheduler.cpp`), checked in the cell `module-state`.
5. Part E, documentation (`docs/snmp-rewrite-config.md`, `docs/snmp-record-behavior.md`, `docs/snmp-worker-reference.md`, `docs/configure-procedure.md`), the mutations of every part, the ordinary matrix, and the run on the two units, GET only, with the addresses, names and secrets kept in a private directory under `work/` and out of every recorded text.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture, commands and record links | Cell `shell-config`: an IOC started from `snmp3ProbePath`, `snmp3Session`, `snmp3Options` and records that name their objects by number, with no file, against the fixture agent; twelve checks taken from the rules of three cells | Linux host, ordinary product | From `set-contract`: for `ao`, `longout`, `int64out`, `stringout` and `lso` the written value reaches the agent and the next GET returns it (5); a record behind a reply delayed 750 ms is active right after the put and without alarm after the reply (1); a refused SET is WRITE/INVALID with `wrongType index 1` (1); a SET after the agent stopped is COMM/INVALID with `no reply` (1). From `request-sizing`, under SNMPv2c and under SNMPv3: a group of eight whose eighth object answers tooBig ends at the limit 1 with 3 reductions, the eighth record with `tooBig` (2). From `recovery`, under SNMPv3: the input records carry COMM/INVALID with `no reply` while the agent is stopped, and are without alarm within 30 s of its return with the same engine ID (2) |
| T2 | Fixture, wrong commands | Separate IOCs, each with one wrong line under `on error break`, followed by a line that writes a marker file and by `iocInit`: an unknown option, `timeoutMs` 0, a session defined twice, a subscription under the name of a session, options for an unknown session, a subscription on an unknown session, a period of 99 and one of 3600001; the unknown option once as the first definition of the script and once after a valid session with its options; one wrong IOC names a secret file whose content is a known random text. And one IOC with two sessions whose `timeoutMs` differ, one of them set through a pattern | Linux host, ordinary product | Each wrong IOC ends with `snmp3Ioc: startup script failed` and exit status 1; the marker file is absent and the line of complete initialization is absent, in the first position and after a valid session alike; the output names the fault of the line, neither the standard output nor the standard error holds the random text of the secret file, and no line the module prints holds the address of a session; in the last IOC `snmp3Show` prints the two values |
| T3 | Fixture, MIB names | Cell `mib-names`: a fixture MIB placed in turn in the place of the IOC, of the module and of a stand-in for the system (a directory given with `snmp3Mib path system`), then in two places with different content, then in none; records by name beside records by number; an input record whose type cannot hold the declared type; an output record on a read-only object; a name the MIB does not hold | Linux host, ordinary product | By name and by number read the same value; `snmp3Show` names the place and file, the nearer place when two hold the module; the three wrong records and, with no MIB, every record by name are rejected at initialization and named, and the missing module is named |
| T4 | Fixture, period | Cell `reply-driven`: a record with `SCAN=I/O Intr` on a subscription of 500 ms with a prompt agent, and one on a second address behind the proxy that delays each reply 750 ms; a counter record on the forward link of each; 20 s between two readings | Linux host, ordinary product | Prompt: the agent logs 40 requests, give or take 1, and the counter rises by the same number. Delayed: both numbers lie between 24 and 28 and equal each other give or take 1; SEVR is NO_ALARM in every reading and LCNT is 0. The configured period, timeout and retry count with their scope, and the agent's log of every request, are kept as evidence beside the counts |
| T5 | Fixture, loss and return on a subscription | The same cell: the prompt agent is stopped and started again with its engine ID and the same value, while a subscription of 500 ms on a second address keeps running against its own agent; an agent under SNMPv3 returns with another engine ID, with one value record and one system information record of a subscription on it | Linux host, ordinary product | While away: COMM/INVALID with `no reply`, with the value, PACT, UDF, STAT and SEVR of the record kept in each reading. After the return with the same engine and the same value: NO_ALARM within 30 s, although the value did not change. During the 20 s in which the first agent is away, the agent of the second address logs 40 requests, give or take 1, and its record's counter rises by the same number. After the return with another engine: the value record is COMM/INVALID with `engine ID changed: restart IOC` and keeps its value, the system information record carries the responder's value with that alarm, and the agent logs no request for the value object after the state was settled |
| T6 | Fixture, one request and the order | The same cell: three objects of one subscription through the proxy in mode `pass`, which logs every datagram; their records have one PRIO and PHAS 2, 0 and 1, and a record on the forward link of each takes the next number of a shared counter | Linux host, ordinary product | The number of request datagrams equals the number of processing passes of one record; in every pass the numbers rise in the order PHAS 0, 1, 2 |
| T7 | Initialization | A record with `SCAN=I/O Intr` whose link names a session, a record with `SCAN=1 second` whose link names a subscription, and an output record whose link names a subscription | Linux host, ordinary product | The three are rejected at initialization and named |
| T8 | Fixture, state records | The cell `module-state` with the state databases loaded with `SCAN=I/O Intr`: the endpoint that returns with another engine ID, then `snmp3Stop` | Linux host, ordinary product | `$(P)PeerState` reads `changed` and `$(P)RuntimeState` reads `Stopped` when read at once after the log line and after the command, with no periodic scan on the records |
| T9 | Regression and both forms | `tests/rewrite/run_matrix.py --stages environment,ordinary` on the unchanged and the changed tree; in `shell-config` one IOC with a file and commands in one script | Linux host | The cells of the unchanged tree keep their name and status, and the added cells are PASS; the IOC with both forms reads the objects of both |
| T10 | Units, read only | Two IOCs on the two laboratory units, GET only: one configured by the private file `work/ioc-new/private/config.json` with the records of `work/ioc-new/apcpdu_snmp3/apcpduApp/Db/ap8932_min.template`, one by commands with the same objects given by name through the PowerNet MIB of the application repository (`mibs/PowerNet-MIB` there, read and not changed), the secrets given as the same private files; then, by commands, one record per unit with `SCAN=I/O Intr` on a subscription of 2000 ms with a counter on its forward link, 300 s | Both laboratory units | The two IOCs read the same values for the identity objects and values without alarm for the others; `snmp3Show` names the place and file of the PowerNet MIB and of each MIB it imports; each `I/O Intr` record is NO_ALARM in every reading and its counter rises by the number of replies, recorded with the interval between values beside the 2.0 s and 5.8 s that M4 recorded |
| T11 | Startup time | Two IOCs with 500 input records on 500 objects that the fixture agent serves from a list given to it as its fifth argument (`OBJECTS`, whose row form the source of the agent states), one IOC with the objects by number and one by name through a MIB written for the test with those 500 objects, which lie below `1.3.6.1.4.1.318` because the agent takes listed objects only there; the time from the start of the process to the line of complete initialization, three starts each | Linux host, ordinary product | The two times are recorded beside each other; by name `snmp3Show` reports one start of the probe for names, and by number none |

The mutations are applied one at a time to scratch copies of the changed tree; the exact old and new text of each is written when the code of its part exists (`work/m7-evidence/part-e/mutation-table.json`; the part E record says which rows changed):

- V1: a session ignores its own `timeoutMs` and uses the default; expected failing assertion: T2, the two values.
- V2: a failed command does not set the shell error; expected failing assertion: T2, the wrong IOCs.
- V3: an output record takes a read-only object; expected failing assertion: T3.
- V4: the type of a record by name is not checked against the MIB; expected failing assertion: T3, the wrong input record.
- V5: the search takes the system before the IOC; expected failing assertion: T3, two places.
- V6: the next request leaves on the period without waiting for the earlier one; expected failing assertion: T4, the delayed counts.
- V7: no scan request when a result is staged; expected failing assertion: T4, the counters.
- V8: the refusal rule of the endpoint state is not applied to a request of a subscription; expected failing assertion: T5, no request after the state was settled.
- V9: each object of a subscription is sent alone; expected failing assertion: T6, the datagram count.
- V10: a record with `SCAN=I/O Intr` on a session is accepted; expected failing assertion: T7, that record.
- V11: the range of the period is not checked; expected failing assertion: T2, the two periods.
- V12: no scan request when the state of an endpoint changes; expected failing assertion: T8, `changed`.
- V13: the requester of one address waits while a request of another address is unanswered; expected failing assertion: T5, the count of the second address.

Size of the test, stated before it is built and accepted by the owner on 2026-11-17: three new cells (`shell-config`, `mib-names`, `reply-driven`) and an extension of `module-state`; about 75 checks (T1 12, T2 16, T3 10, T4 6, T5 14, T6 2, T7 3, T8 2, T9 1, T10 7, T11 2); 13 mutation rows; for each part one run on the unchanged code and one on the changed code; the mutation series with one build per row; one run of the ordinary matrix at the end; on the units two read-only IOCs and one run of 300 s. A check, a series or a tool beyond this is not built; a finding outside it is reported.

Left out, with the reason:

- A checker script for a PVA group: this unit makes no group.
- The SCAN alarm of Base after more than 10 scans of an active record: a rule of Base, read from its source; the proxy cannot delay long enough, and the new way does not scan an active record.
- An exact interval between two requests: the criterion is the count over 20 s, which the agent's log gives without a clock of the test.
- Every option of `snmp3Options` in T2: the options are the fields of a profile, whose defaults and ranges the cell `config` asserts for the file; T2 shows that the command reaches the same check.
- A MIB of another vendor: the fixture MIB and the PowerNet MIB on the units cover a MIB without and with imports.
- A link cut or a power cut on the laboratory units: that is M16.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-17T06:04Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The cell `shell-config` (`tests/rewrite/test_shell_config.bash` with `shell_config.pl`), IOCs started from `snmp3ProbePath`, `snmp3Session` and records that name their objects by number, with no file: the five output record types reach the agent and read back (2.5, 41, 123456789012, `abc`, `longer text`); the record behind the reply delayed 750 ms is active right after the put and without alarm after it; the refused SET is WRITE/INVALID with `wrongType index 1`; the SET after the agent stopped is COMM/INVALID with `no reply`; the group of eight ends at `limit=1 splits=3` with `tooBig` on its eighth record under SNMPv2c and under SNMPv3; the inputs carry COMM/INVALID with `no reply` while the agent is away and are without alarm within 30 s of its return. These are the twelve checks; the cell passes its 23 checks (2026-11-17T07:41Z, after the review corrections). On the unchanged tree the 20 checks of the first form of the cell fail, the IOCs ending at `Command 'snmp3ProbePath' not registered`. Evidence: `work/m7-evidence/part-a/unchanged-3.log`, `changed-3.log`, `before-review-fix-1.log`, `changed-5.log`, `RUNS.txt`, `sources.sha256` (the hashes of the run of 07:41Z; `sources-changed-3.sha256` holds those of the run of 06:04Z) |
| T2 | 2026-11-18T09:16Z to 2026-11-18T09:31Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | 12 checks in two cells of the ordinary matrix run `work/matrix-m7-d1/`. In `shell-config`: seven IOCs, each with one wrong line under `on error break` (an unknown option as the first definition and after a valid session, `timeoutMs` 0, a session defined twice, options for an unknown session, an option that a file endpoint cannot take, an unknown algorithm beside a secret file with a known random text), end with exit status 1, the reason line of the module and `snmp3Ioc: startup script failed`; the marker file and the line of complete initialization are absent, no output holds the random text, and no line of the module holds the address; and `snmp3Show` prints `timeoutMs` 500 for one session and 1500 for the two that a pattern set. In `reply-driven`: a subscription under the name of a session, a subscription on an unknown session, and periods of 99 and 3600001 end with exit status 1, the reason line of the module and `snmp3Ioc: startup script failed`, with no marker file and no line of complete initialization. Evidence: `work/matrix-m7-d1/shell-config.log`, `work/matrix-m7-d1/reply-driven.log` |
| T3 | 2026-11-17T20:39Z to 2026-11-17T20:53Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The cell `mib-names` (`tests/rewrite/test_mib_names.bash` with `mib_names.pl`), 10 checks. With the fixture MIB, written without imports, in the place of the IOC, in the `mibs` directory of the module and in a directory given with `snmp3Mib <path> system`, the record by name and the record by number both read 4321 without alarm after 4321 was written, and `snmp3Show` names the place, the file, one module, the identifier and the type `integer` with `typeSource=mib`; an object whose link carries a name and `type=` shows `typeSource=link`. With the MIB as a file of the IOC and a MIB of the same module with another identifier in the system directory, the record by name reads 4321 and the place shown is the IOC's. A text record on an integer object, an output record on a read-only object, a name the MIB does not hold, a name without its index and an input record on an object declared `not-accessible` are rejected and named, and a valid record by name beside them reads without alarm. With the MIB in no place, the two records by name are rejected, the record by number reads without alarm, and the IOC prints `snmp3: MIB module SNMP3-FIXTURE-MIB not found` once. On the unchanged tree 9 of the 10 fail, with the cell in its last form (see the differences of part B). Evidence: `work/m7-evidence/part-b/unchanged-3.log`, `changed-2.log`, `before-review-fix-1.log`, `before-access-rule-1.log`, `changed-10.log`, `RUNS.txt`, `sources.sha256` |
| T4 | 2026-11-18T08:10Z to 2026-11-18T08:25Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The cell `reply-driven` (`tests/rewrite/test_reply_driven.bash` with `reply_driven.pl`), case `period`, 6 checks: two sessions with `timeoutMs` 300 and 2000 and `retries` 0, each with a subscription of 500 ms and one `longin` record with `SCAN=I/O Intr` and a counter on its forward link. In 20.97 s the prompt agent logs 42 requests and the counter rises by 42 (41.9 periods); the agent of the second address, behind a proxy that delays each reply 750 ms, logs 27 requests and its counter rises by 27 (25.8 per 20 s); the delayed record is NO_ALARM with LCNT 0 in all eleven readings. On the unchanged tree the 29 checks of the first form of the cell fail, the IOCs ending at `Command 'snmp3Subscription' not registered`. Evidence: `work/m7-evidence/part-c/unchanged-1.log`, `changed-5.log`, `RUNS.txt`, `sources.sha256` |
| T5 | Same run as T4 | Same as T4 | Pass | Cases `loss` and `engine`, 14 checks. With the agent of the first address stopped, its record is INVALID COMM `no reply` in eleven readings with its value, PACT 0 and UDF 0, and its counter rises at least 20 times in 20 s; the agent of the second address logs 42 requests in 20.94 s and that counter rises by 42; after the first agent is started again the record is without alarm within 30 s with the value it had and a risen counter. Under SNMPv3, after the agent returned with another engine ID and the value 77 and the endpoint settled as `changed`, the value record is INVALID COMM `engine ID changed: restart IOC` with -123, the system information record carries that alarm with 77, and in the 5 s after the state settled every request at the agent asks for 1 object. Evidence: as T4 |
| T6 | Same run as T4 | Same as T4 | Pass | Case `one-request`, 3 checks: three records of one subscription of 2000 ms with PHAS 2, 0 and 1 through a proxy that logs every datagram. Right after a pass the number of GET datagrams at the proxy equals the number of passes of the first record, at least 3, and the record that compares the three numbers of the shared counter has counted 0 passes out of the order PHAS 0, 1, 2. After the three records were taken off the list by `SCAN` `Passive`, the proxy sees no datagram in 5 s. Evidence: as T4 |
| T7 | Same run as T4 | Same as T4 | Pass | Cases `wrong-records` and `refused`, 5 checks: a record with `SCAN=I/O Intr` whose link names a session, a record with `SCAN=1 second` whose link names a subscription, an output record whose link names a subscription and a record of a subscription with `group=` are named in `snmp3: record initialization rejected:` lines, and a valid record on the subscription beside them is not; two records of one subscription on an address whose queue takes one request are both INVALID READ `request not admitted`. Evidence: as T4 |
| T8 | 2026-11-18T16:24Z to 2026-11-18T16:39Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The cell `module-state` (`tests/rewrite/test_module_state.bash` with `module_state.pl`), 4 checks, with `snmp3Runtime.db` and `snmp3Endpoint.db` of the endpoints A and B loaded a second time with `SCAN=I/O Intr`. Read at once, without a wait: after the group of eight on A was rejected three times, `$(P)BatchLimit` is 1 and `$(P)BatchSplits` is 3; after the log line of endpoint B, which returned with another engine ID, `$(P)PeerState` is `changed`; after `snmp3Stop`, `$(P)RuntimeState` is `Stopped`; the `SCAN` field of each reads `I/O Intr`. In a third IOC, whose group of eight with `PINI=YES` on a session with a community is rejected at its first request, the two records read 4 and 1 after the start. On the unchanged tree the first three fail, the records standing at `Passive` with their first values, and the 28 other checks of the cell pass on both trees. Evidence: `work/m7-evidence/part-d/unchanged-1.log`, `before-review-fix-2.log`, `changed-4.log`, `RUNS.txt`, `sources.sha256` |
| T9 | 2026-11-18T17:43Z to 2026-11-18T17:58Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | `run_matrix.py --stages environment,ordinary` on the changed tree: 48 PASS and `tsan` NOT APPLICABLE; the 45 cells and `tsan` of the M18 run on the same Base (`work/matrix-m18-2/cells.tsv`) keep name and status, and `shell-config`, `mib-names` and `reply-driven` are added and PASS. In `shell-config` the IOC with a file and a command in one startup script reads one record of each form without alarm, with and without `deadline_ms`. Evidence: `work/matrix-m7-e1/cells.tsv`, `work/matrix-m7-e1/shell-config.log` |
| T10 | 2026-11-18T18:29Z to 2026-11-18T18:35Z | Both laboratory units, read only, ordinary product of the tree at commit `c3dc0e8` | Pass | 7 checks, read from the samples of two production IOCs that send GET requests only. The IOC configured by the private file with the records of the application template, after 40 s: the four identity records and the two value records of each unit are without alarm. The IOC configured by commands, with the same six objects of each unit given by name through the PowerNet MIB of the application repository, 31 samples in 301 s: the four identity values of each unit equal the ones of the first IOC, and all records are without alarm in every sample. `snmp3Show` reports one start of the probe, the type source `mib` for all 14 objects, `PowerNet-MIB` from the place of the IOC, and `RFC1155-SMI`, `RFC1213-MIB`, `SNMP-FRAMEWORK-MIB` and `SNMPv2-SMI` from the system directories. One record per unit with `SCAN=I/O Intr` on a subscription of 2000 ms is without alarm in every sample, and its counter rises by 151 on the first unit and 150 on the second in 301.0 s, 150.5 periods: an interval of 1.99 s and 2.01 s, where M4 recorded 5.8 s and 2.0 s for a record with a periodic scan of the larger set of objects. Evidence: `work/m7-evidence/part-e/t10-summary.txt`, `RUNS.txt`; the samples, with the values and the addresses, stay in `work/m7-units/private/run-2/` |
| T11 | Same run as T3 | Same as T3 | Pass | The same cell, 2 checks: two IOCs with 500 input records on 500 objects that the fixture agent serves from a list, three starts each. By number the time from the start of the process to the line of complete initialization is 0.661 s, 0.646 s and 0.655 s and `snmp3Show` reports `probeStarts=0`; by name through a MIB of those 500 objects it is 0.722 s, 0.749 s and 0.736 s with `probeStarts=1`; in the last start of each the first record reads its value without alarm. On the unchanged tree both checks fail. Evidence: as T3 |

##### Closure Evidence

- Completion Criteria checked on 2026-11-18 against the Verification Results: an IOC from commands and record links alone, with the twelve checks taken from three cells (T1); the values of `snmp3Options`, the wrong commands and the secret that stays out of the output (T2); a record by MIB name with its type from the MIB, the three places in their order, and the rejections with the missing module named (T3); the start with 500 objects by number and by name, with one start of the probe (T11); one processing per request at the period and, with a delayed reply, one per reply without the scan alarm of Base (T4); the loss and the return of a unit, another address that keeps its period, and a unit that returns with another engine ID (T5); one request for the objects of a subscription and the order by PHAS (T6); the rejected records and the period outside its range (T7, T2); the state records with `SCAN=I/O Intr` (T8); the cells of the ordinary stage with their names and statuses and the IOC with a file and commands (T9); the two laboratory units, read only (T10); and the documentation of the commands, the link, the MIB search, the subscriptions, the two tables and the procedure (`docs/snmp-rewrite-config.md`, `docs/snmp-rewrite-contract.md`, `docs/snmp-record-behavior.md`, `docs/snmp-worker-reference.md`, `docs/configure-procedure.md`). The criterion of T4 names 40 requests in 20 s; the cell compares with the time that passed, as the differences of part C say.
- Review: each part had third-person and second-person passes before its commit, 25 in all (A 6, B 8, C 4, D 3, E 4); the items they raised were applied, and the last pass of each kind on each part returned no finding above the floor.
- Landing: the changes are the commits `1a0b861` (commands and record links), `4228458` (MIB names), `4ade9d1` (subscriptions), `5308bf4` (state records), `c02c65c` (the cell of the loss case) and `722d085` (the procedure and the two tables); the register records are `c6917a8`, `a0a5c67`, `a7d9f5f`, `c3dc0e8` and `6804cb9`; the `CHANGELOG.md` entry `0.0.7` is commit `ddbedeb595ea089d7746a8d33a119767b3b828bf`; all were pushed to `origin/master`. After `git fetch`, `git rev-parse HEAD origin/master` printed `ddbedeb` twice and `git diff --name-only e65b032 origin/master` listed the 46 paths of these commits (observed 2026-11-18T23:17Z).
- Tag: the annotated tag `0.0.7` (object `563b575200a04ff3e34ede741528e7bcbde9183e`) names `ddbedeb`, the commit that holds the `CHANGELOG.md` entry, created and pushed under the owner's tag authority of 2026-11-18. Recheck with `git ls-remote --tags origin refs/tags/0.0.7 'refs/tags/0.0.7^{}'`, which printed that object and the peeled commit at 2026-11-18T22:18Z. The tagged tree also holds the code of M16, which is not closed; the `CHANGELOG.md` entry `0.0.4` names it as included and not yet verified on a unit.
- Issue #7 was closed as completed on 2026-11-18T23:17Z, after its title and body were rewritten for the widened scope, with the acceptance criteria checked and the release tag named, and a closing comment was posted.
- The `CHANGELOG.md` entry was committed without a second-person pass, by the owner's decision of 2026-11-18.
- Shown by execution on the owner's word of 2026-11-18 (`work/m7-evidence/closure/RUNS.txt`):
  - A SET through a link that names its object by MIB name, on the units (D8, D9): on the unit without load, outlet 8 read off, `immediateOn` completed without alarm and the unit showed on after 0.6 s, and `immediateOff` restored it. On the loaded unit, outlet 8 read off, `immediateOn` completed without alarm in 0.14 s and the unit showed on after 1.5 s.
  - The SCAN alarm of Base: a record with `SCAN=.1 second` whose reply takes 2 s shows SCAN/INVALID with `Async in progress` and LCNT 11 once it has a value and was scanned more than ten times while active; the record of a subscription beside it has LCNT 0 in every sample.
  - The reports under the output redirection of the IOC shell: `snmp3Show * 0 > file` leaves an empty file and prints to the standard output, where `dbl > file` of Base fills its file.
  - `engine-one-object` on requests of two objects: on a subscription whose requests hold two objects the check fails with `20 objects in 10 requests`. No change of the product reaches that state after an engine ID changed: with the refusal removed in the requester and in the worker the endpoint never settles, because the refusal of the worker is what reports the change.
  - A database built twice in one process: a scratch mode of the lifecycle test program builds a database with one record on a subscription twice. The second build rejects the record, because the configuration is closed after the first run and a record link cannot define its object again, so no cycle of a subscription meets a list that Base freed; the process ends with the runtime `Stopped`. A definition by record link is made once in a process, which only a test program that builds the database again can meet.
- A fault of the write check, not of the product: the driver of the check was started a second time over the step files of its first start and took their markers for its own, so on the loaded unit it sent `immediateOn` and `immediateOff` to outlet 8 without waiting for the first read. Outlet 8 of that unit, on in normal state by the owner's word, was off from about 2026-11-18T23:36Z until 2026-11-18T23:39Z, when `immediateOn` was written once on the owner's word and read back as on. The driver now makes a new step directory for every start and stops when it exists. The cycle of off and on that the second unit ran was not repeated on the loaded unit.

##### GitHub Projection

Title: Configure by shell commands, name objects by MIB, and process records on reply arrival
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: closed (completed)
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-18T23:17Z; issue updatedAt 2026-11-18T23:17:13Z; label, assignee jeonghanlee and milestone unchanged; title and body carry the widened scope, the checked acceptance criteria and the release tag. The milestone, renamed 0.1.0, was read at 2026-11-20T17:24Z.

#### M8 - GETBULK table reads

Origin: 0.1.0 / M7
Identity History: M7 -> M8 (baseline row inserted before it, 2026-11-10)
GitHub Issue: #8 - https://github.com/jeonghanlee/snmp3/issues/8
Status: Complete

##### Summary

A 24-outlet PDU exposes its outlets as table columns, and the module reads one record per binding; the scheduler already batches the bindings of one address into one GET. SNMPv2c and SNMPv3 offer GETBULK, with which one request names the first OID of a column and returns the following rows. The request is then smaller (one OID in place of 24); the number of requests does not fall, because a group is already read with one GET. This unit makes the worker send GETBULK for a batch of consecutive instances of one column and map the rows onto the bindings (D41). The records, the database and `group=` do not change.

##### Scope

- Worker: recognise a batch of consecutive instances of one column (same base OID, index rising by one), build one GETBULK request for it and map the returned rows onto the bindings by the OID of each row (the base OID and the index), never by position.
- Response checks for GETBULK: a missing row gives noSuchInstance for its binding, fewer rows than asked is taken as tooBig and uses the halving of M4, a row beyond the column gives noSuchInstance for the bindings left (D41 point 2). The check of tag and storage stays.
- A counter `bulks` per endpoint in `snmp3Report` and in the state records of M18 (D41 point 3).
- A SNMPv1 profile never sends GETBULK (D41 point 4).

Out of scope: a table binding kind or any change of the configuration or the database, sparse tables, discovery of table size, and the learning of an agent limit across restarts.

##### Completion Criteria

- The fixture agent's outlet column of 24 rows is read with one GETBULK where the advertised size allows, the values equal those of the GET path, and `bulks` counts the request.
- The irregular replies of D41 point 2 give the stated results on the fixture agent.
- A SNMPv1 profile reads the same column with GET and `bulks` stays zero.
- On both laboratory units a column of outlets fills without alarm with `bulks` above zero (D41 point 5), or, if a unit does not answer GETBULK, the observed reply is recorded and the records still fill by GET.

##### Dependencies And Decisions

- M4 must be Complete; the response size and reduction rules are shared.
- D41 fixes the decisions of this plan.
- Hypothesis H1, that both units answer GETBULK, is checked read-only with a bulk read on each unit (D8 permits reads) before T4 is run; its result is recorded in T4.
- Differences between the accepted plan and the work as run, accepted by D43:
  1. The GETBULK request and the mapping of the rows are made in `Native.cpp`, in the worker, as D41 point 1 says. The scheduler holds only the count `bulks` and shares the decision with the worker through one function, `consecutiveColumn` in `Binding.h`; item 2 of the plan wrote that the scheduler detects the batch.
  2. The report that shows `bulks` is `snmp3RuntimeReport`, not `snmp3Report` as the plan wrote: a new line `snmp3 bulk:` after the `snmp3 batch:` line, with the existing lines unchanged, and a new record `$(P)Bulks`.
  3. T3 holds 28 checks in three cases, not about 10: the values, the alarm messages, the two counts and the agent command are checked for each round.
  4. The reply that stops short is made with the `missing` mode of the UDP fault proxy. The plan named a small message size too: the Net-SNMP fixture agent answers `genErr index 0` to a GETBULK it cannot fit, observed on 2026-11-21, and does not cut the reply. The module reports `genErr` as it is and does not halve for it.
  5. N2 and N6 of the mutation series had a first prediction that was wrong (N2: the request size falls to one value, which is sent as a GET; N6: the alarm message stays empty when the request is not sent). The first prediction is in `mutation-table-1.json`, the corrected one in `mutation-table-2.json`, and both were run again with the same result.
  6. T4 needed a run configuration of its own, because the measurement IOC has no `group` and reads one value per request: `work/m8-units/run_ioc.sh` with the 24 outlet records of one column in one group.
  7. The fixture agent gained a column of 24 rows, `1.3.6.1.4.1.53864.5.<row>`, and a `command` key in its `agent_handler` event line.
  8. `bulks` counts the requests handed to the worker as one GETBULK, not the requests sent: an SNMPv3 unit that does not answer the request for its engine ID leaves the GETBULK unsent and still raises the count (shown with a unit that did not answer, `bulks=1`). The four texts that name the count say so (`CHANGELOG.md`, `snmp-record-behavior.md`, `snmp-worker-reference.md`, `snmp3Endpoint.db`) and the comments in `Binding.h` and `StateSupport.cpp`; D41 point 3 wrote "requests sent as GETBULK". The owner chose this over counting in the worker, which would change the reply frame between worker and IOC.
  9. The use of GETBULK is described in `docs/snmp-rewrite-config.md`, as the plan said, and also in `docs/snmp-record-behavior.md` and `docs/snmp-worker-reference.md`.
  10. The error index of a reply is checked against the one variable of a GETBULK request, not against the number of bindings; before, a reply with status genErr and error index 2 was accepted for a GETBULK of 24 rows and rejected for a request of one value. The case `bulk-index` of T1 (fault proxy mode `controlled` with `bad-error-index`) checks it; T1 holds 8 cases, not the 5 of the plan (with difference 11).
  11. The rows of a GETBULK reply must rise over the whole reply: a first version checked the order only until every binding was reached, so a reply whose rows were turned around was accepted as a success in which all but one binding were NoSuchInstance (shown with the fault proxy mode `reorder`); a repeated row was already rejected. Every row is now checked and both end as ResponseRejected. The cases `bulk-turned-around` and `bulk-repeated` of T1 check it.
- Observed on 2026-11-21 by read-only reads of both units: both answer GETBULK (H1); a request for 61 rows is answered with 52 rows and no error status, so a unit cuts a reply that does not fit (H2); both report 2000 for `snmpEngineMaxMessageSize.0`. The last value is the premise of M21.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-21, with decision D41 and the size of the checks stated in this plan
Implementation Authorization: 2026-11-21
Superseded Plan Artifacts: none

1. `snmp3App/native/Native.cpp`: build a GETBULK PDU (`SNMP_MSG_GETBULK`, non-repeaters 0, max-repetitions from the batch size) for a batch of consecutive instances of one column, and replace the positional OID check for such a request by the mapping of each row to its binding by OID, with the results of D41 point 2. Closed by T1.
2. `snmp3App/src/Scheduler.cpp` and `Binding.h`: detect the consecutive batch, keep SNMPv1 on GET, treat a short reply as tooBig for the halving of M4, and count `bulks`. Closed by T2 and T3.
3. `snmp3App/src/StateSupport.cpp`, `Register.cpp` and the report: the `bulks` item. Closed by T3.
4. `tests/rewrite/NativeTest.cpp` and `test_native.py` (the Worker layer, against the fixture agent) and `tests/rewrite/SchedulerTest.cpp` (the Scheduler layer): the cases of T1 and T2. Closed by T1 and T2.
5. A matrix cell `getbulk` in `tests/rewrite` that runs the IOC against the fixture agent and checks the records, the report and the state records, with a mutation series by `scripts/build-mutants.py`. Closed by T3.
6. Documentation: `docs/snmp-rewrite-config.md` and `CHANGELOG.md` state when GETBULK is used and what `bulks` counts. Closed by the second-person pass.
7. Both units, read-only bulk read first (H1), then the IOC run. Closed by T4.

Size of the checks, stated before the build and widened only by the owner: T1 5 cases and T2 4 cases, T3 about 10 checks in one cell with one mutation series of 7 mutants and their predictions written first, and T4 one run on each unit. The matrix runs once unchanged and once per mutant for the new cell only, then once in full at the end.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Worker | `NativeTest` against the fixture agent: a column of 24 rows by GETBULK; a partial column; a gap row (an instance left out of the objects file); a reply past the column (endOfMibView, as observed on 2026-11-21: 30 rows asked gives 24 rows and endOfMibView); the values against the GET path | Linux host, ordinary product | Each row reaches its own binding by OID, the gap and the rows past the column give noSuchInstance, values equal the GET path |
| T2 | Scheduler | `SchedulerTest`: a batch of consecutive instances is sent as one GETBULK and a batch with a break is not; a reply with fewer rows than asked is taken as tooBig and halves the limit of M4; a SNMPv1 profile sends GET; `bulks` counts the GETBULK requests | Linux host, ordinary product | Each case gives the result of D41 points 1 to 4 |
| T3 | IOC | New matrix cell `getbulk`: the IOC with a database of 24 consecutive outlet records against the fixture agent, with the checks on records, `snmp3Report` and the state records; the short reply is made by the means observed first (a profile with a small message size, or the UDP fault proxy of the request-sizing cell) and that means is recorded in the result; a mutation series of 7 mutants (no GETBULK, wrong max-repetitions, gap not noSuchInstance, short reply not tooBig, past-column not noSuchInstance, SNMPv1 sends GETBULK, `bulks` not counted) | Linux host, ordinary product | Cell passes unchanged; each mutant fails the check predicted for it |
| T4 | Device | Read-only bulk read on each unit (H1), then the outlet column on both units | Laboratory IOC, both units | Column fills without alarm and `bulks` above zero, or the observed reply recorded |
| T5 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` | Linux host | All cells PASS |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-22T08:19Z | Linux host, ordinary product, fixture agent | Pass | `test_native.py --phase adapter` on the final sources (hashes in `sources-3.sha256`): 830 checks, 0 failing. Before the code 6 failing (the cases `bulk-full`, `bulk-partial`, `bulk-gap` and `bulk-past` sent a GET, which is 4 checks, and in `bulk-gap` and `bulk-past` the missing rows gave NoSuchObject, which is 2 checks); the case `bulk-index` added after the third-person pass (difference 10) failed alone, 1 check, before its fix (`t1-red-2`), and the case `bulk-turned-around` added after the second-person pass (difference 11) failed alone, 1 check, before its fix (`t1-red-3`); local evidence `work/m8-evidence/t1-red-1`, `t1-red-2`, `t1-red-3` and `series-final-2/t1`, index `RUNS.txt` |
| T2 | 2026-11-22T08:34Z | Linux host, ordinary product | Pass | `snmp3SchedulerTest`: 2117 checks, the four cells `bulk-consecutive`, `bulk-break`, `bulk-version-one`, `bulk-halves` among them; they did not compile before `bulks` existed |
| T3 | 2026-11-22T08:19Z | Linux host, ordinary product, fixture agent and UDP fault proxy | Pass | Cell `getbulk` on the final sources (`series-final-2/t3`): 3 cases, 28 checks, 0 failing; before the code the cases were incomplete (no `snmp3 bulk:` line, no `Bulks` record). Mutation series on a snapshot of the sources of 2026-11-21 (`sources-1.sha256`): unchanged copy 0 failing, N1 to N7 each failed exactly the checks predicted, N2 and N6 after the corrected prediction (difference 5). The final sources differ from that snapshot only in the lines of the error index test and of the whole-reply row order test of `Native.cpp` (differences 10 and 11), three comments (`Binding.h`, `StateSupport.cpp`, `snmp3Endpoint.db`), the `DESC` of `$(P)Bulks`, and the new cases of `test_native.py`; no mutated line is among them, and the series was not run again |
| T4 | 2026-11-22T08:19Z (first run 2026-11-22T00:54Z, same result) | Laboratory IOC `snmp3Ioc`, both units, read-only (GET and GETBULK only) | Pass | Per unit: 24 records read, all `NO_ALARM`, no message, `bulks` 1 in the report and in `$(P)Bulks`, no halving, the values equal those of a `snmpbulkget` of the same column; run files private under `work/m8-units/private` |
| T5 | 2026-11-22T08:34Z | Linux host | Pass | `run_matrix.py --stages environment,ordinary` on the final sources: 50 PASS and 1 NOT APPLICABLE (`tsan`, by design), `work/m8-evidence/matrix-changed-3` (earlier runs on earlier sources: `matrix-changed-1` and `-2`, same result) |

##### Closure Evidence

- Completion Criteria checked on 2026-11-22 against the Verification Results: the fixture agent's column of 24 rows is read with one GETBULK, its values equal those of the GET path and `bulks` counts the request (T1, T3); a missing row, a row past the column and a reply that stops short give the results of D41 point 2, and a reply whose rows turn around or repeat is rejected (T1, T3); a SNMPv1 profile reads the same column with GET and `bulks` stays 0 (T2, T3); on both laboratory units the 24 outlet records of one column filled without alarm with `bulks` 1 and the values of a `snmpbulkget` (T4).
- Review: the plan had 2 second-person passes after its first reading; the implementation had 3 third-person passes, which ran inputs the cells did not hold (v3 authPriv, a small message size, two-row edge cases, an error index past the request, a unit that does not answer) and found the count that is made at hand-over and the error index test, both treated as in differences 8 and 10, the missing entry in the configuration document, and the stale limit text of `CHANGELOG.md`; the documents had 5 second-person passes, which found the wording on writes, the outcomes of the native reference and, by running replies, the row order test (difference 11); the register of the results had 3 second-person passes, which corrected a count and the run that the results cite.
- Landing: the changes are the commits `ba7cec5` (the worker, the scheduler count, the report line, the state record and the cell), `3e16ec9` (the `CHANGELOG.md` entry `0.0.9`), `8dc01ab` (rows of a reply must rise), `6aba9b0` (the documents) and `e6a0e3f71e3a75890fe1aae93b32f1a76115864c` (the results and the differences in the register), all pushed to `origin/master`. After `git fetch` at 2026-11-22T09:13Z `git diff origin/master` over the committed paths printed nothing and `origin/master` held `e6a0e3f`.
- Tag: the annotated tag `0.0.9` (object `e4d7527a66a998be8119bf0a79b3707bd9cf8b43`) names `e6a0e3f`, created and pushed under the owner's tag authority of 2026-11-22. Recheck with `git ls-remote --tags origin refs/tags/0.0.9 'refs/tags/0.0.9^{}'`, which printed that object and the peeled commit at 2026-11-22T09:13Z.
- Issue #8 was closed as completed on 2026-11-22T17:11Z under the owner's issue authority, after its body was rewritten for the change as made (the table binding kind of the first plan is replaced) with the seven acceptance criteria checked, and a closing comment naming the tag was posted. The body read back equals the prepared text.
- Not shown by a mutation of the series: the state record `$(P)Bulks` (its text and its reading by an unknown endpoint), the guard of the last arc 4294967295 and the case `bulk-repeated` (the unfixed code already rejected it). Known limits in `CHANGELOG.md` `0.0.9`: a request of more rows than one reply holds was not run through the module on the units, and a group that mixes columns is read with one GET.

##### GitHub Projection

Title: Read table columns with GETBULK
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: closed (completed)
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-22T17:11Z; issue updatedAt 2026-11-22T17:11:34Z; title, label enhancement, assignee jeonghanlee and milestone 0.1.0 unchanged; the body carries the change as made and the checked acceptance criteria, and one closing comment names the tag.

#### M22 - Race and lock review of the module

Origin: 0.1.0 / M22
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The IOC process of the module runs more than one thread: the threads of Base that scan and process the records, and the servicing thread `snmp3Runtime` that the runtime creates. They share the scheduler, the runtime state, the table of the peers and the configuration, which are guarded by mutexes and atomic values. No check of that guarding by a tool exists: the cell `tsan` of the matrix is NOT APPLICABLE ("no thread sanitizer build tool exists"), D37 names the missing run as a known limit of the release, and the sanitizer builds that were run (address and undefined behavior) do not find a data race. The thread sanitizer builds and runs on this host (D45). This unit reviews all shared state and all locks of the module once, fixes what the review confirms, and makes the cell `tsan` a real cell that runs the test programs of the module under the thread sanitizer (D44, D45).

##### Scope

- A review, in one reading, of every mutex, atomic value, condition and structure that more than one thread can reach in `snmp3App/src` (the scheduler, the runtime, the supervisor, the peers, the configuration, the record contexts, the device support and the state support) and of what `snmp3App/native` shares between its owner thread and its callbacks: the guard of each, the lock order, data read or written without its guard, a callback called with a lock held, and the lifetime of an object that two threads hold.
- A classification of every candidate as a confirmed defect, a hypothesis or an owner decision, with its place in the code; the confirmed defects are fixed at once, each with a check or a run that fails before the fix.
- The thread sanitizer on the C++ test programs of the module (D45 point 2), in a new cell `tsan` of the matrix in place of the cell that is NOT APPLICABLE, with a suppression file for Base and Net-SNMP frames only.

Out of scope: the internals of Net-SNMP, EPICS Base and the C library, where a report is recorded and not fixed; a change of the threading model; performance work; and the worker processes, which run one thread each.

##### Completion Criteria

- The shared structures and locks of the files named in the scope are listed in the detail with their guards, and every candidate is classified.
- Each confirmed defect is fixed with a check that failed before the fix and passes after it, or the owner records it as a limit with a decision.
- The cell `tsan` builds the module and its test programs with the thread sanitizer and runs them, and no report has a frame in `snmp3App`; two deliberate races, one in the scheduler and one in the record requests, are reported by it (a negative control for each); the cell is NOT APPLICABLE only where the instrumented products are. This unit checks the cell on Debian 13; the Rocky Linux 8.10 host is covered at the release (M11).
- The tests and the matrix pass as before, the ASan and UBSan stage included.

##### Dependencies And Decisions

- Work ordering: M8 is Complete first (D44); the review reads the scheduler and the worker path as M8 left them.
- D44 fixes the scope and the order; D45 fixes four points after the first pass of the plan review.
- First pass of the plan review (2026-11-22, read only), the result the plan rests on: the thread sanitizer builds and runs on this host; the structures and locks of the module are the scheduler (`Scheduler.mutex`, `sizing`), the runtime (`lifecycleMutex`, `operationMutex`, `stateMutex`, `passes`), the record requests (`Requests.mutex` and its condition), the peers (`Peers.mutex`, the observer), the supervisor (`reportMutex`, `stopping`), the configuration (`Config.mutex`) and the wake descriptor; the order read in the code is record lock, then `Requests.mutex`, then the state lock of the runtime or `Scheduler.mutex`, and `operationMutex` before `Requests.mutex`, `Config.mutex` and the peers, with no edge in the opposite direction; `scanIoRequest` takes no mutex and `scanAdd` calls `interrupt` without a list lock (read in the source of Base 7.0.10), so the requests hold their lock across them without an order conflict.
- Candidates after that pass: confirmed, the reason of the cell `tsan` (it says that no tool exists); hypotheses with the next check the thread sanitizer: the reads of `scheduler` and `supervisor` in `Runtime::stop` against `Runtime::bind`, the read of the notifier context in `Scheduler::release`, and the fields of a record context that `DeviceSupport.cpp` reads and writes without `Requests.mutex` under the call-back state and the record lock; the field by field table is T1.
- Differences between the accepted plan and the work as run, accepted by D46:
  1. The case `wake-loop` of `test_records.py` is replaced by `stop-queued`: it measures latencies with bounds of 2 to 40 ms, and under the thread sanitizer 8 of its checks failed on the bounds without any report.
  2. The fixture agent is copied from the ordinary products and not built with the thread sanitizer: built with it, the agent does not stop on SIGTERM within the 8 s that the runners allow, and every runner failed its `normal-stop` check. The agent holds no code of the module.
  3. `tests/rewrite/tsan.supp` is read by the judge `tsan.pl` and not by the thread sanitizer: a suppression of the sanitizer names a module or function and the report of the shutdown of Base shows only `epicsMutexLock` of libCom, so such a suppression would also hide a lock-order inversion of the module.
  4. The judge counts the frames of the access and lock stacks only; its first version also counted the stack that shows where a thread was created and classified one report of Base, whose thread was started by `main` of `RecordTest.cpp`, as a report of the module.
  5. The cell `tsan` is NOT RUN in a run of the matrix that has no instrumented stage and NOT APPLICABLE where the policy excludes the environment; it was NOT APPLICABLE in every run before.
  6. The repair of `build_r5_sanitizers.py` needed the two causes of D45 and nothing more; the ASan and UBSan products build in 69 s and the instrumented cells of the matrix pass.
  7. The two negative controls were reported as predicted: 6 reports with a frame of `Scheduler::admit` and 115 with a frame of `Requests::admit` (run `work/m22-evidence/cell-4`; 6 and 112 in `matrix-2`).
  8. No defect of the module was confirmed, so this unit changes no code of the product and takes no `CHANGELOG.md` entry and no tag.
  9. A change of a test outside the plan, for the failure that the first run of the matrix showed (the observation of 2026-11-23): the case `ambiguous` of `tests/rewrite/QualificationTest.cpp` takes ChannelFailure as well as WorkerFailure for the SET that was lost with its worker, as the check of the outcome of a group that loses its worker and the read of a lost worker in the same file already do. The case then passed in 450 of 450 runs; before the change it failed in 9 of 611 runs on the same tree.
  10. The two negative controls are not made by `build-mutants.py` (item 4 of the plan): `run_control` of `tests/rewrite/test_tsan.bash` copies the tree and replaces the one line that holds the lock with `tsan.pl apply`, which fails unless the text occurs exactly once, and `tsan.pl frames` checks that a report shows a frame of the function that lost its lock.
- Observed 2026-11-22 (read only, with gdb on the sanitizer products): every report of the thread sanitizer that the cell lists (14 in the runs of the table) is a lock-order inversion inside EPICS Base at the shutdown of an IOC: `testIocShutdownOk`, `iocShutdown`, `callbackCleanup`, the destructor of `timerQueueActiveMgr`; no frame of the module is on the stack. It is listed in `tsan.supp`, not fixed (out of scope).
- Observed 2026-11-23, outside the plan: the case `ambiguous` of the cell `qualification` failed in about 1.5 percent of its runs and ended with `unexpected terminal outcome` after 22 checks, on the tree of the commit `be041e9` (9 of 611 runs, among them one run of the full matrix) and on the tag `0.0.8` (8 of 550 runs), so it is older than the GETBULK change. Cause, from 4 failing runs of a copy of the tag whose test printed the outcome: the SET that is lost with its killed worker ended as ChannelFailure, and the case expected WorkerFailure only. `Supervisor::step` gives ChannelFailure when it reads the closed channel before it reaps the worker and WorkerFailure when it reaps first; the record shows the same COMM alarm for both, and two other cases of the same file take either. Not a defect of the module; the test is changed (difference 9).
- This unit changes the product code only through the defects it fixes; it then adds a `CHANGELOG.md` entry and takes the next free tag at its closing (D31), and otherwise takes neither.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-22, with D44, D45 and the size of the checks stated in this plan
Implementation Authorization: 2026-11-22
Superseded Plan Artifacts: none

1. The table of T1: every field of `RecordContext`, `Cycle` and the runtime, scheduler and peer state that more than one thread reaches, with its writers, its readers and the guard, written in this detail from `Request.cpp`, `DeviceSupport.cpp`, `Runtime.cpp`, `Scheduler.cpp`, `Peer.cpp` and `Supervisor.cpp`. Closed by T1.
2. `tests/rewrite/build_r5_sanitizers.py`: the source list of `libsnmp3.so` gains `Peer` and `StateSupport`, and `-std=c++11` gives way to the standard of the product, so that the ASan and UBSan products build again; further breaks that the build shows are repaired the same way. Closed by T4.
3. `tests/rewrite/build_tsan.bash`: builds with `-fsanitize=thread`, the way the repaired `build_r5_sanitizers.py` builds the ASan products, the libraries `libsnmp3`, `libsnmp3Wire` and `libsnmp3Native`, the programs `snmp3Worker`, `snmp3NativeProbe` and `snmp3NativeAgent`, which every one of the five runners requires in its products directory, `snmp3Ioc`, which `test_record_shutdown.py` and `test_record_startup.py` require besides, and the eight test programs of D45 point 2. Closed by T3.
4. `tests/rewrite/test_tsan.bash` with a Perl judge and `tests/rewrite/tsan.supp`: runs the programs with `TSAN_OPTIONS`, collects the reports, fails on a report with a frame in `snmp3App`, lists every suppressed report. Five runners that take `--products` with the thread sanitizer products start six of the programs: `test_supervisor.py --ioc` (`snmp3SupervisorTest` and, only with `--ioc`, `snmp3RuntimeTest`), `test_qualification.py` (`snmp3QualificationTest`), `test_record_shutdown.py` (`snmp3ShutdownTest`) and `test_record_startup.py` (`snmp3StartupTest`), each in its default of all cases, and `test_records.py --case <case>` (`snmp3RecordTest`) for seven of the 29 cases of `RECORD_CASES`, chosen for threads that meet: `active`, `rebuild`, `stop-inflight`, `stop-enqueue-failed`, `stop-downstream`, `live-detach` and `wake-loop`; whether the other 22 cases follow is for the owner to decide when these are clean. `snmp3LifecycleTest`, which `test_lifecycle.bash` starts from the fixed directory `bin/<arch>`, and `snmp3SchedulerTest`, which takes no argument or the name of one cell and has no ordinary runner, are started by the cell itself from the thread sanitizer products, the first as `test_lifecycle.bash` starts it; those runners are not changed. The two negative controls are copies of the tree with a lock taken out (by `build-mutants.py`) that the cell must report. Closed by T3.
5. `tests/rewrite/run_matrix.py`: the cell `tsan` replaces the record that is NOT APPLICABLE, runs under the policy of the instrumented products, and its comment in the head of the file changes. Closed by T3 and T4.
6. Each confirmed defect is fixed in the file that holds it, after a check that fails before the fix. Closed by T2.
7. `docs/introduction.md` and `docs/snmp-rewrite-contract.md` stop excluding the thread sanitizer from the qualification and name the cell; the known limit of the release notes (D37) changes with the result. Closed by the second-person pass.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Review | The field by field table of item 1, and the classification of every candidate, recorded in this detail | Source of `snmp3App/src` and `snmp3App/native` | Every shared field listed with its guard, every candidate classified |
| T2 | Real path | For each confirmed defect, the check or the run that fails before the fix and passes after it | Linux host, ordinary product | Fails before, passes after |
| T3 | Thread sanitizer | The cell `tsan`: the build with the thread sanitizer, the eight test programs, and the two negative controls | Debian 13 host, products built with `-fsanitize=thread` | No report with a frame in `snmp3App`, every suppressed report listed with its reason, both controls reported |
| T4 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary,instrumented` on the final sources | Debian 13 host | All cells PASS, the ASan and UBSan cells included, `tsan` PASS |

Size of the checks, stated before the build and widened only by the owner: T1 one table; T2 one check for each confirmed defect (none to three are expected), each seen failing before its fix; T3 one build, the eight programs started by eleven runner calls (the record test in seven cases) and two direct starts, two negative controls with their predictions written first and one run of the cell on the unchanged tree; T4 one run of the matrix at the end.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-23 | Source of `snmp3App/src` and `snmp3App/native` | Pass | The table below; every candidate of the first pass is classified: no data race of the module is confirmed |
| T2 | 2026-11-23 | Linux host, ordinary product | Not applicable | No confirmed defect, so no fix and no check that fails before one |
| T3 | 2026-11-23T07:10Z | Debian 13 host, products built with `-fsanitize=thread` (the cell run alone, `bash tests/rewrite/test_tsan.bash --output work/m22-evidence/cell-4`, 07:05Z to 07:10Z, on the sources as they stand with the start-up check of `build_tsan.bash`) | Pass | 8 test programs started by 11 runner calls and 2 direct starts (13 runs, all exit 0); 0 reports with a frame of the module, 0 unlisted; 14 reports listed, all in Base at the shutdown of an IOC; both negative controls reported as predicted (6 and 115 reports). The cell in `matrix-2` (04:50Z, before the start-up check) gave the same result: 13 runs, 14 listed, 6 and 112 reports |
| T4 | 2026-11-23T04:50Z | Debian 13 host | Pass | `run_matrix.py --stages environment,ordinary,instrumented` on the sources of the commit `be041e9` with the changes of this unit (`work/m22-evidence/matrix-2`): 88 PASS, the ASan and UBSan cells and the cell `tsan` among them; `build_tsan.bash` and `test_tsan.bash` changed afterwards (a prerequisite note and a start-up check), and the cell was run again alone (T3, `cell-4`). The first run (`matrix-1`, before the change of difference 9) had 87 PASS and 1 FAIL, the cell `qualification`, case `ambiguous` (see the observation of 2026-11-23) |

Shared structures and the guards of T1, read from the code on 2026-11-22 and checked against the reports of the thread sanitizer:

| Structure | Written by | Read by | Guard |
| --- | --- | --- | --- |
| `Scheduler`: queues, generations, handles, counters, `accepting` | record threads (`admit`, `registerBinding`), call-back threads (`release`), servicing thread (`dispatch`, `complete`, `retired`, `expire`, `take`, `reaped`), the caller of `stop` | the same, and the report | `Scheduler.mutex` in every public method; `sizing` is atomic |
| `Scheduler`: notifier and its context | `setNotifier` on a scheduler that `Runtime::prepare` has not yet published | `release()` after the unlock | none needed: the object is published under `stateMutex` after the call (H3 resolved by reading) |
| `Runtime::current` | `start`, `stop`, `run` | `snapshot`, `report` | `stateMutex` |
| `Runtime::scheduler` | `prepare` under `operationMutex` and `stateMutex` | `schedulerOwner` under `stateMutex`; `start` and `stop` read it under `lifecycleMutex` only | `stateMutex`; the unlocked reads are in paths where `bind` cannot run (H2: not reachable) |
| `Runtime::supervisor` | `start` under `lifecycleMutex` and `operationMutex` | the servicing thread (set before the thread is created), `report` (`operationMutex`), `stop` (`lifecycleMutex`) | the two mutexes; set before the thread starts |
| `Runtime::thread`, `qualification`, `prestartLimits`, `passes`, `wake` | under `stateMutex` (thread), `operationMutex` (the maps), atomic (passes), eventfd (wake) | the same | as named |
| `Requests`: contexts, cursor, activation, cycles, flags, counters | record threads, call-back threads, servicing thread, the caller of `drain`, `start`, `queuesDestroyed` | the same, and the report | `Requests.mutex` and its condition |
| `RecordContext`: `callbackState`, `active`, `ready`, `terminal`, `identity`, `owner`, `syntheticAlarm`, `syntheticMessage` | servicing thread, record and call-back threads | the same | `Requests.mutex`; the servicing thread touches a member only when its `callbackState` is not Running |
| `RecordContext`: `alarm`, `message`, `valueWithAlarm`, `published`, `nativeSuccess`, `staged`, `text`, `failure`, `heldAlarm`, `heldMessage` | the thread that processes the record: a record or call-back thread under the record lock | the same thread; `finish` clears `staged` and `text` under `Requests.mutex` | the record lock (`dbScanLock`) and the call-back state (H5: no report in 7 cases of the record test) |
| `Peers`: entries, observer | `engineChanged`, `verified` | `state`, `view`, `shown`, the report | `Peers.mutex`; the observer is atomic |
| `Config` | the shell commands, `freeze`, `finalize` | everyone through `snapshot` | `Config.mutex`, and nothing is called out while it is held |
| `Supervisor`: workers, channels | the servicing thread, and `reconcile` once the thread has joined | the servicing thread | confined to that thread; `stopping` atomic; `published`, `events`, `dropped` under `reportMutex` |
| `StateSupport`: `stateScan` | `deviceInit` at the initialization of the database | `notify`, from any thread that calls `stateChanged` | the atomic observer publishes it: `stateScan` is written before `setStateObserver` stores the function, and the observer is cleared before Base frees the list (H4 resolved by reading) |
| `Native` service and sessions | the owner thread | the owner thread and its call-backs | confined to the owner thread by `Service::check`; one thread per worker process |

##### Closure Evidence

- Completion Criteria checked on 2026-11-23 against the Verification Results: the shared structures and locks of the files named in the scope are listed with their guards and every candidate is classified, with no data race of the module confirmed (T1); no defect was confirmed, so no fix and no check that fails before one (T2); the cell `tsan` builds the module and its test programs with the thread sanitizer, runs them with no report that has a frame of `snmp3App` or an unlisted one, and reports both deliberate races (T3, run `work/m22-evidence/cell-4`); the matrix on the final product sources has 88 PASS, the ASan and UBSan cells and `tsan` among them (T4, `matrix-2`). The Rocky Linux 8.10 host is covered at the release (M11).
- Review: the whole change had 2 second-person passes after its implementation, which found, in order, the missing prerequisite of the build and run scripts, the wording of `docs/introduction.md` and the run that the results cite, and then a claim of final sources that the scripts had outgrown and a difference between the plan and the controls; all were applied, and the cell was run again alone after the last change to the scripts.
- Landing: the changes are the commits `72c786a` (the cell, its builder, judge and list, the repaired ASan builder and the test change), `ca27be6` (the introduction and the contract) and `4c7874b0e4adbc08c3447f28f08e441578010dd3` (the results and the differences in the register), all pushed to `origin/master`. After `git fetch` at 2026-11-23T07:25Z `git diff origin/master` over the committed paths printed nothing and `origin/master` held `4c7874b`.
- Tag and `CHANGELOG.md`: none, because the unit changed no product code (D46).
- Limit: every report that the cell lists (14 in the run of T3) is a lock-order inversion inside EPICS Base at the shutdown of an IOC; it is listed in `tests/rewrite/tsan.supp` and not fixed, because Base is out of scope.

#### M21 - Message size read from the unit at session start

Origin: 0.1.0 / M21
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

A unit holds the largest message it can send and receive in `snmpEngineMaxMessageSize.0` (SNMP-FRAMEWORK-MIB, read-only). The module does not read it: the message size of a session is the profile setting `maxMessageSize` (default 1472), which an SNMPv3 request advertises to the unit, and the module learns a smaller request size only from a rejection (the halving of M4, and that of M8 for a reply cut short). Observed on 2026-11-21 by read-only reads of both laboratory units: both report 2000, and both cut the reply to a GETBULK for 61 rows to 52 rows. This unit makes the module read the value when a session starts and set the message size of the session to the lower of it and the configured `maxMessageSize` (D47), so that the setting no longer has to be matched to each unit by hand.

##### Scope

- Read the maximum message size of the unit of an endpoint when its session starts.
- Set the message size of the session to the lower of the value read and the configured `maxMessageSize` (D47).
- Show the value read per endpoint in `snmp3RuntimeReport` and in a state record of M18.
- Give the fixture agent of the tests the object `snmpEngineMaxMessageSize.0` with a value of the test's choice: it answers `No Such Object` for it today (observed 2026-11-21), so the tests have no value to read without this.

Out of scope: learning a request size across restarts of a worker, a change of the halving of M4 or M8, and any reading of the unit beyond this one value. D47 settles the four points of the plan review; the plan review decides the rest (see Dependencies And Decisions).

##### Completion Criteria

- On the fixture agent, which holds the object after this unit, the value it reports is read when a session starts and the message size of the session is the lower of it and the configured `maxMessageSize`; for SNMPv3 the request the agent receives shows that size, and for SNMPv1 and SNMPv2c, which have no such field in the request, the value read is shown.
- The report and a state record show the value read for each endpoint.
- On both laboratory units the value read is the value the unit reports, the records fill without alarm, and no write is made.
- A unit whose value cannot be read leaves the session working; it then uses the configured `maxMessageSize` (D47).

##### Dependencies And Decisions

- Work ordering: M8 is Complete first, in the owner's order (D42). Behavioral constraint: the unit shares the request size rules of M4 and M8, so the value read must not undo the halving.
- D42 fixes the scope and the order. D47 records the owner's decision on the four points that the plan review had to settle before the plan is accepted: (1) the size is the lower of the value read and the configured `maxMessageSize`; (2) a value that cannot be read (no reply, an SNMPv1 or SNMPv2c endpoint that does not show the object, an access view that does not hold it) leaves the configured size; (3) the value is read each time a session starts; (4) SNMPv1, SNMPv2c and SNMPv3 read it.
- First pass of the plan review (2026-11-23, code read only, no request sent to a unit), the result the plan rests on: the size is set once, before the open, as `rcvMsgMaxSize = profile.maxMessageSize` (`Native.cpp:454`), so the value can be read only by a request after the open; the worker opens a session at the first request of an endpoint and, for SNMPv3, closes and opens it again after `RestartFailures` timeouts with a back-off, while an SNMPv1 or SNMPv2c session is opened again only with a new worker process (`WorkerMain.cpp:170-200`), so for those two the value is read once for each start of a worker (D47 point 3); `maxMessageSize` is used nowhere else, the number of rows of a request is set by `maxVarbinds` and the halving (`Scheduler.cpp:221, 283-292`), and the value changes the `msgMaxSize` field of an SNMPv3 request and the receive buffer, with no field in an SNMPv1 or SNMPv2c request (`docs/legacy-review.md`, line 79); the fixture agent does not hold `snmpEngineMaxMessageSize.0`; the range of the profile is 484 to 65507 (`Config.cpp:358`, `Ipc.cpp:73`) and the library refuses a session below 484 (M4); the worker reaches the IOC only through `ipc::Result`, which holds no session fact today.
- Candidates after that pass: hypotheses with their checks: H1, whether a change of `rcvMsgMaxSize` in the session structure after the open reaches the next SNMPv3 request or the session must be opened again (item 2 of the plan); H2, a value below 484 (item 4, case `size-small`); H3, the criterion that the request shows the size holds for SNMPv3 only, and for SNMPv1 and SNMPv2c the check is the receive buffer (item 3, cases `size-v1` and `size-v2c`). Owner decisions: D48.
- Differences between the accepted plan and the work as run, accepted by D49:
  1. The owner widened T1 on 2026-11-23 from seven to thirteen cases, the six cases of the two limits of the rule (item 3); T5 has six mutants, the two added ones (M-5, M-6) prove those cases, because they were written after the code.
  2. The result record of the IPC grows from 48 to 52 bytes, not only by the field of item 5: the constant `ResultRecordBytes` replaces the 48 of the result in `Ipc.cpp`, `Scheduler.cpp` and `Supervisor.cpp`, the value 0xFFFFFFFF marks a result that is not from a session, and `IpcTest.cpp` expects the frame of 1024 results to be 8 + 1024 x 52 bytes.
  3. The community of the fixture agent of `test_native.py` reaches the view of the user through `com2sec`, `group` and `access` and no longer through `rwcommunity`, which uses only the first entry that matches a community and a source, so one community could not hold the subtree of the fixture and that of the engine maximum message size.
  4. The UDP fault proxy `helpers/udp_fault.py`, which the plan did not name, tells the read of the session from the application requests (the first non-discovery request of a client and its retries, up to `--read-attempts`; a clock or engine ID REPORT makes the session send it again): its events and counters are `fault_size_read_*` and `size_read_requests`, the counts of the application requests are as they were, every mode lets the read through except the new mode `drop-size`, and `test_native.py` passes `--read-attempts` as the retries of the profile plus one where the retries differ from the default of one (the cases of `fault-drop`). The first run of the ordinary matrix had 33 PASS and 18 FAIL (counts of requests and datagrams, and the cases that hold a request in flight with `drop-all`); with the read in separate events and passed by every mode but `drop-size` none failed.
  5. The helper `check()` of `test_native.py` takes an optional `actual`, which the cases of the size rule fill.
  6. T3 sent five GET requests to each unit, not one run of one reader: the reference of the Net-SNMP client, the native test program (the read and one outlet object) and the production IOC (the same). No unit received anything but GET.
  7. T5: the first predictions of M2 and M4 were wrong; the corrected ones are in `work/m21-evidence/mutation-corrections.md`.
- Observed 2026-11-23: H1, a change of `rcvMsgMaxSize` in the structure of `snmp_sess_session(handle)` after the open reaches the next SNMPv3 request, so the session is not opened again; H2, a value of 100 and of 483 gives the size 484; H3, a request of SNMPv1 or SNMPv2c has no size field (the agent shows -1), and a session of SNMPv2c with the size 484 received a GETBULK reply of more than 484 bytes in full (`work/m21-evidence/review-recv-1`), so the size does not limit what a session receives and the documents do not claim it. The mutant M2 (a value that is not read gives the size 0) stops every SNMPv3 request of an agent that does not hold the object: the configured size as the size of a session that did not read is what keeps such units working. Both laboratory units report a value larger than 1472, so their sessions use 1472; the case that lowers the size was shown with the fixture agent only.
- This unit changes the product, so it adds a `CHANGELOG.md` entry and takes the next free tag at its closing (D31).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-23, with D47, D48, the choice of item 4 (a value below 484 is raised to 484) and the size of the checks stated in this plan
Implementation Authorization: 2026-11-23
Superseded Plan Artifacts: none

1. `tests/rewrite/NativeAgent.cpp`: the fixture agent answers `snmpEngineMaxMessageSize.0` with the number of the environment variable `SNMP3_FIXTURE_MAX_MESSAGE_SIZE` and with `No Such Object` when it is not set, as today, and makes the `msgMaxSize` of every SNMPv3 request it receives observable the way M4 observed it (`work/tmp/m4-verify/advertised.txt`; the first step finds the means that exist). Closed by T1.
2. The check of H1 before any change of the worker: against the fixture agent, one run shows whether a change of `rcvMsgMaxSize` in the structure of `snmp_sess_session(handle)` after the open reaches the `msgMaxSize` of the next SNMPv3 request. If it does, the worker sets it there; if not, the worker closes the session and opens it again with the lower size, using the engine ID it knows. The result is written in this detail before the code. Closed by that note and T1.
3. Tests first, seen failing on the unchanged tree: `tests/rewrite/NativeTest.cpp` and `test_native.py` get the cases `size-below` and `size-above` (SNMPv3, a value below and a value above the configured size), `size-absent` (No Such Object), `size-small` (a value of 100, H2), `size-silent` (the fault runner of `test_native.py`, mode `drop` of `helpers/udp_fault.py`, which lets the discovery reply of an SNMPv3 session through and drops every other reply, so the read gets no answer), `size-v1` and `size-v2c` (the value is read and shown; no field in the request), and, added by the owner on 2026-11-23, the six cases of the two limits of the rule, `size-483`, `size-484`, `size-485` below and at the lowest size, and `size-1471`, `size-1472`, `size-1473` below, at and above the configured size (the agent holds that number, SNMPv3). Closed by T1.
4. `snmp3App/native/Native.cpp`, `detail::open`: after `snmp_sess_open`, one GET of `snmpEngineMaxMessageSize.0` with the timeout and the retries of the profile, for every version; the session size is the lower of the value read and the configured size and not below 484 (the lowest size the library accepts; the plan's choice for H2, for the owner to accept with the plan); when the value cannot be read the session keeps the configured size; the read never fails the open. Closed by T1.
5. `snmp3App/src/Ipc.h`, `Ipc.cpp`: `ipc::Result` carries the value read of the session (0 when it was not read), with the round trip of the encoding in the test of the IPC. Closed by T1 and T2.
6. The IOC keeps the latest value for each endpoint where the other state of an endpoint is kept, and shows it in a report line `snmp3 size:` and in a record of the template `snmp3Endpoint.db` (a longin, 0 when not read), the item and the record named by the tests of T2. Closed by T2.
7. `docs/snmp-record-behavior.md`, `docs/snmp-rewrite-config.md` (`maxMessageSize` is the upper limit of the size that the value read can lower), `docs/snmp-worker-reference.md` and `docs/snmp-native-reference.md`, and the `CHANGELOG.md` entry with the next free tag at the closing (D31). Closed by the second-person pass.
8. The mutation series, predictions written before the first run: M-1 the session size takes the value read without the configured size as the upper limit (killed by `size-above` and `size-1473`); M-2 a value that cannot be read sets the size 0 instead of the configured one (killed by `size-absent` and `size-silent`); M-3 the value read is dropped from the result (killed by T2); M-4 the value below 484 is used as it is (killed by `size-small` and `size-483`); M-5 the lowest size is 485 and not 484 (killed by `size-small`, `size-483` and `size-484`); M-6 the configured size less one is the upper limit (killed by `size-above`, `size-1472` and `size-1473`). The cases of the limits were added after the code, so only these mutants prove that they can fail. Closed by T5.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Worker | The thirteen cases of item 3 (native test, fixture agent, ordinary product), and the check of H1 | Linux host, ordinary product | For SNMPv3 the request the agent receives carries the lower of the value read and the configured size and not below 484; a value that is absent or silent leaves the configured size; for SNMPv1 and SNMPv2c the value is read and shown |
| T2 | IOC | A matrix cell with the production IOC against the fixture agent: three SNMPv3 cases (value below, value above, absent), the report line and the record | Linux host, ordinary product | The report and the record show the value read, 0 when not read; records fill |
| T3 | Device | One read-only run of the laboratory IOC on both units with SNMPv3; the units receive GET only | Laboratory IOC, both units | The value read is the value each unit reports; the size used is the lower of it and the configured size; records fill without alarm; no write is made |
| T4 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary,instrumented` on the final sources | Linux host | All cells PASS, the ASan and UBSan cells and `tsan` included |
| T5 | Mutation | The six mutants of item 8 built with `build-mutants.py`, each run against the cell that is to kill it | Linux host, ordinary product | Each mutant is killed by the case that the prediction names |

Size of the checks, stated before the build and widened only by the owner: T1 the thirteen cases (the seven of the plan and six of the limits that the owner added) and one run of the check of H1; T2 one cell with three cases and about twenty checks; T3 one run on the two units, GET only, SNMPv3 only; T4 one run of the matrix at the end; T5 six mutants, each with one run of its cell, the predictions written first. No check on the units uses SNMPv1 or SNMPv2c, and none uses a write (D48).

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-23T16:37Z | Linux host, ordinary product | Pass | `test_native.py --phase adapter` on the final sources: 937 checks, 0 failed (`work/m21-evidence/native-final-2`, after the last change of comments; the same 937 and 0 at 10:06Z in `native-final-1`); the thirteen cases of the size rule and the exposure of the lost read are among them. Seen failing before the code: 888 checks, 14 failed, all in the seven cases of the plan (`native-red-1`); the six cases of the limits were added afterwards and are proved by T5. H1 resolved (item 2) |
| T2 | 2026-11-23T16:36Z | Linux host, ordinary product | Pass | the cell `message-size` (`test_message_size.bash`, production IOC, SNMPv3, three cases): 18 checks, 0 failed (`work/m21-evidence/cell-size-3`, after the last change of comments; the same 18 and 0 at 10:07Z in `cell-size-2`); registered in `run_matrix.py` |
| T3 | 2026-11-23T10:05Z | Laboratory IOC, both units, SNMPv3 | Pass | `work/m21-units/run_units.sh` (private): per unit the Net-SNMP client read `snmpEngineMaxMessageSize.0` once as the reference, the native test program opened a session and read one outlet object, and the production IOC read the same object and showed the state record and the report line. On both units the value the session read equals the reference, the record and the report line show it, the size used is 1472 (the configured size, because the units report a larger value), the record has no alarm and no message, and the units received GET only. Output in `work/m21-units/private/` (no address, secret or value of a unit in the register) |
| T4 | 2026-11-23T10:14Z to 2026-11-23T10:46Z | Linux host | Pass | `run_matrix.py --stages environment,ordinary,instrumented` on the final sources (`work/m21-evidence/matrix-final`): 89 PASS, the ASan and UBSan cells, `tsan` and the new cell `message-size` among them. The first ordinary run had 33 PASS and 18 FAIL (difference 4). After this run only comment text of `Native.h` and `Binding.h` and the declaration of two variables of `test_message_size.bash` changed; the products were built again and T1 and T2 were run again on them, the matrix was not |
| T5 | 2026-11-23T10:07Z to 2026-11-23T10:14Z | Linux host, ordinary product | Pass | six mutants (`mutation-table.json`, built by `build-mutants.py`, predictions written first): M1 to M6 each killed by the cases that the prediction names; the file each run read has the recorded hash. M2 and M4 first failed more checks than predicted; the corrected predictions (`mutation-corrections.md`, derived from the mechanism and written before the rerun) matched the unchanged reruns |

##### Closure Evidence

- Completion Criteria checked on 2026-11-23 against the Verification Results: on the fixture agent the value it reports is read when a session opens, the message size of the session is the lower of it and the configured size and never below 484, and an SNMPv3 request carries that size, while for SNMPv1 and SNMPv2c the value read is shown (T1, T2, with the cases of the two limits); the report line and the record show the value for the endpoint (T2); on both laboratory units the value the session read equals the one the Net-SNMP client reads, the records fill without alarm, and the units received GET only (T3); a unit whose value is absent or gets no answer leaves the session working with the configured size (T1, T2). The six mutants of T5 each died at the cases that name them.
- Review: the four decisions had 2 second-person passes on their wording; the plan text had 3 second-person passes, which found a case count that did not match the cases, a source file named wrongly, a criterion without its SNMP version and a reading of the proxy mode `drop` that the helper contradicted; the implementation had 2 third-person passes, which ran a hand probe that refuted the claim that the size limits what a session receives (corrected in eight places) and found a statement that no case had shown; the documents had 2 second-person passes, which moved a paragraph to its section and corrected the bytes and times that the verification rows cite.
- Landing: the changes are the commits `d261b9a` (the worker, the IPC, the IOC, the fixture agent, the fault proxy, the cases and the new cell), `06235a3` (the `CHANGELOG.md` entry `0.0.10`), `a4996fb` (the documents) and `4174a846963a33cee34f65f4eda75da0c7c4d0db` (the results and the differences in the register), all pushed to `origin/master`. After `git fetch` at 2026-11-23T19:22Z `git diff origin/master` over the committed paths printed nothing and `origin/master` held `4174a84`.
- Tag: the annotated tag `0.0.10` (object `060443096ce1b783af0daa189121ebf77cbe7e14`) names `4174a84`, created and pushed under the owner's tag authority of 2026-11-23. Recheck with `git ls-remote --tags origin refs/tags/0.0.10 'refs/tags/0.0.10^{}'`, which printed that object and the peeled commit at 2026-11-23T19:22Z.
- No GitHub issue: the unit has none.
- Not shown by a case: that a session which opens again reads the value again (it follows from the code), SNMPv1 and SNMPv2c on the units (the recorded file of the units holds no community), and the lowering of the size on a unit (both report a value larger than 1472). Known limits are in `CHANGELOG.md` `0.0.10`.

#### M9 - SNMPv3 localized keys and secret procedure

Origin: 0.1.0 / M8
Identity History: M8 -> M9 (baseline row inserted before it, 2026-11-10)
GitHub Issue: #9 - https://github.com/jeonghanlee/snmp3/issues/9
Status: In progress

##### Summary

Cause D. The module reads each passphrase from its own file owned by the IOC's effective user with no group or other permission bits, and the worker derives keys with `generate_Ku` and `netsnmp_extend_kul`. The IOC reads the passphrase files (`snmp3App/src/Config.cpp`) and passes the passphrases to the worker (`snmp3App/src/Ipc.cpp`), so the passphrase bytes are in the memory of both processes; no procedure defines how the files are created, stored and rotated, and the permitted algorithms per card generation are not recorded. By decision D10 the configuration can carry the localized keys instead, so a configuration of this form holds no passphrase on the IOC host; this unit adds that form, the key tool that computes the keys off the IOC host, and the procedure for creation, storage and rotation. Existing deployments keep passphrases in the legacy `ver3.txt` form; conversion is part of the procedure. The passphrase-file form stays as it is (D58).

##### Scope

- Configuration with localized keys (D10): a profile takes a localized authentication key file and a localized privacy key file (`authKeyFile`, `privKeyFile`) in place of passphrase files, in the configuration file and as options of `snmp3Session` and `snmp3Options` (D59); because the keys depend on the engine ID of one unit, a profile of this form serves one endpoint only, and the configuration loader rejects a second endpoint on it. The key files get the same owner and mode checks as the passphrase files get today. The message from the IOC to the worker (`snmp3App/src/Ipc.cpp`) carries the key pair, and the worker opens each session with the key pair of its profile without any passphrase.
- One form per profile: a profile carries either passphrase files or a localized key pair, and a profile that carries both is rejected when the configuration file is loaded, or, for a session of `snmp3Session`, when the sessions are completed at iocInit. The passphrase-file form keeps working as it does today.
- Engine ID check: a localized key pair is valid for one engine ID, so the key tool records that engine ID with the pair and the configuration holds it in the new field `keyEngineId` of the profile (D58, D59); the worker always discovers the engine ID at session open for this form, compares it with the recorded one, and sends no request after the discovery under a mismatch. The field `securityEngineId` keeps its present meaning.
- Engine ID change of a unit: an endpoint of the localized key form cannot be asked to authenticate under another engine ID, so `Binding::verifiable()` returns false for it and the endpoint goes to `Unverified`, as `Peers::engineChanged` does today for an endpoint that cannot be asked (`snmp3App/src/Peer.h`).
- Key tool and procedure: a tool in Perl or Bash (D57) that computes the localized keys from the authentication passphrase and the privacy passphrase, given separately and allowed to be the same (D58), an algorithm set and the unit's engine ID, once, off the IOC host, with the passphrases kept in the secret store; the procedure covers an engine ID change (card replacement or reset), which needs new keys.
- The algorithm set each unit is configured with now (SHA and AES-128) verified against both units and recorded per card generation (D58).
- Procedure page: host location, creation from a legacy file, rotation (new process), repository and history exclusion, and the scans that verify it.

Out of scope: an external secret store, changing the configuration-loader file checks, zeroing the passphrase bytes of the passphrase-file form (D58), a change of any setting on the units, which access with localized keys does not need, and the stronger algorithm sets (Backlog M23).

##### Completion Criteria

- Files created by the documented procedure reach both units with the algorithm set each unit is configured with, recorded without addresses, user names or secrets.
- A configuration that holds only localized keys reaches both units through the worker and a wrong key is rejected, recorded without addresses, user names or secrets.
- A profile that carries both forms is rejected when the configuration file is loaded, or, for a session of `snmp3Session`, when the sessions are completed at iocInit, which leaves that session out; and a key pair made for another engine ID is refused at session open, and no GET or SET is sent (only the engine ID discovery exchange takes place).
- An endpoint of the localized key form whose unit returns with another engine ID is `Unverified`, and no GET or SET is sent under that engine ID.
- Tracked-tree and history scans of this repository find no secret material, or findings have an explicit disposition.

##### Dependencies And Decisions

- G1 complete (2026-11-13); status restored to Not started.
- D10 selects localized keys for the configuration.
- First pass of the plan review (2026-12-02, `snmp3App/src/Config.cpp`, `snmp3App/src/Ipc.cpp`, `snmp3App/src/Binding.h`, `snmp3App/src/Peer.h`, `snmp3App/native/Native.cpp`, `snmp3App/native/NativeInternal.h` and `work/baseline-direct-20261109-01/localized-key-check.txt` read; nothing was run). Confirmed: the IOC reads the passphrase files and passes the passphrases to the worker in its message (`Ipc.cpp`, which requires 8 to 1024 bytes for each); the worker keeps them in the profile of each session and in the security material of each engine ID and user, and compares them in `sameProfile` and `compatible`; a profile with `securityEngineId` set skips discovery; `Binding::verifiable()` is true only for a profile that derives its keys from passphrases for an engine ID it discovers; both units were read with SHA and AES-128 on 2026-11-11. Owner decisions, taken on 2026-12-02: D58.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-02, with D58 (items 1 to 5 and the checks T1 to T6 below); revision of item 1 and the Scope by D59 accepted on 2026-12-02
Implementation Authorization: 2026-12-02, for items 1 to 5
Superseded Plan Artifacts: none

1. Configuration and message: add to the profile, in the configuration file and as shell options, the localized key files (`authKeyFile`, `privKeyFile`) with the owner and mode checks of the passphrase files, and the engine ID field `keyEngineId`; reject a profile that carries both forms, a key profile without `keyEngineId`, and a second endpoint on a key profile; carry the key pair and the engine ID in the message to the worker (`snmp3App/src/Config.cpp`, `snmp3App/src/Binding.h`, `snmp3App/src/Ipc.cpp`). Closed by T4.
2. Worker open path: for an endpoint of the localized key form, discover the engine ID, compare it with the recorded one and refuse the open under a mismatch before any GET or SET; otherwise open the session with the key pair as localized keys, with no passphrase; `Binding::verifiable()` returns false for this form (`snmp3App/native/Native.cpp`, `snmp3App/native/NativeInternal.h`, `snmp3App/src/Binding.h`). The passphrase-file form is not changed. Closed by T4, T5 and T6.
3. Key tool in `snmp3App/tools/`, in Perl or Bash: it takes the authentication passphrase and the privacy passphrase separately, the algorithm set and the engine ID, and writes the key files and the engine ID. Closed by T5, on the fixture agent.
4. On both units, keys made by the tool with the algorithm set each unit is configured with (SHA and AES-128), through the worker, with a wrong key as control. Closed by T1 and T3.
5. Write the procedure page, the legacy-file conversion and the engine ID change procedure; run the scans. Closed by T2 (scans) and the page.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Device | Files created by the procedure, with the algorithm set each unit is configured with, on both units | Laboratory IOC, both units | Accepted set recorded per card generation |
| T2 | Tracked tree and history | Secret scan of this repository | Linux host | No secret material or disposition recorded |
| T3 | Device and configuration | A configuration holding only localized keys, through the worker, with a wrong key as control | Laboratory IOC, both units | Right keys accepted, wrong key rejected, no passphrase in the configuration |
| T4 | Configuration and permissions | The 10 cases of D59 (among them a profile with both forms and the existing wrong-mode case repeated for key files; a key file of another owner is not a case), and a key pair recorded for another engine ID, on the fixture agent | Linux host, ordinary product | The valid key profile accepted; every other case rejected with a message, no GET or SET sent for the engine ID mismatch |
| T5 | Key tool and worker | Keys made by the tool from separate passphrases and from one passphrase, used by the worker against the fixture agent configured with those passphrases | Linux host, ordinary product | The fixture agent answers with the keys of the tool |
| T6 | Engine ID change | An endpoint of the localized key form whose fixture agent returns at the same address with another engine ID, as the state scenarios of `tests/rewrite/test_recovery.bash` start it | Linux host, ordinary product | The endpoint is `Unverified`, and no GET or SET is sent under the other engine ID |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Laboratory IOC, both units | Pending | none |
| T2 | Not run | Linux host | Pending | none |
| T3 | Not run | Laboratory IOC, both units | Pending | none |
| T4 | 2026-12-02T22:59Z to 23:21Z | Debian 13 host, ordinary product built against Base 7.0.10, uncommitted tree on `2479f80` | Partial: the item 1 part passes; the engine ID mismatch at session open waits for item 2 | Configuration cell `tests/rewrite/test_config.bash` (`work/m9-evidence/i1-config1`, exit 0, 721 PASS), with the six cases `key-both-forms`, `key-mode`, `key-one-absent`, `key-no-engine`, `key-shared-profile` and `key-form-accepted`; shell cell `tests/rewrite/test_shell_config.bash --only` for `wrong-key-mode`, `wrong-key-both-forms`, `wrong-key-one-absent` and `wrong-key-no-engine` (`work/m9-evidence/i1-shell-key-mode`, `i1-shell2-*`, each exit 0; the earlier runs `i1-shell-key-both-forms`, `i1-shell-key-one-absent` and `i1-shell-key-no-engine` failed only because they expected the IOC not to initialize, and are not evidence); the last three are rejected when the sessions are completed at iocInit, which names the session, fails the startup script and initializes the IOC without it. Mutations K1 to K4 (`work/m9-evidence/i1-mutations.json`, copies in `work/tmp/m9-mutants`, file hash checked): each failed the predicted checks (K1 `key-both-forms_exit`, K2 `key-shared-profile_exit`, K3 `key-no-engine_exit` and `wrong-key-no-engine`, K4 `wrong-key-both-forms` and `wrong-key-no-engine`); in the shell cases the worker refused the profile (`runtime startup failed`) where the configuration did not. Matrix stages `environment,ordinary` (`work/m9-evidence/i1-matrix`, 23:05Z to 23:21Z, rc 0): 51 PASS, `tsan` not run (instrumented stage) |
| T5 | Not run | Linux host, ordinary product | Pending | none |
| T6 | Not run | Linux host, ordinary product | Pending | none |

Observation of localized-key access on 2026-11-11 (reads only, no unit changed): `work/baseline-direct-20261109-01/localized_key_check.py` computed the SHA and AES-128 localized keys of each unit from its existing secret files and its engine ID, read `sysUpTime` through a configuration that held only the keys, and repeated the read with one byte of the authentication key changed. The NMC2 unit and the NMC3 unit both accepted the keys and rejected the changed key by not answering; the results are in `work/baseline-direct-20261109-01/localized-key-check.txt`. AES-192 and AES-256 are not covered by this check. The authentication and the privacy secret files of the laboratory units hold identical content (compared without printing), so both localized keys derive from one passphrase; the key tool takes the two passphrases separately and accepts the same value for both (D58).

##### Closure Evidence

- none

##### GitHub Projection

Title: Keep only localized SNMPv3 keys and document secret handling
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: open
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-11T17:36Z; issue updatedAt 2026-11-11T17:28:55Z; title, label, assignee jeonghanlee and milestone verified with `gh issue view` after the body edit. The milestone, renamed 0.1.0, was read at 2026-11-20T17:24Z.

#### M10 - Shared-library SONAME and symbolic-link versioning

Origin: 0.1.0 / M9
Identity History: M9 -> M10 (baseline row inserted before it, 2026-11-10)
GitHub Issue: #1 - https://github.com/jeonghanlee/snmp3/issues/1
Status: Complete

##### Summary

Give the snmp3 shared libraries on Linux explicit ABI-versioned SONAMEs and reproducible symbolic-link installation. `1.0.0` asserts a stable library interface, so this work precedes the release (D3).

Inventory of 2026-11-16 on the product of commit `dcca500`:

| Library | SONAME today | Exported symbols | Consumers |
| --- | --- | --- | --- |
| `libsnmp3.so` | `libsnmp3.so` | 249 | `snmp3Ioc`, and every IOC application that links the module |
| `libsnmp3Wire.so` | `libsnmp3Wire.so` | 102 | `libsnmp3.so`, `snmp3Worker`, and the measurement IOC application `apcpdu`, whose Makefile links it beside `snmp3` |
| `libsnmp3Native.so` | `libsnmp3Native.so` | 98 | `snmp3Worker`, `snmp3NativeProbe` |

The module installs no header files, and `dbd/snmp3.dbd` names the registrar and eleven device support entries. A consumer outside the module can use more than that: the measurement IOC application `apcpdu` takes `Runtime.h` from the module's source directory (`USR_INCLUDES += -I$(SNMP3)/snmp3App/src`), calls `snmp3::Runtime::instance()` and `snmp3::Runtime::snapshot()`, and links `libsnmp3Wire.so` beside `libsnmp3.so`. `libsnmp3Native.so` is used only by the module's own executables.

Base 7.0.10 has the mechanism: with `SHRLIB_VERSION` set, its build rules write the real file with the version in its name, give it that name as SONAME, and make the unversioned link, as for its own `libCom.so -> libCom.so.3.25.0`. Tried in a scratch copy with `SHRLIB_VERSION = 1` in `snmp3App/src/Makefile` and `snmp3App/native/Makefile`: the three libraries are installed as `lib<name>.so.1` with the link `lib<name>.so`, their SONAMEs and the NEEDED entries of `snmp3Ioc`, `snmp3Worker` and `snmp3NativeProbe` carry `.so.1`, and the `set-contract` cell passes on that build (`work/tmp/m10-probe/`).

##### Scope

- `SHRLIB_VERSION` in the two Makefiles, with the ABI number of D29.
- The rule of D29 for when the number changes, and what an installation looks like, in the documentation, with the move from an installation without versions: the build replaces the unversioned file by the link of the same name, a consumer built before the change names the unversioned library and keeps starting through that link, and a rebuild of the consumer records the versioned name.
- A check of the installed names: real files, links, SONAMEs and the NEEDED entries of the consumers.

Out of scope: a policy for all EPICS modules, device behavior, a three-level link chain (D29), and installed header files.

##### Completion Criteria

- After a normal build each of the three libraries is a real file `lib<name>.so.<ABI>` with that name as its SONAME and a link `lib<name>.so` to it, and a second build leaves the links valid.
- `snmp3Ioc`, `snmp3Worker` and `snmp3NativeProbe` name the versioned SONAMEs, and the real IOC, worker and probe paths run: the cells of the ordinary matrix stage keep their name and status.
- A consumer linked against one ABI number does not start against an installation that holds only another number, and says which library it misses; a consumer linked before the change, which names `libsnmp3.so`, still starts through the link.
- The documentation states the names, the rule for the number and the three facts of the move from an installation without versions that the Scope lists.

##### Dependencies And Decisions

- D3 includes this work in `1.0.0`.
- D29 fixes the two-level form of Base, the single ABI number starting at 1, and the rule for raising it.
- The tag of this unit is taken in the order of closing (D27, D28): D31 gives it `0.0.5`, because it closes before M16.
- New tests are written in bash and Perl as a matrix cell (D19), and are limited to what the purpose needs.
- The work as run follows the accepted plan; no difference was recorded (2026-11-16).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-16, accepted by the owner after the third-person and second-person passes of this detail were closed
Implementation Authorization: 2026-11-16, by the owner: items 1 to 4 of the accepted plan, that is edits and test runs in this repository; every commit, push, tag and issue action needs its own authority
Superseded Plan Artifacts: the draft that began with the inventory and proposed the rules afterwards; the inventory is done and recorded in the Summary, and D29 holds the rules

1. Write the check first: a matrix cell in bash and Perl that reads, for the tree it runs in, the real files, links, SONAMEs and NEEDED entries, with the expected names built from the ABI number 1 and the library names as literals. Run it on the unchanged code and record the failing output.
2. Set `SHRLIB_VERSION` in `snmp3App/src/Makefile` and `snmp3App/native/Makefile`.
3. Document the names, the rule of D29 and the move from an installation without versions, as the Scope lists it, in `docs/configure-procedure.md`.
4. Run the cell, the two checks of T2 in scratch copies, the mutations and the ordinary matrix.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Build and install | The new cell on the built tree, run twice with a build between the runs | Debian 13 host, ordinary product | For `snmp3`, `snmp3Wire` and `snmp3Native`: a real file `lib<name>.so.1`, SONAME `lib<name>.so.1`, a link `lib<name>.so` to it; `snmp3Ioc` names `libsnmp3.so.1`, `libsnmp3.so.1` names `libsnmp3Wire.so.1`, `snmp3Worker` names `libsnmp3Native.so.1` and `libsnmp3Wire.so.1`, `snmp3NativeProbe` names `libsnmp3Native.so.1`; the same after the second build |
| T2 | Another number and an earlier consumer | In scratch copies: the `snmp3Ioc` of a build with the number 1 started against the libraries of a build with the number 2; and a `snmp3Ioc` built before the change, which names `libsnmp3.so`, started against the changed libraries | Debian 13 host | The first does not start and the loader names `libsnmp3.so.1` as missing; the second starts and runs a startup script to its end |
| T3 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` on the unchanged and the changed tree | Debian 13 host | The cells of the unchanged tree keep their name and status, and the added cell is PASS |

The mutations are applied one at a time to scratch copies of the changed tree; the exact old and new text of each is written when the code exists:

- V1: `SHRLIB_VERSION` is removed from `snmp3App/src/Makefile`; expected failing assertion: T1, names of `snmp3` and `snmp3Wire`.
- V2: `SHRLIB_VERSION` is removed from `snmp3App/native/Makefile`; expected failing assertion: T1, names of `snmp3Native`.

Left out, with the reason:

- A build on Rocky Linux 8.10: the names come from the build rules of Base, which are the same file on both systems (`RULES_BUILD`, `CONFIG.Common.UnixCommon` and `CONFIG_COMMON` of the local Debian 13 and Rocky Linux 8.10 trees of Base 7.0.10 have equal hashes); Release Verification 5 and 7 of M11 inspect the installed libraries and install on Rocky Linux 8.10.
- A replacement of a library by a compatible one of the same number: the consumer names the SONAME, and a file of the same name is loaded whatever build wrote it; T2 shows the two cases in which the name decides.
- A check of the exported symbols against a list: no interface is promised before `1.0.0` (D29).

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-16T18:51Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The cell `library-names` (`tests/rewrite/test_library_names.bash` with `library_names.pl`) passes its 13 checks on the built tree, and again after a second build: for `snmp3`, `snmp3Wire` and `snmp3Native` a regular file `lib<name>.so.1` with that SONAME and a link `lib<name>.so` to it; `snmp3Ioc` names `libsnmp3.so.1`, `libsnmp3.so.1` names `libsnmp3Wire.so.1`, `snmp3Worker` names `libsnmp3Native.so.1` and `libsnmp3Wire.so.1`, `snmp3NativeProbe` names `libsnmp3Native.so.1`. In the working tree the first build replaced the three unversioned files by links. On the unchanged tree all 13 checks fail. Mutation V1 fails the six checks of `snmp3` and `snmp3Wire` and the three consumer checks that name them; V2 fails the three checks of `snmp3Native` and the two consumer checks that name it. Evidence: `work/m10-evidence/unchanged-1.log`, `changed-1.log`, `changed-2.log`, `mutation-table.json`, `sources.sha256`, `work/tmp/m10-mutation/results/` |
| T2 | 2026-11-16T18:51Z | Debian 13 host | Pass | A `snmp3Ioc` built before the change, which names `libsnmp3.so`, placed beside the changed libraries loads `libsnmp3.so` through the link and `libsnmp3Wire.so.1` behind it, runs a startup script that loads the database definition, registers the support and prints the report, and exits 0. The `snmp3Ioc` of the changed tree, which names `libsnmp3.so.1`, placed beside the libraries of a scratch build with `SHRLIB_VERSION = 2` (`libsnmp3.so.2` and its link) does not start: `error while loading shared libraries: libsnmp3.so.1: cannot open shared object file`, exit 127. Evidence: `work/m10-evidence/t2/` |
| T3 | 2026-11-16T18:52Z to 2026-11-16T19:05Z | Same as T1 | Pass | `run_matrix.py --stages environment,ordinary` on the changed tree: 44 PASS and `tsan` NOT APPLICABLE; the 44 cells of the M5 run on the same Base (`work/matrix-m5-1/cells.tsv`) keep name and status, and the added cell `library-names` is PASS with 13 checks. Evidence: `work/matrix-m10-1/cells.tsv` |

##### Closure Evidence

- Completion Criteria checked on 2026-11-16 against the Verification Results: the real file, the SONAME and the link of each of the three libraries after a build and after a second build, and the versioned names in `snmp3Ioc`, `snmp3Worker` and `snmp3NativeProbe` (T1); the consumer that does not start against another number and names the missing library, and the consumer built before the change that starts through the link (T2); the ordinary stage with the same 44 cells and the added cell (T3); the names, the rule for the number and the three facts of the move in `docs/configure-procedure.md`. No difference from the plan was recorded.
- Landing: the change is commit `14bcb99`, the register record of the results and of D31 is commit `9b010dd`, and the `CHANGELOG.md` entry `0.0.5` is commit `a1a66d675ba8ae5cb04d98ad045f956d6c70f45b`; all three were pushed to `origin/master`. After `git fetch`, `git rev-parse HEAD origin/master` printed `a1a66d6` twice and `git diff --name-only cdfbefe origin/master` listed the 8 paths of the three commits (observed 2026-11-16T20:57Z).
- Tag: the annotated tag `0.0.5` (object `6aaa4b82572927a2571ab9a0776e12914a54f0a2`) names `a1a66d6`, the commit that holds the `CHANGELOG.md` entry, created and pushed under the owner's tag authority of 2026-11-16. Recheck with `git ls-remote --tags origin refs/tags/0.0.5 'refs/tags/0.0.5^{}'`, which printed that object and the peeled commit at 2026-11-16T20:57Z. The tagged tree also holds the code of M16, which is not closed; the `CHANGELOG.md` entry `0.0.4` names it as included and not yet verified on a unit.
- Issue #1: under the owner's Issue authority of 2026-11-16 its body was rewritten to the final form with the four acceptance items checked, the three-level chain replaced by the two-level form of Base (D29), the Rocky Linux build and the package path named as not run with the reason, and the known limits; the issue was closed as completed. Recheck with `gh issue view 1 --json state,stateReason,closedAt`, which printed CLOSED, COMPLETED and 2026-11-16T20:56:56Z at 2026-11-16T20:57Z.
- The document changes of the first two commits had one second-person pass before commit; the `CHANGELOG.md` entry was committed without one, by the owner's decision of 2026-11-16.
- Unproven and left listed: a build on Rocky Linux 8.10 (Release Verification 5 and 7 of M11), a replacement by a compatible library of the same number, and a check of the exported symbols.

##### GitHub Projection

Title: Version SNMP3 shared libraries with ABI SONAMEs
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: closed (completed)
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-16T20:57Z; issue updatedAt 2026-11-16T20:56:56Z; title, label, assignee jeonghanlee and milestone unchanged; body carries the final form, the checked acceptance criteria and the known limits. The milestone, renamed 0.1.0, was read at 2026-11-20T17:24Z.

#### M18 - Module state as records

Origin: 0.1.0 / M18
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

An IOC application uses a support module through its database definition file, its library, its shell commands and its records (D30). The site modules do the same: autosave reports its state to the records of `save_restoreStatus.db`, and iocStats offers its values as records. The state of snmp3 is visible today only where a person looks at the IOC: the state of an endpoint after a responder showed another engine ID (M16) is on the alarm message of the records of that endpoint, in one line of the IOC log and in the shell report, and a request size that the module lowered for an address (M4) is only in the shell report. An operator screen or an alarm system has no PV for either.

Observed on 2026-11-16 with the product of commit `14bcb99` and the production `snmp3Ioc`: at 19:01Z with two fixture agents (the scenario `two` of the cell `recovery`, `work/matrix-m10-1/o-recovery/two/v3d/ioc.stdout`), and for `snmp3Report` at 18:58Z (the cell `r5-operator`, `work/matrix-m10-1/o-operator/operator.stdout`):

- `snmp3Report` prints one line, `snmp3: Base 7.0.10; capability=owned-worker-transport; recordSupport=available`.
- `snmp3RuntimeReport` prints `snmp3 runtime: state=Running ...` once and, per address, the lines `snmp3 queue:`, `snmp3 batch: address=N limit=0 splits=0`, `snmp3 peer: address=N state=normal`, `snmp3 admit:` and `snmp3 worker:`. A `limit` of 0 means that no rejection has lowered it, or that the worker of the address has ended or was restarted since and the limit is forgotten while `splits` stays; `docs/snmp-worker-reference.md` and `docs/snmp-record-behavior.md` state both, and the report of a stopped module in the grouped run of M4 shows `limit=0 splits=1`.
- Every line names an address by its number. No line says which endpoint of the configuration has that number, so with two units a reader cannot tell from the report which unit `address=2` is.
- When an endpoint changes its state, the time, the previous and the current engine ID are written once, in the `snmp3 engine:` line of the IOC log. The report shows the state and not since when.
- The module has no `Db` directory and installs nothing into `db/`. The code has no support for `SCAN=I/O Intr`.

##### Scope

- Two databases that the module installs into `db/` (D32):
  - `snmp3Runtime.db`, macro `P`: `$(P)RuntimeState`, an `mbbi` with the seven states that the report prints (`Cold`, `Starting`, `Running`, `Stopping`, `Stopped`, `IncompleteStopped`, `Failed`); `IncompleteStopped` and `Failed` carry MAJOR.
  - `snmp3Endpoint.db`, macros `P` and `ENDPOINT` (the `id` of an endpoint in the configuration): `$(P)PeerState`, an `mbbi` with `normal`, `changed` and `unverified`, the last two with MAJOR; an endpoint whose responder is still being asked to authenticate (the state `Pending` of the code) reads `unverified`, as the `snmp3 peer:` line shows it; `$(P)BatchLimit` and `$(P)BatchSplits`, `longin` records with the values of the `snmp3 batch:` line of the address of that endpoint.
  - Every record has `PINI=YES` and a periodic `SCAN` (macro `SCAN`, default `1 second`) and reads the state the IOC process holds; no request goes to a unit. The severities are set in the database by the state severity fields of `mbbi`.
- Device support with its own `DTYP`, `snmp3 state`, for `mbbi` and `longin`, in `dbd/snmp3.dbd`. Its link names what is read: the runtime state, or one of the three values of an endpoint by the endpoint `id`. A link that names an unknown endpoint fails the record at initialization.
- In `snmp3RuntimeReport`, one added line per endpoint: `snmp3 endpoint: id=<id> address=N state=<normal|changed|unverified>`, with ` since=<UTC time>` when the state is not `normal`: the time in the form and with the value of `time=` in the `snmp3 engine:` line that the IOC log holds for that change (for example `2026-11-16T19:01:00Z`). While the responder is still being asked to authenticate, the line shows `unverified` without `since`, because the log line and its time exist only from the moment the state is settled. The state is the one the record of that endpoint reads. The lines that exist keep their text.
- Documentation of the records, with the two meanings of 0 on `$(P)BatchLimit` (not lowered, or forgotten with the worker) and the delay of at most one scan period, of how an application loads them with `dbLoadRecords`, and of the added report line.

Out of scope: records for the worker, queue and admission lines of the report, an `info(archive, ...)` tag and a PVA group, which an application can add by itself; `SCAN=I/O Intr`, which belongs to M7; a process exit status that follows the module state; and any change of an application repository.

##### Completion Criteria

- With the two databases loaded by `dbLoadRecords` from `db/`, `$(P)RuntimeState` shows `Running` while the module runs and `Stopped` after `snmp3Stop`, and for each endpoint `$(P)PeerState` shows `normal`, then `changed` with MAJOR when the responder returns with another engine ID and answers an authenticated request, and `unverified` with MAJOR when it does not.
- `$(P)BatchLimit` and `$(P)BatchSplits` show 0 and 0 before a rejection and the lowered limit and the number of reductions after a unit rejected a request as too large, equal to the `snmp3 batch:` line of that address.
- `snmp3RuntimeReport` prints one `snmp3 endpoint:` line per endpoint with its `id`, its address number and its state, and, for an endpoint settled as `changed` or `unverified`, the time since when, equal to the time of the `snmp3 engine:` line of that change; the lines that existed keep their text.
- A record whose link names an unknown endpoint does not initialize, and the IOC says which record.
- The documentation states the records, their states and severities, the two meanings of 0 on `$(P)BatchLimit`, the delay of at most one scan period, the load lines and the added report line.
- On the two laboratory units, read only and with records that read each unit, the state records show `Running` and `normal` and the report names both endpoints; with a group of 61 values on each unit, which both reject, the two request size records of each endpoint show the lowered limit and the reduction.
- The cells of the ordinary matrix stage keep their name and status, and the added cell is PASS.

##### Dependencies And Decisions

- D30 sets the rule this unit serves.
- D32 fixes which values become records, how a record names an endpoint, how the records are kept current, and what the report gains.
- D33 accepts the differences between the plan and the work as run.
- The code of M16 is on `origin/master`; this unit reads the state it keeps and does not wait for its runs on the units. The state records are read on the two units in two read-only runs of this unit (T5), which need no cut of a link or of power.
- The tag of this unit is the next free number at its closing (D31).
- New tests are written in bash and Perl as a matrix cell (D19), and are limited to what the purpose needs.
- Differences between the accepted plan and the work as run (2026-11-16), accepted by D33:
  1. One more document was changed than item 6 names: `docs/snmp-rewrite-contract.md` gained one sentence under "Supported record types" that points at the state records, because its table reads as the whole record support of the module.
  2. Item 1 found that one IOC holds the three endpoints of T1 on one address with three ports, so T1, T2 and the three cases ran in one IOC and T3 in a second.
  3. The first run of the cell on the unchanged tree showed a fault of the cell, not of the product: its configuration did not mark the `Sys` bindings of B and C as system information, so the responder of B could not be asked to authenticate and B ended `unverified`. The check `applied-log-B` failed for it. The configuration was corrected and the unchanged tree run again; both logs are kept (`work/m18-evidence/unchanged-1.log`, `unchanged-2.log`).
  4. In the second run of T5 the state records were read after each of the three rounds, not only after the third.
  5. The link text of the device support is `runtime`, `peer=<id>`, `batchLimit=<id>` and `batchSplits=<id>`; it is stated in the source of the support and used only by the two installed databases.
- After the third-person passes of the change the owner had three items applied (2026-11-16): two include lines in `StateSupport.cpp`, after which the three product binaries have the hashes they had before, so the runs of T5 stand; the check `batch-shared-B` in the cell, for which the cell, the committed tree, the mutations and the matrix were run again; and the first paragraph and the Scope of `docs/snmp-record-behavior.md`, which now name every section of the page.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-16, accepted by the owner after eight third-person and three second-person passes of this detail
Implementation Authorization: 2026-11-16, by the owner: items 1 to 8 of the accepted plan, that is edits and test runs in this repository and the two read-only runs on the units; every commit, push, tag and issue action needs its own authority
Superseded Plan Artifacts: the draft of 2026-11-16 whose first item left open which values become records; D32 holds that decision

1. Write the check first: a matrix cell `module-state` in bash (`tests/rewrite/test_module_state.bash`, starts and stops the agents and the IOC) and Perl (`module_state.pl`, reads and judges), with a check design table in the header of the Perl file. It loads the two databases from `db/` of the tree it runs in and reads the records through the IOC shell. The cell `recovery` ran the two changed cases in separate IOCs and its two agents on `127.0.0.1` and `::1`; this cell first shows whether one IOC holds the three endpoints of T1 on one address with three ports, and runs the three cases in separate IOCs when it does not. Run it on the unchanged code and record the failing output.
2. Keep the time of the state change, the one the `snmp3 engine:` line prints, with the state of an endpoint (`snmp3App/src/Peer.h`, `Peer.cpp`) and offer the state of one endpoint, the batch values of its address and the runtime state to the device support.
3. Add the device support `snmp3 state` for `mbbi` and `longin` (a new source file in `snmp3App/src/`, its entries in the database definition file, `snmp3App/src/Makefile`, and the object list of `tests/rewrite/run_independence.py`).
4. Add `snmp3App/Db/` with its Makefile (`DB += snmp3Runtime.db snmp3Endpoint.db`), name it in `DIRS` of `snmp3App/Makefile`, and add the two databases, written to the database conventions of the site (no separator after a macro, a DESC of at most 40 characters on every record).
5. Add the `snmp3 endpoint:` line to `snmp3RuntimeReport` (`snmp3App/src/Runtime.cpp`).
6. Document the records, with the two meanings of 0 on `$(P)BatchLimit` and the delay of at most one scan period, and the load lines in `docs/snmp-record-behavior.md`, and the report line in `docs/snmp-worker-reference.md`.
7. Run the cell, the mutations and the ordinary matrix.
8. Run the two runs of T5 on the two units, GET only, with the addresses, names and secrets kept in the private directories under `work/` that T5 names and out of every recorded text.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture, endpoint state | The real IOC with both databases loaded from `db/`, against fixture agents under SNMPv3: one agent that keeps its engine ID, one that returns with another engine ID and the same secrets, one that returns with another engine ID and other secrets, in one IOC or in three as item 1 of the plan finds; the records and `snmp3RuntimeReport` are read before and after the return | Linux host, ordinary product | `$(P)PeerState` is `normal` with NO_ALARM before; after the return `normal`, `changed` with MAJOR and `unverified` with MAJOR for the three endpoints; the `snmp3 endpoint:` lines carry the same states, the `id` and address number of each endpoint, and a `since` time only on the two that changed, equal to the `time` of the `snmp3 engine:` line of that endpoint in the IOC log; the `snmp3 peer:` lines keep their text |
| T2 | Fixture, request size and runtime state | The same IOC with, on the endpoint of the agent that keeps its engine ID, a group of eight values whose eighth is the object that the agent answers with tooBig (`.53864.4.11.0`), the group of the case `toobig-v3` of the cell `request-sizing`: `$(P)BatchLimit` and `$(P)BatchSplits` are read before and after the rejection and compared with the `snmp3 batch:` line; `$(P)RuntimeState` is read while the module runs and after `snmp3Stop` | Linux host, ordinary product | 0 and 0 before; after the rejections 1 and 3, the values the halving rule gives for eight values (8 to 4 to 2 to 1), and the report line carries the same; these are read before `snmp3Stop`; `Running`, then `Stopped` |
| T3 | Initialization | An IOC whose database names an endpoint `id` that the configuration does not hold | Linux host, ordinary product | The record does not initialize and the IOC output names it |
| T4 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` on the unchanged and the changed tree | Linux host | The cells of the unchanged tree keep their name and status, and the added cell is PASS |
| T5 | Units, read only | The production `snmp3Ioc` with both databases, the private configuration of the two laboratory units and records that read each unit, GET only. First run, 60 s, bindings without a group (the configuration `work/ioc-new/private/config.json` with the records of `work/ioc-new/apcpdu_snmp3/apcpduApp/Db/ap8932_min.template`): the read records, the state records and `snmp3RuntimeReport` are read at the end. Second run, 3 rounds, with 61 integer bindings of each unit in one group per unit, the grouped run of M4 that both units reject (configuration and `group.db` made by `work/m4-t3/t3_group.pl config`, as `work/m4-t3/run_group.sh` does, without its relays): the same is read after the third round and before the IOC is stopped | Both laboratory units | First run: the read records of both units carry values with NO_ALARM; `$(P)RuntimeState` is `Running`; for each of the two endpoints `$(P)PeerState` is `normal` with NO_ALARM and `$(P)BatchLimit` and `$(P)BatchSplits` are 0; the two `snmp3 endpoint:` lines carry the two `id`s, `normal` and no `since` time. Second run: for each of the two endpoints `$(P)BatchLimit` is 30 and `$(P)BatchSplits` is 1, the values M4 recorded for both addresses with that group on 2026-11-14, before the change of M16 was in the product; the `snmp3 batch:` lines carry the same; the 61 records fill without alarm in the third round |

The mutations are applied one at a time to scratch copies of the changed tree; the exact old and new text of each is written when the code exists:

- V1: the endpoint state support always reads `normal`; expected failing assertion: T1, `changed` and `unverified`.
- V2: the severity of `changed` is removed from `snmp3Endpoint.db`; expected failing assertion: T1, MAJOR on `changed`.
- V3: the batch support reads 0; expected failing assertion: T2, the limit and the reductions after the rejection.
- V4: the runtime state support reads a constant; expected failing assertion: T2, `Stopped`.
- V5: the `since` time is left out of the report line; expected failing assertion: T1, the `since` time.
- V6: an unknown endpoint is accepted at initialization; expected failing assertion: T3.

Left out, with the reason:

- A change of engine ID on the laboratory units: a unit cannot be made to change its engine ID on request, and the fixture shows it (T1). A rejected request can be provoked on a unit, as M4 did, and T5 does it.
- The states `Cold`, `Starting`, `Stopping`, `IncompleteStopped` and `Failed` of the runtime: the record reads the same value as the report, and T2 shows that it follows a change.
- The delay of a periodic scan: a state is visible at most one scan period late, which the documentation states; `SCAN=I/O Intr` is M7.
- SNMPv1 and SNMPv2c: they carry no engine ID, so the endpoint state stays `normal` (M16).

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-17T00:03Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The cell `module-state` (`tests/rewrite/test_module_state.bash` with `module_state.pl`), one IOC with the endpoints A, B and C on one address and three ports: `$(P)PeerState` is `normal` with NO_ALARM for the three before; after the agents of B and C returned with another engine ID, A is `normal` with NO_ALARM, B is `changed` with MAJOR and C, whose agent has other secrets, is `unverified` with MAJOR. The three `snmp3 endpoint:` lines read `id=<id> address=1 state=normal` before; after the return the line of A is unchanged and the lines of B and C carry their state and `since=2026-11-17T00:03:45Z`, the `time` of the `snmp3 engine:` line of each in the IOC log. The `snmp3 peer:` line reads `address=1 state=normal` before and `state=unverified` after. The returned agents report the engine IDs they were given, and the log holds one line per endpoint, `changed` authenticated 1 for B and `unverified` authenticated 0 for C. The cell passes its 28 checks. On a copy of the committed tree with the cell added, the 18 checks of the new behavior fail and the 10 checks of the fixture and of the lines that existed pass. Mutation V1 fails `peer-after-B` and `peer-after-C`, V2 fails `peer-after-B` with `changed NO_ALARM`, V5 fails `endpoint-after-B` and `endpoint-after-C`; each mutation fails no other check. Evidence: `work/m18-evidence/unchanged-3.log`, `changed-2.log`, `mutation-table.json`, `mutation-2/`, `sources.sha256`. An earlier series of the cell with 27 checks, before the check `batch-shared-B` was added, is kept beside it (`unchanged-2.log`, `changed-1.log`, `mutation/`, `sources-first-series.sha256`) |
| T2 | 2026-11-17T00:03Z | Same as T1 | Pass | The same run, with the group of eight on endpoint A: `$(P)BatchLimit` and `$(P)BatchSplits` read 0 and 0 before and 1 and 3 after four passes of the group, and the two records of endpoint B, which shares the address, read 1 and 3 as well; the eighth record carries `tooBig`, and the report prints `snmp3 batch: address=1 limit=1 splits=3`. `$(P)RuntimeState` reads `Running` before and `Stopped` after `snmp3Stop`, where the report prints `state=Stopped`. Mutation V3 fails `batch-after` and `batch-shared-B` with `0 0`, and V4 fails `runtime-stopped` with `Running`. Evidence: as T1 |
| T3 | 2026-11-17T00:03Z | Same as T1 | Pass | The same run, second IOC, with `snmp3Endpoint.db` loaded for an endpoint the configuration does not hold: the IOC completes its initialization and prints `snmp3: record initialization rejected:` for `X_PeerState`, `X_BatchLimit` and `X_BatchSplits`. Mutation V6 fails the three checks. Evidence: as T1 |
| T4 | 2026-11-17T00:07Z to 2026-11-17T00:20Z | Same as T1 | Pass | `run_matrix.py --stages environment,ordinary` on the changed tree: 45 PASS and `tsan` NOT APPLICABLE; the 45 cells of the M10 run on the same Base (`work/matrix-m10-1/cells.tsv`) keep name and status, and the added cell `module-state` is PASS with 28 checks. Evidence: `work/matrix-m18-2/cells.tsv`; the run before the check was added is `work/matrix-m18-1/` |
| T5 | 2026-11-16T23:04Z to 2026-11-16T23:06Z | Both laboratory units, read only (GET requests; no write); production `snmp3Ioc`, worker and `libsnmp3.so.1` of the changed tree, whose hashes in `sources-first-series.sha256` and `sources.sha256` are equal | Pass | First run, 60 s, bindings without a group: the 12 read records of the two units hold a value with NO_ALARM; `$(P)RuntimeState` is `Running`; both endpoints read `normal` with NO_ALARM and 0 and 0; the report prints `snmp3 endpoint: id=<id> address=N state=normal` for the two endpoints, with the address numbers 1 and 2 and no `since`. Second run, 3 rounds, 61 integer bindings of each unit in one group per unit, no relay: both units answer the first request with `tooBig` (61 records each INVALID with that message); after each of the three rounds both endpoints read `$(P)BatchLimit` 30 and `$(P)BatchSplits` 1 and the report prints `limit=30 splits=1` for both addresses; in rounds 2 and 3 the 61 records of each unit hold a value with NO_ALARM. The values are those M4 recorded before the change of M16. Evidence: `work/m18-units/private/first-1/`, `group-1/`, with the scripts `work/m18-units/run_first.sh` and `run_group.sh` |

##### Closure Evidence

- Completion Criteria checked on 2026-11-16 against the Verification Results: the runtime state `Running` and `Stopped` and the three endpoint states with their severities (T1, T2); the request size records before and after the rejections, on the endpoint of the group and on one that shares its address (T2); the `snmp3 endpoint:` lines with `id`, address number, state and the time of the change, and the unchanged text of the lines that existed (T1, T4); the rejection of a record that names an unknown endpoint (T3); the two read-only runs on the laboratory units (T5); the ordinary stage with the same 45 cells and the added cell (T4); the records, their states and severities, the two meanings of 0, the delay of one scan period, the load lines and the report line in `docs/snmp-record-behavior.md` and `docs/snmp-worker-reference.md`. The differences from the plan are decided by D33.
- Review: the change had four third-person passes and two second-person passes before its commit; the items they raised were applied, and the last pass of each kind returned no finding.
- Landing: the change is commit `bbe30e2`, the register record of the plan, decisions and results is commit `6db2a13`, and the `CHANGELOG.md` entry `0.0.6` is commit `bbe462269f7f7d2ac75b9ceee4478ad86c5c104f`; all three were pushed to `origin/master`. After `git fetch`, `git rev-parse HEAD origin/master` printed `bbe4622` twice and `git diff --name-only cdae1e3 origin/master` listed the 19 paths of the three commits (observed 2026-11-17T02:18Z).
- Tag: the annotated tag `0.0.6` (object `1e0088d288879cb7b96809b4eeeb872352e3f817`) names `bbe4622`, the commit that holds the `CHANGELOG.md` entry, created and pushed under the owner's tag authority of 2026-11-16. Recheck with `git ls-remote --tags origin refs/tags/0.0.6 'refs/tags/0.0.6^{}'`, which printed that object and the peeled commit at 2026-11-17T02:18Z. The tagged tree also holds the code of M16, which is not closed; the `CHANGELOG.md` entry `0.0.4` names it as included and not yet verified on a unit.
- This unit has no linked issue.
- The `CHANGELOG.md` entry was committed without a second-person pass, by the owner's decision of 2026-11-16.
- Unproven and left listed: the runtime states other than `Running` and `Stopped` on the record; what the record and the report line show while a responder is still being asked to authenticate; a change of engine ID on a laboratory unit; and the measured delay of the periodic scan.

#### M16 - Recovery when a unit returns after a power or network loss

Origin: 0.1.0 / M16
Identity History: none
GitHub Issue: none
Status: In progress

##### Summary

An IOC stays up for months while a unit can lose its power or its network link. For the IOC the two look the same: requests time out. When the unit answers again, the IOC must start to communicate again by itself, with no restart of the IOC and no operator action. The owner met the opposite on another device support: the device lost power, came back with its network, and the IOC kept waiting. SNMP runs over UDP and has no connection to restore; SNMPv1 and SNMPv2c keep no state per unit, while an SNMPv3 client remembers the engine ID, the engine boots and the engine time of the unit.

Observed on 2026-11-15 (UTC) with the unchanged product, the production `snmp3Ioc` and worker, and the fixture agent stopped and started again while four IOCs kept running (SNMPv1, SNMPv2c, SNMPv3 with engine discovery, SNMPv3 with the engine ID set); 16 request rounds in about 50 s after the return (`work/tmp/m16-observe/`; `RUNS.txt` there names the runs that count and the ones discarded):

| The agent returns as | SNMPv1 | SNMPv2c | SNMPv3, both profiles |
| --- | --- | --- | --- |
| Paused 20 s and continued, so its engine ran on (stands for a link cut) | recovers | recovers | recovers |
| Started for the first time 20 s after the IOC | recovers | recovers | recovers |
| Restarted with higher engine boots | recovers | recovers | recovers |
| Restarted with the same boots after the IOC ran 20 s | recovers | recovers | recovers |
| Restarted with the same boots after the IOC ran 200 s | recovers | recovers | stays INVALID with `no reply` |
| Restarted with another engine ID (IOC ran 20 s; also with higher boots after 200 s) | recovers | recovers | stays INVALID with `no reply` |

Recovers means normal from the first round after the return. In the two cases that do not recover, all 16 rounds fail with the message `no reply` and the worker is not restarted. What the agent sent back in these rounds was not recorded. When the IOC starts while no agent runs, the records of the SNMPv3 profile with engine discovery are INVALID with an empty message until the agent starts; after an agent that had answered is stopped, they carry `no reply` like the others. The fixture agent stands for a unit here only as a server that disappears and returns; what the two laboratory units do to their engine ID and boots over a power loss has not been observed. Read from both units on 2026-11-15T10:42Z, read only: the engine ID of each is 11 bytes in the format of RFC 3411 with enterprise number 318 and format octet 3, which is a MAC address of 6 bytes, so an unchanged engine ID means the same network card; the engine boots are 125 on the NMC2 unit and 16 on the NMC3 unit, and the engine time equals `sysUpTime` in seconds on both (212995 s and 106229 s). The values themselves are kept in `work/m16-evidence/private/`. In the baseline run of snmp3 `0.0.1` (M2 / T8) the network link of each unit was cut for 300 s and restored, and the unit was answered again.

##### Scope

- Full recovery by itself when the unit returns with its engine ID unchanged, including engine time that went back with the same boots: an SNMPv3 endpoint asks the address for its engine ID again after 2 consecutive failed requests, with a least interval that doubles from 0.02 s to 15 s like the Channel Access beacon (D24), and synchronizes again when the engine ID is the same.
- A state per SNMPv3 endpoint, entered when the responder shows another engine ID than the one first used and kept until the IOC is restarted (D23, D24):
  - changed: the responder answers an authenticated request under the profile's passphrase with its new engine ID;
  - unverified: that request fails, or the profile cannot authenticate another engine ID (localized keys only, no authentication, or the engine ID named in the configuration).
- In either state no SET is sent and no value read from the unit is put into a record: those records are COMM/INVALID with the message of the state and keep the value they had. In the changed state the bindings marked as system information are read and shown, also with COMM/INVALID and the message.
- A binding field that marks system information (read only), for objects such as firmware revision, name, MAC address and status.
- Messages: `no reply` whenever a unit does not answer, also for an SNMPv3 profile with engine discovery whose unit has not answered since the IOC started, where the message is empty today; `engine ID changed: restart IOC`; `engine ID unverified: restart IOC`.
- One log line when a state is entered, with the UTC time, the endpoint, the earlier and the new engine ID and whether the request was authenticated, and a line per address in `snmp3RuntimeReport` with the state.
- Documentation of the states, the messages, the field, the log and report lines, and the limits: SNMPv1 and SNMPv2c carry no engine ID, so a replaced unit cannot be told apart there.

Out of scope: a restart of the IOC itself, the application repository, performance criteria (M13), receiving traps, a probe for endpoints that no record reads periodically, reading the MAC address from the host's neighbor table, a record of a recovery with the engine ID unchanged, a message of its own for the seconds between the first failed request and the outcome of the new question, and the change of the configuration to localized keys (M9).

##### Completion Criteria

- Recovery: in the fixture the records are normal again within 30 s after the agent returns as paused and continued, started after the IOC, restarted with higher boots, and restarted with the same boots after 200 s of IOC run time; while the agent is away the message is `no reply`, also before its first start.
- Changed engine ID: within 30 s the endpoint is in the changed state with the same secrets and in the unverified state with other secrets; no SET reaches the agent, no withheld record takes a value of the returned agent, the system information records show the returned agent's values with COMM/INVALID in the changed state, every record carries the message, the log holds exactly one line for the event and the report shows the state; the state is still held after further rounds.
- Another address is unaffected: its records stay normal and its SET is still sent while the first address is in a changed state.
- On the laboratory units: after a link cut and after a power loss the records return to normal by themselves if the engine ID is unchanged; the engine ID, the boots and the time without power are recorded.
- The checks were seen failing on the unchanged code or on a mutation of the table in the Test Plan, for the intended assertion, and the cells of the ordinary matrix stage keep their name and status.

##### Dependencies And Decisions

- G1 complete (2026-11-13).
- D18 places this unit in release 1.0.0 and sets the observation as its first step. The observation with the fixture agent is done (Summary); the observation on the units remains.
- D22 runs this unit next, after M4, and its row follows M4, so the row order stays the execution order while the ID does not follow it. D22 gave it the tag `0.0.4`; D27 changes it to `0.0.5`, because M5 closes first. D31 gives `0.0.5` to M10, which closes first, and this unit the next free number at its closing.
- D23 is the policy this detail implements, and D24 fills the rules it left open and limits the tests to what the purpose needs.
- D25 accepts the differences listed below.
- M9 changes the configuration to localized keys. This unit defines the behavior for that form (unverified after a change); its check runs when M9 provides the form.
- The power loss of a unit is an action on equipment: each run needs the owner's permission, and the owner or an operator the owner names performs the cut; the owner plans it for the week after 2026-11-14. Outlet 8 of PDU1 is the only output that may be written (D9); what it powers is not recorded here.
- New tests are written in bash and Perl as a matrix cell (D19).
- Preparation of T4 and T5, observed 2026-11-15T22:01Z to 22:04Z, read only: the measurement IOC rebuilt against the module of commit `dfbf10e` ran 180 s against both units. From the fourth sample (20 s) on all 164 read records of each unit are without alarm, both addresses show `snmp3 peer:` `normal` and a batch limit of 0, the IOC log holds no `snmp3 engine:` line, and the engine ID digest and the boots of both units (125 and 16) are the same before and after. `work/m16-units/run_units.sh LABEL SECONDS` starts such a run, reads engine ID digest and boots before and after, samples the report and the record states every 5 s with their UTC time, and writes `summary.txt`; it ends early when a file `stop` appears in its run directory. Evidence: `work/m16-units/runs/normal-1/`.
- Differences between the accepted plan and the work as run, recorded 2026-11-15 and accepted by D25; the plan text is unchanged:
  1. The new question for the engine ID is a new start of the session: after 2 consecutive requests without a reply the worker closes the SNMPv3 session of the endpoint and drops the remembered engine time, and the next request opens a session, which asks for the engine ID where the profile discovers it. A profile that names its engine ID is asked by a separate question at that moment.
  2. The state is decided in two steps. The worker answers a request of an endpoint with another engine ID unsent, with native outcome 13 and both engine IDs; the IOC then lets only the system information bindings through, and the first of them that is answered under authentication gives `changed`, a security failure gives `unverified`. Until then the endpoint is shown as `unverified` and nothing is logged. An endpoint without a system information binding cannot be asked and is `unverified` at once; D24 (7) did not name this case.
  3. A unit that does not answer the question for its engine ID now ends as the native outcome Timeout, where it was OpenFailure, so that its records carry `no reply`.
  4. The SET and the values are held back in more than one place (the start of a request in the IOC, the worker, and the handling of a result), so no single change sends a SET or takes a value. V3 changes the IOC and the worker together, V4 the IOC in two places and the worker. The predictions that did not hold were corrected after the run and the mechanism checked in the output: under V3 the output record still alarms because the result is withheld, and the mutant is seen by the SET in the agent's log and the value 9 that it wrote; under V4 the state also arrives late or never, because the unsent answer is the IOC's only notice; under V8 the state is entered again at every reading, which gives 59 log lines; under V11 the empty message also shows after a session start again.
  5. The worker and the IOC must come from the same build: the binding of the worker bootstrap carries the system information mark, and a result may carry the native outcome 13 with a note of at most 66 bytes.
  6. `tests/rewrite/run_independence.py` holds the list of the objects of the IOC and was given the new `Peer.o`.
  7. The fixture controls are two environment variables of `snmp3NativeAgent`, `SNMP3_FIXTURE_ENGINE_BOOTS` and `SNMP3_FIXTURE_INTEGER`.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-15, accepted by the owner after the third-person passes of this detail were closed
Implementation Authorization: 2026-11-15, by the owner: items 1 to 7 of the accepted plan, that is edits and test runs in this repository and read-only runs against the two units; the power loss of a unit in item 7 needs the owner's permission for each run and is performed by the owner or an operator the owner names; every commit, push, tag and issue action needs its own authority
Superseded Plan Artifacts: the draft of 2026-11-14 that began with an observation on the units, and the first rewrite of the same day, which D24 narrows

1. Fixture: let `snmp3NativeAgent` start with a given engine boots value, with its own time list entry set to the same value (an override after initialization that leaves that entry behind gives an inconsistent agent, observed 2026-11-15), and with a given start value of its objects so that a returned agent holds other values than before. The engine ID argument exists.
2. Write the checks first, from one table of checks kept with the cell (claim, input, state read, source of the expected value): a matrix cell in bash and Perl for T1 to T3, with waits on completion signals and declared bounds as in the request sizing cell, and with the agent's ready line (engine ID, boots) and the measured run time as the evidence that each case was applied. Run it on the unchanged code and record the failing output.
3. Worker: the new question for the engine ID by the rule of D24, the new synchronization for the same engine ID, the authenticated request for another engine ID where the profile allows it, and the report of the outcome to the IOC.
4. IOC: the state per endpoint until the IOC stops, no SET and no value in a state, the system information bindings in the changed state, the alarms and messages of D24, the log line and the report line, and `no reply` in place of the empty message.
5. Configuration: the binding field for system information, with its loader checks.
6. Documentation.
7. Run the cell and the mutations, then the units: link cut and restore, and a power loss and return by the owner, with engine ID and boots read before and after.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture, engine ID unchanged | The real IOC and worker against the fixture agent. SNMPv3 with engine discovery and SNMPv3 with the engine ID set: paused 20 s and continued; started 20 s after the IOC; restarted with higher boots after 200 s of measured IOC run time; restarted with the same boots after 200 s. SNMPv2c: paused and continued; started after the IOC; restarted once | Linux host, ordinary product | `no reply` while the agent is away, also before its first start; records normal within 30 s of the return in every case |
| T2 | Fixture, changed engine ID | The agent restarted with another engine ID and other object values, once with the same secrets and once with other secrets, under SNMPv3 with engine discovery; input records, one output record written before and after the change, and system information records; rounds continue for 30 s after the state is seen | Linux host, ordinary product | Changed state with the same secrets, unverified with other secrets, within 30 s; the SET before the change is seen in the agent's log and the SET after it is not; withheld records keep their earlier values with COMM/INVALID and the message; system information records show the new values with COMM/INVALID in the changed state; exactly one log line; the report line; the state still held at the end |
| T3 | Fixture, two addresses | Two agents; the first restarted with another engine ID, the second left running | Linux host, ordinary product | The records of the second address stay normal and its SET is seen in its agent's log while the first address is in the changed state |
| T4 | Device, link | Cut and restore the network link of one unit while the IOC runs | Measurement IOC, both units | The unit's records return to normal by themselves; the other unit stays normal |
| T5 | Device, power | One unit loses power and returns while the IOC runs; engine ID and boots read before and after, and the time without power recorded | Measurement IOC, both units | With the engine ID unchanged the records return to normal by themselves; the other unit stays normal. If the engine ID is unchanged, the changed state is not exercised on a unit and stays a fixture result |
| T6 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` on the unchanged and the changed tree | Linux host | The cells of the unchanged tree keep their name and status, and the added cell is PASS |

The pause of the fixture agent stands for a link cut with one difference: requests sent during the pause are answered when the agent continues, and the client drops them as late. The cut of a real link is T4.

The mutations are applied one at a time to scratch copies of the changed tree; the exact old and new text of each is written when the code exists, and the failing assertion of each is fixed before the series:

- V1: the engine ID is not asked again after failed requests; expected failing assertion: T1, same boots after 200 s.
- V2: another engine ID is accepted as normal operation; expected failing assertion: T2 state and message.
- V3: a SET is sent in a state; expected failing assertion: T2, SET not seen after the change.
- V4: read values are put into records in a state; expected failing assertion: T2, withheld records keep their earlier values.
- V5: the system information bindings are withheld in the changed state; expected failing assertion: T2, new values shown.
- V6: the system information records carry no alarm; expected failing assertion: T2, COMM/INVALID on the system information records.
- V7: a failed authentication is taken as authenticated; expected failing assertion: T2 with other secrets.
- V8: the state ends when requests succeed again; expected failing assertion: T2, state still held at the end.
- V9: the log line is written per failed request, or not at all; expected failing assertion: T2, exactly one log line.
- V10: the state of one address is applied to every address; expected failing assertion: T3.
- V11: the empty message stays for a unit that has not answered since the IOC started, under engine discovery; expected failing assertion: T1, `no reply` before the first start of the agent.

Left out, with the reason (D24):

- SNMPv1 in the cell: it shares the stateless path of SNMPv2c, and the observation of 2026-11-15 in the Summary ran it in every case.
- A restart with the same boots after 20 s: the 200 s case contains it, and the unchanged product already passes it.
- Normal operation after a restart of the IOC: the state lives in the memory of the IOC process, so a new process cannot hold it.
- The earlier engine ID answering again during a state: the state is latched by one rule, which T2 checks by the rounds after the state is seen (V8).
- A profile with no authentication, and one with the engine ID named in the configuration: they take the same branch as a failed authentication, which T2 checks with other secrets.
- The request count of the other address: the isolation of two addresses was measured on the units in M2, and T3 checks what this change could break, the state reaching another address.

Not covered and listed as unproven until its condition holds: a profile with localized keys only (M9), and a unit whose return differs from the cases above.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-15T10:01Z to 2026-11-15T10:14Z | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The matrix cell `recovery` (`tests/rewrite/test_recovery.bash` with `recovery.pl`), scenarios `pause`, `late`, `boots` and `same`: 48 checks pass. SNMPv2c, SNMPv3 with engine discovery and SNMPv3 with the engine ID set carry `no reply` while the agent is away and are normal within 30 s of its return in every scenario; the run time before the loss is at least 200 s in `boots` and `same`, and the returned agent reports boots 2 and 1. On the product before the change (2026-11-15T09:25Z) the same cell fails `same` for both SNMPv3 profiles (never normal, `no reply` to the end) and `late` for engine discovery (empty message). Mutation V1 fails `same`, and V11 fails the `no reply` check of engine discovery in `late` and, after a session start again, in `pause`, `boots` and `same`. Evidence: `work/matrix-m16-2/o-recovery/`, `work/m16-evidence/unchanged-1.log`, `work/tmp/m16-mutation/results/`, `work/m16-evidence/mutation-table.json`, `mutation-combined.json`, `sources.sha256` |
| T2 | Same run as T1 | Same as T1 | Pass | Scenarios `changed` and `unverified`: 22 checks pass. Within 30 s of the return of an agent with another engine ID the report shows `changed` with the same secrets and `unverified` with other secrets, and holds it for the 30 s of rounds that follow; the SET of 5 before the loss is in the first agent's log and the SET of 9 in the state is not in the returned agent's; the two input records keep 5 with COMM/INVALID and the message of the state; the system information record shows 77 in `changed` and keeps 5 in `unverified`, with COMM/INVALID and the message; the output record is INVALID with the message; the IOC log holds exactly one `snmp3 engine:` line with both engine IDs and `authenticated` 1 or 0. On the product before the change 14 of these checks fail. Mutations V2, V5, V6, V7, V8 and V9 fail the checks named for them; V3 and V4 are combined mutants (difference 4). Same evidence as T1 |
| T3 | Same run as T1 | Same as T1 | Pass | Scenario `two`: 5 checks pass. The first address, on 127.0.0.1, is `changed` within 30 s and the second, on ::1 with its own agent and engine ID, stays normal in every sample; its SET of 6 during the state adds a commit to its agent's log; the report shows one `changed` and one `normal`. On the product before the change 2 checks fail (no state). Mutation V10 fails the two checks of the second address. Same evidence as T1 |
| T4 | Not run | Measurement IOC, both units | Pending | none |
| T5 | Not run | Measurement IOC, both units | Pending | none |
| T6 | 2026-11-15T10:01Z to 2026-11-15T10:14Z | Same as T1 | Pass | `run_matrix.py --stages environment,ordinary` on the changed tree: 42 PASS and `tsan` NOT APPLICABLE; the 42 cells of the M4 run on the same Base (`work/matrix-m4-changed-2/cells.tsv`) keep name and status, and the added cell `recovery` is PASS with 75 checks. A first run had `config` and `lifecycle` FAIL on the object list of difference 6 (`work/matrix-m16-1/`). Evidence: `work/matrix-m16-2/cells.tsv` |

##### Closure Evidence

- none

#### M19 - MIB tools: database check and database draft

Origin: 0.1.0 / M19
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

A MIB file states, for every object, its name, its type, whether it can be read or written, its description, and for an enumerated integer the meaning of each value. An EPICS database for an SNMP unit repeats all of that by hand: the record type, the direction, the link, the description, the states. The owner's experience with SNMP IOC databases is that this copying is where the time and the mistakes are, and that a mistake shows only when the IOC runs against the unit. D35 makes two standalone programs: one that checks a database against MIB files before an IOC is started, and one that writes a draft of records from MIB files, which the author then finishes. M7 already takes the type of an object given by name from the MIB and checks the record at initialization; this unit moves the same knowledge to the time the database is written.

##### Scope

- A checker, the main program: from a database file and MIB files, it reports for every record of the module whether the name resolves, whether the record type can hold the declared type, and whether the direction agrees with the access; it ends with a status that tells a clean database from one with findings, so that it can run before an IOC starts and in a pipeline.
- A draft program: from MIB files and a choice of objects or tables, it writes a draft of database records with the link form of M7 by name, the record type and direction from the declared type and access, the description from the MIB cut to the DESC length, the units where the MIB gives them, and the states of an enumerated integer, taken from the mode `--describe` of the probe; the index values of a table column come from a range the caller gives (for example `--index 1..24`), one record for each index; a read-write object becomes an input record and an output record. The draft is for the author to finish: PV names, the choice of what to keep and everything the MIB does not state stay with the author, and the finished database goes through the checker.
- Both resolve names the way the IOC does, through the MIB function and the search order of M7, so that the names, types and access they judge are the ones the IOC accepts.
- A new mode `--describe` of the native probe that returns, for the names given, the description, the units and the enumeration of each object; the output of `--resolve`, which the IOC reads, is not changed.
- Documentation of both programs and of the mode.

Out of scope: the IOC runtime; any change to the device support; any change of the output of `--resolve`; the rules of the IOC for record fields, link grammar, `SCAN` and subscriptions in the checker (D40); a graphical tool; the naming of PVs beyond what the caller gives.

##### Completion Criteria

- For a database with seeded faults (seven: a name the MIB does not hold, a name of a module that is missing, a name that is no object with a value such as a table, a name without the index of an instance, a record type that cannot hold the declared type, an output record on a read-only object, an input record on an object that cannot be read), the checker names each fault and its record and ends with the status of a database with findings; for a clean database it reports none.
- For the fixture MIB, the PowerNet MIB and the TRIPPLITE-PRODUCTS MIB, the draft program writes records for the objects named under Dependencies And Decisions with the record type, direction, description, units and states the MIB declares; the three drafts pass the checker and an IOC of M7 loads them without a rejected record, and the draft of the fixture MIB reads the fixture agent.
- A record the checker names for one of the seven faults is one the IOC rejects, and a database that the draft program writes and the checker passes initializes in the IOC without a rejected record (D40).
- `--describe` returns, for the fixture MIB, the PowerNet MIB and the TRIPPLITE-PRODUCTS MIB, the description, the units and the enumeration that the MIB file states, and `--resolve` returns the same output as before the change.
- For an indexed column and a range of indexes the draft holds one record for each index, and a read-write object appears as an input record and an output record.
- The documentation states how each program and the mode are run and what the findings mean.

##### Dependencies And Decisions

- D35 creates this unit.
- M7 gives the link form and the MIB resolution these programs use; the unit starts after M7 is Complete.
- D37 and D38 place this unit in release `0.1.0` and in the dependencies of M11. D39 decides the source of the description, the units and the enumeration (a new probe mode), the index range, the read-write object, the language, the tag, and the place and the installation of the programs.
- The fixture MIB of this plan is `SNMP3-FIXTURE-MIB`, which `tests/rewrite/mib_names.pl` writes for the cell `mib-names` (no file of it is tracked); the cell `mib-tools` uses the same text and the objects the fixture agent serves.
- The PowerNet MIB of this plan is the file `mibs/PowerNet-MIB` of the application repository (`apcpdu`); it is read and never changed.
- The TRIPPLITE-PRODUCTS MIB of this plan is the file `tripplitepdu/mibs/TRIPPLITE-PRODUCTS.MIB` of the repository `alliocs`, with its base module `TRIPPLITE.MIB` in the same directory; it is read and never changed.
- The draft is tried on these objects: for the fixture MIB `fixtureInteger` (read-write, so an input and an output record) and `fixtureText`; for the PowerNet MIB `rPDU2OutletSwitchedStatusState` (enumerated, a column of an indexed table, with a range of indexes) and `rPDU2OutletSwitchedControlCommand` (read-write, enumerated); for the TRIPPLITE-PRODUCTS MIB `tlpUpsDevicePowerOnDelay` (read-write, units Seconds) and `tlpUpsDeviceTemperatureC` (read-only, units 0.1 degrees Celsius). The fixture MIB has no enumeration, no units and no table, and the PowerNet MIB states no units, so the states and the index range are shown by the PowerNet objects and the units by the TRIPPLITE-PRODUCTS objects.
- Step 1 of the plan was done on 2026-11-20 under the authorization given for the plan of commit 47112e7; its results are recorded under the Implementation Plan; D40 revised the plan, and the revised plan of commit ed48974 was accepted and authorized on 2026-11-20 for step 2 onward.
- The unit changes the product (the probe gains a mode), so it adds a `CHANGELOG.md` entry and takes the next free tag at its closing (D31, D39).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-20, the owner's acceptance of the plan of commit ed48974 after its second-person passes
Implementation Authorization: 2026-11-20, the owner's explicit authority to implement the plan of commit ed48974
Superseded Plan Artifacts: the plan of commit 47112e7, accepted and authorized on 2026-11-20, revised by D40

1. Observe first: run `--resolve` on the fixture MIB, the PowerNet MIB and the TRIPPLITE-PRODUCTS MIB with the probe of the unchanged tree to see the output that must not change (no file of it is kept); read the rules of `Conversion.cpp`, `DeviceSupport.cpp` and `Config.cpp` that decide a record type and an access; read the databases of the repository (`snmp3App/Db/*.db` and `tests/rewrite/db/*.db`) and list the forms the checker must read: macros, record headers and link forms; the objects of the draft are named under Dependencies And Decisions.
2. Write the checks first, as the matrix cell `mib-tools` in bash and Perl (D19), about 20 checks (the checker on the seven seeded faults of the first completion criterion and on a clean database, the draft on the objects named under Dependencies And Decisions, seven checks of agreement with the IOC, one for each fault), and see them fail on the unchanged tree.
3. Add the probe mode `--describe` in `snmp3App/native/NativeProbe.cpp`, tested by running the command in the cell `mib-tools` (T4), and its entry in the documentation of the probe.
4. Write the checker, then the draft program with the `--index` range, as `snmp3MibCheck.pl` and `snmp3MibDraft.pl` in the new directory `snmp3App/tools/` (added to `DIRS` of `snmp3App/Makefile`), installed into `bin/<arch>` with `PERL_SCRIPTS` as Base installs its own Perl scripts, each with `#!/usr/bin/env perl`, `use strict` and core modules only, and each finding `snmp3NativeProbe` beside itself through `FindBin` or taking `--probe`; then the documentation, which also stands as POD in each script. After the build, read the file mode of the installed scripts.
5. Run the cell, six mutations (three of the checker rules and three of the draft rules, each on a built copy of the tree) and the ordinary matrix once; at closing the `CHANGELOG.md` entry and the tag under their own authority.

Results of step 1, observed on 2026-11-20 with the probe and the sources as they stood:

- The output of `--resolve` holds `schema`, `system`, `names` (each name with `oid`, `type` and `access`, or with `error` of `name`, `module`, `object` or `index`), `missing` and `modules` (name and file). It holds no description, units or enumeration; the Net-SNMP tree node carries `description`, `units` and `enums` (`net-snmp/library/parse.h`).
- The probe names the type as `integer`, `unsigned32`, `counter32`, `gauge32`, `timeticks`, `counter64`, `octets`, `oid` or `ipAddress`, or gives an empty type, for which a link must carry `type=` (`MIB type absent`); the access as `read-only`, `read-write`, `write-only`, `read-create` or `not-accessible` (`snmp3App/native/NativeProbe.cpp`).
- The IOC reads an object when its access is `read-only`, `read-write` or `read-create` and writes it when the access is `read-write`, `write-only` or `read-create`; an input record needs a readable object and an output record a writable one (`snmp3App/src/Config.cpp`, `define` and the resolution of the names).
- The IOC takes these value types by record kind (`snmp3App/src/DeviceSupport.cpp`): `ai` and `ao` any numeric type, with `LINR` at no conversion; `longin`, `longout`, `int64in` and `int64out` an integer type from `integer` to `counter64`, with `OOPT` of `longout` at every time; `stringin` and `lsi` a text type (`octets`, `oid`, `ipAddress`), with `SIZV` of `lsi` from 16 to 32767; `stringout` and `lso` `octets` only, with `SIZV` of `lso` from 16 to 32767; `waveform` by its `FTVL`.
- On the standard error the IOC prints, before it initializes the records, `snmp3: MIB module <module> not found`, `snmp3: MIB name <name> not resolved`, `snmp3: MIB name <name> is no object with a value` and `snmp3: MIB name <name> carries no index of an instance`; for every rejected record it prints `snmp3: record initialization rejected: <record>` and no reason, so an output record on a read-only object, an input record on an object that cannot be read and a record type that cannot hold the declared type are shown by that line alone (`snmp3App/src/Register.cpp`, `snmp3App/src/Config.cpp`, `snmp3App/src/DeviceSupport.cpp`).
- The databases of the repository (`snmp3App/Db/*.db`, `tests/rewrite/db/*.db`) write `record(<type>, "$(P)<name>")` with `$(P)` as the macro (the endpoint database also `$(ENDPOINT)`), `field(DTYP, "snmp3")` for objects and `field(DTYP, "snmp3 state")` for the state records, and links of the form `@binding=<id> deadline_ms=<ms>`; none of them names an object through a MIB. The record kinds are `ai`, `ao`, `longin`, `longout`, `int64in`, `int64out`, `stringin`, `stringout`, `lsi`, `lso`, `waveform`, `mbbi`, `calc` and `fanout`. The checker reads the links that contain `::` and skips the links of the form `@binding=`, the links by number and the state records.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Checker | The checker on a database with the seeded faults and on a clean one, with the fixture MIB | Linux host | Each fault named with its record; the status of findings for the first and of a clean database for the second |
| T2 | Draft | The draft program on the fixture MIB, the PowerNet MIB and the TRIPPLITE-PRODUCTS MIB for the objects named under Dependencies And Decisions; the draft given to the checker and loaded in the production IOC against the fixture agent | Linux host, ordinary product | Records with the declared type, direction, description, units and states; the checker reports none for the three drafts; no record rejected in any; the values of the fixture agent read for the draft of the fixture MIB |
| T3 | Agreement | The seeded database loaded in the production IOC | Linux host, ordinary product | The IOC rejects each record the checker named for the seven faults |
| T4 | Probe | `--describe` on the fixture MIB, the PowerNet MIB and the TRIPPLITE-PRODUCTS MIB, and `--resolve` of the changed probe against `--resolve` of the probe of the unchanged tree, on the same MIB files in the same run (the products directory of the unchanged tree is given to the cell) | Linux host, ordinary product | The description, units and enumeration the MIB file states; the `--resolve` outputs of the two probes byte-equal |
| T5 | Regression | `tests/rewrite/run_matrix.py --stages environment,ordinary` on the unchanged and the changed tree | Linux host | The cells of the unchanged tree keep their name and status, and the added cell is PASS |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-21T00:54Z to 2026-11-21T00:55Z (series), 2026-11-21T01:11Z (matrix) | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The ten checks `chk-name`, `chk-module`, `chk-object`, `chk-index`, `chk-type`, `chk-read-only`, `chk-not-readable`, `chk-status`, `chk-comments` and `chk-bare` of the cell `mib-tools` (`tests/rewrite/test_mib_tools.bash`): PASS in `work/m19-evidence/matrix-changed-4/o-mib-tools/results.json`. Eight failed before the checker existed (`work/tmp/m19-run-1`, status 127 of the missing program), `chk-comments` failed with `a record that is not closed` before the comments were handled (`work/tmp/m19-run-8`) and `chk-bare` failed with no finding before bare words were read (`work/tmp/m19-run-11`) and with a missing record before names that are macros were read (`work/tmp/m19-run-14`). Mutations C1 to C8 of `work/m19-evidence/mutation-table-4.json` each failed the checks predicted for them (`work/m19-evidence/mutants-4/<id>/result.json`, `work/m19-evidence/RUNS.txt`) |
| T2 | 2026-11-21T00:54Z to 2026-11-21T00:55Z (series), 2026-11-21T01:11Z (matrix) | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The seven checks `draft-fixture-records`, `draft-fixture-value`, `draft-powernet-records`, `draft-powernet-states`, `draft-tripplite-units`, `draft-nonascii` and `drafts-accepted`: PASS in `work/m19-evidence/matrix-changed-4/o-mib-tools/results.json`; the five drafts (the fixture, PowerNet, TRIPPLITE and system MIBs and a MIB with non-ASCII text) pass the checker and load in the IOC without a rejected record, and 4321 written through the output record of the fixture draft is read back. Five failed before the draft program existed (`work/tmp/m19-run-1`), `draft-powernet-states` failed with an empty result before the states comment was written (`work/tmp/m19-run-6`), and `draft-nonascii` and the system draft of `drafts-accepted` failed before the size of an object identifier and the UTF-8 output were fixed (`work/tmp/m19-run-8`). Mutations D1 to D6 each failed the checks predicted for them; D2 was run again unchanged after its first prediction missed `draft-nonascii` (see the table of the second series, `work/m19-evidence/mutation-table-2.json`, and `result-first.json` in `mutants-2/D2`) |
| T3 | 2026-11-21T01:11Z (matrix) | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The eight checks `agree-name`, `agree-module`, `agree-object`, `agree-index`, `agree-type`, `agree-read-only`, `agree-not-readable` and `agree-sets`: PASS in `work/m19-evidence/matrix-changed-4/o-mib-tools/results.json`. The IOC rejects the seven seeded records, and the records the checker names are those it rejects, with no record of the clean part in either. The seven `agree-<fault>` checks passed before the checker existed because they read the rejection of the IOC; `agree-sets` failed then, and mutations C1 and C2 failed it |
| T4 | 2026-11-21T01:11Z (matrix) | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | The four checks `describe-fixture`, `describe-powernet`, `describe-tripplite` and `resolve-equal`: PASS in `work/m19-evidence/matrix-changed-4/o-mib-tools/results.json`. `--describe` returns the description of `fixtureInteger`, the labels `off=1,on=2` of the PowerNet state column, and the units `Seconds` and `0.1 degrees Celsius`; the `--resolve` outputs of the probe under test and of a copy of the unchanged probe (`work/tmp/m19-baseline`) are byte-equal for the three MIBs, and equal on a wider set of names and places run by hand. The three `describe-*` checks failed before the mode existed; `resolve-equal` cannot fail on an unchanged probe and no mutation changes the probe |
| T5 | 2026-11-20T21:09Z (unchanged tree), 2026-11-21T01:11Z (changed tree) | Debian 13 host, ordinary product built against Base 7.0.10 of the public 1.5.0 tree | Pass | `run_matrix.py --stages environment,ordinary` on the tree exported from the last commit and on the changed tree: 48 PASS and `tsan` NOT APPLICABLE on the first, 49 PASS and `tsan` NOT APPLICABLE on the second; the 48 cells of the first keep their name and status, and the added cell `mib-tools` is PASS with 29 checks (`work/m19-evidence/matrix-unchanged/cells.tsv`, `work/m19-evidence/matrix-changed-4/cells.tsv`) |

Differences between the accepted plan and the work as run, observed on 2026-11-20:

1. The cell has 29 checks, not about 20: the checker 10, the agreement 8 (the seven faults and the sets), the draft 7 and the probe 4.
2. The cell reads two MIB sets of other repositories, the PowerNet MIB of `apcpdu` and the TRIPPLITE MIBs of `alliocs`; without them the matrix writes the cell as NOT APPLICABLE. `run_matrix.py` gained the option `--baseline-products` for the products of the unchanged tree, and its list of required products holds the two scripts.
3. The contract of the three interfaces (the line of the checker, the call and the output of the draft, the output of `--describe`) is written at the head of `tests/rewrite/mib_tools.pl` before the tools; the tools follow it.
4. Choices the plan left open, made in the draft program and in the documentation: the record names (`<name>`, `<name>_Set`, and for a column `<name>_<index>` and `<name>_<index>_Set`), `DESC` cut to the 40 bytes of the field without splitting a character, units as `EGU` when they fit 15 bytes and otherwise in the comment, the states of an enumerated integer as the comment `# states: 1 = off, 2 = on`, the types `int64in` and `int64out` for the unsigned types, a counter, a gauge and time in ticks, and `lsi` and `lso` of size 256 for text, 128 for an object identifier.
5. The mutation series ran fourteen rows: the six of the plan and eight more (C4 to C8, D4, D5, D6) for the checks added after the third-person passes of the implementation. Not failed by any row, and so unproven by mutation: the seven `agree-<fault>` checks (they read the IOC, which no row changes), the three `describe-*` checks, `resolve-equal` and `draft-powernet-states`. After the series and the matrix only the POD text of the two programs changed, by a few sentences about the names of the records of a column, what the checker reports and what it skips.
6. The unchanged tree of T5 is the last commit exported with `git archive` and built; the copy of the unchanged probe for `resolve-equal` runs against the libraries of the changed tree, which this change leaves as they were.
7. The loading of the MIB modules of the probe was moved out of `resolve` into a function that `resolve` and `describe` share, with the same behaviour for `resolve`.
8. The third-person passes on the implementation ran the installed tools on inputs the cell did not hold and found five faults: the checker stopped on a database with a commented-out record, the draft wrote `SIZV` 256 for an object identifier, which the IOC rejects, the draft wrote non-ASCII text as invalid UTF-8 and cut it by characters, the draft did not refuse a column of a table with several indexes as its documentation said, and the checker skipped a record written with bare words or with a name that is a macro without quotes, which the grammar allows, so that it reported a database clean that the IOC rejected; the checker also counted lines from the start of the file for every record, which took 17.8 s for 8192 records. Each fault except the fourth was reproduced by a check written before the fix (`chk-comments`, the system draft of `drafts-accepted`, `draft-nonascii`, `chk-bare`, in which one record has a name that is a macro) and fixed; the counting of lines is covered by `chk-bare`, which checks the line of its finding. The fourth is not refused, because the probe does not report the indexes of a row; the documentation and the POD of the draft say that such a link gets one arc and is completed by the author.

##### Closure Evidence

- Completion Criteria checked on 2026-11-21 against the Verification Results: the checker names each of the seven seeded faults with its record and ends with the status of a database with findings, and reports none for a clean database (T1); the draft program writes records for the objects named of the fixture, PowerNet and TRIPPLITE-PRODUCTS MIBs with the record type, direction, description, units and states, the drafts pass the checker, load in the IOC without a rejected record, and the fixture draft reads the fixture agent (T2); the records the checker names for the seven faults are those the IOC rejects, and the databases the draft program writes load (T3, T2); `--describe` returns the description, the units and the enumeration of the three MIBs and `--resolve` is equal to that of the unchanged probe (T4); an indexed column gives one record for each index of the range and a read-write object an input and an output record (T2); and the documentation of the programs, of the mode and of the procedure (`docs/snmp-rewrite-config.md`, `docs/configure-procedure.md`, the POD of the two programs).
- Review: the plan had 8 second-person passes, its revision after the observation 2 and the records of its acceptance and authorization 2; the implementation had 4 third-person passes, which ran the installed tools on inputs the cell did not hold and found five faults, all fixed; the documents and the register of the results had 3 second-person passes; the `CHANGELOG.md` entry was committed before its pass, by the owner's decision of 2026-11-21, and the second-person pass run after the commit returned no finding. The last pass of each kind on each part returned no finding above the floor.
- Landing: the changes are the commits `681b9ca` (the checker, the draft program, the probe mode and the cell), `32a3194` (the documentation), `ff26c2a` (the results and the differences in the register) and `2d72aae9ba1e309b08d37b9231718721f000c976` (the `CHANGELOG.md` entry `0.0.8`), all pushed to `origin/master`. After `git fetch`, `git rev-parse HEAD` and `git rev-parse origin/master` printed `2d72aae` each and `git diff --name-only ed48974 origin/master` listed the 12 paths of these commits (observed 2026-11-21T07:56Z).
- Tag: the annotated tag `0.0.8` (object `bfc406bef621c1b88ec25c45af133ed8691a53c3`) names `2d72aae`, the commit that holds the `CHANGELOG.md` entry, created and pushed under the owner's tag authority of 2026-11-21. Recheck with `git ls-remote --tags origin refs/tags/0.0.8 'refs/tags/0.0.8^{}'`, which printed that object and the peeled commit at 2026-11-21T07:49Z. The tagged tree also holds the code of M16, which is not closed; the `CHANGELOG.md` entry `0.0.4` names it as included and not yet verified on a unit.
- This unit has no GitHub issue and none was made.
- Not shown by a mutation of the series: the seven `agree-<fault>` checks, the three `describe-*` checks, `resolve-equal` and `draft-powernet-states` (item 5 of the differences). Left as known limits in `CHANGELOG.md` `0.0.8`: the rules of the IOC for the fields of a record, the grammar of the link, `SCAN` and the subscriptions are not taken over by the checker, and a column of a table with several indexes is not refused by the draft program.

#### M20 - Comparison with the earlier module on the two units

Origin: 0.1.0 / M20
Identity History: none
GitHub Issue: none
Status: Not started

##### Summary

`0.1.0` is to run as the earlier SNMP module does (D37). M2 measured the earlier module and Net-SNMP on the two laboratory units with a measurement IOC that holds one input per input of the earlier module (163 per unit, 326 in all) and recorded the response time of a request and the interval of new values. This unit measures the final product on the same signals in the same way and compares the errors, the response and the values with those of the earlier module. The state records and the recovery of a unit that returns are not compared (D38); the results of the units that made them are its evidence.

##### Scope

- The measurement IOC of M2 configured for the final product (shell commands, MIB names, the GETBULK request of M8 where it applies, the localized keys of M9) with the same record names and signals.
- Matched runs of the earlier module and of the final product on each unit, repeated, and judged on the median of the runs.
- Errors counted as records in alarm and error messages in the same time; the response time of a request and the interval of new values; the values both modules read; the SET of outlet 8 on the unit without load (D8) and on the unit with load (D9).

Out of scope: the second-client ratio and other criteria of M13, SET timing under load beyond the outlet 8 check, other device models, and a new measurement tool before an existing one is shown insufficient (D4).

##### Completion Criteria

- Errors: in the same time on the same signals the final product shows no more errors than the earlier module.
- Response: the median response time of a request and the median interval of new values of the final product are not above those of the earlier module.
- Read and write: every input record that the earlier module fills is filled by the final product with no alarm, and the values that do not change during a run (identity and configuration values) are equal; the SET of outlet 8 succeeds on both units, and each run restores the original state.
- Beyond the earlier module: the results of M5, of M7 / T5 and M7 / T8, of M16 / T4 and M16 / T5 and of M18 are Pass.
- The number of repeated runs is fixed with the accepted plan before the first run.

##### Dependencies And Decisions

- M2 recorded the earlier module on the two units; M7, M8, M9, M21 and M22 must be Complete so that the final product is the one measured (D38, D42, D44).
- D8 and D9 limit the writes; each write run needs the owner's confirmation, restores the original state, and no address, user name, secret or engine ID value is recorded.
- The earlier module runs only under D11: its credential file is made for the run, and each creation needs the owner's permission.
- The fourth criterion waits for M16 (M16 / T4 and M16 / T5): the runs T1 to T3 do not wait for it, and this unit is Complete only after M16 is Complete.
- This unit changes no product code, so it takes no tag and adds no `CHANGELOG.md` entry, as M2 did.
- The criteria are the owner's (D38); no tolerance beyond them is added, and the repeated runs decide a verdict that one run could turn over.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Read the results and the measurement IOC of M2 and state which signals, runs and times it recorded.
2. Write the matched-run procedure with the number of runs and repetitions, and obtain the owner's acceptance of that size.
3. Run on both units, judge by the completion criteria and record the results here.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Device | Errors of the earlier module and of the final product on the same signals in the same time | Laboratory IOC, both units | No more errors in the final product |
| T2 | Device | Response time of a request and interval of new values, matched runs repeated, medians compared | Laboratory IOC, both units | Medians not above those of the earlier module |
| T3 | Device | Inputs filled and equal where they do not change; SET of outlet 8 on both units | Laboratory IOC, both units | All inputs filled; the SET succeeds and the state is restored |
| T4 | Record review | The Verification Results of M5, M7 / T5, M7 / T8, M16 / T4, M16 / T5 and M18 read in the register | Register | All Pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Laboratory IOC, both units | Pending | none |
| T2 | Not run | Laboratory IOC, both units | Pending | none |
| T3 | Not run | Laboratory IOC, both units | Pending | none |
| T4 | Not run | Register | Pending | none |

##### Closure Evidence

- none

#### M17 - Matrix cells moved from Python to bash and Perl

Origin: 0.1.0 / M17
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The cells of `tests/rewrite/run_matrix.py` are driven by Python harnesses (25 harness files of 10,442 lines and 5 helper files of 1,134 lines, counted on 2026-11-14). The owner writes new tests in bash and Perl (D19). This unit moves the existing cells to the same form, one cell at a time, without losing what each cell proves. Recount on 2026-11-23: 24 Python harness files of 10,266 lines besides `run_matrix.py` of 375 lines (25 Python files), 5 helper files of 1,195 lines, and 28 bash and Perl files of 8,123 lines.

##### Scope

- Move each Python cell to bash, which starts and stops the processes, and Perl, which reads the records and judges.
- For each moved cell, run the old and the new cell on the same inputs and the same mutation table and compare the mutations each kills.
- Decide whether the matrix runner itself and the fault proxy move as well (decided by D50: they stay).

Out of scope: the C++ test bodies, product changes, and new checks.

##### Completion Criteria

- A mutation killed by the Python cell and surviving in the moved cell is resolved before the move of that cell is accepted; a mutation surviving in both is recorded and not fixed inside the move.
- The matrix gives the same cell names and statuses before and after the move.

##### Dependencies And Decisions

- D19 placed this work in Backlog on 2026-11-14. D38 returns it to the milestone table on 2026-11-20. D50 names the first batch and its order, and the plan below is of that batch only; the other cells follow by a revision of the plan.
- First pass of the plan review (2026-11-23, files and the last full matrix read, nothing run): the last matrix had 89 cells, 12 driven by bash and Perl and 77 by Python, from 13 Python programs (12 test programs and `build_r5_sanitizers.py`); 36 of the 37 `san-` cells run the same test programs against the instrumented products, and `san-build` builds those products. The matrix reads a cell as PASS when the command exits 0 and as FAIL when it does not, and as INCOMPLETE when it does not and neither `results.json` nor `module-results.json` is in the directory named by `--output` of its arguments (`run_matrix.py`, `Matrix.run`); a cell that is moved keeps `--output`, writes `results.json` and exits 0 when it passes, 1 when a check fails, and 2 when it could not judge. Nine Python files import from `test_native.py` (`ROOT`, `digest` and `write_json`, and seven of them `Runner`); `r5-components` and `spawn-descriptors` import nothing of the repository, while `lifecycle` and `config` import `ARCH`, `BUILD_TIMEOUT`, `ROOT`, `TIMEOUT`, `digest`, `invoke`, `owns_udp`, `udp_port` and `validate_base` from `run_independence.py`, which `record-shutdown`, `record-startup` and `record-ca` import too and which `lifecycle` also runs as a program; the moved cells of the batch write the few functions they use again and keep calling `run_independence.py` as a program where the old cell did. Only `r5-components` has a `san-` twin (`san-r5-components`, started with `--products` and `--sanitizers`). The only mutation tables in the repository are the 167 controls of the record cells; the tables of the earlier cells in bash and Perl are in `work/` and not in the repository.
- Candidates after that pass: hypotheses with their checks: H1, the effort of a move (a copy of the tree and two runs for each mutant), which the first cell measures; H2, the cases of `test_records.py`, which join events of a C++ program and a fault proxy and may not be a plain translation, which the batch cannot show and the plan revision for the next batch decides. Owner decisions: D50.
- This unit changes no product code, so it takes no tag and adds no `CHANGELOG.md` entry, as M2 did.
- First pass of the revision of the plan (2026-11-26, files read, nothing run except counts and the line counts of the first batch), the result the second batch rests on. Confirmed: `test_native.py` (974 lines, with the `Runner` class of 268 lines) is imported by the harnesses `test_supervisor`, `test_qualification`, `test_r5_operator`, `test_records`, `test_record_ca`, `test_record_shutdown` and `test_record_startup`, and `test_record_startup` imports from `test_record_shutdown` and `test_record_ca`, `test_record_shutdown` from `test_record_ca`, `test_r5_operator` from `test_qualification`, so the importing cells move before the cells they import from; `test_record_controls.py` runs the old harnesses for the shutdown and startup controls and imports `phase_inventory` from both, and `test_tsan.bash` runs three of them, so those calls change with the cells (D51); the 12 bash cells of the matrix that exist before this batch are self-contained and copy their small functions, which the second batch follows. Measured on the first batch (H1): the four cells grew from 90, 117, 183 and 514 lines of Python to 175, 236, 593 and 1,368 lines of bash and Perl; three of the 28 first predictions of the mutation tables were wrong (`spawn-descriptors` S5, `lifecycle` L8, `config` C7), each kept in its table. Hypothesis H2, unchanged: the 29 cases of `test_records.py` may not be a plain translation; the check is the move of `rec-baseline`, which a later batch makes first.
- First pass of the revision of the plan for the third batch (2026-11-27, files read, nothing run; the durations and the checks are read from the last full run of the matrix, `work/m17-evidence/i10-final-matrix`). Confirmed: the 29 cells `rec-*` and their 29 twins `san-rec-*` (58 of the 89 cells) are all run by `tests/rewrite/test_records.py` (1,849 lines, one `main` from line 637 with more than 60 branches on `args.case`, 224 calls of `check`); its `--case` has 31 choices, of which `live-dtype` and `support-transition` are run only by `test_record_controls.py` (lines 447 and 1016, as a program with `--case`, no import); `test_tsan.bash` runs 7 of its cases (`active`, `rebuild`, `stop-queued`, `stop-inflight`, `stop-enqueue-failed`, `stop-downstream`, `live-detach`); the file imports `ROOT`, `ARCH`, `Runner`, `digest` and `write_json` from `test_native.py` and `hold` from `helpers/retired_hold.py`, and `test_native.py` stays a Python file, because `test_qualification.py`, `build_r5_sanitizers.py` and `test_record_controls.py` import it too. The cell `rec-baseline` runs the C++ test program `snmp3RecordTest` against one fixture agent and judges 11 checks (`agent-ipv4-1:bind-ready`, `agent-ipv4-1:only-owned-loopback-listener`, `records:return`, `actual-eleven-record-path`, `actual-record-identities`, `actual-callback-pressure`, `actual-GET-and-SET-pressure`, `IOC-native-free`, `agent-ipv4-1:normal-stop`, `secret-sentinels-absent`, `sanitizer-diagnostics-absent`) in 1 s (2 s for its twin); the 29 cells take 262 s in all and their twins 330 s. Hypothesis H2, unchanged: the cases do not move as a plain translation; the check is item 11, whose measurement the next revision uses. Owner decisions, taken on 2026-11-27: D52.
- First pass of the revision of the plan for the fourth batch (2026-11-27, files and the results of the matrix run `work/m17-evidence/rb-final-matrix` read, nothing run). Measured on the third batch (H2): the case `baseline` executes 382 lines of Python (220 of `test_records.py`, 162 of `test_native.py`) and the new cell has 423 lines of bash and Perl, of which the start of the agent, the stop, the scan and the judging frame are shared by every case. Confirmed: the other 28 cells have 891 checks and fall into three groups by what they need: 3 cells that need only the fixture agent (`edges` 17 checks, `shutdown` 12, `queued-shutdown` 12; 1 to 5 s), 20 cells that run a fault proxy (`udp_fault.py`; 608 checks, among them `alarm-flow` 110, `chain-flow` 104, `scan-proc` 55 and `repeat-detach` 55, and `chain-flow` also starts a second agent on IPv6), and 5 cells that use `retired_hold.py` and `runtime_thread_limit.py` (`accounting`, `deadline-queue`, `near-deadline`, `queued-simm`, `retirement-flow`; 242 checks), where `test_records.py` imports the function `hold` of `retired_hold.py` and the module has no command line entry; `stale-record` also needs `ipc_fault.py`. Each of the three cells of the first group judges the 11 checks of `baseline`, in the same order, and adds its own after `actual-GET-and-SET-pressure`: `shutdown` one (`actual-blocked-shutdown`), `queued-shutdown` one (`actual-queued-shutdown`) and `edges` six (`actual-input-edges`, `actual-Base-FLNK-order`, `actual-six-input-simulation`, `actual-normal-mode-native-publication`, `actual-output-edges`, `actual-max-payload-queue`); `edges` also lists `record-edges.db` and `record-order.db` among its inputs. `test_record_controls.py` runs `test_records.py --case` for the cases that its groups name (`edges` for `precision`, `capacity` and `ambient-rounding`, `baseline` for `ties`, `alarms`, and others), and `test_tsan.bash` runs `active`, `rebuild`, `stop-queued`, `stop-inflight`, `stop-enqueue-failed`, `stop-downstream` and `live-detach`. Owner decisions, taken on 2026-11-27: D53.
- First pass of the revision of the plan for the fifth batch (2026-11-27, `tests/rewrite/helpers/retired_hold.py`, `tests/rewrite/test_records.py` and the matrix run `work/m17-evidence/rc3-final-matrix2` read; the five cases run once under the `trace` module with the former harness, `work/m17-evidence/rd-trace`). Confirmed: `retired_hold.py` has 140 lines and one function, `hold(child, worker, marker, windows)`, with no command line entry; `test_records.py` calls it once (line 855) with the `Popen` of the program `snmp3RecordTest` that it has already started, writes the receipt to `<tag>.retired.json` and judges the check `<tag>:retired-hold`; `accounting` holds 7 windows and the others 1. The five cells have 242 checks: `accounting` 20, `near-deadline` 30, `deadline-queue` 28, `queued-simm` 63 and `retirement-flow` 101; in the last full run they took 7, 13, 20, 20 and 20 s and their twins 8, 20, 27, 28 and 31 s. `near-deadline`, `deadline-queue`, `queued-simm` and `retirement-flow` also run `udp_fault.py`, which stays in Python (D50) and is called from the driver; `accounting` does not. Lines of the files of the repository that the former harness executes for each case (`trace`, the sum of `test_records.py`, `retired_hold.py`, `runtime_thread_limit.py` and `test_native.py`): `accounting` 593 (263, 94, 49, 187), `near-deadline` 569 (242, 91, 49, 187), `deadline-queue` 635 (309, 91, 49, 186), `queued-simm` 615 (288, 91, 49, 187) and `retirement-flow` 606 (280, 91, 49, 186). On this host `kernel.yama.ptrace_scope` is 0, where any process of the same user may trace the worker; with the value 1 only an ancestor may, and the worker is a child of that program, so a driver that starts the program and a tracer beside it would work on this host only. Owner decisions, taken on 2026-11-27: D54.
- First pass of the revision of the plan for the sixth batch (2026-11-29, `tests/rewrite/test_records.py`, `tests/rewrite/test_records.bash` and the former harness run once for each of the 20 cases that run a fault proxy and are not moved, `work/m17-evidence/b6-count`, read; every run passed). Confirmed: the 20 cells have 608 checks; the five cells of this batch have 89: `stop-inflight` 14, `stop-downstream` 14, `alarms` 18, `stop-enqueue-failed` 19 and `policy` 24. Each of the five starts one fixture agent and the proxy `record-response-drop` (`udp_fault.py`, mode `drop-all`, endpoint `Dropped`, the bindings doubled with the prefix `Timeout`, `Policy` for `policy`). Their lists of checks are not the 11 checks of `baseline` with additions: `stop-inflight`, `stop-downstream` and `stop-enqueue-failed` have none of the four `actual-` checks of `baseline`, and all five add `record-response-drop:ready` and `record-response-drop:normal-stop`. Only `alarms` (`actual-UDP-responses-dropped`) and `policy` (`actual-policy-GET-count`, `actual-policy-SET-count`) read the log of the proxy. `stop-downstream` runs the program `snmp3RecordTest` twice (`records-stop`, `records-shutdown`) and `stop-enqueue-failed` three times (`within`, `late`, `after`). `test_tsan.bash` and `test_record_controls.py` keep calling the former Python cases. Owner decisions, taken on 2026-11-29: D55.
- First pass of the revision of the plan for the seventh batch (2026-12-01, `tests/rewrite/test_records.py`, `test_records.bash`, `records.pl`, `run_matrix.py`, `test_tsan.bash`, parts of `RecordTest.cpp`, of `test_record_controls.py` and of `README.md`, and the results in `work/m17-evidence/b6-count`, read; no cell was run). Confirmed: 14 of the 29 cells `rec-*` are moved; the 15 that are not have 519 checks, and the five cells of this batch have 116: `live-detach` 14, `stop-queued` 14, `rebuild` 16, `wake-loop` 17 and `repeat-detach` 55. Each of the five starts one fixture agent and one proxy (`udp_fault.py`, family 4, mode `drop-all`), none uses `retired_hold.py`, and none has the four `actual-` checks of `baseline`. `live-detach`, `wake-loop` and `repeat-detach` use the proxy `record-response-drop` with the configuration of `stop-inflight` (endpoint `Dropped`, prefix `Timeout`); `stop-queued` and `rebuild` use the proxy `queue-response-drop` with the configuration of `deadline-queue`. `live-detach` runs the program twice (`records-live`, `records-drain`, with `SNMP3_RECORD_PHASE`). `stop-queued` and `rebuild` run it once with a budget of 300 ms and a bound of 180 s, count the SET requests that the proxy saw, and end with exit status 1 and `passed` false in `results.json`, without judging the checks of the case, under the condition that item 15 states (`InconclusiveWait`); `rebuild` judges the checks of `stop-queued` and 2 of its own. `wake-loop` writes a database of 201 records, sets `SNMP3_WAKE_DB` and `SNMP3_CALLBACK_QUEUE`, has a bound of 60 s and reads `workers.stderr`. `repeat-detach` tells integers from other JSON values and turns a malformed line into the event `repeat_detach_parse_error`, while `records.pl` aborts on one and its `is_number` accepts strings and fractions. The README also calls three of the cases through `RD_DRIVER`. Hypotheses: the bounds of `wake-loop` hold on a loaded host (in five kept runs the largest values were 11.8 of 20 ms for the reap, 1.2 of 7 ms for the burst and 4.3 of 40 ms for the read; a loaded host was not examined); the flags of `JSON::PP` tell integers apart on Perl 5.26 as they do on the 5.40 of the host (not examined; item 15 and T21 check it). Owner decisions, taken on 2026-12-01: D56.
- D57 retires this unit on 2026-12-01, after the seventh batch (T21 and T22); its Closure Evidence records what stays in Python.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-01, with D56, item 15 (the cells `live-detach`, `stop-queued`, `rebuild`, `wake-loop` and `repeat-detach` with their twins, moved in that order), the size of the checks stated for the seventh batch (11 new mutants and five runs of the judge on Perl 5.26.3) and the seven commits of D56; 2026-11-29, with D55, item 14 (the cells `stop-inflight`, `stop-downstream`, `alarms`, `stop-enqueue-failed` and `policy` with their twins, moved in that order), the size of the checks stated for the sixth batch (10 new mutants) and the seven commits of D55; 2026-11-27, with D54, item 13 (the cells `accounting`, `near-deadline`, `deadline-queue`, `queued-simm` and `retirement-flow` with their twins, moved in that order), the size of the checks stated for the fifth batch (10 new mutants), one commit of code for each cell and one commit of the register for the batch; 2026-11-27, with D53, item 12 (the cells `shutdown`, `queued-shutdown` and `edges` with their twins, moved in that order) and the size of the checks stated for the fourth batch (6 new mutants, and the 6 mutants of `baseline` run again); 2026-11-27, with D52, item 11 (the cell `rec-baseline` and its twin, moved first as the measurement of H2), the size of the checks stated for the third batch (6 mutants) and one commit for the cell; 2026-11-26, with D51, the second batch of five cells in the order of items 5 to 9, the two changes of items 10, the size of the checks stated for the second batch (38 mutants) and one commit for each cell; the first batch (items 1 to 4) was accepted on 2026-11-23 with D50 and is verified by T1 to T5
Implementation Authorization: 2026-12-01, for item 15; 2026-11-29, for item 14; 2026-11-27, for item 13; 2026-11-27, for item 12; 2026-11-27, for item 11; 2026-11-26, for items 5 to 10; the authorization of 2026-11-23 covers items 1 to 4
Superseded Plan Artifacts: none

Rules for every cell of the batch. A cell is moved to `tests/rewrite/test_<name>.bash`, which starts and stops the processes, and `tests/rewrite/<name>.pl`, which reads what the run produced and judges, where `<name>` is the name of the cell with its hyphens written as underscores, as in `test_request_sizing.bash` and `request_sizing.pl` (`r5_components` for the cell `r5-components`); it keeps the command line of the old cell (`--output`, and `--products` and `--sanitizers` or `--base` where the old cell has them), writes `results.json` with `passed` and one entry for each check, and exits 0, 1 or 2 as the first pass of the plan review states. The only change in `run_matrix.py` is the command of the cell. A checksum or another reference that the old cell took from Python (`hashlib`) is taken from a tool that does not belong to the product (`sha256sum`), so that the reference stays independent of the code under test. The names of the old receipts or checks are the names of the new checks, so that the killed sets can be compared by name. The table of the cell is `tests/rewrite/mutations/<name>.json`, with its rows and the expected failing checks written before the first mutant runs, from the mechanism of each change; a row whose kill depends on the logic of the harness (a reference that the product cannot fake, a program that exits 0 and prints to the error output, a program that is left out) is among them, and a row that only the C++ test bodies can kill is not counted as proof of the move. The old cell runs first on the unchanged tree and passes every check; then the old and the new cell run on every mutant. A mutant that the old cell kills and the new cell does not is resolved before the move is accepted; a mutant that neither kills is recorded in the Backlog and not fixed here, because new checks are out of scope. After the cell is accepted the old file is removed with `git rm` once a search of the documents, the inputs lists of the other harnesses and `run_matrix.py --list` finds no reference to it. Each cell is one commit (the new files, the table, the change of `run_matrix.py` and the removal), and its results go to the register.
1. `r5-components`: the new cell runs the four test programs (Ipc, Scheduler, Inventory, Conversion), the digest of nine fixtures of the lengths 0, 1, 55, 56, 63, 64, 65, 4096 and 65537 and the digest of the worker and of the `libnetsnmp` that the native library loads, with the environment `PATH=/usr/bin:/bin`, `LANG=C` and `LC_ALL=C` and, under `--sanitizers`, `ASAN_OPTIONS` and `UBSAN_OPTIONS`; a check passes when the program exits 0, is not ended by the bound of 15 s, prints nothing to the error output and, for a digest, prints the value of `sha256sum`; the list of source hashes names the new files. The table has 6 rows, among them a change of the padding of the SHA-256 in `Identity.cpp` (`digest`, declared in `Ipc.h`) that only the independent reference catches. Closed by T1.
2. `spawn-descriptors`: the new cell starts the production IOC with two inheritable pipes and reads `/proc` of the IOC and of its worker for the six checks of the old cell (the worker is ready, the pipes are open in the IOC, the pipes are absent in the worker, descriptors 0 and 1 of the worker are `/dev/null`, descriptor 3 is a socket, the worker has no other pipe). The table has 6 rows, one for each check. Closed by T2.
3. `lifecycle` (with `--base`): the new cell runs the checks of the old cell, among them the order of the hook of `PINI` and of the shutdown, the counts of the report, the cold fallback, the partial cleanup, the repeated stop, the real failure of a thread limit and the isolated Base, and runs `run_independence.py` as a program where the old cell did; the few functions it takes from `run_independence.py` (`digest`, `invoke`, `owns_udp`, `udp_port`, `validate_base`) are written again in bash and Perl. The table has 8 rows. Closed by T3.
4. `config` (with `--base`): the new cell runs the checks of the old cell (22 calls of `check` in `test_config.py`) and writes the same functions again as item 3. The table has 8 rows. Closed by T4.
5. `r5-operator` (the second batch, D51; no `--products`): the new cell runs the production IOC with the documented operator commands (`snmp3QueueLimit`, `iocInit`, the three reports, `snmp3Stop`) on the configuration that `configure(runner, "fifo")` of `test_qualification.py` writes, written again in bash and Perl, and judges the 15 checks of the old cell in the matrix run of 2026-11-26 (`work/m17-evidence/final-matrix`): the `bind-ready` and `only-owned-loopback-listener` of each of the two agents (4), the seven checks of the harness itself, the `normal-stop` of the two agents (2) and the two that `Runner.scan` adds (`secret-sentinels-absent`, `sanitizer-diagnostics-absent`). The table has 6 rows. Closed by T6.
6. `supervisor-ioc` (with `--ioc`, `--products`, `--sanitizers`): the new cell starts the two fixture agents (IPv4 and IPv6) with the secret files and the configuration that `Runner.agent` writes, runs `snmp3SupervisorTest` and, with `--ioc`, `snmp3RuntimeTest`, and judges the checks of the old cell, among them the exact reap of every worker, the two real native closes and the join counts of the two activations; the twin `san-supervisor-ioc` runs the same cell. The table has 8 rows. Closed by T7.
7. `record-startup` (with `--case`, `--products`, `--sanitizers`): the new cell runs the 10 cases of the old harness (`normal`, `production-break`, `production-continue`, `failure-break`, `failure-continue`, `thread-normal`, `thread-break`, `thread-continue`, `production-thread-break`, `production-thread-continue`) and judges their 313 checks in that run, with the functions that it takes from `test_record_ca.py` and `test_record_shutdown.py` (`private_port`, `events`, `wait_for`, `owns_udp`) written again; the twin `san-record-startup` runs the same cell. The table has 8 rows. Closed by T8.
8. `record-shutdown` (with `--case inflight|retained|all`, `--products`, `--sanitizers`): the new cell runs the 2 cases of the old harness and judges their 72 checks in that run (`inflight` 26, `retained` 46); the twin `san-record-shutdown` runs the same cell. The table has 8 rows. Closed by T9.
9. `record-ca` (with `--products`, `--sanitizers`): the new cell judges the 315 checks of the old harness in that run, with the private repeater and the Channel Access clients of the old harness; the twin `san-record-ca` runs the same cell. The table has 8 rows. Closed by T10.
10. The calls of the harnesses of items 6 to 9: `tests/rewrite/test_record_controls.py` runs `test_record_shutdown.py` (the call with `--case retained`) and `test_record_startup.py` (the call with `--case`) and imports `phase_inventory` from both; it calls the new cells with the same arguments and holds a copy of the two functions; `tests/rewrite/test_tsan.bash` runs `test_supervisor.py`, `test_record_shutdown.py` and `test_record_startup.py` and calls the new cells. The old harness files of items 6 to 9 are removed after a reference search, as in the first batch; the file of item 5 was removed with its cell. Closed by T11.
11. `rec-baseline` and its twin `san-rec-baseline` (the third batch, D52; `--case baseline`, `--output`, `--products`, `--sanitizers`): the new cell is `tests/rewrite/test_records.bash` with the judge `tests/rewrite/records.pl`, which accept `--case baseline` only and refuse every other case with exit status 2; it starts the fixture agent with the secret files and the configuration that `Runner.agent` writes and runs `snmp3RecordTest` as the old case does, written again in bash and Perl, and judges the 11 checks of the old case under their names and in their order. `run_matrix.py` runs the new cell for `rec-baseline` and `san-rec-baseline`; the other 28 cases keep the old command, so the loop over `RECORD_CASES` takes the moved cases from a list of its own. The old `test_records.py` is not changed and not removed: its other 28 cases and the 2 cases that only the controls run still need it, and the controls call it until the last batch (D50, D52). The table `tests/rewrite/mutations/records.json` has 6 rows, each naming its case, with its rows and the expected failing checks written before the first mutant runs. The measurement for H2 goes to the register with T13: the size of the new cell in lines beside that of the old case, and the first predictions that were wrong. Closed by T13 and T14.
12. `shutdown`, `queued-shutdown` and `edges` with their twins (the fourth batch, D53; `--case`, `--output`, `--products`, `--sanitizers`), moved one at a time in that order: the driver `tests/rewrite/test_records.bash` passes the case to `snmp3RecordTest` as the old harness does, and the judge `tests/rewrite/records.pl` judges the 11 checks of `baseline` and, after `actual-GET-and-SET-pressure` and before `IOC-native-free`, the checks that the old harness adds for the case, under their names and in their order: `actual-blocked-shutdown` for `shutdown`, `actual-queued-shutdown` for `queued-shutdown`, and for `edges` the six checks `actual-input-edges`, `actual-Base-FLNK-order`, `actual-six-input-simulation`, `actual-normal-mode-native-publication`, `actual-output-edges` and `actual-max-payload-queue`; the inputs of `edges` list `record-edges.db` and `record-order.db` as the old harness does. A case that is not moved is refused with exit status 2, as for item 11. `run_matrix.py` adds each case to `MOVED_RECORD_CASES`; `test_records.py`, the calls of `test_tsan.bash` and the calls of `test_record_controls.py` are not changed. The table `tests/rewrite/mutations/records.json` gets 6 rows, each naming its case: one for `shutdown`, one for `queued-shutdown` and four for `edges`; the 6 rows of `baseline` run again with the new cell on the changed driver. Closed by T15 and T16.
13. `accounting`, `near-deadline`, `deadline-queue`, `queued-simm` and `retirement-flow` with their twins (the fifth batch, D54; `--case`, `--output`, `--products`, `--sanitizers`), moved one at a time in that order: `tests/rewrite/helpers/retired_hold.py` first gets a command line entry `--marker MARKER --worker WORKER --windows N --receipt FILE -- COMMAND...` that starts the command itself with the descriptors of its caller, calls `hold` without a change, writes the receipt of `hold` to `FILE`, waits for the command and ends with its exit status; the driver `tests/rewrite/test_records.bash` passes the case to `snmp3RecordTest` as the old harness does and starts it through that entry for the cases that set `SNMP3_RETIRED_HOLD`, and the judge `tests/rewrite/records.pl` judges for each case the checks that the old harness makes for it, under their names and in their order (20, 30, 28, 63 and 101 checks, listed in the results of the former cells), among them the checks of the fixture agents, `<tag>:retired-hold` with the condition of the old harness and `<tag>:return` for each execution; the inputs of each case list the files that the old harness lists for it, `retired_hold.py` and `runtime_thread_limit.py` among them. A case that is not moved is refused with exit status 2, as for item 11. `run_matrix.py` adds each case to `MOVED_RECORD_CASES`; `test_records.py`, the calls of `test_tsan.bash` and the calls of `test_record_controls.py` are not changed. The table `tests/rewrite/mutations/records.json` gets 10 rows, 2 for each case, each naming its case: one for the check `<tag>:retired-hold` and one for a check of the case; the 12 rows of `baseline`, `shutdown`, `queued-shutdown` and `edges` are not run again. One commit of code for each cell, the entry point in the commit of `accounting`. Closed by T17 and T18.
14. `stop-inflight`, `stop-downstream`, `alarms`, `stop-enqueue-failed` and `policy` with their twins (the sixth batch, D55; `--case`, `--output`, `--products`, `--sanitizers`), moved one at a time in that order: the driver `tests/rewrite/test_records.bash` gets a branch of `start_proxies` that starts one fixture agent and the proxy `record-response-drop` (`udp_fault.py`, mode `drop-all`), writes the configuration of the old harness (endpoint `Dropped`, bindings doubled with the prefix `Timeout`, `Policy` for `policy`) and runs `snmp3RecordTest` as the old harness does, twice for `stop-downstream` (`records-stop`, `records-shutdown`) and three times for `stop-enqueue-failed` (`within`, `late`, `after`, with `SNMP3_RECORD_RELEASE`); the judge `tests/rewrite/records.pl` judges for each case the checks of the old harness under their names and in their order (14, 14, 18, 19 and 24 checks, listed in the results of the former cells), among them the checks of the fixture agent, `record-response-drop:ready` and `record-response-drop:normal-stop`, and reads the log of the proxy for `actual-UDP-responses-dropped`, `actual-policy-GET-count` and `actual-policy-SET-count` only. A case that is not moved is refused with exit status 2, as for item 11. `run_matrix.py` adds each case to `MOVED_RECORD_CASES`; `test_records.py`, the calls of `test_tsan.bash` and the calls of `test_record_controls.py` are not changed. The table `tests/rewrite/mutations/records.json` gets 10 rows, 2 for each case, each naming its case and written with its expected failing checks before the first mutant runs: for `alarms` and `policy` one row aims at a check that reads the log of the proxy and one at a check of the case, for the other three cells both rows aim at checks of the case; the rows of the earlier cells are not run again. One commit of code for each cell. Closed by T19 and T20.
15. `live-detach`, `stop-queued`, `rebuild`, `wake-loop` and `repeat-detach` with their twins (the seventh batch, D56; `--case`, `--output`, `--products`, `--sanitizers`), moved one at a time in that order. The driver `tests/rewrite/test_records.bash` starts one fixture agent and the proxy of the case (`record-response-drop` for `live-detach`, `wake-loop` and `repeat-detach`, `queue-response-drop` for `stop-queued` and `rebuild`, mode `drop-all`), writes the configuration of the old harness and runs `snmp3RecordTest` as the old harness does: `live-detach` twice (`records-live`, `records-drain`, with `SNMP3_RECORD_PHASE`); `stop-queued` and `rebuild` once without a held send (`SNMP3_RECORD_BUDGET_MS` 300, bound 180 s), with the lines of the proxy before and after the run; `wake-loop` once (the database `record-wake.db` of 201 records in the output directory, `SNMP3_WAKE_DB`, `SNMP3_CALLBACK_QUEUE` 512, bound 60 s); `repeat-detach` once. The judge `tests/rewrite/records.pl` judges for each case the checks of the old harness under their names and in their order (14, 14, 16, 17 and 55 checks), with the bounds of the old harness for `wake-loop`, with the abort of `stop-queued` and `rebuild` as in the old harness: when `wait_exit` of the event `stop_queued` is neither `queued` nor `rejected`, and either that event exists or `records.stderr` has the text `record test failed after`, the checks of the case are not judged, `record-observations.json` is written and the exit status is 1; when neither exists, the checks are judged (no check or mutant of this batch runs the abort, and the table lists it as unproven), and for `repeat-detach` with a test that accepts only JSON integers (shown on Perl 5.26.3 before the commit of the cell: `records.pl judge` on five copies of the kept output of the ordinary run, in a container of the image `jeonghanlee/rocky8-epics-runner`, ID `89b444741886`, Rocky Linux 8.10, with the value of `contexts` in the line `repeat_detach_cleanup` of `records.stdout` written as `0`, `"0"`, `0.0`, `false` and `null`) and with the event `repeat_detach_parse_error` in place of a malformed line. A case that is not moved is refused with exit status 2, as for item 11. `run_matrix.py` adds each case to `MOVED_RECORD_CASES`; the README commands of each case call the new cell, among them those through `RD_DRIVER` and the recheck of `repeat-detach`; `test_records.py`, the calls of `test_tsan.bash` and the calls of `test_record_controls.py` are not changed. The table `tests/rewrite/mutations/records.json` gets 11 rows, R33 to R43, each naming its case and written with its expected failing checks before the first mutant of its cell runs: 2 for each case that aim at checks of the case (for `rebuild` at `rebuild-second-activation-new-worker` and `rebuild-new-scheduler-counters`), and R43 for `repeat-detach`, which takes the closing brace from the line `repeat_detach_cleanup` of `RecordTest.cpp`; the rows of the earlier cells are not run again. One commit of code for each cell. Closed by T21 and T22.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Conversion | `r5-components`: the old and the new cell on the unchanged tree and on each of the 6 mutants of its table | Linux host, ordinary product | Both pass on the unchanged tree; the same mutants are killed, by the checks that the table names |
| T2 | Conversion | `spawn-descriptors`: the same, 6 mutants | Linux host, ordinary product | The same |
| T3 | Conversion | `lifecycle`: the same, 8 mutants | Linux host, ordinary product | The same |
| T4 | Conversion | `config`: the same, 8 mutants | Linux host, ordinary product | The same |
| T5 | Regression | For each cell, `run_matrix.py` with `--only` for the cell before and after its move (for `r5-components` with its twin `san-r5-components` and `san-build`, in the stage `instrumented`), and at the end of the batch one run of `--stages environment,ordinary,instrumented` | Linux host | The same cell names and statuses before and after |
| T6 | Conversion | `r5-operator`: the old and the new cell on the unchanged tree and on each of the 6 mutants of its table | Linux host, ordinary product | Both pass on the unchanged tree; the same mutants are killed, by the checks that the table names |
| T7 | Conversion | `supervisor-ioc`: the same, 8 mutants, on the ordinary and on the instrumented products | Linux host, ordinary and instrumented product | The same |
| T8 | Conversion | `record-startup`: the same, 8 mutants, on the ordinary and on the instrumented products | Linux host, ordinary and instrumented product | The same |
| T9 | Conversion | `record-shutdown`: the same, 8 mutants, on the ordinary and on the instrumented products | Linux host, ordinary and instrumented product | The same |
| T10 | Conversion | `record-ca`: the same, 8 mutants, on the ordinary and on the instrumented products | Linux host, ordinary and instrumented product | The same |
| T11 | Regression | For each cell of items 5 to 9, `run_matrix.py` with `--only` before and after its move (with its twin in the stage `instrumented`); the control groups `--startup-controls` and `--shutdown-controls` of `test_record_controls.py` and the cell `tsan`, each before and after the change of its calls | Linux host | The same cell names and statuses, and the same controls killed, before and after |
| T12 | Regression | At the end of the second batch one run of `--stages environment,ordinary,instrumented` | Linux host | The same 89 cell names and statuses as the last full run |
| T13 | Conversion | `rec-baseline`: the old and the new cell on the unchanged tree, on the ordinary and on the instrumented products, and on each of the 6 mutants of its table, on the ordinary product | Linux host, ordinary and instrumented product | Both pass on the unchanged tree; the same mutants are killed, by the checks that the table names |
| T14 | Regression | `run_matrix.py` with `--only rec-baseline` (stage `ordinary`) and with `--only san-build --only san-rec-baseline` (stages `environment,instrumented`) before and after the change of the commands; at the end of the third batch one run of `--stages environment,ordinary,instrumented` | Linux host | The same cell names and statuses before and after, and the same 89 cell names and statuses as the last full run |
| T15 | Conversion | `shutdown`, `queued-shutdown` and `edges`: the old and the new cell on the unchanged tree, on the ordinary and on the instrumented products, and on each of the 6 new mutants of the table, on the ordinary product; the 6 mutants of `baseline` again with the new cell | Linux host, ordinary and instrumented product | Both pass on the unchanged tree; the same mutants are killed, by the checks that the table names; the new cell still kills the 6 mutants of `baseline` by the checks that it killed them by |
| T16 | Regression | `run_matrix.py` with `--only` for each of the three cells (stage `ordinary`) and with `--only san-build` and `--only` for each twin (stages `environment,instrumented`), before and after the change of the commands; at the end of the fourth batch one run of `--stages environment,ordinary,instrumented` | Linux host | The same cell names and statuses before and after, and the same 89 cell names and statuses as the last full run |
| T17 | Conversion | `accounting`, `near-deadline`, `deadline-queue`, `queued-simm` and `retirement-flow`: the old and the new cell on the unchanged tree, on the ordinary and on the instrumented products, and on each of the 10 new mutants of the table, on the ordinary product; the receipts of the hold of the old and of the new cell compared field by field, time fields left out | Linux host, ordinary and instrumented product | Both pass on the unchanged tree; the same mutants are killed, by the checks that the table names; the receipts have the same fields and values |
| T18 | Regression | `run_matrix.py` with `--only` for each of the five cells (stage `ordinary`) and with `--only san-build` and `--only` for each twin (stages `environment,instrumented`), before and after the change of the commands; at the end of the fifth batch one run of `--stages environment,ordinary,instrumented` | Linux host | The same cell names and statuses before and after, and the same 89 cell names and statuses as the last full run |
| T19 | Conversion | `stop-inflight`, `stop-downstream`, `alarms`, `stop-enqueue-failed` and `policy`: the old and the new cell, each on the tree that holds the change of its cell, on the ordinary and on the instrumented products, and on each of the 10 new mutants of the table, on the ordinary product | Linux host, ordinary and instrumented product | Both pass on the tree without a mutant; the same mutants are killed, by the checks that the table names; the names of the checks are those of the old cell, in the same order (14, 14, 18, 19 and 24) |
| T20 | Regression | `run_matrix.py` with `--only` for each of the five cells (stage `ordinary`) and with `--only san-build` and `--only` for each twin (stages `environment,instrumented`), before and after the commit of code of the cell; at the end of the sixth batch one run of `--stages environment,ordinary,instrumented` | Linux host | The same cell names and statuses before and after, and the same 89 cell names and statuses as the last full run |
| T21 | Conversion | `live-detach`, `stop-queued`, `rebuild`, `wake-loop` and `repeat-detach`: the old and the new cell, each on the tree that holds the change of its cell, on the ordinary and on the instrumented products, and on each of the 11 new mutants of the table, on the ordinary product; `records.pl judge` on the five copies of item 15 | Linux host, ordinary and instrumented product; the container of item 15 (Perl 5.26.3) for the five copies | Both pass on the tree without a mutant; the same mutants are killed, by the checks that the table names; the names of the checks are those of the old cell, in the same order (14, 14, 16, 17 and 55); of the five copies only the one with `0` passes `repeat-detach-cleanup-contexts-zero` |
| T22 | Regression | `run_matrix.py` with `--only` for each of the five cells (stage `ordinary`) and with `--only san-build` and `--only` for each twin (stages `environment,instrumented`), before the change of the cell and after it, the latter before the commit of its code; at the end of the seventh batch one run of `--stages environment,ordinary,instrumented` on the clean tree of the last commit of code | Linux host | The same cell names and statuses before and after, and the same 89 cell names and statuses as the last full run |

Size of the checks, stated before the build and widened only by the owner: 28 mutants in four tables (6, 6, 8 and 8 rows), each with a copy of the tree and two runs, the old cell and the new; one run of the old and one of the new cell on the unchanged tree for each of the four cells; for T5 two runs of `--only` for each cell and one run of the matrix at the end of the batch. No check is added to a moved cell.

Size of the checks of the second batch, stated before the build and widened only by the owner: 38 mutants in five tables (6, 8, 8, 8 and 8 rows), each with a copy of the tree and two runs, the old cell and the new; one run of the old and one of the new cell on the unchanged tree for each of the five cells, and for the four cells that have a twin one more of each on the instrumented products; for T11 two runs of `--only` for each cell (the twins in the stage `instrumented`), two runs of the two control groups and two runs of `tsan`; for T12 one run of the matrix. No check is added to a moved cell.

Size of the checks of the third batch, stated before the build and widened only by the owner: 6 mutants in one table, each with a copy of the tree and two runs, the old cell and the new (12 runs); one run of the old and one of the new cell on the unchanged tree on each of the two products (4 runs); for T14 two runs of `--only` for the cell and two for its twin with `san-build`, and one run of the matrix at the end of the batch. No check is added to the moved cell.

Size of the checks of the fourth batch, stated before the build and widened only by the owner: 6 new mutants, each with a copy of the tree and two runs, the old cell and the new, of its case (12 runs); the 6 mutants of `baseline` again, each with one run of the new cell (6 runs); one run of the old and one of the new cell on the unchanged tree on each of the two products for each of the three cases (12 runs) and one run of the new cell for `baseline` on each product (2 runs); for T16 two runs of `--only` for each cell and for each twin with `san-build` (12 runs), and one run of the matrix at the end of the batch. No check is added to a moved cell.

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-24T06:21Z to 2026-11-24T06:27Z | Linux host, ordinary product | Pass | `r5-components`: the former Python cell on the unchanged tree: 15 receipts, passed (`work/m17-evidence/r5c-old-unchanged`); the new cell (`test_r5_components.bash` and `r5_components.pl`): the same 15 checks under the same names, passed (`r5c-new-unchanged`, and `r5c-new-final` after the old file was removed); the 6 mutants of `tests/rewrite/mutations/r5_components.json`, whose predictions were written at 06:22Z, before the series at 06:23Z: for every mutant the old and the new cell failed the same checks, exactly those that the table predicts (R1 `digest-55`, R2 `digest-56`, R3 the ten digests of non-empty files, R4 `conversion`, R5 `scheduler`, R6 `inventory`), and the file that each run read has the recorded hash (`work/m17-evidence/r5c-mutants`, `r5c-judge.py`). No mutant survived and none was killed by one cell only; R1 to R4 are kills that no C++ test body makes |
| T2 | 2026-11-24T17:24Z to 2026-11-24T18:22Z | Linux host, ordinary product | Pass | `spawn-descriptors`: the former Python cell on the unchanged tree: 6 checks, passed (`work/m17-evidence/sd-old-unchanged`); the new cell (`test_spawn_descriptors.bash` and `spawn_descriptors.pl`): the same 6 checks under the same names, passed, with the same descriptors of the IOC (0 to 6 and 8 to 13) and of the worker (`sd-new-unchanged`, and `sd-new-final` after the old file was removed); the 6 mutants of `tests/rewrite/mutations/spawn_descriptors.json`, whose predictions were written at 17:28Z, before the series at 17:29Z: for every mutant the old and the new cell failed the same checks (S1 `worker-ready`, S2 `markers-open-in-ioc`, S3 `markers-absent-in-worker` and `worker-no-other-pipe`, S4 `worker-stdin-stdout-null`, S5 `worker-ready`, S6 `worker-stdin-stdout-null` and `worker-no-other-pipe`), and the file that each run read has the recorded hash (`sd-mutants`, `sd-judge.py`). The prediction of S5 was wrong: it assumed a ready worker with its channel at descriptor 7, and `WorkerMain.cpp` accepts `--ipc-fd=3` only; the first and the corrected prediction are in the table, the correction was written at 17:34Z, and the unchanged rerun of S5 on both cells (17:36Z) failed `worker-ready` only, as corrected. The check `worker-fd3-socket` is listed in the table as unproven: a ready worker always holds its channel at descriptor 3, so no change of one file reaches the check; it follows from `worker-ready`. The 3rd-person review found that a worker that is ready with the IOC process not found would be reported as three failed checks; the cell now ends with status 2 and no `results.json` in that case (shown with a `pgrep` that finds nothing, `sd-rev-nopgrep2`), and after that change the new cell was run again on the unchanged tree (`sd-new-final2`) and on the six mutants (`new-3` in `sd-mutants`), with the same failed checks as predicted |
| T3 | 2026-11-25T03:11Z to 2026-11-25T04:39Z | Linux host, ordinary product | Pass | `lifecycle`: the former Python cell on the unchanged tree: 38 checks, passed, 32 s (`work/m17-evidence/lc-old-unchanged`); the new cell (`test_lifecycle.bash` and `lifecycle.pl`, with `--base` and `--output`, calling `run_independence.py` as a program): the same 38 checks under the same names in the same order, passed, 32 s (`lc-new-unchanged`). The 8 mutants of `tests/rewrite/mutations/lifecycle.json`, whose predictions were written at 03:11Z, before the series at 03:15Z: for every mutant the old and the new cell failed the same single check (L1 `V2.2_hook_PINI_shutdown_order`, L2 `V2.2_counts`, L3 `V2.2_actual_Pini_value`, L4 `V2.3_cold_fallback`, L5 `V2.3_preinit_error`, L6 `V2.4_partial_cleanup`, L7 `V2.5_real_limit_failure`, L8 `V2.1_V2.6_module`), and the file that each run read has the recorded hash (`lc-mutants`, `lc-L8-new`, `lc-judge.py`). The prediction of L8 was wrong: the first L8 (the line `wake.clear()` removed from `start`) survived in both cells, because a second line in the loop of the thread clears the same wake, so a change of one line is not a mutant of it; the first L8 is kept in the table as `first_attempt`, L8 was replaced at 04:30Z by `ActivationCount` 20 changed to 19 in `LifecycleTest.cpp`, and the new L8 failed `V2.1_V2.6_module` in both cells. The table lists as unproven: `V2.7_independence`, `test_build`, `V2.4_repeat_stop`, `V2.6_isolated`, `owned_repeater_ready`, `frozen_inputs`, the exit, library and identity checks of every case, and the clearing of the wake at the start of an activation; the evidence of the first L8 is in `work/trash/lc-L8-first-20261125T0431Z`. The 3rd-person review found that the cell left its repeater running when it ended as not judged (shown with an injected read failure of the judge, `rv-out`); the cell now ends the repeater first (`rv-out3`: exit status 2, no repeater left, repeater status 143), and after that change and two hygiene ones (file modes, `mkdir`) the new cell was run again on the unchanged tree (`lc-new-final`, 38 checks passed) and on the 8 mutants (`new-2` in `lc-mutants` and `lc-L8-new`, 04:46Z to 04:50Z) with the same failed checks as predicted. Because the old file was removed, the call of `test_config.py` that read its result (`V3.11_regressions`) now runs the new cell, which writes the same `status`; the cell `config` and `shell-config` passed after that one-line change (`lc-matrix-config`) |
| T4 | 2026-11-25T08:14Z to 2026-11-25T17:03Z | Linux host, ordinary product | Pass | `config`: the former Python cell on the unchanged tree: 703 checks, passed, 60 s (`work/m17-evidence/cfg-old-unchanged`); the new cell (`test_config.bash`, `config_fixtures.pl` and `config.pl`, with `--base` and `--output`, calling the new lifecycle cell): the same 703 checks under the same names in the same order, passed, 62 s (`cfg-new-unchanged`, and `cfg-new-final` and `cfg-new-final2` after the changes below); the generator wrote the 238 input files that the former cell wrote with the same bytes, modes and link targets, except the three secret files, whose values are random, and three files that name their directory (equal after the directory is replaced; `cfg-gen-test`); `V3.3_wrong_owner` is under `not_run` in both cells (chown refused with errno 1). The 8 mutants of `tests/rewrite/mutations/config.json`, whose predictions were written at 16:19Z, before the series that started at 16:19Z: for every mutant the old and the new cell failed the same single check (C1 `json-comment_exit`, C2 `secret-mode-640_exit`, C3 `V3.2_4_5_8_9_positive_exit`, C4 `V3.6_actual_native_catalog`, C5 `IOC_argument_failure`, C6 `V3.13_command_help`, C7 `ioc-frozen-build_exit`, C8 `helper-timeout_bounded`), and the file that each run read has the recorded hash (`cfg-mutants`, run by `cfg-series.sh` and `cfg-series2.sh`). Two things went wrong in the first series. On C4 the new cell ended as not judged (no `results.json`), because the judge read the secret list that the generator writes later than the check that C4 fails; the judge now takes a missing list as empty, as the former cell did, and the new cell then failed `V3.6_actual_native_catalog` on C4 (second series, 16:50Z to 16:58Z, which ran the new cell on C1 to C6 and C8 again). The first C7 (the call `Config::freeze` removed in the hook `AfterFinishDevSup`) survived in both cells, against the prediction: a run of the same configuration with no record (load, `iocInit`, a report before and after) prints the same report lines with and without the removal, so the cell shows nothing of that freeze; it is kept in the table as `first_attempt` (`work/trash/cfg-C7-first-20261125`), replaced by the removal of `iocshSetError(1)` in `load` of `Register.cpp`, and the new C7 failed `ioc-frozen-build_exit` in both cells. The table lists as unproven the checks that no mutant is aimed at and the freeze in that hook. Because the old file was removed, `run_matrix.py` and the four documents that named it (five places) now name the new cell, and the new `results.json` has `component_checks` and `elapsed_seconds` as the README describes (`cfg-new-final2`) |
| T5 | 2026-11-24T06:24Z to 2026-11-26T09:00Z (the four cells, and the run of the matrix at the end of the batch) | Linux host | Pass | `r5-components` and its twin: `run_matrix.py --stages environment,ordinary --only r5-components` and `--stages environment,instrumented --only san-build --only san-r5-components`, before and after the move: `r5-components` PASS and PASS, `san-r5-components` PASS and PASS, `san-build` PASS and PASS, the same cell names (`work/m17-evidence/r5c-matrix-before-*` and `r5c-matrix-after-*`). `spawn-descriptors`: `run_matrix.py --stages environment,ordinary --only spawn-descriptors` before and after the move (2026-11-24T17:37Z, and again after the last change of the cell): PASS and PASS, the same cell name (`sd-matrix-before`, `sd-matrix-after`, `sd-matrix-after2`). `lifecycle`: `run_matrix.py --stages ordinary --only lifecycle` before and after the change of its command (2026-11-25T04:34Z): PASS and PASS, 32 s each, the same cell name (`lc-matrix-before`, `lc-matrix-after`). `config`: `run_matrix.py --stages ordinary --only config` before and after the change of its command (2026-11-25T16:58Z): PASS and PASS, 61 s and 62 s, the same cell names (`cfg-matrix-before`, `cfg-matrix-after`). The run at the end of the batch: `run_matrix.py --stages environment,ordinary,instrumented` on the tree of commit `bc94a490976bf7f0f66148e0f1232a47660fb1f0` (2026-11-26T08:28Z to 2026-11-26T09:00Z, `work/m17-evidence/final-matrix`): 89 PASS and no other status, the same 89 cell names, in the same order and with the same status as the last full run (`work/m21-evidence/matrix-final`, 89 PASS), so the four moved cells and the cells that were not moved keep their names and statuses |
| T6 | 2026-11-26T20:46Z to 2026-11-26T20:48Z | Linux host, ordinary product | Pass | `r5-operator`: the former Python cell on the unchanged tree: 15 checks, passed (`work/m17-evidence/ro-old-unchanged`); the new cell (`test_r5_operator.bash` and `r5_operator.pl`, with `--output`): the same 15 checks under the same names in the same order, passed (`ro-new-unchanged`). The 6 mutants of `tests/rewrite/mutations/r5_operator.json`, whose predictions were written at 20:47Z, before the series that started at 20:47Z: for every mutant the old and the new cell failed the same single check (O1 `documented-capability`, O2 `actual-running-then-stopped`, O3 `actual-default-limits`, O4 `exact-one-join`, O5 `frozen-config`, O6 `actual-operator-exit`), and the file that each run read has the recorded hash (`ro-mutants`, run by `ro-series.sh`); no prediction was wrong. The table lists as unproven the checks of the two agents (the cell starts them), `actual-IOC-loader-native-free` and the checks of the scan. Because the old file was removed, `run_matrix.py` and the two documents that named it (`tests/rewrite/README.md`, `docs/snmp-worker-verification.md`) now name the new cell |
| T7 | 2026-11-26T21:20Z to 2026-11-26T21:32Z | Linux host, ordinary and instrumented product | Pass | `supervisor-ioc`: the former Python cell with `--ioc` on the unchanged tree: 25 checks, passed (`work/m17-evidence/si-old-unchanged`); the new cell (`test_supervisor_ioc.bash` and `supervisor_ioc.pl`, with `--output`, `--ioc`, `--products` and `--sanitizers`): the same 25 checks under the same names in the same order, passed (`si-new-unchanged2`); the same on the instrumented products (`si-old-san`, `si-new-san2`: 25 checks each, passed) and without `--ioc` (`si-old-noioc`, `si-new-noioc`: 17 checks each, passed). The first run of the new cell failed the two checks `actual-equal-deadline-two-member-batch`, because the judge counted the handler events of the agents after the runtime test had also sent requests, while the former cell counts them when the supervisor test ends; the cell now keeps the events of that moment (`NAME.two-address.events`) and the rerun passed. The 8 mutants of `tests/rewrite/mutations/supervisor_ioc.json`, whose predictions were written at 21:22Z, before the series that started at 21:22Z: for every mutant the new cell failed the checks that the table names (S1 `one-ready-worker-per-address`, S2 `every-worker-exact-reap` and `ioc:every-real-worker-reaped`, S3 `two-real-native-closes`, S4 `ioc:ready-before-initial-process:1` and `:2`, S5 `ioc:real-exit`, S6 `ioc:unconsumed-terminal-retains-full-charge`, S7 `ioc:nonblocking-reconciliation-without-second-join`, S8 `ioc:concurrent-stop-one-join-retained-native-owner` and `ioc:every-real-worker-reaped`), and the former cell failed the same checks for 7 of them; on S4 the former cell is killed without a named check (`text.index` raised `ValueError`, `aborted` true), so both cells kill it and the names differ, which the table records as `difference`. The file that each run read has the recorded hash (`si-mutants`, run by `si-series.sh`). The table lists as unproven the checks of the two agents, `two-address:return`, `real-two-address-consumption`, `no-forced-stop`, `native-events-no-drop`, the two `actual-equal-deadline-two-member-batch`, `ioc:two-real-activations-exact-join`, and the stop and scan checks. The former file `test_supervisor.py` stays until item 10, because `test_tsan.bash` runs it; `run_matrix.py`, `tests/rewrite/README.md` and `docs/snmp-worker-verification.md` now name the new cell |
| T8 | 2026-11-26T23:27Z to 2026-11-26T23:37Z | Linux host, ordinary and instrumented product | Pass | `record-startup`: the former Python harness on the unchanged tree: 10 cases and 313 checks, passed (`work/m17-evidence/rs-old-unchanged`); the new cell (`test_record_startup.bash` and `record_startup.pl`, with `--output`, `--products`, `--sanitizers` and `--case`): the same checks under the same names in the same order for every case (31, 18, 18, 40, 40, 34, 44, 44, 22 and 22), passed (`rs-new-unchanged`), and the same on the instrumented products (`rs-old-san`, `rs-new-san`, 313 checks each). The first run of the new cell failed in every case, because an operator precedence error made the integer test of the judge always false and the fault proxy was started inside a command substitution, so the parent shell did not know its process; both are corrected (the first run is kept in `work/trash/rs-new-unchanged-first-20261126`). The thread cases run the tracer of `helpers/runtime_thread_limit.py` as a process, and the helper got a command line entry (`main`, with `--output`, `--inject` and the command) because the harness imported its function `trace`; `trace` is unchanged. The 8 mutants of `tests/rewrite/mutations/record_startup.json`, whose predictions were written at 23:30Z, before the series that started at 23:30Z: for every mutant and every case the old and the new cell failed the same checks, and the names of every mutant are those that the table predicts (R1 `startup-real-preflight-failure`, R2 `startup-real-thread-failure`, R3 `startup-real-shutdown-order`, R4 `startup-rejection-diagnostics`, R5 `startup-observations-complete`, R6 `startup-two-contexts-before-runtime`, R7 `ioc:expected-exit` and `startup-all-child-receipts-clean`, R8 `startup-real-preflight-failure` and `startup-real-thread-failure`); the file that each run read has the recorded hash (`rs-mutants`, run by `rs-series.sh`); no prediction was wrong. The table lists as unproven the checks of the agent and the proxy, of the tracer and of the child exits, the script policy and fallback checks, the GET and SET and worker checks, and the checks of the phase events other than `startup-two-contexts-before-runtime`. The former file `test_record_startup.py` stays until item 10, because `test_record_controls.py` and `test_tsan.bash` run it; `run_matrix.py` and `tests/rewrite/README.md` now name the new cell |
| T9 | 2026-11-27T00:32Z to 2026-11-27T00:42Z | Linux host, ordinary and instrumented product | Pass | `record-shutdown`: the former Python harness on the unchanged tree: 2 cases and 72 checks (`inflight` 26, `retained` 46), passed (`work/m17-evidence/rh-old-unchanged`); the new cell (`test_record_shutdown.bash` and `record_shutdown.pl`, with `--output`, `--products`, `--sanitizers` and `--case`): the same checks under the same names in the same order in both cases, passed (`rh-new-unchanged`, and `rh-new-final` after the change below), and the same on the instrumented products (`rh-old-san`, `rh-new-san`, `rh-new-san-final`). The first run of the new cell failed the case retained, because the judge shadowed a loop variable in one check (the first run is kept in `work/trash/rh-new-unchanged-first-20261127`). The 8 mutants of `tests/rewrite/mutations/record_shutdown.json`, whose predictions were written at 00:34Z, before the series that started at 00:34Z: for 7 mutants the old and the new cell failed the same checks in both cases and the names are those that the table predicts (H1 `actual-Base-shutdown-order` in both cases, H3 `retained-incomplete-stopped` and `retained-fallback-incomplete`, H4 `pending-before-exit` in both cases, H5 `retained-exact-transport-retirement`, H6 `retained-phase-inventory`, H7 `inflight-stopped`, H8 `retained-real-GET-SET-responses`); on H2 (the fallback line renamed) the new cell also failed `pending-before-exit`, because it cut the report before the exit out of the final output at the fallback line while the former harness reads it when the exit is requested; the new cell now keeps the output at that moment (`before-exit.stdout`), and its second run on the unchanged tree and on all 8 mutants (00:37Z to 00:38Z) failed exactly the checks of the former cell and of the table (H2 `single-fallback` and `parse-complete-observations` in both cases). The file that each run read has the recorded hash (`rh-mutants`, run by `rh-series.sh` and `rh-series2.sh`). The table lists as unproven the checks of the agent and the proxy, the client and exit checks, the worker and link-close checks, the other checks of the phase events of the case retained, and the receipts and libraries of both cases. The former file `test_record_shutdown.py` stays until item 10, because `test_record_startup.py`, `test_record_controls.py` and `test_tsan.bash` run or import it; `run_matrix.py` and `tests/rewrite/README.md` now name the new cell |
| T10 | 2026-11-27T06:18Z to 2026-11-27T06:42Z | Linux host, ordinary and instrumented product | Pass | `record-ca`: the former Python harness on the unchanged tree, twice: 315 checks, passed, the same names in the same order both times (`work/m17-evidence/ca-old-1`, `ca-old-2`); the new cell (`test_record_ca.bash` and `record_ca.pl`, with `--output`, `--products`, `--sanitizers`) twice: the same 315 checks under the same names in the same order, with the same statuses, and the same 19 observations of `record-observations.json` (`ca-new-1`, `ca-new-2`); on the instrumented products the former harness and the new cell the same again (`ca-old-san`, `ca-new-san`). The new cell ran without a failed first run. The 8 mutants of `tests/rewrite/mutations/record_ca.json`, whose predictions were written at 06:33Z, before the series that ran from 06:33Z to 06:42Z: for 6 mutants (A1, A3, A4, A5, A7, A8) the old and the new cell failed the same checks and the names are those that the table predicts (A1 the ten `agent-stored-first-then-latest`, A3 `exact-native-completion-count-and-closed-gate`, A4 `Base-normal-shutdown`, A5 `native-worker-reaped`, A7 `PINI-native-input`, A8 `Counter64-UINT64_MAX-decimal-CA` and the two `int64-decimal-CA-SET-GET`); for A6 both cells failed the same three checks, one of which the prediction missed (`Ca_WideIn:NO_ALARM`: the agent holds 2^63 and the int64in record cannot convert it), and the table keeps the wrong prediction with its correction; for A2 the new cell failed the ten predicted `two-SETs-second-after-first-delivery` checks, while the former harness raised IndexError in its first active output (the proxy no longer records the request), ended after 121 checks and failed `native-worker-reaped` and `exact-native-completion-count-and-closed-gate` only; the owner accepted the difference (2026-11-27), and the table records it. The file that each run read has the recorded hash (`ca-mutants`, run by `ca-series.sh`). The table lists as unproven the checks of the agent, the proxy, the repeater and the IOC at start, the client checks, the `PACT-cleared` and `NO_ALARM` checks except `Ca_WideIn:NO_ALARM`, which A6 fails, `PINI-Base-FLNK`, the checks of the text values and of the capacity rejection, `INT32_MIN-CA-SET-GET`, the other checks of the active outputs, and the checks of the exit and of the scans of the output. The former file `test_record_ca.py` stays until item 10, because `test_record_startup.py` and `test_record_shutdown.py` import its function `private_port`; `run_matrix.py` and `tests/rewrite/README.md` now name the new cell |
| T11 | 2026-11-26T20:47Z to 2026-11-27T08:22Z | Linux host | Pass | One cell at a time: `r5-operator`: `run_matrix.py --stages ordinary --only r5-operator` before and after the change of its command (2026-11-26T20:47Z): PASS and PASS, 1 s each, the same cell names (`ro-matrix-before`, `ro-matrix-after`). `supervisor-ioc`: `--stages ordinary --only supervisor-ioc` and `--stages environment,instrumented --only san-build --only san-supervisor-ioc`, before and after the change of the two commands (2026-11-26T21:28Z to 21:32Z): PASS and PASS for `supervisor-ioc` (5 s each) and for `san-supervisor-ioc` (8 s each), `san-build` PASS (69 s), the same cell names (`si-matrix-before`, `si-matrix-san-before`, `si-matrix-after`, `si-matrix-san-after`). `record-startup`: the same two runs before and after the change of its two commands (2026-11-26T23:33Z to 23:37Z): PASS and PASS for `record-startup` (9 s and 12 s) and for `san-record-startup` (16 s and 18 s), `san-build` PASS (69 s), the same cell names (`rs-matrix-before`, `rs-matrix-san-before`, `rs-matrix-after`, `rs-matrix-san-after`). `record-shutdown`: the same two runs before and after the change of its two commands (2026-11-27T00:38Z to 00:42Z): PASS and PASS for `record-shutdown` (9 s each) and for `san-record-shutdown` (10 s each), `san-build` PASS (68 s and 66 s), the same cell names (`rh-matrix-before`, `rh-matrix-san-before`, `rh-matrix-after`, `rh-matrix-san-after`). `record-ca`: the same two runs before and after the change of its two commands (2026-11-27T06:49Z to 06:53Z): PASS and PASS for `record-ca` (34 s and 31 s) and for `san-record-ca` (35 s and 31 s), `san-build` PASS (66 s and 67 s), the same cell names (`ca-matrix-before`, `ca-matrix-san-before`, `ca-matrix-after`, `ca-matrix-san-after`). Item 10, the control groups and `tsan` before and after the change of their calls: the groups `--shutdown-controls` (6 controls), `--startup-controls` (7 controls) and `--startup-controls --startup-phase thread` (7 controls) of `test_record_controls.py` with the sanitizer receipt of `ctl-build` (its 381 source digests matched the tree), and `test_tsan.bash`, run by `i10-before.sh` with the former files (2026-11-27T07:53Z to 08:07Z; `i10-shutdown-before`, `i10-startup-before`, `i10-thread-before`, `i10-tsan-before`) and by `i10-after.sh` with the calls changed to the new cells (08:08Z to 08:22Z; the same names with `-after`, and the thread sanitizer products of the first run reused): every group passed with every control killed, and the result of each control (the reference passed, the defective library loaded, the lifecycle completed, the exit status and the names of the failed checks) is the same before and after; `test_tsan.bash` passed both times with 13 runs of exit status 0, the 2 controls of the same result and the same 14 listed reports, and the new cells judged the same numbers of checks in it as the former files (supervisor 25, shutdown 26 and 46, startup 18 to 44 in 10 cases). The copies of `phase_inventory` in `test_record_controls.py` gave the same answer as the originals in 107 comparisons, none different: the recorded observations of the shutdown case and of the 6 startup cases that have phase events (startup in both modes), 10 damaged lists of shutdown observations and 84 of startup; the originals are the files of the last commit before the change, saved with the script (`work/m17-evidence/i10-phase-copies`, `compare.py` and `compare.log`). The four former files `test_supervisor.py`, `test_record_startup.py`, `test_record_shutdown.py` and `test_record_ca.py` were removed with `git rm` after a search of the tracked files; the one mention that remains, in the `note` of `mutations/record_ca.json`, describes the comparison of the mutants with the former harness |
| T12 | 2026-11-27T08:23Z to 2026-11-27T08:55Z | Linux host | Pass | `run_matrix.py` with `--stages environment,ordinary,instrumented` on the tree without the four former files: 89 cells, 89 PASS, the same 89 cell names and statuses as the full run of T5 (`work/m17-evidence/final-matrix`), among them `tsan` (343 s), the five cells of the batch and their twins (`work/m17-evidence/i10-final-matrix`) |
| T13 | 2026-11-27T16:06Z to 2026-11-27T16:08Z | Linux host, ordinary and instrumented product | Pass | `rec-baseline`: the former Python harness on the unchanged tree: the case baseline, 11 checks, passed (`work/m17-evidence/rb-old-unchanged`); the new cell (`test_records.bash` and `records.pl`, with `--case baseline`, `--output`, `--products` and `--sanitizers`): the same 11 checks under the same names in the same order, with the same statuses, passed (`rb-new-unchanged`), with 22 observations in `record-observations.json` as in the former run and the same loaded libraries; on the instrumented products the former harness and the new cell the same again (`rb-old-san`, `rb-new-san`). The new cell ran without a failed first run. The 6 mutants of `tests/rewrite/mutations/records.json`, whose predictions were written at 16:07Z, before the series that ran from 16:07Z to 16:08Z: for every mutant the old and the new cell failed the same single check, and its name is the one that the table predicts (R1 `actual-eleven-record-path`, R2 `actual-record-identities`, R3 `actual-callback-pressure`, R4 `actual-GET-and-SET-pressure`, R5 `agent-ipv4-1:normal-stop`, R6 `sanitizer-diagnostics-absent`); the file that each run read has the recorded hash (`rb-mutants`, run by `rb-series.sh`); no prediction was wrong. The table lists as unproven `agent-ipv4-1:bind-ready`, `agent-ipv4-1:only-owned-loopback-listener`, `records:return`, `IOC-native-free` and `secret-sentinels-absent`. Measurement for H2: the case baseline executes 220 lines of `test_records.py` (1,849 lines) and 162 lines of `test_native.py`, 382 lines in all (counted with the `trace` module, `rb-trace`); the new cell has 423 lines (`test_records.bash` 165 and `records.pl` 258). Error paths: the new cell refuses a case that is not moved, an existing output directory, a missing `--output` and an unknown option with exit status 2, and creates no output directory for a refused case. The old file `test_records.py` is unchanged and stays for the other 28 cases and for the controls; `run_matrix.py` runs the new cell for `rec-baseline` and `san-rec-baseline` (the list `MOVED_RECORD_CASES`) and `tests/rewrite/README.md` names it for the call of `rec-baseline` |
| T14 | 2026-11-27T16:08Z to 2026-11-27T16:43Z | Linux host | Pass | `run_matrix.py --stages ordinary --only rec-baseline` and `--stages environment,instrumented --only san-build --only san-rec-baseline`, before (16:08Z) and after (16:10Z) the change of the two commands: PASS and PASS for `rec-baseline` (1 s each) and for `san-rec-baseline` (2 s each), `san-build` PASS (69 s each), the same cell names (`work/m17-evidence/rb-matrix-before`, `rb-matrix-san-before`, `rb-matrix-after`, `rb-matrix-san-after`). The run at the end of the batch: `--stages environment,ordinary,instrumented` on the tree of commit `ac7e6a8ca95bd6aae054e735fea733bb5d1b23db` with the changes of the batch not yet committed (2026-11-27T16:11Z to 16:43Z, `work/m17-evidence/rb-final-matrix`): 89 PASS and no other status, the same 89 cell names and statuses as the full run of T12 (`i10-final-matrix`), among them `rec-baseline`, `san-rec-baseline` and `tsan` (341 s) |
| T15 | 2026-11-27T17:45Z to 2026-11-27T17:49Z | Linux host, ordinary and instrumented product | Pass | `shutdown`, `queued-shutdown` and `edges`: the former Python harness on the unchanged tree, with the case that the cell names: 12, 12 and 17 checks, passed, on the ordinary and on the instrumented products (`work/m17-evidence/rc3-old-shutdown`, `rc3-old-queued-shutdown`, `rc3-old-edges`, and on the instrumented products `rc3-old-san-shutdown`, `rc3-old-san-queued-shutdown`, `rc3-old-san-edges`); the new cell (`test_records.bash` and `records.pl`, with `--case`): the same checks under the same names in the same order, with the same statuses, passed, with the same observations (time fields left out; 23, 23 and 132 events) and the same loaded libraries and numbers of inputs (`rc3-new-shutdown`, `rc3-new-queued-shutdown`, `rc3-new-edges` and `rc3-new-san-shutdown`, `rc3-new-san-queued-shutdown`, `rc3-new-san-edges`; `edges` lists `record-edges.db` and `record-order.db`); the new cell for `baseline` passed on both products with the same 11 checks as before (`rc3-new-baseline`, `rc3-new-san-baseline`). The new cell ran without a failed first run. The 6 new mutants of `tests/rewrite/mutations/records.json`, whose predictions were written at 17:47Z, before the series that ran from 17:47Z to 17:49Z: for every mutant the old and the new cell failed the same single check on the case of the row, and its name is the one that the table predicts (R7 `actual-blocked-shutdown`, R8 `actual-queued-shutdown`, R9 `actual-input-edges`, R10 `actual-Base-FLNK-order`, R11 `actual-six-input-simulation`, R12 `actual-output-edges`); the 6 mutants of `baseline` (R1 to R6) run again with the new cell on the changed driver failed the same single checks as in T13; the file that each run read has the recorded hash (`rc3-mutants`, run by `rc3-series.sh`); no prediction was wrong. The table lists as unproven, besides the checks of T13, `actual-normal-mode-native-publication` and `actual-max-payload-queue`. The judge `records.pl` grew from 258 to 312 lines for the 8 checks of the three cases; the driver has 165 lines as before. `run_matrix.py` runs the new cell for the three cases and their twins (the list `MOVED_RECORD_CASES`); `test_records.py`, `test_tsan.bash` and `test_record_controls.py` are unchanged, and `tests/rewrite/README.md` names the new cell for the calls of the three cases (9 places) |
| T16 | 2026-11-27T17:49Z to 2026-11-27T19:12Z | Linux host | Pass | `run_matrix.py --stages ordinary --only rec-shutdown --only rec-queued-shutdown --only rec-edges` and `--stages environment,instrumented --only san-build --only` for each twin, before the change of the commands (17:49Z, run with the file of the last commit) and after it (17:51Z): PASS and PASS for `rec-edges` (1 s), `rec-shutdown` (5 s) and `rec-queued-shutdown` (5 s) and for their twins `san-rec-edges` (2 s), `san-rec-shutdown` (6 s) and `san-rec-queued-shutdown` (6 s), `san-build` PASS (68 s each), the same cell names (`work/m17-evidence/rc3-matrix-before`, `rc3-matrix-san-before`, `rc3-matrix-after`, `rc3-matrix-san-after`; the new cell leaves `records.rc` in its output directory and the former harness does not, which the runs show). The first run at the end of the batch: `--stages environment,ordinary,instrumented` on the tree of commit `4a3a3d461f2a5bedc2ca12f7595ac6b2cb689363` with the changes of the batch not yet committed (17:52Z to 18:24Z, `rc3-final-matrix`): 88 PASS and 1 FAIL, `rec-retirement-flow`, a cell that this batch did not change; its program ended with status 1 in the trial `records-deadline-Lsi` after 125 checks (`retirement retry replayed or lost native work`), and 4 of its 96 checks failed (`records-deadline-Lsi:return`, `retirement-inventory`, `retirement-source-wire`, `retirement-wire-commands`); the other 88 cell names and statuses are those of `i10-final-matrix`, among them the three cells and their twins. The cause of that failure is not known. The cell alone, run three times afterwards (18:29Z, `rc3-retire-1` to `rc3-retire-3`), passed each time (20 s). At the time of the failed run, old test processes of earlier runs were still on the host (11 `udp_fault.py`, 3 `snmp3NativeAgent` and 14 `caRepeater`, the oldest 1550 hours); the owner had them ended between 18:30Z and 18:40Z (all of the owner's account; two of the `caRepeater` ignored SIGTERM and were ended with SIGKILL). The second run at the end of the batch, on a host with none of them left: `--stages environment,ordinary,instrumented` (18:40Z to 19:12Z, `rc3-final-matrix2`): 89 PASS and no other status, the same 89 cell names and statuses as the full run of T12 (`i10-final-matrix`), among them `rec-retirement-flow` (20 s), the three cells and their twins, and `tsan` (340 s); no test process was left on the host afterwards |
| T17 | 2026-11-27T22:55Z to 2026-11-28T20:42Z | Linux host, ordinary and instrumented product | Pass | `accounting`, `near-deadline`, `deadline-queue`, `queued-simm` and `retirement-flow`: the former Python harness on the unchanged tree, with the case that the cell names: 20, 30, 28, 63 and 101 checks, passed, on the ordinary and on the instrumented products (`work/m17-evidence/rd-old-accounting`, `nd-old`, `dq-old`, `qs-old`, `rf-old`, and `rd-old-san-accounting`, `nd-old-san`, `dq-old-san`, `qs-old-san`, `rf-old-san`); the new cell (`test_records.bash` and `records.pl`, with `--case`): the same checks under the same names in the same order, passed, with the same loaded libraries (`rd2-new-accounting`, `nd-new`, `dq-new`, `qs-new`, `rf-new` and the `san` twins). The receipts of the hold (`records-*.retired.json`), compared field by field with time fields, process numbers and sequence numbers left out, are equal for every cell on both products (1, 10, 5, 5 and 6 receipts), and the observations in `record-observations.json` have the same number of events (27, 21, 12, 30 and 108). The 10 new mutants of `tests/rewrite/mutations/records.json` (R13 and R14 for `accounting`, R15 and R16 for `near-deadline`, R17 and R18 for `deadline-queue`, R19 and R20 for `queued-simm`, R21 and R22 for `retirement-flow`), run on the ordinary product, one series for each cell (`rd-mutants` and `rd2-mutants`, `nd-mutants`, `dq-mutants`, `qs-mutants`, `rf-mutants`), whose predictions were written before each series: for every mutant the old and the new cell failed the same checks, and they are the checks that the table names (R13 `records:retired-hold`, R14 `raised-limit-admits-explicit-request`, R15 the 10 `records-near-<ms>-<n>:retired-hold` checks, R16 `near-deadline-grace-exercised-in-every-early-trial`, R17 the 5 `retired-hold` checks of the `records-sample-*`, `records-below` and `records-above` trials, R18 `followup-after-never-sent-has-no-stale-message`, R19 the 5 `records-normal-<kind>:retired-hold` checks of the output kinds, R20 the 5 `deadline-<kind>-message-monitor` checks, R21 the 6 `records-normal-<kind>:retired-hold` checks of the input kinds, R22 the 6 `deadline-<kind>-retirement-message` checks); the file that each run read has the recorded hash; no prediction was wrong. The table lists as unproven, for each cell, the checks that no mutant aims at. `run_matrix.py` runs the new cell for the five cases and their twins (the list `MOVED_RECORD_CASES`); `test_records.py`, `test_tsan.bash` and `test_record_controls.py` are unchanged |
| T18 | 2026-11-27T22:57Z to 2026-11-29T05:46Z | Linux host | Pass | `run_matrix.py --stages ordinary --only rec-NAME` and `--stages environment,instrumented --only san-build --only san-rec-NAME` for each of the five cells, before and after the change of the commands for `accounting`, `near-deadline` and `deadline-queue`, and only after it for `queued-simm` and `retirement-flow` (no run before the change was made for these two): PASS and PASS for `rec-accounting` (7 s), `rec-near-deadline` (13 s), `rec-deadline-queue` (20 s), `rec-queued-simm` (21 s) and `rec-retirement-flow` (20 s) and for their twins (8 s, 20 s, 28 s, 28 s and 31 s), `san-build` PASS (69 s each), the same cell names before and after for the first three cells (`work/m17-evidence/rd-matrix-before`, `rd-matrix-after`, `rd-matrix-san-before`, `rd-matrix-san-after`, and the series `nd-matrix-*` and `dq-matrix-*`); the runs after the change for the other two are `qs-matrix-moved`, `qs-matrix-san`, `rf-matrix-ord` and `rf-matrix-san`. The run at the end of the batch: `--stages environment,ordinary,instrumented` on the tree of commit `66f22f2fd3fe` (the tree clean, 2026-11-29T05:14Z to 05:46Z, `work/m17-evidence/rf-final-matrix`): 89 cells, 89 PASS and no other status, the same 89 cell names and statuses as the full run of T12 (`i10-final-matrix`), among them the five cells and their twins and `tsan` (342 s); no test process was left on the host afterwards. The failure of `rec-retirement-flow` in the first run at the end of the fourth batch (T16) did not occur again in any run of this batch; its cause is not examined here (D54) |
| T19 | 2026-11-30T03:33Z to 2026-12-01T09:21Z | Linux host, ordinary and instrumented product | Pass | `stop-inflight`, `stop-downstream`, `alarms`, `stop-enqueue-failed` and `policy`: the former Python harness with `--case`, on the tree of commit `1d204dffccb3`, which holds the changes of all five cells (the tree clean, 2026-12-01T09:20Z to 09:21Z), on the ordinary and on the instrumented products: 14, 14, 18, 19 and 24 checks, passed (`work/m17-evidence/b6-old-NAME` and `b6-old-NAME-san`); the new cell (`test_records.bash` and `records.pl`) on the same tree and products, in the full run of T20 (`b6-full/o-rec-NAME` and `s-rec-NAME`): the same checks under the same names in the same order, passed, with the same loaded libraries (27 on the ordinary and 29 on the instrumented product) and the same number of events in `record-observations.json` (2, 4, 58, 9 and 147). The runs of both at the time of each move (`sf`, `sx`, `al`, `ef` and `pl`, `-old-unchanged` and `-new-unchanged` with their `san` twins) agree as well; the former harness had run there before the files of the cell were changed for `stop-inflight`, `alarms`, `stop-enqueue-failed` and `policy`, so the runs on `1d204dffccb3` are the ones that count. The 10 new mutants of `tests/rewrite/mutations/records.json` (R23 and R24 for `stop-inflight`, R25 and R26 for `stop-downstream`, R27 and R28 for `alarms`, R29 and R30 for `stop-enqueue-failed`, R31 and R32 for `policy`), run on the ordinary product, one series for each cell (`sf-mutants`, `sx-mutants`, `al-mutants`, `ef-mutants`, `pl-mutants`), whose predictions were written before each series: for every mutant the old and the new cell failed the same checks, and they are the checks that the table names (R23 `stop-inflight-every-record-completes-with-alarm`, R24 `stop-inflight-drain-succeeds-and-worker-reaped` and `records:return`, R25 `downstream-link-is-external-and-connected`, R26 `held-downstream-does-not-hold-the-stop`, R27 `actual-UDP-responses-dropped`, R28 `actual-eleven-native-timeouts`, R29 `enqueue-retry-passes-on-timer-without-spinning`, R30 `release-after-expiry-fails-drain-and-retains-records`, R31 `actual-policy-GET-count` and `actual-policy-SET-count`, R32 `actual-lso-dol-and-Base-capacity-boundary`); the file that each run read has the recorded hash. One prediction was incomplete: that of R24 did not list `records:return`, which the table lists in `also` since its run and says so. `run_matrix.py` runs the new cell for the five cases and their twins (the list `MOVED_RECORD_CASES`); `test_records.py`, `test_tsan.bash` and `test_record_controls.py` are unchanged |
| T20 | 2026-11-30T03:32Z to 2026-12-01T09:19Z | Linux host | Pass | `run_matrix.py --stages ordinary --only rec-NAME` and `--stages environment,instrumented --only san-build --only san-rec-NAME` for each of the five cells, before the change of the cell and after it, each before the commit of its code: PASS for `rec-stop-inflight` (1 s), `rec-stop-downstream` (7 s), `rec-alarms` (2 s), `rec-stop-enqueue-failed` (16 s) and `rec-policy` (6 s) and for their twins (2 s, 8 s, 3 s, 19 s and 7 s), `san-build` PASS (69 s each), the same cell names and statuses before and after (`work/m17-evidence/PREFIX-matrix-before-ord`, `-before-san`, `-after-ord` and `-after-san`, with the prefixes `sf`, `sx`, `al`, `ef` and `pl`). The commits of code are `bd9d519`, `0cd7a65`, `20553a1`, `2081320` and `1d204df`; the run after the last of them is the run at the end of the batch: `--stages environment,ordinary,instrumented` on the tree of commit `1d204dffccb3` (the tree clean, 2026-12-01T08:47Z to 09:19Z, `work/m17-evidence/b6-full`): 89 cells, 89 PASS and no other status, the same 89 cell names and statuses as the full run of T18 (`rf-final-matrix`), among them the five cells and their twins and `tsan` (342 s); no process `snmp3RecordTest`, `snmp3Worker` or `snmp3NativeAgent` of the run was left on the host afterwards |
| T21 | 2026-12-01T18:51Z to 2026-12-02T00:08Z | Linux host, ordinary and instrumented product; the container of item 15 (Perl 5.26.3, JSON::PP 2.97001) for the five copies | Pass | `live-detach`, `stop-queued`, `rebuild`, `wake-loop` and `repeat-detach`: the former Python harness with `--case` and the new cell (`test_records.bash` and `records.pl`), each on the tree that holds the change of its cell (the driver, the judge and `run_matrix.py` that each series ran have the bytes of the commit of its cell, `fd6c294`, `d49ab47`, `1e58999`, `28ed72a` and `9cd7404`, `work/m17-evidence/PREFIX-series.sha256` with the prefixes `ld`, `sq`, `rd7`, `wl` and `rp`), on the ordinary and on the instrumented products: 14, 14, 16, 17 and 55 checks, passed, the same names in the same order in the four runs of each cell, with the same loaded libraries (27 on the ordinary and 29 on the instrumented product) and the same number of events in `record-observations.json` (4, 2, 22, 2 and 9) (`PREFIX-old-unchanged`, `PREFIX-new-unchanged` and their `-san` twins). In the four runs of `wake-loop` the supervisor made 99 idle passes in 10 s (bound 130) and the idle worker one iteration between two idle lines 10.007 to 10.010 s apart (bound 30). The 11 new mutants of `tests/rewrite/mutations/records.json`, run on the ordinary product, one series for each cell (`PREFIX-mutants`), whose predictions were written before each series: for every mutant the old and the new cell failed the same checks, and they are the checks that the table names (R33 `live-replacement-refused-idle-and-after-operator-stop`, R34 `in-flight-request-completes-once-after-refusal` and `live-replacement-refused-during-record-drain`, R35 `stopping-successor-has-no-never-sent-message`, R36 `queued-successor-completes-stopping-once`, R37 `rebuild-second-activation-new-worker`, R38 `rebuild-new-scheduler-counters`, R39 `result-frame-accepted-within-2ms-of-completion`, R40 `worker-idle-iterations-within-bound`, R41 `repeat-detach-contexts-retained-before-free`, R42 `repeat-detach-cleanup-stopped`, R43 `repeat-detach-events`, `repeat-detach-cleanup-contexts-zero` and `repeat-detach-cleanup-stopped`); no run aborted, R43 included, and the file that each run read has the recorded hash. The first form of R38 failed no check in either cell (an equivalent mutant, not counted, `rd7-mutants`); its second form, predicted before it was built, is the row of the table (`rd7-mutants2`, 2026-12-01T20:24Z to 20:26Z). Runs of `records.pl judge` on copies of the retained output of the ordinary run of the new cell, not runs of the cell: for `stop-queued` (2026-12-01T20:06Z, `sq-abort-a` and `sq-abort-b`), the copy whose event `stop_queued` has `wait_exit` `timeout` ends with `aborted` true and no check of the case judged, and the copy without that event and without the failure line is judged and fails four checks of the case; the abort stays unproven (D56); for `repeat-detach` (2026-12-02T00:08Z, `rp-perl526`), the five copies of item 15 in the container, with the value of `contexts` of the cleanup line written as `0`, `"0"`, `0.0`, `false` and `null`: the copy with `0` passes all 55 checks, each of the other four fails `repeat-detach-cleanup-contexts-zero` only. Runs beyond the size stated for the batch: the new cell of `stop-downstream` and `stop-enqueue-failed` on both products after the change of `live-detach`, which changed the function that runs a case in several modes (2026-12-01T19:35Z, 14 and 19 checks, passed, `ld-modes-NAME`); the new cell of `deadline-queue` and `stop-queued` on both products after the change of `rebuild` (2026-12-01T20:25Z to 20:26Z, 28 and 14 checks, passed, `rd7-shared-NAME`); the two judge runs of `sq-abort`; the second build of R38. `run_matrix.py` runs the new cell for the five cases and their twins (the list `MOVED_RECORD_CASES`); `test_records.py`, `test_tsan.bash` and `test_record_controls.py` are unchanged; `docs/snmp-worker-reference.md`, which item 15 does not name, changed in `d49ab47` and `28ed72a` to name the new cell beside `test_records.py` (`test_records.bash` in `d49ab47`, `records.pl` in `28ed72a`), where it named `test_records.py` only |
| T22 | 2026-12-01T18:49Z to 2026-12-02T03:50Z | Linux host | Pass | `run_matrix.py --stages ordinary --only rec-NAME` and `--stages environment,instrumented --only san-build --only san-rec-NAME` for each of the five cells, before the change of the cell (on the clean tree of the commit before it: `d7af716`, `fd6c294`, `d49ab47`, `1e58999` and `28ed72a`) and after it, each before the commit of its code: PASS for `rec-live-detach` (5 s), `rec-stop-queued` (3 s), `rec-rebuild` (3 s before, 4 s after), `rec-wake-loop` (27 s) and `rec-repeat-detach` (1 s) and for their twins (6 s, 4 s, 5 s, 29 s and 2 s), `san-build` PASS (69 s each), the same cell names and statuses before and after (`work/m17-evidence/PREFIX-matrix-before-ord`, `-before-san`, `-after-ord` and `-after-san`, with the prefixes `ld`, `sq`, `rd7`, `wl` and `rp`). The commits of code are `fd6c294`, `d49ab47`, `1e58999`, `28ed72a` and `9cd7404`; the run after the last of them is the run at the end of the batch: `--stages environment,ordinary,instrumented` on the tree of commit `9cd7404c991d` (the tree clean, 2026-12-02T03:18Z to 03:50Z, `work/m17-evidence/b7-full`): 89 cells, 89 PASS and no other status, the same 89 cell names and statuses as the full run of T20 (`b6-full`), among them the five cells and their twins and `tsan` (336 s); no process `snmp3RecordTest`, `snmp3Worker` or `snmp3NativeAgent` of the run was left on the host afterwards |

##### Closure Evidence

- Retired by the owner's decision of 2026-12-01 (D57). The cells moved in the seven batches stay moved and verified (T1 to T22); the run of the matrix at the end gave 89 PASS with the names and statuses of the last full run (T22). Waived: the move of the 10 cells `rec-*` that `test_records.py` still runs (`scan-proc`, `alarm-flow`, `chain-flow`, `boundaries`, `active`, `numeric`, `active-unforced`, `contract`, `stale-record` and `final-clauses`, 403 checks) and of their twins, of the cells `qualification` and `native-adapter` and their twins (`test_qualification.py`, `test_native.py`), of the 167 controls of `test_record_controls.py`, and of the Python programs that the cell `tsan` runs through `test_tsan.bash`; for these cells neither Completion Criterion was checked, because none of them was moved.

#### M11 - Release 0.1.0

Origin: 0.1.0 / M10
Identity History: M10 -> M11 (baseline row inserted before it, 2026-11-10)
GitHub Issue: #10 - https://github.com/jeonghanlee/snmp3/issues/10
Status: Not started

##### Summary

Release `0.1.0` when the product runs as the earlier SNMP module does (D37): every guarantee of the five causes reads Implemented, the comparison of M20 meets its criteria and the combined product is verified on both laboratory units. The release carries the changelog of M1 to M10 and M16 to M20, the annotated tag and the GitHub release. The operations deployment is a separate decision after the release.

##### Scope

- Integrated re-runs of the checks that later units may have invalidated, on the final combined candidate.
- Two-unit acceptance on the laboratory IOC with the final candidate: M3's three phases, M4's sizing, M7's `I/O Intr` cadence, M8's `bulks` count, M9's credentials and M21's message size together.
- The comparison with the earlier module of M20 repeated on the candidate when the product changed after M20.
- The release notes state what the cell `tsan` covers and its known limits, in place of the limit that the threaded runtime was not run under a thread sanitizer (D37, D45).
- Installation on a clean Rocky Linux 8.10 host by the documented procedure.
- On the Rocky Linux 8.10 host of Release Verification 5, the ASan and UBSan stage and the cell `tsan` of the matrix, where its policy asks for them (D45); the result is recorded with Release Verification 5, which runs before the version change on Debian 13 and Rocky Linux 8.10.
- Version values, tag, GitHub release, and the next register entry point.

Out of scope: operations deployment, performance acceptance beyond the comparison of M20 (M13), the deferred cells (M14).

##### Completion Criteria

- Every Release Verification row below is Pass with evidence.
- Tag `0.1.0` and the GitHub release exist on the commit whose `CHANGELOG.md` entry is `0.1.0`.

##### Dependencies And Decisions

- M1 to M5, M7 to M10 and M16 to M22 Complete.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Freeze the candidate commit; run the integrated re-runs (Release Verification 1 to 5) and the version pre-check (Release Verification 8).
2. Run the two-unit acceptance on the candidate (Release Verification 6) and, when the product changed after M20, the comparison of M20 again (Release Verification 11).
3. Write the `0.1.0` changelog entry and verify it (Release Verification 9); execute Release Execution 1 to 5 under separate `git-workflow` authority.
4. Verify the released objects and the clean-host installation (Release Verification 10, Release Verification 7); then set the next entry point (Release Execution 6).

##### Integrated Verification

| Source Check | Re-run Trigger | Shared Surface | Release Verification Label | Expected Result | Result Evidence |
| --- | --- | --- | --- | --- | --- |
| M1 / T1 | any later change to `Config.cpp` or `Supervisor.cpp` | process spawn | Release Verification 1 | Lists identical | pending |
| M4 / T1, M4 / T2 | M5, M7, M8 | request outcome and batch rules | Release Verification 2 | Split and message as specified | pending |
| M5 / T1 | M7, M8 | outcome path | Release Verification 4 | SET completion and alarms as specified | pending |
| M10 / T2 | any library change after M10 | installed library identity | Release Verification 5 | Intended libraries load | pending |
| M20 / T1, M20 / T2, M20 / T3 | any change of the product after M20 | request path, outcome path and response time | Release Verification 11 | The criteria of M20 are met | pending |

##### Production Environment Tests

| Release Verification Label | Timing | System | Version | Architecture | Deployment Path | Method | Expected Result | Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Release Verification 6 | pre-change | Laboratory IOC host with both units | candidate | x86_64 | laboratory IOC startup | M3 three phases plus M4, M7, M8, M9 and M21 criteria on the candidate | All criteria met | pending |
| Release Verification 11 | pre-change | Laboratory IOC host with both units | candidate | x86_64 | laboratory IOC startup | the comparison of M20 repeated on the candidate | The criteria of M20 are met | pending |
| Release Verification 7 | post-release | Clean Rocky Linux 8.10 host | 0.1.0 | x86_64 | documented installation procedure | Install from the release and run the fixture startup | IOC starts and acquires from the fixture agent | pending |

##### Version Changes

| Field | File | Before | Planned After | Pre-check | Pre-check Label | Post-check | Post-check Label |
| --- | --- | --- | --- | --- | --- | --- | --- |
| latest changelog entry | `CHANGELOG.md` | the number of the last closed unit | `0.1.0` | read the first entry heading | Release Verification 8 | read the first entry heading | Release Verification 9 |

##### Release Execution

| Step | Action | Authorization | Expected Result | Evidence |
| --- | --- | --- | --- | --- |
| 1 | Commit the `0.1.0` changelog entry | Commit/add scope or user-run | Commit on master | pending |
| 2 | Push master | Push scope or user-run | `origin/master` at the commit | pending |
| 3 | Annotated tag `0.1.0` on that commit | Tag create scope or user-run | Tag object | pending |
| 4 | Push the tag | Tag push scope or user-run | Tag on origin | pending |
| 5 | `gh release create 0.1.0 --notes-file` with the changelog entry | user-run | Release page | pending |
| 6 | Set the next entry point of this register | documentation commit | Register points past `0.1.0` | pending |

##### Release Verification Plan

| Label | Layer | Timing | Method | Environment | Expected Result | Evidence Target |
| --- | --- | --- | --- | --- | --- | --- |
| Release Verification 1 | Configuration | pre-change | `ConfigTest` | Linux host | Lists identical | test receipt |
| Release Verification 2 | Native and scheduler | pre-change | `NativeTest`, `SchedulerTest` | Linux host | Split and message as specified | test receipts |
| Release Verification 3 | Record | pre-change | `RecordTest` input and output cases | Linux host | Records behave as specified | test receipt |
| Release Verification 4 | Record | pre-change | `RecordTest` SET cases | Linux host | Completion and alarms as specified | test receipt |
| Release Verification 5 | Installed libraries | pre-change | consumer identity inspection | Debian 13 and Rocky Linux 8.10 | Intended libraries load | inspection record |
| Release Verification 6 | Device acceptance | pre-change | laboratory two-unit run | Laboratory IOC | All criteria met | run record under `work/` summarized here |
| Release Verification 7 | Installation | post-release | documented installation on a clean host | Rocky Linux 8.10 | IOC acquires from the fixture agent | installation record |
| Release Verification 8 | Version | pre-change | read `CHANGELOG.md` first heading | repository | the number of the last closed unit | command output |
| Release Verification 9 | Version | post-change | read `CHANGELOG.md` first heading | repository | `0.1.0` | command output |
| Release Verification 10 | Release objects | post-release | `git rev-parse 0.1.0^{commit}` and `gh release view 0.1.0` | repository and GitHub | Tag and release on the changelog commit | command output |
| Release Verification 11 | Device acceptance | pre-change | the comparison of M20 repeated on the candidate | Laboratory IOC | The criteria of M20 are met | run record under `work/` summarized here |

##### Release Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| Release Verification 1 | Not run | Linux host | Pending | none |
| Release Verification 2 | Not run | Linux host | Pending | none |
| Release Verification 3 | Not run | Linux host | Pending | none |
| Release Verification 4 | Not run | Linux host | Pending | none |
| Release Verification 5 | Not run | Debian 13 and Rocky Linux 8.10 | Pending | none |
| Release Verification 6 | Not run | Laboratory IOC | Pending | none |
| Release Verification 7 | Not run | Rocky Linux 8.10 | Pending | none |
| Release Verification 8 | Not run | repository | Pending | none |
| Release Verification 9 | Not run | repository | Pending | none |
| Release Verification 10 | Not run | repository and GitHub | Pending | none |
| Release Verification 11 | Not run | Laboratory IOC | Pending | none |

##### Closure Evidence

- none

##### GitHub Projection

Title: Release 0.1.0
Labels: enhancement
GitHub Milestone: 0.1.0
Observed State: open
Observed Labels: enhancement
Observed Milestone: 0.1.0
Last Compared: 2026-11-20T17:24Z; issue updatedAt 2026-11-20T16:18:49Z; title `Release 0.1.0` and body rewritten for the release line under Issue authority, label and assignee jeonghanlee unchanged, milestone read as 0.1.0.

## Backlog

### Work

| Group | ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Tools | M12 | Negative-control harness outcome classification | Carry-forward | Open | No | D2 | Scope decided and selected outcomes classified by real execution or retained by dated decision; [detail](#m12---negative-control-harness-outcome-classification) |
| Performance | M13 | Predictable acquisition performance and second-client impact | Carry-forward | Deferred | No | D5 | Existing performance criteria met on their identified scope or changed by an explicit decision; [detail](#m13---predictable-acquisition-performance-and-second-client-impact) |
| Records | M14 | Deferred record verification cells | Carry-forward | Deferred | No | D6 | Each listed cell has a real-path receipt or a dated retirement; [detail](#m14---deferred-record-verification-cells) |
| Security | M23 | Localized keys with the stronger algorithm sets | Milestone | Conditional | No | M9, D58 | The stronger sets (SHA-256, AES-256) are recorded as accepted or rejected through the worker on each unit whose card offers them; [detail](#m23---localized-keys-with-the-stronger-algorithm-sets) |
| Records | M6 | Reply time stamp on records | Milestone | Deferred | No | D28 | Record TIME equals the worker receive time with `TSE=-2`, when an exactly equal time stamp for the values of one reply is asked for; [detail](#m6---reply-time-stamp-on-records) |

### Backlog Details

#### M12 - Negative-control harness outcome classification

Origin: 0.1.0 / M11
Identity History: M11 -> M12 (baseline row inserted before it, 2026-11-10)
GitHub Issue: none
Status: Open

##### Summary

`tests/rewrite/test_record_controls.py` qualifies a control only when its reference passes and the defective run fails without aborting. Forced-cleanup, child-bound, stop-queued and missing-event outcomes are classified by code reading only. The retained scope and observations are in the [prior register](https://github.com/jeonghanlee/snmp3/blob/ba6c558a1118c792e769aed79ded7581538c3888/docs/milestone-6f015f8.md#m1---negative-control-harness-outcome-classification).

##### Scope

- Decide whether qualification cells apply the same forced-cleanup rule as record cells.
- Decide how to record a cell when the 900 s `run_cell` bound ends the entire control run.
- Classify stop-queued, timeout, inconclusive, forced-kill and missing-event outcomes by execution.
- Decide whether to surface the trial failure line and SchedulerTest check names.

Out of scope: product changes and the stop-queued wait rule in `docs/snmp-worker-supervision.md`.

##### Completion Criteria

- A dated decision fixes which outcomes qualify, abort or are judged.
- Each active outcome is classified by an executed real-path run, or its absence is recorded by decision.

##### Dependencies And Decisions

- D2 places this work in Backlog; the 2026-10-04 hold remains in effect.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Discuss the scope items and record the decision before changing the harness.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Negative-control harness | Run the selected outcomes through `test_record_controls.py --d7-controls` on identified sanitizer products | Linux host, sanitizer products | Each selected outcome is classified as recorded |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Linux host, sanitizer products | Pending | none |

##### Closure Evidence

- none

#### M13 - Predictable acquisition performance and second-client impact

Origin: 0.1.0 / M12
Identity History: M12 -> M13 (baseline row inserted before it, 2026-11-10)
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

- D5 keeps execution Deferred. D2 places the work in Backlog.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-10-10, accepted readiness and grouping plan at `131842c`, with the later scope and execution decisions preserved in the committed performance evidence of the prior register
Implementation Authorization: historical 2026-10-10 authority is suspended by D5; new bounded direction and separate equipment authority are required before resumption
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

- none; D5 is a deferral, not completion or a performance exception.

#### M14 - Deferred record verification cells

Origin: 0.1.0 / M13
Identity History: M13 -> M14 (baseline row inserted before it, 2026-11-10)
GitHub Issue: none
Status: Deferred

##### Summary

Cells excluded from the accepted record qualification and still unexecuted: Channel Access signed-minimum int64 access, maximum-capacity `lsi`/`lso` `VAL$` access, `ao`/`longout` writes, long active client writes, delayed output-simulation mode changes, and isolated rebuild and reuse beyond the existing `rebuild` clause. Their definitions are in the [prior register](https://github.com/jeonghanlee/snmp3/blob/ba6c558a1118c792e769aed79ded7581538c3888/docs/milestone-6f015f8.md#m5---deferred-record-verification-cells). M5 of this register covers the SET outcome contract; a cell it executes is recorded there and retired here by decision.

##### Scope

- Each listed cell defined against shipped records, Channel Access and the fixture agent, with its failing check named.

Out of scope: other accepted record cells.

##### Completion Criteria

- Each listed cell has a real-path receipt on identified ordinary and instrumented products, or is retired by a dated decision.

##### Dependencies And Decisions

- D6 excludes these cells from the accepted record qualification. D2 places the work in Backlog.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

1. Define each cell and name the failing check before execution.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Channel Access | Real IOC and Base CA clients: signed minima, maximum capacity and output writes | Linux host, ordinary and instrumented products | Values and alarms meet the retained conversion requirements |
| T2 | Active writes and simulation | Long active client writes and delayed output-simulation mode changes against a delayed SET | Linux host, ordinary and instrumented products | Completion, alarms and ownership meet retained record policy |
| T3 | Isolated rebuild | Rebuild isolated databases with delayed or abandoned completions, `lsi`/`lso` buffers and maximum-capacity payloads | Linux host, ordinary and instrumented products | No post-detach access; ownership released |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Linux host, ordinary and instrumented products | Deferred | none |
| T2 | Not run | Linux host, ordinary and instrumented products | Deferred | none |
| T3 | Not run | Linux host, ordinary and instrumented products | Deferred | none |

##### Closure Evidence

- none

#### M6 - Reply time stamp on records

Origin: 0.1.0 / M5
Identity History: M5 -> M6 (baseline row inserted before it, 2026-11-10)
GitHub Issue: #6 - https://github.com/jeonghanlee/snmp3/issues/6
Status: Deferred

##### Summary

Problems 4 and 5, cause C. A record's TIME is its processing time, so a client cannot tell when the value was read from the device. Base 7.0.10 lets device support set the time stamp when `TSE=-2`. This unit carries the worker's receive time of each reply through the IPC result and writes it into the record when `TSE=-2`; `TSE=0` records keep Base behavior.

Deferred by D28 on 2026-11-16 after the delay was measured on the product of commit `37008cb`, with `TSE=0`: the time from the arrival of a reply at the IOC host to the TIME of the record that takes its value, the TIME read through a Channel Access monitor.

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

Out of scope: `I/O Intr` (M7), UTAG, and time synchronization of the IOC host.

##### Completion Criteria

- With `TSE=-2`, record TIME equals the worker receive time recorded in the result within the IPC transfer latency, for every input record type.
- With `TSE=0`, TIME is unchanged from `0.0.1` behavior.

##### Dependencies And Decisions

- D28 defers this unit and moves it to the Backlog. Its issue #6 stays open: under the owner's Issue authority of 2026-11-16 its body was given a section on the current state with the deferral and the measurements, and the issue was taken out of the GitHub milestone `1.0.0`.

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

#### M23 - Localized keys with the stronger algorithm sets

Origin: 0.1.0 / M23
Identity History: none
GitHub Issue: none
Status: Conditional

##### Summary

M9 verifies the localized key form with the algorithm set each laboratory unit is configured with, SHA and AES-128, and changes no setting on the units (D58). Whether each card generation accepts SHA-256 and AES-256 with localized keys is not known; a test needs a user with those algorithms on the unit, which the owner adds, and a card that offers them.

##### Scope

- On each unit whose card offers SHA-256 or AES-256, the owner adds a user with those algorithms; keys made by the key tool of M9 for that user are used through the worker, with a wrong key as control.
- The accepted sets per card generation are recorded in the procedure page of M9.

Out of scope: a card that does not offer the stronger algorithms, and changes of the module beyond what the test shows to be needed.

##### Completion Criteria

- For each card generation that offers them, the stronger sets are recorded as accepted or rejected through the worker, without addresses, user names or secrets.

##### Dependencies And Decisions

- Condition: a card of the laboratory units offers SHA-256 or AES-256 in its SNMPv3 user settings, observed by the owner on the unit; when observed and M9 is Complete, the row moves to Not started.
- M9 provides the localized key form and the key tool. D58 places this work here.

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

## History

| Reset Date | Prior State Commit |
| --- | --- |
| 2026-11-09 | ba6c558a1118c792e769aed79ded7581538c3888 |
