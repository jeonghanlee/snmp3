# Observation Tools

## Scope

Collect and evaluate native SNMP request events, fresh IOC resource reports,
CA values and grouped polling cycles, and compare the module with the earlier
SNMP module on two units. Python commands require Python 3 and accept
`--help`. Perl commands use only core modules and accept `--help`, which prints
their synopsis and options; `pod2text <command>` prints their output and exit
statuses as well. Runtime inputs and outputs belong outside this directory.

**Out of scope:** Equipment configuration, write tests other than the SET of
one outlet, application-specific legacy conversion rules and deployment.
APC-specific recovery scenarios belong in the APC application's `tests/`
directory. The comparison with the earlier SNMP module covers the read
measurement of two units, labelled `PDU1` and `PDU2`, by the Perl commands
below. `outlet_set_time.pl` sends the only SNMP SET to a unit that this
directory holds: the SET of one outlet through an IOC record.

## Components And Data Flow

| Component | Input | Output |
| --- | --- | --- |
| `build_observer.py` | Explicit module source/install tree and EPICS Base | `observer.so`, compiler output and build receipt |
| `native_observer.cpp` | `SNMP3_OBSERVER_LOG`, an absolute path | Runtime qualification sink selected before IOC startup |
| `native_observation.py` | Actual IOC child, report log and native events | Fresh report samples and request-lifetime observations |
| `evaluate_native.py` | Log, independent SHA-256 and monotonic microsecond window | Native coverage, callback counts and descriptive timing |
| `capture_ca.py` | Installed `libca.so` and requested channel lists | Values, native status/severity and integer timestamps |
| `poll_cycles.py` | CA monitor text and UTC nanosecond window | Paired State/Meas/Slow polling generations |
| `evaluate_cycles.py` | Monitor digest and window JSON | Polling coverage and cycle durations |
| `analyze_observation.py` | Completed run, binding inventory and PV prefix | Separate replay inputs, commands and combined summary |
| `startup_from_bindings.pl` | Database of binding links, configuration with one profile, MIB names and key directories | `startup.cmd` and `records.db` of a module IOC |
| `udp_relay.pl` | Listen address, unit address and an optional control directory | Forwarded datagrams, one JSON line per datagram and a summary of paired requests; while a switch file exists, requests not forwarded, replies passed on late or a reply cut by one byte |
| `interval_stats.pl` | `camonitor -tsc` lines of one record and an optional window | Intervals between new values on server and client time |
| `measure_run.pl` | Targets file, IOC command, input record names and freshness records | Run directory with relay logs, `camonitor.log`, `inputs.json` and `run.json` |
| `count_errors.pl` | `dbl` listing, `camonitor -tsc` log, `run.json` and IOC log | Alarm events per unit and error lines of the log |
| `link_check.pl` | `dbl` listing, `camonitor -tsc` log of the `AMSG` of every input record, times of the cut and of the restore, optional window | Four checks of one cut and restore of the link of a unit, and the messages per unit and interval; with a window, the records of each unit in alarm in it |
| `start_times.pl` | Run directory of `measure_run.pl`, input record names, record prefix of each unit | Per unit, the time from the start of the IOC to the first line without an alarm status of every input record, and the error lines of the IOC log |
| `return_times.pl` | Run directory, label of a unit, times of the cut and of the restore, one record, optional input record names | The time from the restore and from the first reply of the unit to the first line without an alarm status of the record, and of the last of all input records |
| `reply_intervals.pl` | Run directory, label of a unit, one record and a window | Intervals between the replies of the unit to the request that carries the record |
| `compare_hold.bash` | Site file, `legacy` or `module`, and `start`, `steady` or `hold` with its seconds | One run of `measure_run.pl` in a new directory; for a hold also the `AMSG` log of every input record |
| `compare_judge.bash` | Site file, a run of `compare_hold.bash` and, for a cut, the label of the unit and the two times | The results of the tools above for a start, a steady run or a cut |
| `outlet_set_time.pl` | Command record of one outlet, flag file, targets file or fixture session, observer | One JSON result per run: the time from each put to the changed state, the alarm of the record, and the restore |
| `outlet_watch.c` | Unit address, SNMPv3 user and secret files, optional object identifier | One line per change of the object read: wall time in ms and value |

