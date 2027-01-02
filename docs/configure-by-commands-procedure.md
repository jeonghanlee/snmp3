# Configure the module by shell commands

You configure the input/output controller (IOC) of the module without a JavaScript Object Notation (JSON) file: the startup file names the unit as a session, and each record names its object in its link.

## Prerequisites

- The module built with `make -j4` at the checkout root, so that `bin/linux-x86_64` holds `snmp3Ioc`, `snmp3NativeProbe`, and `snmp3Worker`.
- The directory `<config_dir>` and its community file `community.txt`, as created in steps 1, 4, and 5 of [Configure the module at startup](configure-procedure.md).
- The numeric address of your device.
- A shell that runs the commands from the checkout root.

## Steps

1. To write a database with one input record that reads through a subscription and one that reads when it is processed, create `<config_dir>/records.db` with this content:

    ```text
    record(int64in, "Example_UpTime") {
        field(DTYP, "snmp3")
        field(SCAN, "I/O Intr")
        field(INP, "@UnitFast 1.3.6.1.2.1.1.3.0 type=timeticks")
    }
    record(stringin, "Example_Name") {
        field(DTYP, "snmp3")
        field(INP, "@Unit 1.3.6.1.2.1.1.5.0 type=octets")
    }
    ```

2. To write the startup file, create `<config_dir>/startup.cmd` with this content:

    ```text
    on error break
    dbLoadDatabase("<checkout>/dbd/snmp3Ioc.dbd")
    snmp3Ioc_registerRecordDeviceDriver(pdbbase)
    snmp3WorkerPath("<checkout>/bin/linux-x86_64/snmp3Worker")
    snmp3ProbePath("<checkout>/bin/linux-x86_64/snmp3NativeProbe")
    snmp3Session Unit <address> version=2c communityFile=<config_dir>/community.txt
    snmp3Subscription UnitFast Unit 1000
    dbLoadRecords("<config_dir>/records.db")
    iocInit
    snmp3Show * 1
    ```

    Replace `<checkout>` with the absolute path of the checkout root, `<config_dir>` with its absolute path, and `<address>` with the numeric address of your device.

3. To start the IOC and leave it at once, run:

    ```bash
    printf 'exit\n' | bin/linux-x86_64/snmp3Ioc <config_dir>/startup.cmd
    ```

## Verification

The output of `snmp3Show` begins with one line for the session, one for each record's object and one for the subscription, followed by `snmp3 mib:` lines:

```text
snmp3 session: name=Unit address=<address> port=161 version=2c timeoutMs=1000 retries=3 maxVarbinds=32 maxMessageSize=1472 checkRanges=1
snmp3 object: session=Unit id=link.1 oid=1.3.6.1.2.1.1.3.0 type=timeticks operation=get group=none systemInfo=0 subscription=UnitFast
snmp3 object: session=Unit id=link.2 oid=1.3.6.1.2.1.1.5.0 type=octets operation=get group=none systemInfo=0
snmp3 subscription: name=UnitFast session=Unit periodMs=1000
```

A wrong line of the startup file ends the IOC there with `snmp3: <reason>` and `snmp3Ioc: startup script failed`. [Configuration by shell commands](snmp-rewrite-config.md#configuration-by-shell-commands) lists the commands, the options and the link, and [Records that process on a reply](snmp-record-behavior.md#records-that-process-on-a-reply) explains the subscription. An IOC of several units that use version 3 of the Simple Network Management Protocol (SNMPv3) with localized keys loads `iocsh/snmp3Unit.iocsh` once per unit with `iocshLoad`; [One startup file per unit](snmp-rewrite-config.md#one-startup-file-per-unit) lists its macros.
