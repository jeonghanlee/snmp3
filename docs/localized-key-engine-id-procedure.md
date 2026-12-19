# Make new keys after an engine ID change

A replaced network management card of a unit, or a card reset to its defaults, has another engine ID, and the keys of the old engine ID do not work with it. The worker reads the engine ID of the unit before it opens a session of version 3 of the Simple Network Management Protocol (SNMPv3) with localized keys and sends no GET or SET under another engine ID. The endpoint goes to the state `unverified`, and the input/output controller (IOC) writes one line to its log:

```text
snmp3 engine: endpoint=<endpoint_id> state=unverified previous=<hex> current=<hex> authenticated=0 time=<utc_time>
```

The state lasts until the IOC restarts with keys for the new engine ID. A restart with the old keys returns to the same state, because the worker compares the engine ID again at the start.

## Prerequisites

- The prerequisites of [Create SNMPv3 localized keys](localized-key-procedure.md).
- The passphrase files of the user in `<secret_dir>`. When they do not exist, write them as in [Create the passphrase files from passphrases](localized-key-procedure.md#create-the-passphrase-files-from-passphrases).
- Access to the management interface of the unit, when the card lost its users.

## Steps

1. When the card lost its users, create the user with its passphrases and algorithm set on the unit again.
2. Read the engine ID and make the keys into a new `<key_dir>`, as in [Read the engine ID of the unit](localized-key-procedure.md#read-the-engine-id-of-the-unit) and [Make the key files](localized-key-procedure.md#make-the-key-files).
3. Install the keys with the new `keyEngineId`, and restart the IOC, as in [Install the keys on the IOC host](localized-key-procedure.md#install-the-keys-on-the-ioc-host).

[Another engine ID at the address](snmp-record-behavior.md#another-engine-id-at-the-address) describes the records and the report in this state.

## Verification

To show the state of each endpoint, run `snmp3RuntimeReport` in the IOC shell. An endpoint whose unit has the engine ID of its keys shows `state=normal` in these lines of the report:

```text
snmp3 peer: address=<address_index> state=normal
snmp3 endpoint: id=<endpoint_id> address=<address_index> state=normal
```

The records of the unit read without alarm; see the [Verification](localized-key-procedure.md#verification) section of the creation procedure for keys that do not match the passphrases.
