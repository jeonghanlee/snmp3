# Rotate the passphrases of SNMPv3 localized keys

A rotation replaces the passphrases of the user on the unit and the keys of the unit together.

Abbreviations on this page: SNMPv3 is version 3 of the Simple Network Management Protocol, IOC is an EPICS input/output controller, AMSG is the alarm message field of a record, and COMM/INVALID is the alarm status COMM with the severity INVALID.

## Prerequisites

- The keys of the unit made and installed as in [Create SNMPv3 localized keys](localized-key-procedure.md), and the prerequisites of that page.
- Access to the management interface of the unit, to change the passphrases of the user.

## Steps

1. Write the new passphrases into new files of a new `<secret_dir>`, as in [Create the passphrase files from passphrases](localized-key-procedure.md#create-the-passphrase-files-from-passphrases).
2. Change the passphrases of the user on the unit through its management interface.
3. Make the keys into a new `<key_dir>`, as in [Read the engine ID of the unit](localized-key-procedure.md#read-the-engine-id-of-the-unit) and [Make the key files](localized-key-procedure.md#make-the-key-files). The engine ID does not change with the passphrases.
4. Install the keys into a new `<ioc_key_dir>`, set the new paths in the configuration, and restart the IOC, as in [Install the keys on the IOC host](localized-key-procedure.md#install-the-keys-on-the-ioc-host).
5. After the IOC reads the unit, remove the old key directory from the IOC host and the old passphrase files from the secret store.

Between steps 2 and 4, the unit does not answer the old keys, and every record of the unit is COMM/INVALID with the AMSG text `no reply` or `deadline before send`.

## Verification

To check the new keys, follow the [Verification](localized-key-procedure.md#verification) section of the creation procedure: the endpoint shows `state=normal`, and the records of the unit read without alarm.
