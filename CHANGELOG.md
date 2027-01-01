# Changelog

## Unreleased

### Product

- A record with `TSE=-2` takes the time at which the worker received its reply. The records that take their values from one reply, those of one request of a group or of a subscription, have exactly the same `TIME`. An output record takes the time of the reply to its SET. Without a reply before the deadline, and for a state record, `TIME` is the time of the processing. Before, the module wrote no time, and a record with `TSE=-2` kept the time it had. A record with `TSE=0`, the default, is as before.
- The worker and the IOC of one release are installed together, as before: a result frame carries the receive time in 12 more bytes, and the version in the header of a frame is 2.
- A declared group is checked against the frame limit with those 12 bytes. A group whose results came within 12 bytes of the limit is rejected with `group exceeds the request frame`.

### Tests

- The record cell has the case `reply-time`. It also checks a security report, a rejected reply, records of a subscription, output records without a reply, and requests that end at their deadline, with the loss of their worker or of its channel, and at a stop.
- The subscription cell has the cases `reply-time` and `reply-time-processing`. The IPC program checks the receive time of a result frame and the version of a frame header.
- The negative-control runner runs rows of the IPC program, of the configuration cell, of the subscription cell and of the native adapter cell. The native adapter cell checks that a security report and a rejected reply have a receive time and a failed send has none. `test_config.bash` takes `--products` to judge the configuration documents with the programs of a given directory. The configuration and native adapter tests name a stand-in program that is built beside them as their worker path, in place of `/usr/bin/true`.

## 0.2.1 — EPICS Base 7.0.11 And Values After Each Reply

This release builds on EPICS Base 7.0.11. A reply that cannot be parsed is asked for again at once, the records of a subscription process with each reply, and a unit that stops answering is asked with its smallest requests first.

### Product

- The module builds on EPICS Base 7.0.10 and on every later 7.0 release. Before, it built on 7.0.10 only.
- A GET or GETBULK whose reply Net-SNMP cannot parse is sent again at once, once for a request. Before, it waited for `timeoutMs`. It still waits after an SNMPv1 or SNMPv2c reply that is damaged outside its PDU, because the library does not count such a reply. A SET is not sent again this way. The timeout, the retries and the latest end of a request do not change.
- The read of `snmpEngineMaxMessageSize.0` at the open of a session is sent again at once in the same way. Before, a reply that could not be parsed held the open for `timeoutMs`.
- With Net-SNMP 5.8, the version of Rocky Linux 8.10, the same read is also sent again at once after the report `notInTimeWindows` of the unit. Before, it waited for its timeout, and with `retries` 0 the session did not read the size of the unit and used `maxMessageSize` of the profile.
- The records of a subscription process when the request that holds their object ends. Before, all records of a subscription waited for its last request. The records of a subscription of more than `maxVarbinds` objects therefore process at different times in a round, and `PHAS` orders the records of one reply only: a record that computes from values of several replies can no longer rely on its `PHAS` to see them all from the same round.
- After two or more requests in a row that ended with a timeout, the first request of each subscription is its smallest one, of at most 4 objects, and leaves before the other requests of the address, the smallest one of all subscriptions first, except before a SET. While the unit does not answer, a request that ends with a timeout also ends the requests of the same round that have not left, with `no reply`; before, they waited for their own attempt or their deadline. A request that reaches its deadline before its timeout does not count. The order of the requests of a unit that answers does not change.
- The link of a record of a subscription takes the word `first`. A marked record is read at the front of each round, and after a silence the subscription asks first with its marked records alone, before the smallest requests of the other subscriptions. A subscription takes at most 4 marked records, and not more than `maxVarbinds`; a record beyond that, and a marked record that is not on a subscription, is rejected at initialization.
- A worker keeps the session of a GET that reaches its deadline when the unit has answered since the request was handed over, for example during a slow open. Before, it closed the session, and a unit whose open and first reply together took longer than the deadline never gave a value.
- A declared group is checked against the frame limit with the full size of a result record, 52 bytes before each value in place of 48. A group between the two totals is rejected with `group exceeds the request frame`, or, for records that name their object in their own link, the record that takes the group above the limit is rejected. Before, such a group was accepted and read in two requests without a message.

### Tests

- The fault proxy `tests/rewrite/helpers/udp_fault.py` takes the number of replies that it changes (`--mutations`). The request sizing cell has the cases `unreadable-once` and `unreadable-always`, and the native adapter cell checks that a SET whose reply cannot be parsed is not sent again before its timeout.
- The fault proxy has the mode `malformed-size`, which cuts the replies to the read of `snmpEngineMaxMessageSize.0`. The native adapter cell has the cases `size-unreadable-once` and `size-unreadable-always`.
- The subscription cell has the cases `each-reply`, `deadline-late`, `deadline-silent`, `deadline-set` and `silence-return`, the IPC program checks which request the worker takes as stale, and the scheduler program has the cells `silence-order`, `silence-smallest`, `silence-limit`, `silence-late-round`, `silence-single`, `silence-write`, `silence-ends`, `silence-marked` and `silence-marked-limits`. The subscription cell also has the case `first-return`, and its case `wrong-records` checks the rejected marks.
- The fault proxy takes `--damage-pdu`, which makes the PDU of an SNMPv1 or SNMPv2c reply unreadable. The request sizing and native adapter cells use it for the second send and the second size read of those versions.
- The case `wake-loop` judges the hand-over of a burst of records by the order of the calls of the servicing thread, which `gdb` records. The case needs `gdb`.
- The negative-control rows of the record cases that `test_records.bash` runs use that script, so they test the checks of the matrix cells.
- `tests/performance` tests the tools of the measurements against changed copies, and `tests/book` checks the built book.

### Documentation

