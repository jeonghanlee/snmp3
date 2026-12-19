# Documentation for the snmp3 module

snmp3 is a module for the Experimental Physics and Industrial Control System (EPICS). It reads and writes objects of the Simple Network Management Protocol (SNMP) from records of an input/output controller (IOC). It runs the Net-SNMP library in separate worker processes, one per device address, and keeps the IOC free of Net-SNMP code. This book explains how the module is built, configured, supervised, and verified.

## Scope

This book covers installing, configuring, starting, and operating the module: the architecture, startup configuration, record support contract, record request behavior, worker supervision, and SNMPv3 localized keys.

**Out of scope:** migrating an existing IOC database to snmp3, which the work register tracks outside this book, and the legacy SNMP module beyond [The operating problems behind snmp3](why-snmp3.md). Developer verification, performance, and design-decision records stay under `docs/` in the repository.

## Readers of this book

- **IOC engineers** install and configure the module and write records against it. Start with [Install the module from a release tag](installation-procedure.md), [Configure the module at startup](configure-procedure.md), and [Start the IOC and check the workers](start-ioc-procedure.md). Then read [Startup configuration](snmp-rewrite-config.md) and [Module contract and record support](snmp-rewrite-contract.md).
- **Module developers** change the module. Start with [The operating problems behind snmp3](why-snmp3.md), [Architecture](snmp-rewrite-architecture.md), and [Address worker supervision](snmp-worker-supervision.md), then inspect the design decisions, native transport notes, verification procedures, and [performance records](https://github.com/jeonghanlee/snmp3/blob/master/docs/snmp-performance/evaluation.md) in the repository under `docs/`.

## How the book is organized

| Part | Pages |
| --- | --- |
| Concepts | The operating problems behind snmp3, architecture, address worker supervision, record request behavior |
| Procedures | Install the module from a release tag, configure the module at startup, start the IOC and check the workers, create and rotate SNMPv3 localized keys |
| Reference | Startup configuration, module contract and record support, worker commands, limits and timers, glossary |

The book has no tutorial. Its readers know the system, configure, operate, or maintain an IOC, and look up one task or one value at a time. The module needs site hardware to run end to end, so no environment lets a reader follow one lesson and see each result. The pages are organized by task and by data set.

## Verification status of the module

Verification applies to identified builds and executed paths. The checks exercise the shipped IOC, address workers, native SNMP library, and Base records. Negative controls demonstrate failures when selected rules are removed.

| Qualified product | Environment | Verified scope |
| --- | --- | --- |
| Module `c3246fb`, EPICS Base 7.0.10 | Debian 13, Rocky Linux 8.10 and 10.2, Ubuntu 24.04 LTS and 26.04 LTS | Defined integration matrix and a 3600-second fixture load after 300 seconds of idle observation; functional requirements met and resource trends recorded |
| Separate instrumented products of `c3246fb` | Debian 13 and Rocky Linux 8.10 | Address sanitizer and undefined behavior sanitizer paths; these products do not supply performance measurements |
| Module `76eee8b`, APC application `96fa207`/`3314b1e` | Identified APC monitoring application with EPICS Base 7.0.10 | Accepted GET-only scope: 385 application checks, 10 selected PVAccess checks, and 124 startup checks |

The [qualification record](https://github.com/jeonghanlee/snmp3/blob/6f015f8aa1d6b8c7c92811d5a87ded0bac9228bf/docs/milestone-5dff352.md) identifies the products, executed cases, controls, and accepted limits. A qualified snapshot does not establish that every later build ran the same matrix. The entries of the releases `0.1.0` and `0.2.0` in the [change log](https://github.com/jeonghanlee/snmp3/blob/master/CHANGELOG.md) state, under "Verification of the release", what was run on each release.

Unfinished work and the next entry point are in the [work register](https://github.com/jeonghanlee/snmp3/blob/master/docs/milestone-0.2.0.md).

## Limits of product acceptance

- APC acceptance covers GET-only monitoring. It does not establish application SET delivery, complete legacy equivalence, or every physical outage scenario. Module-level SET support has separate verification. In the checks of the releases `0.1.0` and `0.2.0`, one outlet of each of the two laboratory units was set off and on again through this module, and the checks set no other object of a unit; see "Verification of the release" in the [change log](https://github.com/jeonghanlee/snmp3/blob/master/CHANGELOG.md).
- On a Base 7.0.10 without the EPICS-env site patch `7.0.10-site03-lsi-udf`, the APC compatibility serial-number long string input (LSI) record can keep its undefined flag at `UDF=1` despite a valid value, timestamp, and alarm state. With that patch, the record reads `UDF=0`. This observed Soft Channel limitation is distinct from the module's native LSI support; see [record validity](snmp-rewrite-contract.md#mapping-of-failures-to-alarms).
- The [grouped performance comparison](https://github.com/jeonghanlee/snmp3/blob/master/docs/snmp-performance/results.md#grouped-module-comparison-on-a-device) meets the single-pass target and fails the sustained second-client target. It does not establish a production speedup or predictable latency and CPU use.
- The thread sanitizer runs the module's test programs in the `tsan` cell of the test matrix, on the environments of the instrumented products (Debian 13 and Rocky Linux 8.10 by the policy of the matrix). EPICS Base and Net-SNMP are not instrumented; `tests/rewrite/tsan.supp` lists, with their reason, the Base lock-order reports at IOC shutdown that the cell meets. The recorded resource baseline establishes no leak check and no resource acceptance threshold.
- A worker is started at most four times in 60 s per address; a worker that stops more often leaves its address without a worker for the rest of that window.
- The unit file serves one form of unit, SNMPv3 at `authPriv` with localized keys; a unit of another form is defined by `snmp3Session` directly. The IOC shell prints each line of the unit file with its macros expanded, so the console shows the key file paths and the key engine ID of every unit, though not the keys. See [One startup file per unit](snmp-rewrite-config.md#one-startup-file-per-unit).
