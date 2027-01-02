# Record request behavior

This page shows when a record sends a request, what it shows when the request fails, and how subscriptions, groups, and state records behave. Record types and alarms are in [Module contract and record support](snmp-rewrite-contract.md). Limits and timers are in [Worker commands, limits and timers](snmp-worker-reference.md).

The [glossary](glossary.md) defines the abbreviations.

## Who decides what

| Kind of record | A request leaves when | The record processes and completes when |
| --- | --- | --- |
| Input record, periodic or `Passive` `SCAN`, on a session or a binding of the file | Base processes the record, by scan, `PROC`, or a link | It processes, then completes with the reply, the deadline, or a failure |
| Input record, `SCAN=I/O Intr`, on a subscription | The period passed and the previous request of the subscription ended | The request that holds its object ends, once per round |
| Output record | Base processes the record, by a put or a link | It completes with the result of the SET, the deadline, or a failure |
| State record (`DTYP` `snmp3 state`) | Never | Its scan period passes, or a state changes with `SCAN=I/O Intr` |

The module keeps no value of a unit between two requests.

| Setting | Applies to | Given by |
| --- | --- | --- |
| `timeoutMs`, `retries`, `maxVarbinds`, `maxMessageSize`, `checkRanges`, version, and security | One session (profile) | `snmp3Session`, `snmp3Options`, or the file |
| Period | One subscription | `snmp3Subscription` |
| `deadline_ms` | One record | The record link |
| `type`, `group`, `systemInfo`, `first` | One record | The record link, or the binding fields `valueType`, `group`, and `systemInfo`; `first` applies to a subscription only |
| Queue count and bytes | One address | `snmp3QueueLimit` |
| Places of MIB files | The IOC | `snmp3Mib` |
| Worker and probe programs | The IOC | `snmp3WorkerPath`, `snmp3ProbePath`, or `snmp3Load` |

## Order of record processing

The device support admits the request. When the reply or error arrives, the record lock is taken, the value or alarm is applied, Base completes the record, runs the forward link (`FLNK`), and clears `PACT`. A fanout record is not a completion barrier. A successful SET and a readback are different observations.

## Time stamp of a record

`TSE` selects what the `TIME` field of a record shows.

| `TSE` | `TIME` |
| --- | --- |
| 0 (the default) | The time at which the record processed the outcome |
| -2 | The time at which the worker received the reply that gave the outcome |

With `TSE=-2`, the records that take their values from one reply have exactly the same `TIME`: the records of one request of a `group` or of a subscription.