- The book is revised to the code of `0.2.0`, and the localized key procedure is four task pages.
- The book is about half as long: it keeps commands, values, limits, alarms, and procedures, and leaves out the internal verification detail. The pages [Why snmp3](docs/why-snmp3.md), which states the goals and the measured differences from the earlier module, and [When a value does not arrive](docs/value-troubleshooting.md) are part of it.
- The pages [Compare the module with the legacy module on two units](docs/snmp-performance/comparison-procedure.md) and [Hold an IOC while a relay loses a unit](docs/snmp-performance/relay-loss-procedure.md) use the new tools of `docs/snmp-performance/tools`: switches of the UDP relay that drop, delay or damage, measures of a start, a steady run and a return, and `compare_hold.bash` with `compare_judge.bash`.
- Two measurement tools are corrected: the module database tool counts an unanswered request as lost, and the direct sweep tool ends each request once.
- The build of the book fails on an mdBook error and on a broken internal link.

### Verification of the release

- The test matrix passed all 98 cells on Debian 13 with EPICS Base 7.0.10 and with 7.0.11. On Rocky Linux 8.10 with Base 7.0.10 it passed 97 cells, and `mib-tools` is not applicable there. The module sources of the release are those of these runs. Later changes touched the tests only, and the changed checks ran again.
- On Debian 13 with Base 7.0.11 each of the 163 negative controls was detected. On Rocky Linux 8.10 with Base 7.0.11 the 79 rows of the record cases that changed last were detected.
- The tests of the book check and of the measurement tools passed, and each changed copy was detected.
- On the two laboratory units, one APC NMC2 and one NMC3 sharing one IOC built on Base 7.0.11, with GET requests only: a run of 300 s had no alarm event and no error line, with a median interval of new `EngineTime` values of 1470 ms on the NMC2 unit and 1000 ms on the NMC3 unit. With the requests to the NMC2 unit stopped at a UDP relay for 300 s, its records showed `no reply`, the other unit was read without alarm, and all records of the stopped unit were valid again 3.3 s after the relay forwarded again. No SET was sent to a unit for this release.

### Compatibility

- A configuration, a database, a record link and the lines of the report work as in `0.2.0`, except that a declared group above the frame limit by the full result record size is rejected. A link of a subscription record also takes the word `first`.
- The records of a subscription of more than `maxVarbinds` objects process at different times in a round; a database that relies on `PHAS` across them must be checked.
- The worker and the IOC are installed together from one build, and the shared libraries keep their SONAME.

### Known limits

- The known limits of `0.2.0` still hold unless this entry changes them.
- On Rocky Linux 8.10, only the negative-control rows named above ran with Base 7.0.11; the whole matrix ran there with Base 7.0.10.

## 0.2.0 — Worker Kept Through Unsent Deadlines And Per-Unit Startup

This release takes up the known limits of `0.1.0`. The worker of an address keeps running when requests reach their deadline before they are sent or while a unit does not answer the engine discovery, the queue of an address takes the records of a PDU by default, and an IOC of several units loads one startup file per unit.

### Product

- A batch of which no byte has entered the worker channel when a member reaches its deadline is taken back: the expired members end with their deadline and the others return to the front of the queue. Before, such a batch stopped the worker, and with at most four starts in 60 s per address a few such stops left the address without a worker.
- A worker that opens an SNMPv3 session without a fixed engine ID, or checks the engine ID of a localized-key profile, waits in the engine discovery no longer than the time left to the deadline of its batch, so it retires the batch and keeps running while the unit does not answer. Before, it could wait the whole `timeoutMs x (retries + 1)`, beyond the deadline and its grace of 1 s, and was stopped; with the profile of the laboratory units, about every 12 s.
- The default byte limit of the queue of an address is 16777216; the default count limit stays 1024, and the capacity of an octets value stays 1048576 bytes. The byte limit accounts for admitted charges and reserves no storage. The two generations of the 396 bindings of one PDU of the APC application charge 4341152 bytes, which the former default of 1048576 refused while the unit did not answer.
- The unit file `iocsh/snmp3Unit.iocsh` is installed. An IOC that serves several units loads it once per unit with `iocshLoad` before `iocInit`; each load defines one SNMPv3 session at `authPriv` with localized keys and its subscription, and leaves the units of earlier loads defined. The file begins with `on error break`, so a load with a macro that is not given fails instead of starting the IOC without that unit.

### Documentation

- `docs/snmp-rewrite-config.md` has the section "One startup file per unit" with the macros of the unit file.
- `docs/snmp-worker-reference.md`, `docs/snmp-rewrite-contract.md` and `docs/snmp-record-behavior.md` state the default byte limit of 16777216; `docs/snmp-worker-supervision.md` and `docs/snmp-record-behavior.md` the withdrawal of an unsent batch; `docs/snmp-native-transport.md` the bound of the discovery wait.
- `docs/introduction.md` and `docs/snmp-rewrite-contract.md` name the limit of the compatibility serial-number `lsi` record with its condition: it holds only on a Base 7.0.10 without the EPICS-env site patch `7.0.10-site03-lsi-udf`.

### Tests

- The negative controls run from one table, `tests/rewrite/mutations/controls.json`, through the Perl runner `tests/rewrite/controls.pl`, which records each control as Killed, Survived or Incomplete; the test matrix calls it, and the Python harness is removed. Both harnesses killed every control they shared on one sanitizer build.
- The 5 ms drain check of the case `stop-enqueue-failed` reads the time from the last completion to the close of callback entry, not to the return of the stop, which includes a write to standard output. This was the failure of `ctl-d7-controls` named in the known limits of `0.1.0`.
- The recovery cell checks the withdrawal of an unsent batch and the bounded discovery wait, each with a negative control.

### Verification of the release

