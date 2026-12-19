# Measure devices through the module database

You read the devices through the shipped module: an input/output controller (IOC) with a record database, one binding and one record per object, and the address worker, all on the operator host. The once run (T2) measures the pass time of the monitoring set. The sustained run (T3) measures the schedule with a second client on the device.

## Prerequisites

- The permission of the owner of the devices. A person must be present, as for phase 4 of [Measure device request performance](test-procedure.md).
- The repository built with `make -j4` at its root, and the tools built with `bash docs/snmp-performance/tools/build.sh <bin_dir>`.
- A targets file and an object list, as described in the [performance test reference](test-reference.md#inputs-of-the-measurements).
- For the paired T3 comparison, each target's `idle_seconds` is 60. The direct phase has a fixed 60 s idle phase; a target's value overrides the module option.
- An SNMPv3 user with read access only. The module sends GET requests only.
- The passphrase files of each target owned by the user who runs the tool, with no group or other permission bits. Each file holds the passphrase with at most one trailing newline.
- No other client on the devices. The tool cannot detect other clients, so stop them first and announce the hold to other users of the device.
- Bash at the repository root, because the commands use arrays and paths relative to it.
- Python 3 and the Base installation that `configure/RELEASE.local` names.

## Steps

1. To set the variables once, run these commands. Replace each path placeholder with an absolute path.

    ```bash
    export T=<targets_file> O=<objects_file> OUT=<results_dir> BIN=<bin_dir> EPICS_BASE=<base_dir>
    TOOLS=docs/snmp-performance/tools
    AUTH="<authorizing_person_and_date>"
    MODULE=(python3 "$TOOLS/run_module_database.py" --targets "$T" --objects "$O")
    MODULE+=(--groups on --confirm-authorized "$AUTH")
    ```

    Replace `<authorizing_person_and_date>` with the authorizing person and date. The main commands select declared groups explicitly; the tool otherwise defaults to `--groups off`.

2. To create the results directory, run:

    ```bash
    mkdir -p "$OUT"
    ```

3. To run T2, the once run with its direct pass for each device, run this command from the repository root:

    ```bash
    "${MODULE[@]}" --output "$OUT/mod-t2" --once --direct-binary "$BIN/device_sweep"
    ```

4. To run T3, the sustained run with its idle phase and its second client, run:

    ```bash
    "${MODULE[@]}" --output "$OUT/mod-t3" --probe-binary "$BIN/device_sweep"
    ```

    Optional: to record the resources of the IOC and the worker during T3, add `--sample-seconds 10` to this command. The run then writes `resources.csv` and `counters.csv` into each case directory. The [resource sampling](test-reference.md#resource-sampling) section lists the columns.

5. To get the direct comparison for T3, run phase 4 of the device tool in the same session, with 10 s between devices:

    ```bash
    PHASE=(python3 "$TOOLS/run_device_phases.py" --targets "$T" --oids "$O" --out "$OUT" --tools "$BIN")
    "${PHASE[@]}" phase4
    ```

6. To print the report tables of the direct phase, run:

    ```bash
    python3 "$TOOLS/summarize_results.py" "$OUT"
    ```

A T2 run takes about 7 minutes per device with a second-generation network management card (NMC2) and about 3 minutes per device with a third-generation card (NMC3). A T3 run with a 60 s idle phase takes about 17 minutes per device; with the 300 s idle phase of the NMC3 reference inputs, it takes about 21 minutes on NMC3. Phase 4 takes about 16 minutes per device. The [time budget](test-reference.md#time-budget-of-a-full-run) lists the details.

## Verification

Read these fields of `module-results.json` in the output directory of each run. The [result fields](test-reference.md#result-fields-to-read) table of the reference explains each field.

- T2: `pass_p50_ms`, `valid_passes`, `direct_p50_ms`, and `module_to_direct_ratio`. The ratio must be at most 1.5.
- T3: `schedule.overruns` must be 0, `schedule.loss_percent` must be below 0.5, and the `second_client.p95_ratio` must be at most 1.25 times the direct ratio of `phase4.json`.
- Both: `stopped` must be `null` and `invalid` must be `false`. For a device run, `authorization` must name the authorizing person and the date. A fixture run leaves `authorization` as `null`.

The exit code of the tool is 0 for a completed run, 1 for an error, 10 for a stop, and 12 for an invalid run. The [stop rules](test-reference.md#stop-rules-of-the-module-tool) table of the reference lists what to do for each stop.

A run with `--groups off`, one request per record, is the module baseline of T2 and T3. It is expected to exceed the 1.5 ratio. With an added round trip of 20 ms and of 100 ms, the fixture diagnostic of 2026-10-12 gives a ratio of about 26 (7977 ms against 308 ms, and 36746 ms against 1433 ms); the [performance qualification record](https://github.com/jeonghanlee/snmp3/blob/6f015f8aa1d6b8c7c92811d5a87ded0bac9228bf/docs/milestone-5dff352.md#m14---group-record-requests-and-wake-on-readiness-on-the-record-path) holds the run. Record such a run as the baseline.