The native collector reuses `resource_sampler.py`. CA capture reuses
`tests/rewrite/apcpdu_grouped_ca.py`; it does not install another CA framework.
The cycle evaluator imports `poll_cycles.py`, without an equipment runner.
Keep this repository layout when using the CA capture command.

## Interfaces

`build_observer.py` requires `--module-root`, `--base` and a new `--output`
directory. It supports Linux shared-library builds, with `--arch` defaulting
to `linux-x86_64` and `--compiler` to `g++`. Use the module and Base that built
the observed IOC. The receipt identifies direct source/header/library inputs;
it is not a complete compiler or transitive dependency manifest.

For an authorized IOC observation, preload the resulting library with
`LD_PRELOAD` and select an absolute log using `SNMP3_OBSERVER_LOG`.
The constructor calls the existing Runtime qualification API. It removes both
variables before worker execution. It does not override transport symbols.
The IOC and its startup configuration remain the caller's responsibility.

`evaluate_native.py` requires `--native-log`, `--sha256`, `--start-us`,
`--end-us` and a new `--output` JSON. Both window edges are inclusive.
Use `--callback-header` and `--callback-header-sha256` to bind evaluation to
the SDK header used by the capture. The default header is
`/usr/include/net-snmp/library/snmp_api.h`. Unknown or incomplete coverage
returns 2; complete coverage returns 0. A complete timeout observation is
valid evidence and does not by itself mean a successful device operation.

`capture_ca.py` requires `--libca` and `--request`. The request JSON contains
`numeric` and `strings` lists of PV names. The command uses DBR_TIME_DOUBLE
and DBR_TIME_STRING, checks the installed ABI and retains status, severity,
`secondsPastEpoch1990` and `nanoseconds`. Sequential query bounds are monotonic
nanoseconds. Numeric nonfinite values become JSON null. This command only reads.

`evaluate_cycles.py` requires `--input`, `--sha256`, `--window` and a new
`--output`. Window JSON contains integer `start_utc_ns` and `end_utc_ns`.
State, Meas and Slow periods are 5, 10 and 60 seconds. Missing tiers or broken
generation/timestamp evidence return 2. Observed coverage returns 0;
period exceedances remain separate descriptive counts. An absent tier cannot
establish zero overruns. The matcher is scoped to this grouped polling format.

`analyze_observation.py` requires `--run`, a new `--output`, `--inventory`
and `--pv-prefix`. It defaults to `--duration-seconds 900`. The completed run
must contain `result.json`, `observation-window.json`,
`observation-complete.json`, `native-window.json`, `native.stderr`,
`tier-monitor.stdout`, `samples.json` and input-observation snapshots in the
existing grouped observation format. The inventory contains `bindings` with
`rawRecord`, `record` and `tier`. The native callback header must match the
original result's header digest. Selected sends use the requested closed
window; retained terminal observations may extend into the captured drain.

`measure_run.pl` measures the two units of the targets file labelled `PDU1`
and `PDU2`, and rejects a file without them. It starts one `udp_relay.pl` per
unit on its own listen address, the IOC with the given command and a
`camonitor -tsc` of the input records, and then runs a check of the freshness
records (`--check-only`) or one phase A of a fixed length; it calls
`interval_stats.pl` for the intervals of the phase.
The IOC must name each unit by the listen address of its relay. With
`--legacy-credentials` it writes the credential file of the earlier module into
a new directory below `--credential-base` and removes it at `iocInit`.
`count_errors.pl` reads the `run.json` of `measure_run.pl`.
`link_check.pl` judges a run that `measure_run.pl` holds while the link of one
unit is cut and restored; the `AMSG` log is taken by a second `camonitor`.
`startup_from_bindings.pl` writes no passphrase and no unit address: the
addresses of the sessions come from environment variables when the IOC starts,
and only an address given with `--queue-limit` is written as given.

