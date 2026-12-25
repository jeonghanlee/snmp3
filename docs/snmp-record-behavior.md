# Record request behavior

A record of the Experimental Physics and Industrial Control System (EPICS) can admit an asynchronous GET or SET when Base calls the snmp3 device support. Completion processing consumes that result without admitting another request. This page explains processing order, pending writes, SET outcomes, simulation mode, deadlines, and per-address request sizing. It also covers unit recovery, module state records, declared groups, and containment recovery time.

## Scope

This page covers single-record requests, declared groups, and reply-driven subscription records. It also explains what records show when a unit rejects a request, stops answering, or changes engine ID, and how state records expose module state. It explains the rules that the record contract states as values.

**Out of scope:** the record types, the alarm mapping, and the exact limits (see [Module contract and record support](snmp-rewrite-contract.md)); the worker protocol and timers (see [Worker commands, limits and timers](snmp-worker-reference.md)); the migration of an existing IOC database.

Abbreviations on this page: IOC is the input/output controller, SNMP is the Simple Network Management Protocol, MIB is the management information base, OID is an object identifier, PV is a process variable, UTC is Coordinated Universal Time, IPC is inter-process communication, and K is the number of objects in one request.

## Who decides what

A record of this module is one of four kinds. The kind decides who sends a request, who processes the record, and where its value comes from.

| Kind of record | A request leaves when | The record processes when | Its value is | It completes when |
| --- | --- | --- | --- | --- |
| Input record with a periodic or `Passive` `SCAN`, on a session or a binding of the file | Base processes the record, by its scan, a put to `PROC` or a link | the same processing begins, and again when the reply arrives | the value of that reply | the reply, the deadline or a failure of the request arrives |
| Input record with `SCAN=I/O Intr`, on a subscription | the period of the subscription has passed and the request before it has ended | the request that holds its object has ended, once per round of the subscription | the value of that request | within that processing |
| Output record | Base processes the record, by a put or a link | the same processing begins, and again when the result of the SET arrives | the value that was written | the result of the SET, the deadline or a failure arrives |
| State record (`DTYP` `snmp3 state`) | never | its scan period passes, or with `SCAN=I/O Intr` a state the module shows changes | the state the IOC process holds | within that processing |

The module keeps no value of a unit between two requests: every value on a record came with the reply of one request.

Every setting has one scope:

| Setting | Scope | Given by |
| --- | --- | --- |
| `timeoutMs`, `retries`, `maxVarbinds`, `maxMessageSize`, `checkRanges`, the version and the security values | one session (one profile of the file) | `snmp3Session`, `snmp3Options`, or the file |
| Period | one subscription | `snmp3Subscription` |
| `deadline_ms` | one record | the record link |
| `type`, `group`, `systemInfo`, `first` | one record | the record link that names a session or a subscription (`first`: a subscription only); for a record on a binding of the file, the fields `valueType`, `group` and `systemInfo` of that binding |
| Queue count and bytes | one address | `snmp3QueueLimit` |
| Places of MIB files | the IOC | `snmp3Mib` |
| Worker and probe products | the IOC | `snmp3WorkerPath`, `snmp3ProbePath` or `snmp3Load` |

No setting of a unit applies to the whole IOC.

## Order of record processing

For an admitted asynchronous request, events happen in this order:

1. The device support admits the request.
2. The terminal response or error arrives.
3. The callback applies the value and the alarm under the record lock.
4. Base completes the record processing.
5. Base runs the forward link (FLNK).
6. Base clears the process-active flag (PACT).

The device support does not run FLNK manually. A fanout record does not imply an asynchronous completion barrier. A successful SET completion and a device readback are distinct observations.

The generation and activation identity reject stale or duplicate completions and prevent an implicit SET replay. Checked input stays staged until Base selects completion through the device support entry table (DSET) rather than simulation. The callback finalizes its terminal even when simulation or an output policy skips the DSET. A failed `callbackRequest` keeps the borrowed result and the reservation, and the module retries it without native replay or a deadline reset.

