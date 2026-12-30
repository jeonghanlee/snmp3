# Architecture of the snmp3 module

The input/output controller (IOC) links only EPICS Base. A separate worker process for each device address runs Net-SNMP. This page shows the parts and how data moves between them.

The [glossary](glossary.md) defines the abbreviations.

## Programs and libraries

| Product | Built in | Role |
| --- | --- | --- |
| `snmp3Ioc` | `snmp3App/src` | The IOC |
| `libsnmp3.so.1` | `snmp3App/src` | Configuration, request queues, worker supervision, and device support; EPICS Base only |
| `libsnmp3Wire.so.1` | `snmp3App/src` | The messages between the IOC and a worker; no Net-SNMP code |
| `libsnmp3Native.so.1` | `snmp3App/native` | Net-SNMP sessions and the native event service |
| `snmp3Worker` | `snmp3App/native` | The worker of one address |
| `snmp3NativeProbe` | `snmp3App/native` | Lists the algorithms and MIB names that Net-SNMP offers; opens no session |

The IOC binary links `libsnmp3`, `libdbRecStd`, `libdbCore`, and `libCom`. The build also installs the state databases `snmp3Runtime.db` and `snmp3Endpoint.db`, the module MIB directory `mibs/`, the unit file `iocsh/snmp3Unit.iocsh`, and the Perl tools `snmp3MibCheck.pl`, `snmp3MibDraft.pl`, and `snmp3LocalizedKey.pl`.

## Request data flow

1. A record processes and its device support admits a request.
2. The scheduler of the address forms a batch from the head of its queue.
3. The supervisor sends the batch to the worker of the address.
4. The worker calls Net-SNMP and returns one result for each object.
5. A Base callback takes the record lock, writes the value or the alarm, and processes the record.

A record that has finished can admit its next request while the worker still releases the previous one. The next request waits in the queue of the address and keeps its own deadline.

Records with the same absolute deadline can share a batch, and so can the members of one declared group. The module never sends a transmitted request again on its own. See [Batching and declared groups](snmp-worker-supervision.md#batching-and-declared-groups).

## Ownership

| Owner | Owns |
| --- | --- |
| Runtime of the module | Configuration, queues, requests, the channel to the workers, and threads |
| Net-SNMP | Protocol encoding, retries, engine discovery, and the SNMPv3 security model |
| EPICS Base | Record processing, alarms, callbacks, and threads |

The worker holds no record pointers.

## Configuration

The IOC reads the configuration from a JSON file or from shell commands, and checks it against the native probe. It reads secrets from private files. A rejected configuration leaves the previous one unchanged. The first of `iocBuild`, the first record that binds, the end of record initialization, or `snmp3Stop` freezes the configuration. See [Startup configuration](snmp-rewrite-config.md).

## Start and stop

The `AfterFinishDevSup` hook freezes the configuration and starts the servicing thread before Base processes its first records, including `PINI` records. With no configuration, the module starts no worker.

At shutdown, the module stops admitting requests, joins the servicing thread, and completes the outstanding records through Base callbacks. It tries for 2000 ms. A drain that does not finish leaves the runtime `IncompleteStopped` and refuses a restart. See [Lifecycle and stop](snmp-worker-supervision.md#lifecycle-and-stop).

The `snmp3RuntimeReport` command prints the queue counters of each address. See [Runtime report lines](snmp-worker-reference.md#runtime-report-lines).