`udp_relay.pl` reads switch files from the directory of `--control` or, when the
option is absent, of the environment variable `UDP_RELAY_CONTROL`, which a relay
started by `measure_run.pl` inherits. Each file carries the label of the relay
and acts while it exists. `drop-<label>`: a request is logged with
`"dropped": true` and not forwarded. `delay-<label>` holds a number of seconds:
a reply is logged with `"delayed"` and that number and passed on that much
later. `damage-<label>` holds a count and a length in bytes: while the count is
above 0, a reply of that length loses its last byte, is logged with
`"damaged": true`, and the count in the file goes down by one. Without a
control directory the relay forwards every datagram.

`start_times.pl`, `return_times.pl` and `reply_intervals.pl` read a run
directory of `measure_run.pl` and print one JSON object. `start_times.pl`
counts from the event `ioc started` of `events.log`, and counts the error
lines of `ioc.log` by the rule of `count_errors.pl`. `return_times.pl` takes
`--restore`, and with `--cut` also counts the replies of the unit between the
cut and the restore, leaving out those of the first `--settle` seconds, 10 when
not given. `reply_intervals.pl` tells the request by its length: it takes the
length whose reply comes before most lines of the record, and reports how many
lines that explains. `link_check.pl --alarm-window FROM,TO` adds `alarm_window`
to the report and changes neither a check nor the exit status. For the three
programs above, a time is epoch seconds, a UTC time such as
`2026-12-25T01:04:55.45Z`, or a local time such as `2026-12-24 17:04:55.45`;
`link_check.pl` takes epoch seconds or a local time and no UTC text.

`compare_hold.bash` and `compare_judge.bash` take everything that belongs to
one site from a site file of `key=value` lines kept outside the repository; the
head of each program lists the keys, and the
[comparison procedure](../comparison-procedure.md) says how each input is made. They read no
credential file and print no address. `compare_hold.bash` writes
`<out>/<kind>-<mode>-<UTC>/run`, prints `ready <directory> at <UTC>` once the
`AMSG` monitor of a hold runs, and ends with `done <directory> exit=<status>`,
the status of `measure_run.pl`. `tests/performance/test_tools.bash` checks the
switches of the relay against the fixture agent and the measures on logs that
it writes; `tests/performance/run_mutations.pl` runs it on the changed copies
of `tests/performance/mutations/tools.json`.

`outlet_set_time.pl` times the SET of one outlet: it starts `outlet_watch`,
puts the value of off and the value of on to the command record of the IOC,
waits for the observer to read each new state, and restores the first state
whatever happened. It runs only when the file of `--flag-file` holds
`{"write": true}`, the record matches `--record-pattern` and `--repeat` is 1 to
5; otherwise it exits 5 before anything is started or sent. Without options it
times outlet 8 of `PDU1` through its command object, with 1 for on and 2 for
off. `--unit` and `--object` name another unit and the object the observer
reads, and then `--record-pattern` is required. `--put-on` and `--put-off` give
the values put to the record, and `--read-on` and `--read-off` the values the
observer reads: the state object of an outlet
(`1.3.6.1.4.1.318.1.1.26.9.2.3.1.5.8` for outlet 8) reads on as 2 and off as 1,
while the command takes 1 for on and 2 for off. `build.sh` builds `outlet_watch`,
which reads the command object of outlet 8 unless the object is given; it sends
no SET.

## Fault Helper And Interpretation

`tests/rewrite/helpers/udp_fault.py` owns loopback UDP fault injection.
`--mode drop-protected` forwards requests unchanged and drops only responses
with SNMPv3 authPriv flags. Cleartext discovery REPORTs pass. Controlled mode
reads `SNMP3_RECORD_FAULT_CONTROL`; write `pass` or `drop-protected` to that
file for baseline, loss and recovery. `drop-count N TOKEN` drops the responses
of the next N application requests, counted afresh for each new TOKEN, and
lets the later ones pass; each dropped response is the event `fault_dropped`.
Metadata contains flags and counts, without decrypted values or credentials.
A separate proxy is unnecessary.

Post-submit-to-callback time is not wire RTT. Received callbacks are not
validated-PDU success counts. Resource CPU deltas cover their sampled process
lifetime. Record ages use sequential query-end upper bounds. Unchanged
Busy-suppressed polls, transient alarms and wire packet loss remain unknown.