- On Debian 13 the test matrix passed with all 98 cells; on Rocky Linux 8.10 it passed with 97 cells, and `mib-tools` is not applicable there.
- On the two laboratory units, one APC NMC2 and one NMC3 sharing one IOC: with the link of the NMC3 unit cut for about five minutes, every input record of that unit showed `no reply`, the other unit was read without alarm, and the records of the cut unit were read again 21 s after the command that restored the link, with the IOC left running.
- In three matched runs of 300 s against the earlier module on the same units: no alarm event on any input record and no error line in the IOC log of this module; the median interval of new `EngineTime` values was 1487 ms against 1970 ms on the NMC2 unit and 1000 ms against 1248 ms on the NMC3 unit; every input record that the earlier module fills was filled, and the values that did not change were equal. The SET of outlet 8 succeeded and was restored through the earlier module on one unit and through this module on both units.

### Compatibility

- A configuration, a database, a record link and the lines of the report work as in `0.1.0`. An application that sets `snmp3QueueLimit` keeps its limits; one that relied on the former default of 1048576 bytes now has 16777216.
- The worker and the IOC are installed together from one build, as before.
- The shared libraries keep the SONAME of `0.1.0`.

### Known limits

- The known limits of `0.1.0` still hold unless this entry changes them.
- A worker is still started at most four times in 60 s per address; the deadline of an unsent batch and the discovery wait no longer stop it. On the laboratory units the records of a unit whose link was restored were read again 21 s after the command, within the 20 to 22 s of `0.1.0`.
- The compatibility serial-number `lsi` record of the APC application keeps `UDF=1` with a valid value only on a Base 7.0.10 without the EPICS-env site patch `7.0.10-site03-lsi-udf`.
- The unit file serves one form of unit, SNMPv3 at `authPriv` with localized keys; a unit of another form is defined by `snmp3Session` directly. The IOC shell prints each line of the unit file with its macros expanded, so the console shows the key file paths and the key engine ID of every unit, though not the keys.
- Record `TIME` is the time the record was processed, not the time the reply arrived.
- Localized keys are made for MD5 and SHA with DES and AES-128 only.
- The sustained second-client criterion of `0.0.1` is not met; performance work is deferred.

## 0.1.0 — Replacement For The Earlier SNMP Module

This release gathers the entries `0.0.2` to `0.0.15`. On the two laboratory units, one APC NMC2 and one NMC3 read by the APC application, the module reads the same signals as the earlier EPICS SNMP module, with no more errors and a response that is not slower, fills every input that the earlier module fills, and sets an output as it does. Each item below names the entry that holds its full description.

### Product

- Records show the cause of a failed request in `AMSG`: `no reply` while a unit does not answer (`0.0.14`), `tooBig` and `unreadable rejection` (`0.0.3`), `<status> index <n>` for an error status of the unit (`0.0.4`), `request not admitted` for a request that the queue of its address does not take (`0.0.12`), and `engine ID changed: restart IOC` or `engine ID unverified: restart IOC` for another responder at the address (`0.0.4`, `0.0.11`).
- A unit that returns after a power or network loss is read again without a restart of the IOC; an SNMPv3 session is started again after repeated timeouts (`0.0.4`).
- Output records complete on the result of their SET (`0.0.4`).
- An IOC is configured by shell commands with objects named by MIB, and records with `SCAN=I/O Intr` read through subscriptions that send the next request when the period has passed and the earlier result was processed (`0.0.7`). Two programs check a database against the MIB and draft one (`0.0.8`).
- Requests are sized from the message size of the unit, read when a session opens (`0.0.10`), and halved when a unit rejects one as too large (`0.0.3`); consecutive instances of one column are read with one GETBULK (`0.0.9`).
- SNMPv3 profiles can hold localized keys in place of passphrases, with the program `snmp3LocalizedKey.pl` (`0.0.11`).
- The state of the module and of each endpoint is offered as records (`0.0.6`).
- The shared libraries carry a versioned name and SONAME (`0.0.5`); the module builds with Net-SNMP 5.8 and 5.9 (`0.0.13`) and with compilers whose default language is C++14 or C++17 (`0.0.15`).

### Documentation

- The mdBook book is organized around user guides; `docs/installation-procedure.md` installs the module from a release tag.

### Verification of the release

- On Debian 13 the test matrix passed with all 98 cells; on Rocky Linux 8.10 it passed with 97 cells, and `mib-tools` is not applicable there.
- On the two laboratory units, one APC NMC2 and one NMC3 sharing one IOC: with the link of one unit cut for about five minutes, every input record of that unit showed `no reply`, the other unit was read without alarm, and the records of the cut unit were read again after the restore with the IOC left running.
- In three matched runs of 300 s against the earlier module on the same units: no alarm event on any input record and no error line in the IOC log of either module; the median interval of new `EngineTime` values was 1472 ms against 1954 ms on the NMC2 unit and 1000 ms against 1279 ms on the NMC3 unit; every input record that the earlier module fills was filled, and the values that did not change were equal. The SET of outlet 8 succeeded and was restored through the earlier module on one unit and through this module on both units.

### Compatibility

- A configuration file and the record link `@binding=<id>` of `0.0.1` work as before. The worker and the IOC are installed together from one build.
- `snmp3WorkerPath` is called before `snmp3Load` (`0.0.2`).
- A consumer built from `0.0.5` on names `libsnmp3.so.1`.
- Records that failed with an empty `AMSG` in `0.0.1` carry one of the messages above.

### Known limits

