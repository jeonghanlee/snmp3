# When a value does not arrive

A record that cannot get its value shows an alarm, and `AMSG` names the reason. This page lists each reason and what to check.

The [glossary](glossary.md) defines the abbreviations.

## Read the message

```bash
caget <record_name>.SEVR <record_name>.STAT <record_name>.AMSG
```

Replace `<record_name>` with the name of the record.

| `AMSG` | Meaning | Check |
| --- | --- | --- |
| `no reply` | The unit did not answer in time | Power and link of the unit, address and port, community or user and passphrases |
| `deadline before send` | The request waited in the queue until its deadline | How many records share the address; use a subscription or a `group` |
| `request not admitted` | The queue of the address is full, the module is not running, or the value does not fit the object or the transfer | Queue limits (`snmp3QueueLimit`), `snmp3RuntimeReport`, and the size of the value |
| `tooBig` | The unit refused the size of the request | Nothing for reads: the module makes the next request smaller |
| `unreadable rejection` | The request timed out after a reply that could not be parsed | Nothing for reads: the module makes the next request smaller |
| `<status> index <n>` | The unit refused the value at position `n` with that error status | The object identifier, the type, and the access of the object |
| `engine ID changed: restart IOC` | Another unit answers at this address | Find the cause, then restart the IOC |
| `engine ID unverified: restart IOC` | The module cannot prove which unit answers | Find the cause, then restart the IOC |

A record can also stay in alarm with an empty `AMSG`, for a link that the record cannot use (LINK/INVALID) or a value the record type cannot hold. See [Mapping of failures to alarms](snmp-rewrite-contract.md#mapping-of-failures-to-alarms).

## Check the module

1. To see the state of the module and of each address, run this command in the IOC shell:

    ```text
    snmp3RuntimeReport
    ```

    `state=Running` shows that the module runs. `ready=1` on the `snmp3 worker:` line of the address shows that its worker is ready.

2. To see the configuration that the IOC holds, run:

    ```text
    snmp3ConfigReport
    snmp3Show * 1
    ```

## Records that are slow to update

A record with a periodic `SCAN` sends its own request each time it processes. Many such records on one address wait for each other. Move them to a subscription with `SCAN="I/O Intr"`; see [Records that process on a reply](snmp-record-behavior.md#records-that-process-on-a-reply).

## Verification

The record shows no alarm and its time stamp (`TIME`) advances at the period of its `SCAN` or of its subscription.
