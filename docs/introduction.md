# Documentation for the snmp3 module

snmp3 is an Experimental Physics and Industrial Control System (EPICS) module. Records of an input/output controller (IOC) use it to read and write Simple Network Management Protocol (SNMP) objects. Read [Why snmp3](why-snmp3.md) for its goals and how it compares with the earlier module.

## Readers of this book

- **IOC engineers:** [Install the module](installation-procedure.md), [configure it](configure-procedure.md), and [start the IOC](start-ioc-procedure.md). Then read [Startup configuration](snmp-rewrite-config.md) and [Module contract](snmp-rewrite-contract.md).
- **Module developers:** Read [Architecture](snmp-rewrite-architecture.md) and [Address worker supervision](snmp-worker-supervision.md). Design decisions, test procedures, and performance records are in the repository under `docs/` and `tests/`.

The book has no tutorial. Its readers look up one task or one value, and the module needs site hardware to run end to end.

## Verification status of the module

Release `0.2.1` was verified as follows. The [change log](https://github.com/jeonghanlee/snmp3/blob/master/CHANGELOG.md) lists, for each release, what was run.

| Environment | EPICS Base | Verified |
| --- | --- | --- |
| Debian 13 | 7.0.10 and 7.0.11 | Test matrix of the module |
| Rocky Linux 8.10 | 7.0.10 | Test matrix of the module |
| Two laboratory power distribution units | 7.0.11 | GET requests only: a run of 300 seconds, and a loss of 300 seconds of one unit |

## Limits of product acceptance

- The verification covers GET monitoring on the laboratory units. No SET was sent to a unit for release `0.2.1`.
- A worker is started at most four times in 60 seconds for one address. A worker that stops more often leaves its address without a worker for the rest of that window.
- The sustained second-client performance target of the earlier comparison was not met. See [Request performance](https://github.com/jeonghanlee/snmp3/blob/master/docs/snmp-performance/results.md#grouped-module-comparison-on-a-device).
- The unit file serves one form of unit: SNMPv3 at `authPriv` with localized keys. Define another form with `snmp3Session`. The IOC shell prints each line of the unit file, so the console shows the key file paths and the key engine IDs, though not the keys. See [One startup file per unit](snmp-rewrite-config.md#one-startup-file-per-unit).
- On Base 7.0.10 without the EPICS-env patch `7.0.10-site03-lsi-udf`, a long string input record can keep `UDF=1` with a valid value. See [record validity](snmp-rewrite-contract.md#mapping-of-failures-to-alarms).

Unfinished work is in the [work register](https://github.com/jeonghanlee/snmp3/blob/master/docs/milestone-0.2.1.md).