- The known limits of the entries `0.0.2` to `0.0.15` still hold unless a later entry changes them; among them, the module ships no MIB file, and a MIB that imports standard modules needs them in a place the IOC names or in the directories of the system (`0.0.7`).
- The queue of an address holds 1024 requests and 1048576 bytes unless `snmp3QueueLimit` sets others, and its limits must cover two generations of each record handle. In the checks of this release the 164 input records of one unit exceeded the default bytes while the unit did not answer, and records of a subscription then showed `request not admitted`; with `snmp3QueueLimit` of 16777216 bytes for the address they showed `no reply`. An application with some hundred records per unit sets the limit as `docs/snmp-rewrite-config.md` states.
- While an SNMPv3 unit does not answer, the worker of its address waits in the engine discovery and the open of the session, can be stopped at the deadline of its requests, and is started at most four times in 60 s per address (`0.0.14`); the records of a unit that returns can then stay in alarm until the worker is started again. On the laboratory units the records were read again 20 to 22 s after the command that restored the link.
- One run of the Debian 13 matrix failed the cell `ctl-d7-controls` once: a drain waited 11053 us against a bound of 5000 us. The failure was not reproduced in 40 further runs of that case or in the next complete run of the matrix.
- The thread sanitizer runs the test programs of the module in the cell `tsan` of the test matrix, on Debian 13 and Rocky Linux 8.10, where the cell passed in the checks of this release. EPICS Base and Net-SNMP are not instrumented, and the lock-order reports of Base at IOC shutdown that the cell meets are listed with their reason in `tests/rewrite/tsan.supp`.
- Record `TIME` is the time the record was processed, not the time the reply arrived.
- Localized keys are made for MD5 and SHA with DES and AES-128 only (`0.0.11`).
- The sustained second-client criterion of `0.0.1` is not met; performance work is deferred.
- The compatibility serial-number `lsi` record of the APC application can keep `UDF=1` with a valid value (`0.0.1`).

## 0.0.15 — Worker Link Under C++14

### Product

- `snmp3Worker` links at every optimization level with a compiler whose default language is C++14, such as gcc 8 of Rocky Linux 8.10. The worker passed a static constexpr member, the longest interval between new starts of the session of an SNMPv3 endpoint whose requests end without a reply, to `std::min`, which takes its arguments by reference; C++14 then needs a definition of the member outside its class, which the worker did not have, so a build without optimization (`HOST_OPT=NO`) or with the sanitizers stopped at the link of `snmp3Worker`. The worker passes a copy of the value, which needs no definition under C++14 or C++17.

### Documentation

- `docs/installation-procedure.md` installs the module from a release tag and checks the build with the fixture agent and one input record.

### Tests

- The tests run on Rocky Linux 8.10 with bash 4.4, Perl 5.26, Net-SNMP 5.8 and Python 3.9 of the package `python39`; the Python 3.6 of the system is not supported. The cells `module-state`, `record-startup`, `record-ca` and `native-adapter`, which failed there, pass, and the sanitizer builds define `SNMP3_ADD_MIBFILE_STREAM` below Net-SNMP 5.9 as the product build does.
- The cell `tsan` classifies a report by the first frame of its access and lock stacks outside the interceptor of the thread sanitizer as well as by its summary line, so the reports of EPICS Base that `tests/rewrite/tsan.supp` lists are classified with the summary line of gcc 8 too; a report with a frame of the module still fails the cell.

### Compatibility

- A configuration, a database, a record link and the lines of the report work as in `0.0.14`. The least interval between new starts of the session of an SNMPv3 endpoint whose requests end without a reply keeps its values: 0.02 s, doubled with every new start up to 15 s, and set back by a reply that completes or carries an error status.

### Known limits

- Observed on 2026-12-09 on a Rocky Linux 8.10 test host (gcc 8.5.0): the build with `HOST_OPT=NO` and the sanitizer build of `snmp3Worker` fail before the change and link after it. With gcc 14.2 of Debian 13, whose default is C++17, the defect does not occur, and the change was checked there only for unchanged results of the cells.
- On Rocky Linux 8.10 the tests ran at this version for the four cells above and for the stages `instrumented` and `controls`; the other cells of the stage `ordinary` and the stage `load` were not run there at this version.

## 0.0.14 — Message Of A Unit That Does Not Answer

### Product

- While a unit does not answer, every record of its endpoint shows `COMM` / `INVALID` with the `AMSG` text `no reply`. Before, only the request that waited for its timeout carried `no reply`; the requests of the other records queued behind it on the address and ended at their deadline, with `deadline before send` or with no message, so most records of a silent unit named the queue.
- An endpoint is silent from a request that ends with a native timeout until a result that its unit answered: a completed request, an error status, a security failure, a changed engine ID or a rejected response. While it is silent, a request of it that times out or reaches its deadline, sent or not, carries `no reply`. The first result that the unit answers ends the state, and the records are without alarm again with no restart of the IOC.
- The state belongs to the endpoint and not to the IP address: a request of an endpoint that answers keeps `deadline before send` when it reaches its deadline unsent, also behind a silent endpoint at the same address.
- `docs/snmp-record-behavior.md`, section "Deadline path of a request", states the rule.

### Compatibility

- A configuration, a database, a record link and the lines of the report work as in `0.0.13`. Only the `AMSG` of a request of a silent endpoint that reaches its deadline changes, from `deadline before send` or empty to `no reply`; its alarm stays `COMM` / `INVALID`. A client that tells a silent unit by `deadline before send` must read `no reply`.

### Known limits

- The requests that reach their deadline before the first timeout of the endpoint has ended keep `deadline before send`; this follows from the code and was not seen in the checks.
- The checks ran on a fixture agent with 24 records per endpoint. The case of two endpoints at one IP address, one silent and one answering, was not run.
- A request that reaches its deadline after it was dispatched and before a byte of it has left stops the worker of its address, and a worker is started at most four times in 60 s per address, so four such requests leave the address without a worker for up to 60 s. This was seen with record deadlines of 1 ms, and once in each of 3 of 10 IOC runs with record deadlines of 50 ms on an agent whose responses were delayed by 120 ms; it is not changed by this version.

## 0.0.13 — Build With Net-SNMP 5.8

### Product

