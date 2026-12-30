# Module contract and record support

The commands, startup behavior, record types, alarms, and limits of the module. How a request behaves over time is in [Record request behavior](snmp-record-behavior.md). Configuration fields are in [Startup configuration](snmp-rewrite-config.md).

The [glossary](glossary.md) defines the abbreviations.

## Product and commands

The build makes `libsnmp3.so.1`, `libsnmp3Wire.so.1`, and `libsnmp3Native.so.1` (each with a `.so` link), `snmp3Ioc`, `snmp3Worker`, `snmp3NativeProbe`, the Perl tools `snmp3MibCheck.pl`, `snmp3MibDraft.pl`, and `snmp3LocalizedKey.pl`, and the unit file `iocsh/snmp3Unit.iocsh`. The module builds on EPICS Base 7.0.10 and on every later 7.0 release; other versions are rejected.

The library registers these IOC shell commands: `snmp3Report`, `snmp3RuntimeReport`, `snmp3Stop`, `snmp3Load`, `snmp3ConfigReport`, `snmp3WorkerPath`, `snmp3QueueLimit`, `snmp3ProbePath`, `snmp3Mib`, `snmp3Subscription`, `snmp3Session`, `snmp3Options`, and `snmp3Show`.

`snmp3Report` prints `snmp3: Base 7.0.10; capability=owned-worker-transport; recordSupport=available`. The version is that of the EPICS Base that built the module. The line does not show that configuration, startup, or a device works.

## Shared library names

| File in `lib/<arch>/` | What it is |
| --- | --- |
| `libsnmp3.so.1`, `libsnmp3Wire.so.1`, `libsnmp3Native.so.1` | The libraries; each SONAME is its file name |
| `libsnmp3.so`, `libsnmp3Wire.so`, `libsnmp3Native.so` | Links used to link a consumer |

The number is the ABI number of the module (`SHRLIB_VERSION`), separate from the release number. It is raised only for an incompatible change of a released interface. A consumer built before versioned names still starts through the link; a rebuild records the versioned name.

## IOC startup behavior

| Situation | Result |
| --- | --- |
| A startup file returns a nonzero `iocsh` result | Exit status 1 |
| More than one file argument | Exit status 2 |
| The startup file returns zero, or there is none | Interactive shell |
| The shell returns | `epicsExit` with 0, or 1 on a nonzero result or state `Failed` |

Begin a startup file with `on error break`: Base continues after errors by default. A script also fails when the module is in `Failed`. An `exit` command returns from the current `iocsh`.

## Record binding syntax

A record uses `DTYP="snmp3"` and an `INST_IO` link:

```text
record(longin, "<record_name>") {
    field(DTYP, "snmp3")
    field(INP, "@binding=IntegerRead deadline_ms=5000")
}
```

- `@binding=<id> [deadline_ms=<ms>]` names a binding of the configuration.
- `@<session or subscription> <object> [type=<type>] [deadline_ms=<ms>] [group=<label>] [systemInfo] [first]` names the object directly, by numeric OID with `type=` or by `MODULE::name.index`; see [Configuration by shell commands](snmp-rewrite-config.md#configuration-by-shell-commands).
- `deadline_ms` is 1 to 600000. The default is `2 x timeoutMs x (retries + 1) + 1000` ms, at most 600000.
- The module refuses a live change of `INP` or `OUT`. A `DTYP` that no longer matches gives LINK/INVALID and no request.

The IOC has no translation of links of other SNMP modules; rewrite them.

## Supported record types

`DTYP="snmp3 state"` records send nothing; see [State of the module as records](snmp-record-behavior.md#state-of-the-module-as-records).

| Record | Operation and value |
| --- | --- |
| `ai` | Numeric GET to `VAL`; `LINR` NO CONVERSION; the integer must convert exactly |
| `longin` | Integer GET to signed 32-bit `VAL`; overflow rejected |
| `int64in` | Integer GET to signed 64-bit `VAL`; Counter64 above `INT64_MAX` rejected |
| `stringin` | Octets, OID, or IPv4 to 39 bytes; embedded NUL or overflow rejected |
| `lsi` | The same text into `SIZV` storage; `LEN` includes the NUL |
| `waveform` | One number, or an octet, OID, or IPv4 array, as LONG, ULONG, INT64, UINT64, FLOAT, DOUBLE, or UCHAR |
| `ao` | Numeric SET from `OVAL`; `LINR` NO CONVERSION; rounding to binary32 for OpaqueFloat |
| `longout` | Integer SET from 32-bit `VAL`; `OOPT` Every Time |
| `int64out` | Integer SET from 64-bit `VAL` |
| `stringout` | Octets SET from a 40-byte string |
| `lso` | Octets SET of `LEN-1` bytes from `SIZV` storage |

## Conversion and storage rules

A value that would lose range, precision, or capacity is rejected, except the binary32 rounding of `ao` to OpaqueFloat. A rejected input keeps the previous value. Base clamps `lsi` and `lso` `SIZV` to 16 to 32767. Truncation by Base or a client before device support is separate.

## Mapping of failures to alarms

| Condition | Alarm |
| --- | --- |
| Local admission or conversion error | READ or WRITE, INVALID |
| Protocol, security, or exception failure from the unit | READ or WRITE, INVALID |
| Timeout, session or send failure, cancel | COMM/INVALID |
| Deadline, lost worker, or stopping | COMM/INVALID |
| Endpoint `changed` or `unverified` (`engine ID changed: restart IOC`, `engine ID unverified: restart IOC`) | COMM/INVALID |
| Invalid identity | LINK/INVALID |

A failed input keeps `UDF`; a successful one clears it. `BUSY` of a waveform is false at initialization, at admission, and at a completion before Base processes the record; `PACT` shows pending work. On Base 7.0.10 without the EPICS-env patch `7.0.10-site03-lsi-udf`, a Soft Channel `lsi` record can keep `UDF=1` with a valid value; with the patch it reads 0.

## Startup configuration contract

- The configuration is strict schema-1 JSON, or shell commands.
- A failed load keeps the previous one. A load before the freeze replaces it.
- `iocBuild`, the first binding, the end of record initialization, or `snmp3Stop` freeze every setting. A database cleanup does not allow a reload.
- Algorithms must be offered by the native probe. Loading performs no network I/O.
- Secret files must belong to the IOC user with private permissions. Reports print no secrets.

## Capacity limits of the contract

The default limits are 1024 requests and 16777216 charged bytes per address. `snmp3QueueLimit` sets 1 to 16384 requests and 1 to 67108864 bytes. A lower limit keeps the accepted work. See [Charge formulas](snmp-worker-reference.md#charge-formulas-for-a-request).

## Lifecycle rules of the contract

The states are `Cold`, `Starting`, `Running`, `Stopping`, `Stopped`, `IncompleteStopped`, and `Failed`; see [Lifecycle and stop](snmp-worker-supervision.md#lifecycle-and-stop).

- A second start while running creates nothing. A later start waits until the old workers and results are settled.
- A failed preflight, thread start, or service failure closes admission.
- A stop that cannot prove cleanup leaves `IncompleteStopped` and blocks a start. A stop drains records for 2000 ms; callbacks that have started must finish before links close, so shutdown can take longer.
- There is no operator start, credential replacement, or rate reset.
- A new worker starts only after the old one is reaped, and a sent SET is never sent again by the module.

## Limits not verified

The verified environments and runs are in [Verification status](introduction.md#verification-status-of-the-module). Not verified: other device models or operating systems, outages other than those recorded, load targets for a second client, leak checking and resource thresholds, and SNMPv3 localized keys beyond MD5 or SHA with DES or AES-128.
