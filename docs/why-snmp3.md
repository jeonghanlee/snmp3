# Why snmp3

One input/output controller (IOC) reads and writes several devices with the Simple Network Management Protocol (SNMP). Each request ends within a known time, a value that cannot be read shows why, and a fault of one device does not reach the others.

The [glossary](glossary.md) defines the abbreviations.

## Goals

| Goal | How snmp3 does it |
| --- | --- |
| Isolate the devices | One worker process for each device address; the IOC process has no Net-SNMP code |
| Show only values that were read | No value cache; every value is the reply to a request |
| End every request, with a reason | A deadline, an alarm, and a message in `AMSG`; limits on each queue |
| Need no tuning for each device | The module groups objects into requests and makes a rejected request smaller |
| Join record processing and reading | The reply to a subscription processes its records |

A subscription is the way to reach these goals for many records: the module reads the objects by a period and the records process with the reply. See [Records that process on a reply](snmp-record-behavior.md#records-that-process-on-a-reply).

## Measured against the earlier module

The earlier module is `devSnmp` (`snmp-1.1.0.4ja`). Both modules ran in turn, one at a time, on two APC power distribution units, one with an NMC2 card and one with an NMC3 card, with GET requests only.

| Measure | Earlier module | snmp3 | Build and date of snmp3 |
| --- | --- | --- | --- |
| Interval between new values, NMC2 unit | 1.9 to 2.0 s | 1.48 to 1.50 s | `0.2.0`, 2026-12 |
| Interval between new values, NMC3 unit | 1.15 to 1.25 s | 1.00 s | `0.2.0`, 2026-12 |
| NMC2 unit while the link of the NMC3 unit is cut | A value every 27 to 36 s | A value every 1.5 s | `0.2.0`, 2026-12-21 |
| NMC3 unit while the link of the NMC2 unit is cut | A value every 8 to 12 s | A value every 1.0 s, in one of six cuts 1.5 s | `0.2.0`, 2026-12-22 |
| Records of the unit that is cut | No `no reply` message | All 164 show `no reply` | `0.2.0`, 2026-12 |
| First value after the first reply of a returned unit | 1.2 to 3.5 s | Under 0.1 s, record marked `first` | Development build after `0.2.0`, 2026-12-25 |
| Alarm events and error lines in a steady run | 0 | 0 | `0.2.0`, 2026-12 |

Both modules ran with a timeout of 2 s and one retry. The earlier module also had the `MAXOIDS` of the deployed IOC, 20 for the NMC2 unit and 50 for the NMC3 unit; snmp3 had no request size set.

The intervals are medians. The runs of release `0.2.1` gave 1.47 s and 1.00 s for the two units in a steady run, without the earlier module beside them.

## Where snmp3 is not better, or was not compared

- One request takes longer: a median of 663 to 673 ms against 43 to 52 ms on the NMC2 unit, and 19 ms against 9 to 10 ms on the NMC3 unit (release `0.1.0`).
- After a loss made at a UDP relay, one run of each gave the first value 4.0 s after the loss ended with snmp3 and 1.9 s with the earlier module (`0.2.0`).
- The sustained performance target with a second client is not met.
- CPU and memory use were not compared.

The runs and their conditions are in the [register of release `0.2.0`](https://github.com/jeonghanlee/snmp3/blob/f1e16e9cee0d422d03b38e2433932404cee6eaf9/docs/milestone-0.2.0.md); those of release `0.2.1` are in [its register](https://github.com/jeonghanlee/snmp3/blob/f1e16e9cee0d422d03b38e2433932404cee6eaf9/docs/milestone-0.2.1.md). How the earlier module works is in the [review of its source](https://github.com/jeonghanlee/snmp3/blob/master/docs/legacy-review.md).
