# Draft and check a database against its MIB

You write the draft of the records of one column of a Management Information Base (MIB) and check a database against its MIB. The two programs read MIB files and a database and contact no unit.

## Prerequisites

- The module built with `make -j4` at the checkout root, so that `bin/linux-x86_64` holds `snmp3MibDraft.pl`, `snmp3MibCheck.pl`, and `snmp3NativeProbe`.
- A directory with the MIB files, named `<mib_dir>` in the steps. The steps use an object of `PowerNet-MIB`; the checkout does not hold this MIB, so `<mib_dir>` must hold its file.

## Steps

The steps name the absolute path of the checkout root as `<checkout>` and the directory that receives the database as `<config_dir>`.

1. Optional: If `<config_dir>` does not exist, to create it, run:

    ```bash
    mkdir -p <config_dir>
    ```

2. To write the draft of the records of one column, for the indexes 1 to 8, run:

    ```bash
    tool=<checkout>/bin/linux-x86_64/snmp3MibDraft.pl
    "$tool" --mib <mib_dir> --index 1..8 PowerNet-MIB::rPDU2OutletSwitchedStatusState > <config_dir>/records.db
    ```

3. To check the database, run:

    ```bash
    <checkout>/bin/linux-x86_64/snmp3MibCheck.pl --mib <mib_dir> <config_dir>/records.db
    ```

    A script reads the result from the exit status: 0 for a database without findings, 1 for findings, and 2 for a fault of the call or of the probe.

## Verification

The draft begins with a three-line header comment. Each instance then carries comments with its object name, access, type, optional units, and enumeration labels, followed by its records:

```text
# PowerNet-MIB::rPDU2OutletSwitchedStatusState.1: read-only, integer
# states: 1 = off, 2 = on
record(longin, "$(P)rPDU2OutletSwitchedStatusState_1") {
    field(DESC, "Indicates the present switch state of th")
    field(DTYP, "snmp3")
    field(INP, "@$(SESSION) PowerNet-MIB::rPDU2OutletSwitchedStatusState.1")
}
```

For a database without findings, the checker prints one line and exits with status 0:

```text
snmp3MibCheck: 0 findings in 8 records checked
```

A finding of the checker names the file, the line, the record and the class of the fault, for example `records.db:12: $(P)Example: index: MIB name PowerNet-MIB::rPDU2OutletSwitchedStatusState carries no index of an instance`. [Checking and drafting a database](snmp-rewrite-config.md#checking-and-drafting-a-database) lists the classes, the options and what the draft writes.
