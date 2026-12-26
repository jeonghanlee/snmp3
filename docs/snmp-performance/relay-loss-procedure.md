# Hold an IOC while a relay loses a unit

You make one unit silent for the IOC without touching a cable or the unit. The relay of that unit stops forwarding requests while a switch file exists, and the unit sees no request in that time.

## Prerequisites

- The site file of [Compare the module with the legacy module on two units](comparison-procedure.md), with the key `control`.
- The control directory that the key names, empty.
- Bash at the repository root, with `TOOLS=docs/snmp-performance/tools` set.

## Steps

1. To start the hold, run this command in one terminal. A loss of 300 s fits in a hold of 480 s.

    ```bash
    bash "$TOOLS/compare_hold.bash" <site_file> module hold 480
    ```

2. After the line `ready <run_directory> at <time>`, wait about 60 s. Then, to begin the loss, create the switch file of the unit in a second terminal. The command prints the time of the cut.

    ```bash
    touch <control_dir>/drop-<label> && date -u +%FT%T.%2NZ
    ```

    `<control_dir>` is the control directory and `<label>` the label of the unit, `PDU1` or `PDU2`.

3. After the length of the loss, to end it, remove the switch file. The command prints the time of the restore.

    ```bash
    rm <control_dir>/drop-<label> && date -u +%FT%T.%2NZ
    ```

4. After the line `done <run_directory> exit=1`, judge the hold with the two times. The status is 1 because the freshness record of the lost unit showed an alarm.

    ```bash
    bash "$TOOLS/compare_judge.bash" <site_file> module cut <run_directory> <label> <cut_time> <restore_time>
    ```

## Verification

Count the requests that the relay did not forward:

```bash
grep -c '"dropped": true' <run_directory>/run/relay-<label>.jsonl
```

The count is above 0, for example:

```text
150
```

In the output of step 4, `replies_in_cut` is 0 and the four checks of `link_check.pl` have `"passed" : true`. `first_reply_after_restore_s` and `record_valid_after_first_reply_s` give the return of the freshness record, and `all_inputs_valid_after_restore_s` the return of all input records of the unit.

The files `delay-<label>` and `damage-<label>` switch the relay in the same way; `pod2text "$TOOLS/udp_relay.pl"` describes their content.