- The module builds and installs from one source with Net-SNMP 5.8, the version of Rocky Linux 8.10, and with Net-SNMP 5.9. Net-SNMP before 5.9 declares `add_mibfile` with a third argument; `snmp3App/native/Makefile` reads `net-snmp-config --version` and defines `SNMP3_ADD_MIBFILE_STREAM` for `NativeProbe.cpp` below 5.9, and the program then passes no stream in that argument.
- A MIB file named by `snmp3Mib` is read the same way with both versions: its module is registered under its name and read when a name asks for it, a module it imports from a later place is found, and of two places that hold one module the one the IOC names first is used.

### Compatibility

- A configuration, a database, a record link and the lines of the report work as in `0.0.12`. With Net-SNMP 5.9 the program is built from the same call as before.

### Known limits

- Observed on 2026-12-07 on a Rocky Linux 8.10 test host (gcc 8.5.0, `net-snmp-devel` 5.8-33.el8_10, EPICS Base 7.0.10): the module built and installed with no error or warning, and the case `probe` of the MIB tools cell passed. The other cells, the sanitizer stages and the cell `tsan` were not run on that host, and the installation by the documented procedure on a clean Rocky Linux 8.10 host was not run.
- The declaration of `add_mibfile` was read in Net-SNMP 5.8, 5.9.1 and 5.9.4; 5.9.0 was not checked, and the build takes it as 5.9.

## 0.0.12 — Message Of A Refused Admission

### Product

- An input record of a session whose request the runtime does not admit shows `READ` / `INVALID` with the `AMSG` text `request not admitted`, and an output record so refused shows `WRITE` / `INVALID` with the same text; the value of the input record stays and the unit is not written. The runtime refuses a request when the queue of its address is full for its count or its bytes, when its value or result does not fit its object or the transfer frame, and when it has closed its admission. A record of a subscription shows the same text, as before.
- A request of a session that the module refuses on its own state before the request reaches the runtime, as in an IOC whose runtime failed before it started, keeps `READ` / `INVALID` or `WRITE` / `INVALID` with no message, as before.
- `docs/snmp-record-behavior.md` has the section "A request that is not admitted": the place and the charge of a request in the queue of its address, the limits that the sessions and subscriptions of one IP address share, and what each kind of record shows.

### Compatibility

- A configuration, a database, a record link and the lines of the report work as in `0.0.11`. Only the `AMSG` of a refused record of a session changes, from empty to `request not admitted`.

### Known limits

- The message does not tell which limit refused the request; the queue lines of `snmp3RuntimeReport` show the count and the bytes of each address.

## 0.0.11 — SNMPv3 Localized Keys

### Product

- An SNMPv3 profile can hold localized keys in place of passphrases, so that the IOC host holds no passphrase: `authKeyFile` and `privKeyFile` name the key files, and `keyEngineId` names the engine ID the keys were made for, in the configuration file and as options of `snmp3Session` and `snmp3Options`. A key file holds a key of 16 to 64 bytes as hexadecimal text with one optional line end, and gets the owner and mode checks of a passphrase file.
- The loader rejects a profile that holds a passphrase file and a key file, a key profile without `keyEngineId` or with `securityEngineId`, a second endpoint that names a key profile, and a key file of other content. For a session of `snmp3Session`, a key file is checked when its command runs and the rules between fields when the sessions are completed at `iocInit`, as for the other fields.
- Before it opens a session of a key profile, the worker asks the unit for its engine ID and compares it with `keyEngineId`. Under another engine ID it opens no session and sends no GET or SET: the endpoint is `unverified`, its records show `engine ID unverified: restart IOC`, and the IOC log has one `snmp3 engine:` line. An endpoint of a key profile whose unit returns with another engine ID while the IOC runs is `unverified` too, because it cannot be asked under authentication. The worker gives the keys to Net-SNMP as localized keys and derives nothing from a passphrase for this form.
- The Perl program `snmp3LocalizedKey.pl` is installed into `bin/<arch>`. It reads the authentication and the privacy passphrase from separate files of the user with no group or other permission bits (one file may serve both), localizes the keys for one engine ID (RFC 3414; MD5 or SHA, with DES or AES-128), writes `auth.key` and `priv.key` of mode 0600 into an existing directory without replacing a key file, and prints the profile fields as one line of JSON. It exits with 0 when it wrote the keys, 1 when a file or the directory was rejected, and 2 for a command line error.
- The procedure page `docs/localized-key-procedure.md` covers the passphrase files, from a legacy `ver3.txt` or from the terminal, the reading of the engine ID, the key files and their installation, the rotation, an engine ID change, and the secret scans of the repository.

### Compatibility

- A profile of passphrase files works as in `0.0.10`. A configuration, a database, a record link and the lines of the report work as before.
- The worker and the IOC of one release are installed together, as before: the profile that the IOC sends to the worker has three more fields, the two keys and the key engine ID.

### Known limits

- A key profile serves one endpoint, because a localized key is valid for one engine ID. A unit with another engine ID needs new keys and a restart of the IOC.
- The program computes keys for MD5 and SHA with DES and AES-128 only.
- A profile of passphrase files keeps the passphrase bytes in the memory of the IOC and the worker, as before.
- Observed on 2026-12-03 with the two laboratory units (one APC NMC2 and one NMC3, SNMPv3): both accept keys made by the program with SHA and AES-128. A configuration that held only keys read the records without alarm; with one byte of a key changed, every input record of that unit was COMM/INVALID and took no value, while the endpoint stayed `normal`. Other algorithms were not run on the units, and the rotation and the steps of the procedure on the IOC host were not run as such.

## 0.0.10 — Message Size Read From The Unit

### Product