## Latest write on a pending record

A write to an output record whose request is pending takes one of two Base routes.

A plain put to a process-passive field of a Passive record, or a write to `PROC`, sets the reprocess flag (RPRO). RPRO is one flag. After the pending request completes, Base clears it and reprocesses the record once. Several such puts therefore give one reprocess using the latest value, subject to Base output policies and request admission.

Base holds a put-callback until the processing of the record completes. Then it puts and processes normally. Each put-callback has a separate processing attempt; a SET requires Base to select the snmp3 DSET and the module to admit the request.

The pending request keeps the payload it captured at admission. The module never rewrites or replays it. In both routes, the next request is admitted behind the native retirement of the preceding request and keeps the deadline of its own admission. The DSET neither waits for the retirement nor retries.

A put-callback completes when Base finishes the completion processing of the record, after the final outcome of the request has been applied to the record. The record's alarm status (STAT), severity (SEVR), and alarm message (AMSG) fields carry the outcome. A SET completion does not show device readback. A separate GET does.

## Outcome of a SET

An output record stays active until the result of its SET arrives; it never reports a SET that was only sent. The module keeps no value queue of its own. Three puts that each wait for completion send three SETs in order. Plain puts that arrive during a pending request merge in Base into one further SET with the latest value.

| Result | Record |
| --- | --- |
| The unit accepts the SET | No alarm; a later GET of the object returns the written value |
| The unit refuses it with an error status | WRITE/INVALID with the AMSG text `<status> index <n>`, or `tooBig` |
| No reply | COMM/INVALID with the AMSG text `no reply`; the record keeps the written value in VAL although the unit did not take it |

## Behavior in simulation mode

Base input simulation is a separate value source. A record whose simulation mode (SIMM) selects simulation reads the simulation input link (SIOL) before admission and sends no native request.

A SIMM change while a request is in flight can make Base bypass the DSET read at completion. The module never forces SIMM off. Whatever Base selects, the completion wrapper releases the terminal once, preserves the requested values and errors, and leaves FLNK and PACT to Base.

## Deadline path of a request

The `deadline_ms` value bounds a request from its admission. Queueing, relaunch, IPC, and native service share one budget.

A request ends at the earlier of its native outcome and its deadline. The profile fields `timeoutMs` and `retries` set the native service time of a lost response, so a `deadline_ms` below that time ends the request as a Deadline instead of a native timeout.

A request that reaches its deadline before transmission is reported as COMM/INVALID with the AMSG text `deadline before send`. If the request was dispatched but no byte of its batch had gone to the worker, the supervisor withdraws the batch, the worker keeps running, and the other requests of the batch return to the queue. Because a worker of an address is started at most four times in 60000 ms ([Worker commands, limits and timers](snmp-worker-reference.md)), a worker that stops repeatedly leaves its address without a worker for the rest of that window. A request that was sent and failed carries one of the AMSG texts below; every other outcome of a sent request keeps an empty AMSG.

An endpoint becomes silent when one of its requests ends with a native timeout, and stays silent until its unit answers: a completed request, an error status, a security failure, a changed engine ID, or a rejected response. Other results leave the state as it is. While the endpoint is silent, any request of it that times out or reaches its deadline, before or after transmission, carries `no reply`. Records of a silent unit therefore name that silence rather than the queue. The state belongs to the endpoint: a request of another endpoint at the same address that waited behind the silent one keeps `deadline before send`. The requests that reach their deadline before the first native timeout of the endpoint ends keep the message of their outcome.

| AMSG | Alarm | Cause |
| --- | --- | --- |
| `tooBig` | READ or WRITE, INVALID | The unit answered the request with the error status tooBig |
| `unreadable rejection` | READ or WRITE, INVALID | The request timed out and the library counted a reply that it could not parse while the request was pending |
| `no reply` | COMM, INVALID | The request timed out and no unparsable reply was counted, or the endpoint is silent and the request reached its deadline |
| `<status> index <n>` | READ or WRITE, INVALID | The unit answered the request with another error status: its name as RFC 3416 lists it and the error index, the position in the request of the value it names, for example `wrongType index 1` |

