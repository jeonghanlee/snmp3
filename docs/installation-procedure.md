# Install the module from a release tag

You build the module in a clone of the repository at a release tag and use its products from that clone. The build has no separate install step: the programs, libraries, database definitions, databases, MIB directory, and unit file stay in the directories `bin`, `lib`, `dbd`, `db`, `mibs`, and `iocsh` of the clone. The verification reads one value from the fixture agent that the build produces, so it needs no device.

## Prerequisites

- A Linux host of the architecture `linux-x86_64`. The build was observed on Debian 13 and on Rocky Linux 8.10.
- EPICS Base 7.0.10 or a later 7.0 release, built for `linux-x86_64`.
- A C++ compiler, GNU Make, Perl, and Git.
- The development files of Net-SNMP 5.8 or 5.9, with the program `net-snmp-config`. On Debian 13 the package is `libsnmp-dev`; on Rocky Linux 8.10 it is `net-snmp-devel`.

## Steps

1. To clone the repository at the release tag, run:

    ```bash
    git clone --branch <tag> https://github.com/jeonghanlee/snmp3.git <install_dir>
    ```

    Replace `<tag>` with the release tag, for example `0.2.0`. The release `0.2.0` builds on EPICS Base 7.0.10 only. Replace `<install_dir>` with the absolute path of a directory that does not exist yet.

2. To name the EPICS Base installation of the build, run:

    ```bash
    printf 'EPICS_BASE = %s\n' '<base_dir>' > <install_dir>/configure/RELEASE.local
    ```

    Replace `<base_dir>` with the absolute path of the EPICS Base installation.

3. To build the module, run:

    ```bash
    make -C <install_dir> -j4
    ```

    The command ends with exit status 0. On Debian 13 the compiler prints the warnings `"linux" redefined` and `'-Werror=implicit-function-declaration' is not valid for C++`, which come from the compiler flags of `net-snmp-config`. On Rocky Linux 8.10 the build prints no warning.

## Verification

1. To list the programs of the build, run:

    ```bash
    ls <install_dir>/bin/linux-x86_64
    ```

    The list holds the IOC, the worker, the probe, the fixture agent, and the tools:

    ```text
    snmp3Ioc  snmp3LocalizedKey.pl  snmp3MibCheck.pl  snmp3MibDraft.pl  snmp3NativeAgent
    snmp3NativeApiProbe  snmp3NativeProbe  snmp3NativeTest  snmp3Worker
    ```

2. To create a private directory for the check, run:

    ```bash
    mkdir -m 700 <check_dir>
    ```

    Replace `<check_dir>` with the absolute path of a directory that does not exist yet.

3. To write the configuration of the fixture agent and the community file of the session, run these two commands. The agent and the module reject a file that another user owns or that has any group or other permission bit:

    ```bash
    (umask 077 && printf '%s\n' 'rwcommunity fixture-community 127.0.0.1 .1.3.6.1.4.1.53864' > <check_dir>/agent.conf)
    (umask 077 && printf '%s\n' 'fixture-community' > <check_dir>/community.txt)
    ```

4. To start the fixture agent on UDP port 16161 of the loopback address, run:

    ```bash
    <install_dir>/bin/linux-x86_64/snmp3NativeAgent 16161 4 <check_dir>/agent.conf > <check_dir>/agent.out 2>&1 &
    ```

    The agent runs as a background job of the shell and writes its events to `<check_dir>/agent.out`.

5. In `<check_dir>/check.db`, write one input record that reads the integer object of the fixture agent every second:

    ```text
    record(longin, "Check:Value") {
        field(DTYP, "snmp3")
        field(INP, "@Fixture 1.3.6.1.4.1.53864.4.1.0 type=integer")
        field(SCAN, "1 second")
    }
    ```

6. In `<check_dir>/check.cmd`, write the startup commands, with `<install_dir>` and `<check_dir>` replaced in every line:

    ```text
    dbLoadDatabase("<install_dir>/dbd/snmp3Ioc.dbd")
    snmp3Ioc_registerRecordDeviceDriver(pdbbase)
    snmp3WorkerPath("<install_dir>/bin/linux-x86_64/snmp3Worker")
    snmp3ProbePath("<install_dir>/bin/linux-x86_64/snmp3NativeProbe")
    snmp3Session Fixture 127.0.0.1:16161 version=2c communityFile=<check_dir>/community.txt
    dbLoadRecords("<check_dir>/check.db")
    iocInit
    epicsThreadSleep 3
    dbgf Check:Value
    dbgf Check:Value.SEVR
    ```

    The commands define one session by shell command, load the record, wait three seconds, and print the value and the alarm severity of the record.

7. To run the IOC with these commands, run:

    ```bash
    <install_dir>/bin/linux-x86_64/snmp3Ioc <check_dir>/check.cmd
    ```

    The IOC prints the value of the fixture object and no alarm, and then the prompt of the IOC shell:

    ```text
    DBF_LONG:           -123 = 0xffffff85
    DBF_STRING:         "NO_ALARM"
    ```

    The value came through the worker, so the IOC, the worker, the probe, and the libraries of the build load and work together.

8. At the prompt, to stop the IOC, enter:

    ```text
    exit
    ```

9. To stop the fixture agent, run:

    ```bash
    kill %?snmp3NativeAgent
    ```

    The job specification `%?snmp3NativeAgent` names the background job whose command holds that text, so other background jobs of the shell are left alone.

To configure the module for a device, continue with [Configure the module at startup](configure-procedure.md).