- When a session opens, the worker reads `snmpEngineMaxMessageSize.0` of the unit (SNMP-FRAMEWORK-MIB) with one GET, for every version, with the timeout and the retries of the profile. The session uses the lower of the value read and `maxMessageSize` (default 1472, which stays the upper limit) as its message size, never less than 484. A unit that does not report the value (no reply, an error, an exception, or a value that is not a positive integer) leaves `maxMessageSize`, and the read never fails the open. An SNMPv3 request carries the size used as `msgMaxSize`; a request of SNMPv1 or SNMPv2c has no such field.
- `snmp3RuntimeReport` prints a new line `snmp3 size: id=<endpoint> unit=<value>` after each `snmp3 endpoint:` line. The value is the number the unit reported, `unread` when the unit did not report it, or `unknown` before a request of the endpoint has completed. `snmp3Endpoint.db` has a new record `$(P)MessageSize` (`longin`) with the same number, 0 for the last two.

### Compatibility

- The lines of the report and the records of `0.0.9` are as before; the new line and the new record are added. A configuration, a database and a record link work as before. A session sends one more GET when it opens, and the open of a session of a unit that does not answer waits for the timeout and the retries of the profile once more.
- The worker and the IOC of one release are installed together, as before: the result record that the worker sends to the IOC has a new field and is 52 bytes before its value, not 48.

### Known limits

- The number of values of a request is not limited from the value read; a unit that rejects a request as too large still halves it, as in `0.0.3` and `0.0.9`.
- The read is part of the open of every session; a session of an SNMPv1 or SNMPv2c endpoint is opened once for each start of a worker, and an SNMPv3 session is opened again after repeated timeouts. That a session opened again reads the value again follows from the code and was not shown by a case.
- Observed on 2026-11-23 with the two laboratory units (one APC NMC2 and one NMC3, SNMPv3 only): both report a value larger than 1472, so their sessions use 1472, and the value read equals the one the Net-SNMP client reads. The case that lowers the size was shown with the fixture agent only. SNMPv1 and SNMPv2c were shown with the fixture agent only, because the recorded configuration of the units holds no community.

## 0.0.9 — GETBULK Table Reads

### Product

- A request is sent as one GETBULK when its values are consecutive instances of one column (the same object identifier but the last arc, which rises by one from each binding to the next) of an SNMPv2c or SNMPv3 endpoint. The request names the instance before the first one and asks for as many rows as the request has values. Any other read request, and every read request of an SNMPv1 endpoint, is sent as one GET as before; a write is sent as one SET as before. The records, the databases and `group` do not change.
- Each row of the reply reaches the binding that has its object identifier, not the binding at its position. A row the unit leaves out between two rows it answers is NoSuchInstance for its binding. A row that is not of the column, or the end of the MIB view, ends the rows, and the bindings left are NoSuchInstance. A reply with fewer rows than were asked and neither of these is taken as a tooBig reply: the records show `tooBig` and the request size of the address is halved as for any tooBig reply.
- `snmp3RuntimeReport` prints a new line `snmp3 bulk: address=<n> bulks=<count>` after the `snmp3 batch:` line of each address, and `snmp3Endpoint.db` has a new record `$(P)Bulks` (`longin`) with the same number: the requests handed to the worker as one GETBULK since the IOC started. A request that the worker then does not send, as when an SNMPv3 unit does not answer the request for its engine ID, is counted too.

### Compatibility

- The lines of the report and the records of `0.0.8` are as before; the new line and the new record are added. A configuration, a database and a record link work as before.

### Known limits

- Only a request whose values are all consecutive instances of one column is sent as GETBULK. A group that mixes columns is read with one GET.
- The Net-SNMP agent answers `genErr` when a GETBULK reply would not fit the message size of the request, and does not cut the reply; the module reports that status and does not halve the request size for it. A unit that cuts the reply is handled as described above.
- Observed on 2026-11-21 with the two laboratory units (one APC NMC2 and one NMC3, SNMPv3): both answer GETBULK; a request for 61 rows of an outlet column read with `snmpbulkget` was answered with 52 rows and no error status, so these units cut a reply that does not fit; both report 2000 for `snmpEngineMaxMessageSize.0`. The module read the 24 rows of an outlet column from each unit with one GETBULK, without alarm and with the values of `snmpbulkget`. A request of more rows than one reply holds was not run through the module on the units.

## 0.0.8 — MIB Tools

### Product

- Two Perl programs are installed into `bin/<arch>` beside `snmp3NativeProbe`, which they find through their own location; `--probe` names another probe. They read MIB files and a database and contact no unit.
- `snmp3MibCheck.pl [--probe PATH] [--mib PLACE]... [--system DIR] DATABASE...` checks the records with `DTYP` `snmp3` whose link names an object as `MODULE::name.index`. It resolves the names in one run of the probe and prints `FILE:LINE: RECORD: CLASS: TEXT` for each record the IOC would reject because of its MIB name, its access or its type. The classes are `name`, `module`, `object`, `index`, `type`, `read-only` and `not-readable`. The exit status is 0 for a database without findings, 1 for findings and 2 for a fault of the call or of the probe. Comments are skipped, and names and values written without quotes, with or without macros, are read.
- `snmp3MibDraft.pl [--probe PATH] [--mib PLACE]... [--system DIR] [--index FIRST..LAST] MODULE::name...` writes the draft of a database on the standard output. Each object gets an input record, and an output record `<name>_Set` when its access allows writing; a column of a table gets the records for each index of the range. The record type comes from the declared type, `DESC` is the description cut to 40 bytes, units of at most 15 bytes become `EGU`, longer units and the labels of an enumerated integer stay in comments, and the text is written as UTF-8.
- `snmp3NativeProbe --describe SYSTEM PLACES NAME...` returns, for each `MODULE::name` without an index, whether it is a scalar or a column, its type and access, its description, its units and the labels of an enumerated integer. The output of `--resolve` and `--capabilities` is unchanged.

### Compatibility

- The commands, the records and the output of the probe of `0.0.7` work as before. The release adds the two programs and the probe mode.

### Known limits