The startup file defines a session before `iocInit`, as in [Configuration by shell commands](snmp-rewrite-config.md#configuration-by-shell-commands). Here the session has the name `UNIT`, `<address>` is the address of the unit, and `<file>` is the file that holds its community:

```text
snmp3Session UNIT <address> version=2c communityFile=<file>
```

This record of that session shows the time of its reply:

```text
record(int64in, "$(P)Uptime") {
    field(DTYP, "snmp3")
    field(TSE, "-2")
    field(INP, "@UNIT 1.3.6.1.2.1.1.3.0 type=timeticks")
    field(SCAN, "1 second")
}
```

| Record with `TSE=-2` | `TIME` |
| --- | --- |
| Input record | The time of the reply to its GET |
| Output record | The time of the reply to its SET |
| Either, when the reply carries an error status or a security report, or is rejected | The time of that reply |
| Either, without a reply: a timeout, a stopped worker, a request that was not admitted | The time at which the record processed |
| Either, when the request ends at its deadline, also when the reply comes later | The time at which the record processed |
| State record | The time at which the record processed |

The time of a reply is the wall clock of the IOC host at the moment when Net-SNMP hands the reply to the worker. It is not a time of the unit.

## Latest write on a pending record

- A plain put to a process-passive field of a `Passive` record, or a write to `PROC`, sets `RPRO`. After the pending request completes, Base processes the record once with the latest value. Several puts give one reprocessing.
- A put-callback waits until the record completes, and then processes with its own request. It completes when the outcome is on the record (`STAT`, `SEVR`, `AMSG`).

The pending request keeps the value it captured. The module never rewrites or resends it.

## Outcome of a SET

An output record stays active until the result of its SET arrives. Three puts that each wait for completion send three SETs in order; plain puts during a pending request merge into one SET with the latest value.

| Result | Record |
| --- | --- |
| The unit accepts the SET | No alarm; a later GET returns the written value |
| The unit refuses it | WRITE/INVALID, `AMSG` `<status> index <n>` or `tooBig` |
| No reply | COMM/INVALID, `AMSG` `no reply`; `VAL` keeps the written value although the unit did not take it |

## Behavior in simulation mode

A record whose `SIMM` selects simulation reads `SIOL` and sends no request. If `SIMM` changes while a request is in flight, Base decides what the record takes; the module never forces `SIMM` off.

## Deadline path of a request

`deadline_ms` bounds a request from its admission, including queueing, worker restart, and the exchange. A request ends at its native outcome or its deadline, whichever comes first. If `deadline_ms` is below the native time of `timeoutMs` and `retries`, a lost reply ends as a deadline.

A request that reaches its deadline before it is sent shows COMM/INVALID `deadline before send`; the other requests of its batch stay queued. A sent request that fails carries one of the messages below.

| AMSG | Alarm | Cause |
| --- | --- | --- |
| `tooBig` | READ or WRITE, INVALID | The unit answered with the error status tooBig |
| `unreadable rejection` | READ or WRITE, INVALID | Timeout, and the library counted a reply it could not parse |
| `no reply` | COMM, INVALID | Timeout with no unparsable reply, or the endpoint is silent at the deadline |
| `<status> index <n>` | READ or WRITE, INVALID | Another error status, by its RFC 3416 name, and the position of the value, for example `wrongType index 1` |

The count of unparsable replies rises for an SNMPv3 reply that cannot be parsed, and for an SNMPv2c reply whose PDU cannot be parsed. A reply damaged outside its PDU, such as a cut-off reply, is not counted, so it ends as `no reply`. SNMPv1 was not measured.

An endpoint is **silent** after a native timeout until its unit answers: a completed request, an error status, a security failure, a changed engine ID, or a rejected response. While it is silent, a request that times out or reaches its deadline shows `no reply`. The state belongs to the endpoint, not to the address.

## Request size per address

A request holds at most `maxVarbinds` values. When the unit rejects it with `tooBig` or `unreadable rejection`, the limit of the address is halved, never below one, and the records of the request get the alarm. For example, 61 values give 30, then 15, 7, 3, and 1. Other errors and `no reply` do not change the limit. The limit is forgotten when the worker is restarted. `snmp3RuntimeReport` shows it in the `snmp3 batch:` line.

When a session opens, the worker reads `snmpEngineMaxMessageSize.0` and uses the lower of that value and `maxMessageSize`, never below 484. `snmp3 size:` and `$(P)MessageSize` show the value of the unit.

## A request that is not admitted

Each request holds one place and its bytes in the queue of its address, until the record has its result. The default limits are 1024 requests and 16777216 bytes; `snmp3QueueLimit` sets others. A request that the queue does not take is not sent:

| Record | Shows |
| --- | --- |
| Input record | READ/INVALID `request not admitted`; the value stays |
| Output record | WRITE/INVALID `request not admitted`; the unit is not written |
| Records of a subscription request | READ/INVALID `request not admitted` |

Many periodically scanned records on one address can fill the queue. Use a `group`, a subscription, or a higher limit. A value that does not fit its object or the transfer frame is refused with the same message. If the runtime failed before start, the records show READ or WRITE/INVALID with an empty `AMSG`.

## Table reads with GETBULK

Read bindings that are consecutive instances of one column, on SNMPv2c or SNMPv3, leave as one GETBULK. The OIDs differ only in the last arc, which rises by one, and the first one is not 0. Other reads leave as GET, including all SNMPv1 reads. Writes leave as SET.

- A row missing between two answered rows is NoSuchInstance.
- A row outside the column, or `endOfMibView`, ends the rows; the rest are NoSuchInstance.
- A shorter reply without either condition counts as `tooBig` and halves the request size.
- An error such as `genErr` is reported as that status and does not halve it.

`snmp3 bulk:` and `$(P)Bulks` count the GETBULK requests handed to the worker since the IOC started.

## A unit that is lost and returns

An unanswered request shows COMM/INVALID `no reply`. When the unit answers again, the next request succeeds and the records recover without a restart of the IOC.

After two unanswered requests in a row on an SNMPv3 endpoint, the worker closes the session and forgets the engine time. The next request discovers the engine ID again, so a unit that returns with a lower engine time recovers. Restarts of the discovery wait at least 0.02 s, doubling to 15 s, and reset on any reply.

### Another engine ID at the address

A responder with another engine ID is another unit. The endpoint stays in this state until the IOC restarts, even if the first engine ID answers again.

| State | Condition |
| --- | --- |
| `changed` | It answered an authenticated request with the secrets of the profile |
| `unverified` | That request failed, or it cannot be asked: the profile names its engine ID, uses localized keys, has no authentication, or has no `systemInfo` binding |

In either state no SET is sent, records keep their values and show COMM/INVALID `engine ID changed: restart IOC` or `engine ID unverified: restart IOC`, and the IOC log gets one line:

```text
snmp3 engine: endpoint=<id> state=<changed|unverified> previous=<hex> current=<hex> authenticated=<0|1> time=<UTC>
```

In `changed`, bindings marked `systemInfo` are still read. `snmp3RuntimeReport` and `$(P)PeerState` show the state. After you find the cause, restart the IOC. A profile with an explicit engine ID needs the new ID, and localized keys must be made again (see [Make new keys after an engine ID change](localized-key-engine-id-procedure.md)). SNMPv1 and SNMPv2c have no engine ID, so a replaced unit is not detected.

## Records that process on a reply

A periodically scanned record completes when the reply arrives, so a slow unit lowers its update rate. A subscription sends the requests itself, and the records process when the reply arrives. Define it in the startup script:

```text
snmp3Subscription PDU1Fast PDU1 1000
```

An `I/O Intr` input record names it:

```text
record(int64in, "<record_name>") {
    field(DTYP, "snmp3")
    field(SCAN, "I/O Intr")
    field(INP, "@PDU1Fast 1.3.6.1.2.1.1.3.0 type=timeticks")
}
```

| Rule | Behavior |
| --- | --- |
| Requests per round | The objects of the records are admitted together, in as few requests as the size rules allow |
| When a request leaves | While a record of the subscription scans. The next one leaves after the period has passed, the round before has ended, and its records have processed |
| When records process | The records of one request process when it ends, so a subscription that needs several requests processes at different times |
| Order of one reply | By `PHAS`, then `first` records, then record type, then load order, within one `PRIO`. Records of different `PRIO` or different replies have no order |
| No reply | COMM/INVALID `no reply`; the value stays. From the second timeout in a row, unsent requests of the round end too |
| First request after a silence | Each subscription asks first with its smallest request, at most 4 objects, or its `first` records, ahead of other requests but not ahead of a SET. This needs `deadline_ms` above `timeoutMs x (retries + 1)`, as the default is |
| Another engine ID | No value is requested; `systemInfo` records are still read in `changed` |
| Not admitted | All records of the request show `request not admitted` |
| Processing without a result | A put to `PROC` or a link changes nothing and raises the last alarm again |

Initialization rejects: an `I/O Intr` record on a session or file binding, another record on a subscription, an output record on a subscription, and `group=` on a subscription record. Base refuses to set `SCAN` of a session record to `I/O Intr` while the IOC runs. The deadline of a subscription request is the shortest deadline of its records.

### Values that must return early

After a silence, only the first request of a subscription returns with a short reply. Add `first` to the link of a record that must be in it:

```text
record(longin, "<record_name>") {
    field(DTYP, "snmp3")
    field(SCAN, "I/O Intr")
    field(INP, "@PDU1Fast SNMP-FRAMEWORK-MIB::snmpEngineTime.0 first")
}
```

| Rule | Behavior |
| --- | --- |
| Place | Marked records are at the front of the round, in load order |
| After a silence | The marked records alone make the first request, ahead of other subscriptions' smallest requests but not ahead of a SET |
| Limit | At most 4 marked records, and not more than `maxVarbinds`; more, or a mark outside a subscription, is rejected at initialization |

A subscription of its own has the same effect, if its objects fit in one request. It sends one more small request each period. If `timeoutMs x (retries + 1)` is shorter than the period, a request that times out just before the unit answers again leaves in the next period, so its value can return one period after the others:

```text
snmp3Subscription PDU1Fast PDU1 1000
snmp3Subscription PDU1First PDU1 1000
```

## State of the module as records

The module installs two databases in `db/`. Their records read state in the IOC; no request goes to a unit. Load the runtime database once, and the endpoint database once per endpoint:

```text
dbLoadRecords("$(SNMP3)/db/snmp3Runtime.db", "P=<prefix>")
dbLoadRecords("$(SNMP3)/db/snmp3Endpoint.db", "P=<prefix of the unit>,ENDPOINT=<endpoint id>")
```

| Record | Type | Value |
| --- | --- | --- |
| `$(P)RuntimeState` | `mbbi` | `Cold`, `Starting`, `Running`, `Stopping`, `Stopped`, `IncompleteStopped`, or `Failed`; the last two are MAJOR |
| `$(P)PeerState` | `mbbi` | `normal`, `changed`, or `unverified`; the last two are MAJOR |
| `$(P)BatchLimit` | `longin` | The reduced request size; 0 if never lowered or forgotten with the worker |
| `$(P)BatchSplits` | `longin` | Number of reductions since the IOC started |
| `$(P)MessageSize` | `longin` | Maximum message size the unit reported; 0 if not known |
| `$(P)Bulks` | `longin` | GETBULK requests since the IOC started |

`ENDPOINT` is the `id` of an endpoint of the configuration; an unknown one is rejected at initialization with `snmp3: record initialization rejected: <record>`. Endpoints of one address share the batch records. The records have `PINI=YES`, and the macro `SCAN` sets the scan mode (default `1 second`). With `SCAN=I/O Intr` they process on each state change and once when Base starts to scan.

## Declared groups of bindings

A binding with a `group` label (see [Startup configuration](snmp-rewrite-config.md)) shares requests with its group. Each record is admitted on its own, and a group can still need several requests.

- The request takes the earliest deadline, so a member with a later `deadline_ms` can show COMM/INVALID early. A member whose deadline passed before sending expires alone.
- A timeout, a lost worker, or a failure gives every member the same outcome.
- A ready worker waits up to 2 ms after the first member, or 0.5 ms after the last one, for the rest.

## Recovery time after a containment

A stopped worker is replaced after it is reaped and a backoff of 250, 500, 1000, 2000, then 4000 ms; a matching Retired frame resets the count. A queued request keeps its own deadline during this time and ends as `deadline before send`, or `no reply` for a silent endpoint, if it expires first. The deadline does not cover Base processing and callback delivery. A put-callback can complete with an alarm without a SET. Values of the timers are in [Timers and fairness](snmp-worker-reference.md#timers-and-fairness).