The count of unparsable replies is the `snmpInASNParseErrs` statistic of the Net-SNMP library, read by the worker when it sends the request and when the request times out. It rises for an unparsable reply on an SNMPv3 session. On an SNMPv2c session it rises for a reply whose PDU cannot be parsed. It does not rise for a reply that is damaged outside its PDU, such as a reply that is cut off, so a request with only such replies is reported as `no reply`. SNMPv1 was not run.

## Request size per address

A request holds at most `maxVarbinds` values. When the unit rejects a request with `tooBig` or `unreadable rejection`, the scheduler halves that address limit, rounded down and never below one. The records of the rejected request complete with the alarm above, and later requests use the lower limit. A rejected request of 61 values lowers the limit to 30, and further rejections halve it to 15, 7, 3, and 1. A rejection never raises the limit. A `no reply` timeout and every other error status leave the limit unchanged.

The limit belongs to one address and lasts until its worker is restarted; the first request after the restart uses `maxVarbinds` again. `snmp3RuntimeReport` prints the limit and the number of reductions since the IOC started in the `snmp3 batch:` line of the address.

Observed on 2026-11-14 with two APC AP8932 units using 328 ungrouped read bindings: of 4576 requests in 120 s, 4571 carried one value each (134 to 140 bytes), 2 were engine discovery requests (64 bytes), and 3 were 160 bytes. No request was rejected at `maxVarbinds` 61 or 120. A group of 61 integer bindings left as one request of 1460 bytes, which the unit rejected; after the limit became 30 the same group left as requests of 778, 787, and 140 bytes and every record filled.

When a session opens, the worker reads `snmpEngineMaxMessageSize.0` with one GET. The session uses the lower of that value and the configured `maxMessageSize` (never below 484), and SNMPv3 requests carry it as `msgMaxSize`; see [Startup configuration](snmp-rewrite-config.md). The message size does not limit the number of values per request. SNMPv1 and SNMPv2c sessions open once per worker start, while SNMPv3 sessions reopen after repeated timeouts. `snmp3RuntimeReport` prints the unit size in `snmp3 size:` (`unread` if absent, `unknown` before the first completion), and `$(P)MessageSize` in `snmp3Endpoint.db` shows the same number (0 for the last two).

## A request that is not admitted