- The checker takes over the rules of the IOC for the MIB name, the access and the type only. A record can still be rejected for the fields of its record (`LINR`, `OOPT`, `SIZV`, the waveform), the grammar of its link, `SCAN` or a subscription. A link that holds a macro and a record whose `DTYP` is written as a macro are not checked.
- The draft is a starting text: the names of the records, the scan and everything the MIB does not state are for the author. A column of a table whose rows have more than one index, or an index that is not a number, gets only the one arc given with `--index`, which names no row; the author completes those links.
- The programs were tested with a fixture MIB, the PowerNet MIB and the TRIPPLITE MIBs, and the drafts were loaded in an IOC that reads the fixture agent. No laboratory unit was contacted, because the programs contact none.

## 0.0.7 — Shell Commands, MIB Names and Reply-Driven Records

### Product

- An IOC can be configured by shell commands, without a JSON file: `snmp3ProbePath`, `snmp3Session name address [options]`, `snmp3Options pattern [options]`, `snmp3Subscription name session period`, `snmp3Mib path [system]` and `snmp3Show pattern verbosity`. The options are the fields a profile has in the file, with the same names, defaults and ranges, and every value belongs to one session. A file and commands in one startup script give one configuration.
- A record link can name its object: `@<session or subscription> <object> [type=..] [deadline_ms=..] [group=..] [systemInfo]`. The object is a numeric identifier with `type=`, or `MODULE::name.index`, whose identifier, type and access come from its MIB.
- MIB names are resolved by the probe in one run when `iocInit` begins; the IOC process reads no MIB. A module is taken from the first place that holds it: the places of `snmp3Mib`, the `mibs` directory the module installs, then the directories of the system. `snmp3Show <pattern> 1` prints the place and file of every module that was read.
- A subscription is a set of read objects of one session with a period. The module sends one request for them when the period has passed and Base has processed the records of the request before it. A record with `SCAN=I/O Intr` reads through a subscription and takes one result per processing, with the value, alarm and message a request of the record itself gives. A unit that answers later than the period is asked again as soon as its reply was processed.
- The state records of `DTYP` `snmp3 state` accept `SCAN=I/O Intr`: they process when a state the module shows changes, and once when Base begins to scan.
- A record is rejected at initialization, and named on the standard error, when its name does not resolve, is no object or carries no index, when its record type cannot hold the type, when it writes an object the MIB declares read-only or reads one declared not readable, and when its `SCAN` does not fit its link: `I/O Intr` needs a subscription, and a subscription takes input records with `I/O Intr` and no `group=` label.

### Compatibility

- A configuration from a JSON file and the link `@binding=<id>` work as before.
- `deadline_ms` is optional on both link forms. Without it the budget is `2 x timeoutMs x (retries + 1) + 1000` ms, at most 600000. A link `@binding=<id>` without `deadline_ms` was rejected before and is accepted now.
- The module installs a directory `mibs/` with a note and no MIB file; `make uninstall` removes it.
- The records of `0.0.6` keep their behavior. The macro `SCAN` of the two state databases keeps `1 second` as its default.

### Known limits

- The module ships no MIB file. A MIB that imports standard modules needs them in a place the IOC names or in the directories of the system.
- A subscription with more records than the count limit of the queue of its address is not admitted, and its records carry READ/INVALID with `request not admitted`; `snmp3QueueLimit` raises the limit.
- The reports of the module print to the standard output of the IOC process, which the output redirection of the IOC shell (`command > file`) does not move.
- On the laboratory units the commands, the names and the subscriptions were run read only. A SET through a link that names its object was run against the fixture agent only.

## 0.0.6 — Module State Records

### Product

- The module installs two databases into `db/`. `snmp3Runtime.db` gives `$(P)RuntimeState`, the state of the module. `snmp3Endpoint.db`, loaded once per endpoint with the macro `ENDPOINT`, gives `$(P)PeerState`, the state of the endpoint after a responder showed another engine ID (`normal`, `changed`, `unverified`), and `$(P)BatchLimit` and `$(P)BatchSplits`, the request size of its address. `changed`, `unverified`, `IncompleteStopped` and `Failed` carry MAJOR.
- The records read the state the IOC process holds and send nothing to a unit. They have `PINI=YES` and a periodic scan, 1 second unless the macro `SCAN` sets another period, so a change is visible at most one scan period late.
- `snmp3RuntimeReport` prints one `snmp3 endpoint:` line per endpoint with its `id`, the number of its address, its state and, once the state is settled as `changed` or `unverified`, the time of the change.

### Compatibility

- `dbd/snmp3.dbd` gains the device support `snmp3 state` for `mbbi` and `longin`. The records of `DTYP="snmp3"` are unchanged.
- The lines that `snmp3RuntimeReport` printed before keep their text; the `snmp3 endpoint:` lines follow the worker lines.

### Known limits

- The state records do not offer `SCAN=I/O Intr`.

## 0.0.5 — Shared Library Names

### Product

- The three shared libraries of the module are installed under a versioned name, the way EPICS Base installs its own: `libsnmp3.so.1`, `libsnmp3Wire.so.1` and `libsnmp3Native.so.1` are the libraries, each with its own name as SONAME, and `libsnmp3.so`, `libsnmp3Wire.so` and `libsnmp3Native.so` are links to them.
- The number is the ABI number of the module, `SHRLIB_VERSION` in `snmp3App/src/Makefile` and `snmp3App/native/Makefile`. It is one number for the three libraries, independent of the release number, and raised only for an incompatible change of an interface that a release has promised. It stays 1 until `1.0.0`.

### Compatibility

- A consumer built before this version names `libsnmp3.so` and keeps starting through the link.
- A consumer built from this version on names `libsnmp3.so.1` and does not start against an installation that holds only another ABI number.

## 0.0.4 — SET Outcome

### Product

