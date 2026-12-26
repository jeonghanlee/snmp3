# Compare the module with the legacy module on two units

You run one IOC at a time on the two units, the legacy IOC or the module, and read the times of its start, its steady reading and its return from a loss. The programs send SNMP GET only. They take everything that belongs to your site from one site file that stays outside the repository.

## Prerequisites

- The repository built with `make` at its root, and Bash at the repository root for the commands below.
- The legacy IOC application, built outside this repository.
- The permission of the owner of the two units. No other IOC reads the units during a run.
- A site file with one `key=value` in each line. A line that begins with `#` is a comment, and a key marked with `*` can repeat. The table lists the keys.

| Key | Value | How to make it |
| --- | --- | --- |
| `out` | Directory that receives the run directories | Create an empty directory outside the repository. |
| `targets` | Targets file with the labels `PDU1` and `PDU2` | Write it in the [format of the targets file](test-reference.md#format-of-the-targets-file). The legacy IOC needs the user, the two algorithms and the two secret files of each target; the module IOC needs only the address and the port. |
| `ca_bin` | Directory of `camonitor` | Use `bin/<host_arch>` of the EPICS Base that built the IOC. |
| `ca_address` | Channel Access address of the IOC | Write `127.0.0.1:19101`. `measure_run.pl` monitors the records at that address only, and a startup file of `startup_from_bindings.pl` makes the module IOC serve it. Make the legacy IOC serve it too, with `EPICS_CAS_INTF_ADDR_LIST=127.0.0.1` and `EPICS_CA_SERVER_PORT=19101` in its startup file or as `legacy_env`. |
| `record*` | `<label>=<record>`, the freshness record of a unit | Name one input record of each unit whose value advances with time. |
| `listen*` | `<label>=<address>:<port>`, the listen address of the relay of a unit | Choose a free loopback address and port for each unit. |
| `unit*` | `<prefix>=<label>`, the beginning of the record names of a unit | Take the prefix from the record names of the IOC. |
| `ioc_env*` | `<name>=<value>`, set for both IOCs | Give each IOC the listen address of each relay in place of the address of the unit. |
| `module_cwd`, `module_command` | Working directory and command line of the module IOC | Write the startup file and its records with `startup_from_bindings.pl`; the passphrase files stay where your configuration names them. |
| `legacy_cwd`, `legacy_command` | Working directory and command line of the legacy IOC | Use a startup file that names each unit by the listen address of its relay. |
| `module_env*`, `legacy_env*` | `<name>=<value>`, set for that IOC only | Add what one IOC needs and the other does not. |
| `module_hash*`, `legacy_hash*` | Path whose hash the run records | Name the startup file, the records file, the IOC executable and its libraries. |
| `module_records`, `legacy_records` | Listing of the records of the IOC | Start the IOC, run `dbl "" "RTYP DTYP"` at its shell, and save the lines of the form `<record>, "<type>", "<device_support>"`. |
| `module_support`, `legacy_support` | Device support name of the input records | Read the third field of the listing. |
| `module_inputs`, `legacy_inputs` | Names of the input records, one in each line | Filter the listing as step 2 shows. |
| `credential_base` | Directory in memory for the credential file of the legacy module | Create a directory of mode 0700 below `/dev/shm`. `measure_run.pl` writes the file `ver3.txt` in a directory below it and removes that directory at `iocInit`. |
| `control` | Optional control directory of the relays | Create an empty directory. It is needed only for a loss made at a relay. |

## Steps

Run steps 3 to 9 for `legacy` and then for `module`, as `<kind>`. Never run two IOCs on the units at one time.

1. To set the variables once, run these commands at the repository root:

    ```bash
    TOOLS=docs/snmp-performance/tools
    TYPES='aai|ai|bi|int64in|longin|lsi|mbbi|mbbiDirect|stringin|waveform'
    ```

2. To write the list of input record names of one IOC from its listing, run:

    ```bash
    perl -ne 'print "$1\n" if /^(\S+), "(?:'"$TYPES"')", "<device_support>"$/' <listing_file> > <inputs_file>
    ```

    `<device_support>` is the device support name of that IOC, `<listing_file>` its listing, and `<inputs_file>` the file that the key `module_inputs` or `legacy_inputs` names.

3. To time the start of the IOC, run a start. It watches the IOC for 75 s and ends with the line `done <run_directory> exit=0`.

    ```bash
    bash "$TOOLS/compare_hold.bash" <site_file> <kind> start
    ```

4. To read the start times of each unit and the error lines of the IOC log from that run, run:

    ```bash
    bash "$TOOLS/compare_judge.bash" <site_file> <kind> start <run_directory>
    ```

5. To measure a steady phase of 300 s, run a steady run. It ends with the line `done <run_directory> exit=0`.

    ```bash
    bash "$TOOLS/compare_hold.bash" <site_file> <kind> steady
    ```

6. To read the alarm events, the error lines and the interval of new values of that run, run:

    ```bash
    bash "$TOOLS/compare_judge.bash" <site_file> <kind> steady <run_directory>
    ```

7. To hold the IOC for a loss of one unit, start a hold in one terminal. `<seconds>` covers the time before the loss, the loss and the return. Wait for the line `ready <run_directory> at <time>`.

    ```bash
    bash "$TOOLS/compare_hold.bash" <site_file> <kind> hold <seconds>
    ```

8. Make the loss, and note the UTC time of its begin and of its end to a hundredth of a second. For a loss at the relay, run steps 2 and 3 of [Hold an IOC while a relay loses a unit](relay-loss-procedure.md). A cut of the link itself is made by the owner of the network equipment.

9. After the line `done <run_directory> exit=1`, judge the loss:

    ```bash
    bash "$TOOLS/compare_judge.bash" <site_file> <kind> cut <run_directory> <label> <cut_time> <restore_time>
    ```

    `<label>` is the label of the unit that was lost. The two times have the form `2026-12-25T01:04:55.45Z`.

## Verification

Print the field of a run that names what it lacks:

```bash
grep '"incomplete_reasons"' <run_directory>/run/run.json
```

The output of a complete run is:

```text
   "incomplete_reasons" : [],
```

`compare_hold.bash` ends with the exit status of `measure_run.pl`: 0 for a complete steady run or a check that passed. A hold with a loss ends with status 1, because the freshness record of the lost unit showed an alarm. After a run of the legacy IOC, the last line of `<run_directory>/holder.out` holds `"credential_file_left":null`, and the directory of `credential_base` holds nothing.

The start prints, for each unit, `inputs`, `valid` and `all_valid_s`, the time from the start of the IOC to the last input record without an alarm status, and `log.error_lines`. The steady run prints the alarm events of each unit, the error lines and the median interval of new values. The judgment of a loss prints the report of `link_check.pl` with `alarm_window`, the times of the return of the lost unit, and for the other unit the intervals of new values and of the replies that carry its freshness record. Its exit status is 0 when every tool ended with 0; `link_check.pl` ends with 1 when one of its four checks fails.