Every request takes a place in the queue of its address before it leaves: one count and its charge in bytes, which [Charge formulas for a request](snmp-worker-reference.md#charge-formulas-for-a-request) gives. The sessions and subscriptions of one address share that queue and its limits, 1024 requests and 16777216 bytes unless `snmp3QueueLimit` sets others. A request keeps its place until it has ended and its record has taken the result, so a request in flight still counts. When the queue does not take a request, for its count or its bytes, or the runtime has closed its admission, the request is not sent:

| Record | Shows |
| --- | --- |
| An input record of a session | READ/INVALID with the AMSG text `request not admitted`; the value stays |
| An output record of a session | WRITE/INVALID with the AMSG text `request not admitted`; the unit is not written |
| The records of a request of a subscription | Each READ/INVALID with the AMSG text `request not admitted` |

Records that a periodic scan processes leave in one request each unless they share a `group`, so many of them on one address can fill the queue at once. A subscription, which sends one request for all its records, or a higher limit set with `snmp3QueueLimit` avoids this. A request whose value or result does not fit its object or the transfer frame is refused with the same message. In an IOC whose runtime failed before it started, a record of a session is refused before its request reaches the runtime: an input record shows READ/INVALID and an output record WRITE/INVALID, with an empty AMSG.

## Table reads with GETBULK

A request is sent as one GETBULK when its read bindings are consecutive instances of one column on an SNMPv2c or SNMPv3 endpoint. The OIDs match except for the last arc, which rises by one across bindings, and the first binding has a predecessor (last arc not 0). The request names the instance before the first one and asks for as many rows as the request has values, so it is one object identifier long in place of one for each value. Any other read request is sent as one GET: mixed columns, non-consecutive instances, single bindings, and all SNMPv1 reads. A write is sent as one SET. The records, the database, and `group` stay identical; a single-column group uses GETBULK, while a mixed-column group uses GET.

Each row of the reply reaches the binding that has its object identifier. A row the unit leaves out between two rows it answers is NoSuchInstance for its binding. A row outside the column, or endOfMibView, ends the rows and marks remaining bindings NoSuchInstance. A shorter reply without either condition counts as `tooBig`: the records show `tooBig`, and the scheduler halves the address request size as in Request size per address. A unit that cuts a reply that would not fit with another error status, as the Net-SNMP agent does with `genErr`, is reported by that status and does not halve the request size.

`snmp3RuntimeReport` prints `bulks`, the number of requests handed to the worker as one GETBULK since the IOC started, in the `snmp3 bulk:` line of the address, and the record `$(P)Bulks` of `snmp3Endpoint.db` shows the same number. The count is made when the request is handed to the worker, so a request that the worker then does not send, as when an SNMPv3 unit does not answer the request for its engine ID, is counted too. A count that stays 0 on an SNMPv2c or SNMPv3 endpoint shows that no request had consecutive instances of one column.

## A unit that is lost and returns

A unit that does not answer gives COMM/INVALID with the AMSG text `no reply`, also when it has not answered since the IOC started. SNMP has no connection to restore: when the unit answers again, the next request of a record succeeds, and the records return to normal without a restart of the IOC.

An SNMPv3 session remembers the engine ID, the engine boots, and the engine time of its unit. After 2 consecutive unanswered requests on an SNMPv3 endpoint, the worker closes that session and drops the remembered engine time. The next request discovers the engine ID and resynchronizes engine time from the start. That discovery waits for the unit no longer than the time left to the deadline of the request: the retries of the profile go first, then its timeout. The discovery therefore ends at the deadline at the latest; a unit that does not answer ends the request with `no reply`, and the worker of the address keeps running. This recovers a unit that returns with its engine time behind the remembered one and the same boots, which the library otherwise refuses for good. The least interval between two restarts follows the Channel Access beacon: 0.02 s at first, doubled each time, 15 s at most, and reset by any reply.

### Another engine ID at the address

A responder whose engine ID differs from the one the endpoint used first is treated as a different unit. The endpoint enters a state that lasts until the IOC is restarted, also when the earlier engine ID answers again:

| State | Condition |
| --- | --- |
| `changed` | The responder answered an authenticated request under the secrets of the profile with that other engine ID |
| `unverified` | That request failed, or the responder cannot be asked: the profile names its engine ID in the configuration, holds localized keys, has no authentication, or the endpoint has no `systemInfo` binding to read |

Until the responder has answered the first reading of a `systemInfo` binding, the endpoint is shown as `unverified`. It becomes `changed` after that first authenticated reply arrives.

In either state:

- no SET is sent; an output record completes with the alarm below;
- no value read from the unit reaches a record; the records keep the value they had;
- every record of the endpoint is COMM/INVALID with the AMSG text `engine ID changed: restart IOC` or `engine ID unverified: restart IOC`;
- in the state `changed` the bindings marked `systemInfo` are read, and their records show the responder's values with the same alarm and message.

The entry into a state writes one line to the IOC log:

```
snmp3 engine: endpoint=<id> state=<changed|unverified> previous=<hex> current=<hex> authenticated=<0|1> time=<UTC>
```

`snmp3RuntimeReport` shows each address state in `snmp3 peer:` and each endpoint state with its change timestamp in `snmp3 endpoint:`. `$(P)PeerState` exposes the endpoint state as a PV (see [State of the module as records](#state-of-the-module-as-records)). Recovery is a restart of the IOC once the cause is identified. Profiles with an explicit engine ID need the updated ID in configuration, and localized-key profiles need keys generated for the updated engine ID (see [Make new keys after an engine ID change](localized-key-engine-id-procedure.md)).

SNMPv1 and SNMPv2c carry no engine ID, so a replaced unit cannot be told apart there.

## Records that process on a reply

A record with a periodic `SCAN` sends its request when Base processes it and completes on reply arrival. If a unit answers slower than the scan period, the update rate drops to a multiple of the period. A subscription turns this around: the module sends the request, and the record processes when the reply has arrived.

The startup script defines the subscription:

```text
snmp3Subscription PDU1Fast PDU1 1000
```

An `I/O Intr` input record names that subscription:

```text
record(longin, "<record_name>") {
    field(DTYP, "snmp3")
    field(SCAN, "I/O Intr")
    field(INP, "@PDU1Fast 1.3.6.1.2.1.1.3.0 type=timeticks")
}
```

| Rule | Behavior |
| --- | --- |
| One round of requests per subscription | The objects of the records of one subscription are admitted together and leave one request after the other, in as few requests as the request size rules of the address allow |
| When a request leaves | While a record of the subscription is on the `I/O Intr` list and Base scans; a subscription whose records have all left the list, by a change of `SCAN`, sends nothing. The first one when a record joins a list that held none. The next one when the period has passed, every request of the round before has ended, and all its records have been processed. A unit that answers within the period is asked once per period; a slower unit is asked again as soon as its last reply was processed |
| When the records process | The records of one request process when that request ends, without the wait for the other requests of the round. The records of a subscription that needs more than one request therefore process at different times in a round |
| One processing, one result | Each record processes once per round, with the value, the alarm and the message a request of the record itself gives. The module keeps no value of its own |
| Order of one reply | The module processes the records of one reply by `PHAS`, then the records marked `first` before the others, then by record type in the order of the loaded database definition, and within one type by the order they were loaded, among the records of one `PRIO`. Records of one reply with different `PRIO` have no order between them. A record that must process after the others of a reply takes the highest `PHAS` of that `PRIO`. `PHAS` gives no order between the records of two replies |
| No reply | Each attempt ends as COMM/INVALID with `no reply`; the value stays. When the unit answers again the records are without alarm, with no restart of the IOC. A subscription of another address keeps its period meanwhile. From the second request in a row that ends with a timeout on, the requests of the same round that have not left end with it, also with `no reply` |
| First request after a silence | When two or more requests in a row ended with a timeout, each subscription of the unit asks with its smallest request, of at most 4 objects, or with its records marked `first`, and these requests go before the others in the queue of the address, the smallest one first, but not before a SET. So the first values of a subscription return with one short reply; [Values that must return early](#values-that-must-return-early) tells how to choose them. The order of the queue returns for a subscription when one of its requests was answered. A request that reaches its deadline before its timeout does not count, so this rule and the one above need a `deadline_ms` above `timeoutMs x (retries + 1)`; the default deadline is above it |
| Another engine ID | The rules of [Another engine ID at the address](#another-engine-id-at-the-address) hold: no request for a value leaves, the records carry the alarm of the state, and a record marked `systemInfo` is still read in the state `changed` |
| A request that is not admitted | When the queue of the address does not take the request of a subscription, for its count or its bytes, every record of it is READ/INVALID with `request not admitted`, as for a record of a session ([A request that is not admitted](#a-request-that-is-not-admitted)). A subscription with more records than the count limit of its address needs a higher limit (`snmp3QueueLimit`) |
| A processing without a result | A put to `PROC` or a link that processes the record changes nothing: the value stays and the alarm of the last result is raised again |

Initialization rejects four subscription mismatches: an `I/O Intr` record linked to a session or file binding, a non-`I/O Intr` record linked to a subscription, an output record linked to a subscription, and a subscription record carrying `group=`. It also rejects the marks that [Values that must return early](#values-that-must-return-early) names. A subscription holds read objects only; the link of an output record names the session. Setting `SCAN` of a record of a session to `I/O Intr` while the IOC runs is refused by Base, which sets it to `Passive`.

The deadline of a request of a subscription is the shortest deadline of its records.

### Values that must return early

After a silence, only the records of the first request of a subscription are sure to return with a short reply. Without a mark that request is the smallest one of the round, and you do not choose its records: the module fills its requests in the order of the record types and of loading, and the objects that are left over form the smallest one. The other records wait for the larger replies, which a slow unit can take seconds to send. Smaller requests do not shorten that wait on a unit that spends its time for each object.

To have a value return among the first, add the word `first` to the link of its record:

```text
record(longin, "<record_name>") {
    field(DTYP, "snmp3")
    field(SCAN, "I/O Intr")
    field(INP, "@PDU1Fast SNMP-FRAMEWORK-MIB::snmpEngineTime.0 first")
}
```

| Rule | Behavior |
| --- | --- |
| Place in a round | The marked records stand at the front of the round of their subscription, in the order they were loaded, before the records without a mark. A unit that answers reads them in the first request of the round, and among the records of one reply with one `PHAS` and one `PRIO` they process first |
| After a silence | The subscription asks first with a request of its marked records alone, in place of its smallest request. This request goes before the smallest requests of the subscriptions without a mark, but not before a SET. Of two requests of marked records, the one with fewer objects goes first, and of two of one size the one admitted first. A round that ended with a timeout just before the unit answers again is not waiting then, and its marked request leaves when the next round is due, up to one period later; this happens when `timeoutMs x (retries + 1)` is shorter than the period |
| Limit | A subscription takes at most 4 marked records, and not more than the `maxVarbinds` of its session. Initialization rejects a marked record beyond that number, and a marked record that is not on a subscription |

A subscription of its own for the value, on the same session, has the same effect without a mark; so has one whose objects all fit in one request. A request in a silence holds at most 4 objects, or the `maxVarbinds` of the session when this is smaller. When another subscription without a mark has a request of the same size, the one admitted first leaves first. The following definitions give the value a subscription of its own:

```text
snmp3Subscription PDU1Fast PDU1 1000
snmp3Subscription PDU1First PDU1 1000
```

The record of that value names `PDU1First` in its link, and the other records keep `PDU1Fast`. The unit then receives one more small request in each period. If `timeoutMs x (retries + 1)` is shorter than the period, a request of that subscription that ends with a timeout just before the unit answers again leaves only in the next period, and its value returns up to one period after the others.

## State of the module as records

The module installs two databases into `db/`. Their records read the state that the IOC process holds; no request goes to a unit. An IOC application loads them with `dbLoadRecords`, the runtime database once and the endpoint database once for each endpoint it wants to show:

```text
dbLoadRecords("$(SNMP3)/db/snmp3Runtime.db", "P=<prefix>")
dbLoadRecords("$(SNMP3)/db/snmp3Endpoint.db", "P=<prefix of the unit>,ENDPOINT=<endpoint id>")
```

| Record | Type | Value |
| --- | --- | --- |
| `$(P)RuntimeState` | `mbbi` | State of the module, as the `snmp3 runtime:` line prints it: `Cold`, `Starting`, `Running`, `Stopping`, `Stopped`, `IncompleteStopped`, or `Failed`. `IncompleteStopped` and `Failed` carry MAJOR |
| `$(P)PeerState` | `mbbi` | State of the endpoint after a responder showed another engine ID: `normal`, `changed`, or `unverified`. `changed` and `unverified` carry MAJOR. While the responder is being asked to authenticate, the record reads `unverified` |
| `$(P)BatchLimit` | `longin` | `limit` of the `snmp3 batch:` line of the address of the endpoint. 0 means that no rejection has lowered the request size, or that the worker of the address has ended or was restarted since. `$(P)BatchSplits` tells the two apart: 0 there means that no request was ever rejected, and a number above 0 beside a limit of 0 means that the limit was lowered and then forgotten with the worker |
| `$(P)BatchSplits` | `longin` | `splits` of the same line, the number of reductions since the IOC started |
| `$(P)MessageSize` | `longin` | `unit` of the `snmp3 size:` line of the endpoint: the maximum message size that the unit reported to the session when it opened; 0 when the unit did not report it or no request of the endpoint has completed yet |
| `$(P)Bulks` | `longin` | `bulks` of the `snmp3 bulk:` line of the address of the endpoint, the number of requests handed to the worker as one GETBULK since the IOC started; a request the worker then does not send is counted too |

`ENDPOINT` is the `id` of an endpoint in the configuration; a record that names an endpoint the loaded configuration does not hold is rejected at initialization, and the IOC prints `snmp3: record initialization rejected: <record>`. Endpoints that share an address share its request size, so their `$(P)BatchLimit` and `$(P)BatchSplits` records read the same values.

Every record has `PINI=YES`, and the macro `SCAN` sets its scan mode (default `1 second`). With a periodic Base SCAN choice such as `5 second` or `.5 second`, a state change appears within one scan period. With `SCAN=I/O Intr`, all `snmp3 state` records share one `I/O Intr` list and process whenever runtime state, endpoint state, or address request size changes. They also process once when Base begins to scan, so that a state that changed during the start of the IOC is shown.

With the macro `SCAN=I/O Intr`, the state records process on state changes:

```text
dbLoadRecords("$(SNMP3)/db/snmp3Runtime.db", "P=<prefix>,SCAN=I/O Intr")
```

## Declared groups of bindings

A binding can carry a `group` label (see [Startup configuration](snmp-rewrite-config.md)). The records of the bindings of one group are admitted one by one, each with its own `deadline_ms`. The dispatcher combines compatible members at the queue front, subject to profile and IPC batch limits. One declared group can span several native requests.

Three consequences are part of the contract:

- **One deadline per request.** A request of a group has the earliest deadline of its members. A member with a later `deadline_ms` can therefore be reported as COMM/INVALID before its own budget has passed, because another member of its request expired first. A member whose own deadline has passed before dispatch expires alone with `deadline before send`, or `no reply` while its endpoint is silent. It does not shorten the request of the others.
- **Shared failures.** A timeout, a worker loss, or a native failure of the group request gives every member the same outcome. K records of a group fail together where K single requests would fail one at a time. The loss count of a monitoring set read in groups is counted per request, not per record.
- **A short wait for the rest of the group.** The dispatcher allows up to 2 ms from the first member's admission, or 0.5 ms after the last member arrived, for more members to join. This collection wait ends when the group is complete and is part of the request budget. Worker readiness and earlier requests can cause additional queueing.

## Recovery time after a containment

After containment, recovery requires the worker to exit and be reaped, the restart backoff to pass, and a replacement worker to send Ready. The first backoff is 250 ms. Consecutive failures increase it to 500, 1000, 2000, and then 4000 ms. A matching Retired frame resets the failure count. The [worker timer reference](snmp-worker-reference.md#timers-and-fairness) gives the configured limits.

A successor admitted behind a retirement keeps the deadline of its own admission throughout recovery. When its predecessor ends in a Deadline, the worker ends that request at the deadline on its own, and the successor is dispatched after the Retired frame on the same worker. A worker that sends nothing within the 1000 ms retire grace is contained, reaped, and relaunched. If the successor's budget expires before dispatch, it completes unsent with COMM/INVALID and `deadline before send`, or `no reply` while its endpoint is silent. Its budget must outlast any remaining retire grace, reap, backoff, relaunch, and Ready exchange for dispatch to remain possible.

The request budget does not bound time spent waiting for Base processing or callback delivery. A put-callback can complete with an alarm without a SET being transmitted. Neither a put nor a put-callback guarantees device delivery within two request budgets. SET completion and GET readback remain separate observations.

The [qualification record](https://github.com/jeonghanlee/snmp3/blob/6f015f8aa1d6b8c7c92811d5a87ded0bac9228bf/docs/milestone-5dff352.md) identifies the products and measured relaunch and put-to-dispatch observations. Those measurements do not establish a fixed recovery or client-completion bound for another execution.