- A request that the unit answers with an error status other than tooBig sets the alarm message of its records to the name of the status and the error index, as `<status> index <n>` (for example `wrongType index 1`), for a SET and a GET alike.
- The SET path is qualified for `ao`, `longout`, `int64out`, `stringout` and `lso`: an output record stays active until the result of its SET arrives, a refused SET is WRITE/INVALID with the message above, and a SET without a reply is COMM/INVALID with `no reply`.
- Consecutive writes to one record follow EPICS Base: a put that waits for completion is sent on its own, in order, and plain puts that arrive while a request of the record is pending are merged into one further SET with the latest value. The module keeps no queue of values of its own.

### Included and not yet verified on a unit

This version also holds the recovery of a unit that returns, which is verified with the fixture agent and waits for the runs on the laboratory units before it is closed:

- After 2 consecutive requests without a reply the worker starts the SNMPv3 session of the endpoint again and drops the remembered engine time, so a unit that returns with its engine time behind the remembered one is synchronized again. A unit that has not answered since the IOC started carries `no reply`.
- A responder with another engine ID at the address puts the endpoint into the state `changed` or `unverified` until the IOC is restarted: no SET is sent and no value is taken, except bindings marked `systemInfo` in the state `changed`; the records carry `engine ID changed: restart IOC` or `engine ID unverified: restart IOC`, the IOC log holds one `snmp3 engine:` line, and `snmp3RuntimeReport` prints a `snmp3 peer:` line per address.
- The binding field `systemInfo` marks system information of a unit.

### Compatibility

- A sent request that fails with an error status now carries an alarm message where the field was empty before.
- The worker and the IOC must come from the same build: the binding of the worker bootstrap carries the system information mark, and a result may carry the native outcome 13.
- A unit that does not answer the question for its engine ID ends as a timeout, where it was an open failure.

### Known limits

- A SET that a unit answers with tooBig was not run; it takes the path of a read request.
- SNMPv1 and SNMPv2c carry no engine ID, so a replaced unit cannot be told apart there.

## 0.0.3 — Request Sizing

### Product

- When a unit rejects a request as too large, the scheduler halves the number of values per request of that address, rounded down and never below one, and keeps the lower limit until the worker of the address restarts. A tooBig reply and a timeout during which the library counted a reply it could not parse both count as a rejection; a timeout with no reply and every other error status leave the limit unchanged.
- A failed request sets the alarm message of its records to `tooBig`, `unreadable rejection`, or `no reply`.
- The profile field `maxMessageSize` (default 1472, range 484 to 65507) sets the message size that an SNMPv3 session advertises to the unit.
- `snmp3RuntimeReport` prints a `snmp3 batch:` line per address with the current limit and the number of reductions since the IOC started.
- A record that failed twice in a row with the same alarm message no longer keeps that message after its request succeeds.

### Compatibility

- The worker and the IOC must come from the same build: the profile of the worker bootstrap carries the new field.
- A sent request that fails with tooBig, an unreadable rejection or no reply now carries an alarm message where the field was empty before.

### Known limits

- In the device run, bindings without a `group` travelled one value per request in 4571 of 4574 object requests, and no request was rejected; a declared group of 61 values was rejected and then split.
- The count of unparsable replies rises on SNMPv3 sessions only; on SNMPv2c such a reply is reported as `no reply`, and SNMPv1 was not run.
- Endpoints with the same host address and different ports share one limit.

## 0.0.2 — Probe Environment

### Product

- `snmp3Load` launches the native probe with the same environment list as the worker, built by one function from the libraries of the worker executable, so the capability catalogue no longer depends on the IOC environment.
- `snmp3WorkerPath` must be called before `snmp3Load`. A load while no worker path is set, or with a worker for which `ldd` fails, is rejected before the probe starts, and a different worker path after a successful load is rejected.

### Compatibility

- A startup script that calls `snmp3Load` before `snmp3WorkerPath` is rejected: swap the two lines. The startup of an application repository must be changed the same way.

### Known limits

- The sanitizer options of a qualification run reach the worker only; the probe never receives them.
- Termination of the probe by a signal during the load is not covered by the checks.

## 0.0.1 — Baseline Release

First tagged state of the snmp3 module. It fixes the accepted scope and its limits as the reference point for later versions; it is not a completion claim.

### Product

- EPICS Base 7.0.10 device support for eleven record types, with the IOC linking only Base: Net-SNMP runs in one separate worker process per device address.
- Strict JSON startup configuration with per-file secret references, SNMP v1, v2c and v3 (USM) profiles, and a native capability probe.
- Per-address scheduling with bounded admission, declared request groups, deadlines and owned completion; a blocked device cannot stall IOC servicing or another address.
- Supervised worker lifecycle: bootstrap handshake, framed IPC, deadline containment, exact reap, and a stop sequence that drains Base callbacks before shutdown.

### Accepted scope

- GET-only monitoring of an identified APC PDU application: 385 application checks, 10 selected PVAccess checks and 124 startup checks passed on module `76eee8b`.
- Integration matrix and a 3600-second fixture load on module `c3246fb` across Debian 13, Rocky Linux 8.10 and 10.2, Ubuntu 24.04 LTS and 26.04 LTS; sanitizer products on Debian 13 and Rocky Linux 8.10.
- The product source of this tag is identical to module `76eee8b`.

### Known limits

- Application SET delivery, complete legacy equivalence and physical outage scenarios are not established.
- The single-pass device comparison meets its 1.5 ratio target (observed 1.23); the sustained second-client criterion of 1.25 is not met (observed 1.98). Performance work is deferred.
- The compatibility serial-number LSI record can retain `UDF=1` with a valid value (Soft Channel limitation).
- Shared libraries carry no ABI SONAME yet (#1).

### Documentation

- mdBook with architecture, procedures, references, design decisions and the PowerNet-MIB 4.6.0 review; the work register of that release ([`docs/milestone-6f015f8.md` at `ba6c558`](https://github.com/jeonghanlee/snmp3/blob/ba6c558a1118c792e769aed79ded7581538c3888/docs/milestone-6f015f8.md)) holds the product judgment, retrospective and the rule for writing the next goal.
