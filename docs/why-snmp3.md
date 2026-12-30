# What the snmp3 module does

snmp3 reads and writes Simple Network Management Protocol (SNMP) objects from records of an Experimental Physics and Industrial Control System (EPICS) input/output controller (IOC). It serves several devices from one IOC.

The [glossary](glossary.md) defines the abbreviations.

## Isolation of the devices

- Each device address has its own worker process. The worker runs the Net-SNMP library.
- The IOC process does not link Net-SNMP.
- A device that is slow or does not answer delays only the records of its own address.
- The module replaces a worker that fails. It starts a worker at most four times in 60 seconds for one address.

## Values and failures

- Every value on a record comes from the reply to a request. The module keeps no value cache.
- A subscription reads a set of objects on a period. Its records process with each reply.
- Every request ends with a value or with a failure, no later than its deadline.
- A failure sets the alarm of the record, and the alarm message (`AMSG`) names the reason.

## What you configure

- Sessions for SNMPv1, SNMPv2c, and SNMPv3, by shell commands or by one configuration file.
- One startup file for each unit of the SNMPv3 localized-key form.
- Objects by numeric object identifier (OID) or by name from a management information base (MIB).
- SNMPv3 passphrases or localized keys, read from files that only the IOC user can read.

The [architecture page](snmp-rewrite-architecture.md) shows how the parts connect. The [module contract](snmp-rewrite-contract.md) lists the record types and the alarms.
