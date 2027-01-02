# Startup configuration reference

The module reads its definitions before record initialization, from one JSON file, from shell commands, or from both. This page lists the fields, the secret files, the commands, and the unit file.

The [glossary](glossary.md) defines the abbreviations.

## Loading and records

Loading a configuration and initializing records send no request; `iocInit` starts the workers. A record names a definition with `DTYP="snmp3"` and `@binding=<id> [deadline_ms=<1..600000>]`, or names a session and an object directly (see [Configuration by shell commands](#configuration-by-shell-commands)). The `deadline_ms` budget covers queueing, worker restart, and the exchange. Choose it with [worker recovery](snmp-record-behavior.md#recovery-time-after-a-containment) in mind, and size the queue limits by the [charge formulas](snmp-worker-reference.md#charge-formulas-for-a-request).

## JSON file

The file is strict JSON: no comments, no duplicate keys, no unknown fields, valid UTF-8, and no macro or environment expansion. Integers are unsigned decimal integers (not `1.0`, `1e3`, `true`, or `"1"`). The limit is 1 MiB, 32 levels of nesting, and 4096 entries per array or object.

| Root field | Type | Constraint |
| --- | --- | --- |
| `schema` | Integer | `1` |
| `profiles`, `endpoints`, `bindings` | Arrays of objects | Required, can be empty; at most 4096 each |

IDs are 1-64 characters of `A-Z`, `a-z`, `0-9`, `_`, `-`, and `.`, unique within their array. A missing referenced ID rejects the file.

## Profile fields

| Field | Type | Default and range |
| --- | --- | --- |
| `id` | String | Required |
| `version` | String | Required: `"1"`, `"2c"`, or `"3"` |
| `timeoutMs` | Integer | 1000; 1-60000 |
| `retries` | Integer | 3; 0-10 |
| `maxVarbinds` | Integer | 32; 1-1024 |
| `maxMessageSize` | Integer | 1472; 484-65507 |
| `checkRanges` | Boolean | `true` |

Versions 1 and 2c require `communityFile` and reject the version 3 fields.

`maxMessageSize` is the upper limit of the message size of a session. When a session opens, the worker reads `snmpEngineMaxMessageSize.0` of the unit and uses the lower value, never below 484. A unit that does not report it keeps `maxMessageSize`. SNMPv3 requests carry the size as `msgMaxSize`; versions 1 and 2c have no such field. With the test agent at size 484, requests of 484 bytes and more got no reply. `maxVarbinds` is the upper bound of one request; a unit that rejects a request as too large lowers it (see [Request size per address](snmp-record-behavior.md#request-size-per-address)).

Version 3 rejects `communityFile` and requires `user` (1-32 bytes) and `securityLevel`. `contextName` is optional, at most 255 bytes.

| `securityLevel` | Also required |
| --- | --- |
| `noAuthNoPriv` | Nothing; no authentication or privacy fields |
| `authNoPriv` | `authAlgorithm`, and `authSecretFile` or `authKeyFile` |
| `authPriv` | `authAlgorithm`, `privAlgorithm`, and `authSecretFile` with `privSecretFile`, or `authKeyFile` with `privKeyFile` |

Algorithm names must match a name of the native probe exactly. Optional fields are `securityEngineId` and `contextEngineId`: 5-32 bytes as hexadecimal digits, with an optional `0x`; all-zero and all-FF are rejected. Without `securityEngineId` the module discovers it; without `contextEngineId` it uses the security engine ID.

A profile holds passphrase files or localized key files with `keyEngineId`, not both. A key is valid for one unit, so the loader rejects: both forms (`passphrase and key forms rejected`), keys without `keyEngineId` (`key engine ID absent`) or with `securityEngineId` (`securityEngineId with keys rejected`), and a second endpoint on a key profile (`key profile shared by endpoints`). The worker sends nothing when the unit has another engine ID, and the endpoint is `unverified`. See [Create SNMPv3 localized keys](localized-key-procedure.md).

## Endpoint fields

| Field | Type | Default and requirement |
| --- | --- | --- |
| `id` | String | Required |
| `address` | String | Required numeric IPv4 or IPv6 address; no host names or scope suffixes |
| `port` | Integer | 161; 1-65535 |
| `profile` | String | Required profile ID |

## Binding fields

| Field | Type | Default and requirement |
| --- | --- | --- |
| `id`, `endpoint` | String | Required |
| `oid` | String | Required numeric OID, 2-128 arcs; the first is 0-2, the second at most 39 when the first is 0 or 1 |
| `operation` | String | Required: `get` or `set` |
| `valueType` | String | Required, from the table below |
| `capacity` | Integer | 1; bounded by the type |
| `group` | String | Optional label, 1-64 ID characters |
| `systemInfo` | Boolean | `false`; `get` only. Marks system information of the unit, the only values read after another engine ID appears |

The loader rejects a group that has a `set` binding, spans two endpoints, has more members than `maxVarbinds`, or needs a request or reply above 2 MiB.

Read bindings on SNMPv2c or SNMPv3 that are consecutive instances of one column leave as one GETBULK; see [Table reads with GETBULK](snmp-record-behavior.md#table-reads-with-getbulk). There is no setting for it.

| `valueType` | Capacity | Value |
| --- | --- | --- |
| `integer` | 1 | Signed 64-bit |
| `unsigned32`, `counter32`, `gauge32`, `timeticks` | 1 | Unsigned 32-bit |
| `counter64` | 1 | Unsigned 64-bit |
| `octets` | 1-1048576 bytes | Bytes, including NUL |
| `oid` | 1-128 arcs | Arc list |
| `ipAddress` | 1 | IPv4 |
| `opaqueFloat`, `opaqueDouble` | 1 | Float32, Float64 |

## Secret files and permissions

`communityFile`, `authSecretFile`, and `privSecretFile` hold the raw secret. A relative path starts from the directory of the configuration file. The secret file must be a regular file, not a symbolic link, owned by the IOC user, with mode `0600` (no group or other bits). The limit is 1026 bytes; one final line end is removed, and control bytes are rejected. A community is 1-255 bytes; a passphrase 8-1024 bytes.

`authKeyFile` and `privKeyFile` follow the same rules and hold a key of 16-64 bytes as hexadecimal digits (`key content rejected` otherwise). Reports and errors show no secrets. The module does not guarantee locked memory or complete erasure of secrets in memory.

| File | Host | Owner and mode |
| --- | --- | --- |
| Passphrase files | The key host, in the secret store of the site | The user who runs the key program, `0600` |
| `auth.key`, `priv.key` of a unit | The IOC host, outside any checkout | The IOC user, `0600` |
| The configuration | The IOC host | Readable by the IOC user |
| Any of these | A Git repository | Never |

A key gives the same access to its unit as the passphrase, but none to other units, and does not reveal the passphrase.

## Native capability probe

`snmp3NativeProbe --capabilities` lists the algorithms that Net-SNMP can really use, without reading user configuration or opening a session. `snmp3Load` runs it with an absolute path, with a 5-second limit and 64 KiB of output; a failure rejects the configuration. Call `snmp3WorkerPath` first: the probe runs with the environment of the worker, and a later change of the worker path is rejected.

## Publication and freeze

`snmp3Load(config, nativeProbe)` checks the whole file and publishes it, or keeps the previous one. A later load before the freeze replaces everything. The first of `iocBuild`, the first binding, the end of record initialization, or `snmp3Stop` freezes the configuration. After the freeze, only a new IOC process can change it.

`snmp3ConfigReport` prints counts only:

```text
snmp3 config: revision=1 frozen=1 profiles=1 endpoints=1 bindings=1
```

A load failure sets the shell error; with `on error break` the IOC exits with status 1. Base's default policy continues and can report success although the load failed. Other commands are in [Operator commands](snmp-worker-reference.md#operator-commands-of-the-ioc) and [Report commands](snmp-worker-reference.md#report-commands-of-the-ioc).

## Configuration by shell commands

```text
snmp3WorkerPath("<worker_path>")
snmp3ProbePath("<native_probe>")
snmp3Session PDU1 192.0.2.1 version=2c communityFile=<file>
snmp3Session PDU2 [2001:db8::1]:1161 version=3 user=<user> securityLevel=authPriv authAlgorithm=SHA authSecretFile=<file> privAlgorithm=AES privSecretFile=<file>
snmp3Options PDU* timeoutMs=2000 retries=1
snmp3Subscription PDU1Fast PDU1 1000
snmp3Show PDU* 1
```

| Command | Effect |
| --- | --- |
| `snmp3ProbePath(absolutePath)` | Names the probe before the first session |
| `snmp3Session name address [options]` | Defines a session; `address` with or without port (default 161); at most 4096 |
| `snmp3Options pattern [options]` | Sets options on existing sessions matching `*` and `?` |
| `snmp3Subscription name session periodMs` | Reads a set of objects of one session every `periodMs` (100-3600000 ms); at most 4096. See [Records that process on a reply](snmp-record-behavior.md#records-that-process-on-a-reply) |
| `snmp3Mib path [system]` | Names a MIB directory or file; `system` replaces the system directories; at most 64 |
| `snmp3Show pattern verbosity` | Prints sessions and subscriptions; verbosity 1 adds values, objects, and MIB lines. No secrets |

An option is `name=value` with the names and rules of the profile fields: `version`, `timeoutMs`, `retries`, `maxVarbinds`, `maxMessageSize`, `checkRanges`, `communityFile`, `user`, `securityLevel`, `authAlgorithm`, `authSecretFile`, `privAlgorithm`, `privSecretFile`, `authKeyFile`, `privKeyFile`, `keyEngineId`, `contextName`, `securityEngineId`, `contextEngineId`.

A failed command prints `snmp3: <reason>`. At `iocInit`, a session missing required fields is skipped with `snmp3: session <name>: <reason>`, and `iocInit` counts as failed. Commands after `iocInit` are rejected with `configuration frozen`.

`snmp3Load` makes each file endpoint a session under its `id`, so `snmp3Options` can change it; other endpoints that share its profile keep the file values. A name is defined once (`name defined twice`).

A record names a session and object:

```text
record(int64in, "<record_name>") {
    field(DTYP, "snmp3")
    field(INP, "@PDU1 1.3.6.1.2.1.1.3.0 type=timeticks")
}
```

| Word of the link | Meaning |
| --- | --- |
| first | Session, or subscription for an input record with `SCAN="I/O Intr"` |
| second | Numeric OID or `MODULE::name.index` |
| `type=<type>` | A `valueType`; required with a numeric OID, optional with a name |
| `deadline_ms=<ms>` | 1-600000; default `2 x timeoutMs x (retries + 1) + 1000`, at most 600000 |
| `group=<label>` | Group of an input record; not on a subscription |
| `systemInfo` | Marks system information |
| `first` | Read first after a silence, subscription only; see [Values that must return early](snmp-record-behavior.md#values-that-must-return-early) |

An input record reads the object and an output record writes it. The capacity comes from the record: 40 characters for `stringin` and `stringout`, `SIZV` for `lsi` and `lso`, `NELM` for `waveform`.

### One startup file per unit

`iocsh/snmp3Unit.iocsh` defines one session and one subscription for a unit with SNMPv3, `authPriv`, and localized keys. Load it once per unit before `iocInit`, after the worker and probe paths:

```text
snmp3WorkerPath("<worker_path>")
snmp3ProbePath("<native_probe>")
iocshLoad("$(SNMP3)/iocsh/snmp3Unit.iocsh", "UNIT=PDU1,ADDRESS=192.0.2.1,SNMP_USER=<user>,AUTH_ALGORITHM=SHA,AUTH_KEY_FILE=<file>,PRIV_ALGORITHM=AES,PRIV_KEY_FILE=<file>,KEY_ENGINE_ID=<engine_id>,PERIOD_MS=1000")
iocshLoad("$(SNMP3)/iocsh/snmp3Unit.iocsh", "UNIT=PDU2,ADDRESS=192.0.2.2,SNMP_USER=<user>,AUTH_ALGORITHM=SHA,AUTH_KEY_FILE=<file>,PRIV_ALGORITHM=AES,PRIV_KEY_FILE=<file>,KEY_ENGINE_ID=<engine_id>,PERIOD_MS=1000,REPORT=")
```

| Macro | Value |
| --- | --- |
| `UNIT` | Session name |
| `ADDRESS` | Numeric address, with or without port |
| `SNMP_USER` | User name |
| `AUTH_ALGORITHM`, `PRIV_ALGORITHM` | Names the probe reports |
| `AUTH_KEY_FILE`, `PRIV_KEY_FILE` | Localized key files |
| `KEY_ENGINE_ID` | Engine ID of the keys |
| `PERIOD_MS` | Read period, 100-3600000 |
| `SUBSCRIPTION` | Optional; default `<UNIT>Read` |
| `REPORT` | Optional; `REPORT=` prints the configuration report |

A macro not given takes an environment variable of the same name, so give every required macro in each load. A failing line ends the load and the `iocshLoad`. The records name the subscription:

```text
record(int64in, "<record_name>") {
    field(DTYP, "snmp3")
    field(SCAN, "I/O Intr")
    field(INP, "@PDU1Read 1.3.6.1.2.1.1.3.0 type=timeticks")
}
```

### Objects by MIB name

A link can name an object as `MODULE::name.index`, with the index written out (`.0` for a scalar).

```text
snmp3Mib /path/to/site/mibs
record(int64in, "<record_name>") {
    field(DTYP, "snmp3")
    field(INP, "@PDU1 PowerNet-MIB::rPDULoadStatusLoad.1")
}
```

The MIB gives the OID, type, and access at initialization only.

| Declared in the MIB | Value type |
| --- | --- |
| `INTEGER`, `Integer32` | `integer` |
| `Unsigned32`, `Counter32`, `Gauge32`, `TimeTicks`, `Counter64` | `unsigned32`, `counter32`, `gauge32`, `timeticks`, `counter64` |
| `OCTET STRING`, `BITS`, and textual conventions on them | `octets` |
| `OBJECT IDENTIFIER` | `oid` |
| `IpAddress` | `ipAddress` |
| Other | None; the link needs `type=` |

Modules are searched in the places of `snmp3Mib`, then `mibs/` of the installation (a note and no MIB file as shipped), then the system directories (those built into Net-SNMP, absolute paths only, or the one given with `system`). No environment variable is used.

A record is rejected with `snmp3: record initialization rejected: <record>` when the name does not resolve, is not a value object, lacks an index, has a type the record cannot hold, or has the wrong access (writing a read-only object, or reading `not-accessible`, `accessible-for-notify`, or `write-only`). A numeric OID avoids the MIB. The IOC first prints one line per fault:

| Fault | Line |
| --- | --- |
| Missing module | `snmp3: MIB module <MODULE> not found` |
| Unknown name | `snmp3: MIB name <text> not resolved` |
| Not a value object | `snmp3: MIB name <text> is no object with a value` |
| No index | `snmp3: MIB name <text> carries no index of an instance` |

An IOC resolves at most 16384 names at `iocInit`, within 30 seconds and 8 MiB of output. `snmp3Show <pattern> 1` shows the objects (`name=`, `typeSource=mib` or `link`), the places (`snmp3 mib: place=`), the modules read (`snmp3 mib: module=`), and the probe starts (`snmp3 mib: probeStarts=`).

### Checking and drafting a database

Two Perl programs in `bin/<arch>` check a database or draft one from MIB files, without contacting a unit:

| Program | Use |
| --- | --- |
| `snmp3MibCheck.pl [--probe PATH] [--mib PLACE]... [--system DIR] DATABASE...` | Prints one line for each record the IOC would reject for its MIB name, access, or type |
| `snmp3MibDraft.pl [--probe PATH] [--mib PLACE]... [--system DIR] [--index FIRST..LAST] MODULE::name...` | Writes a draft database for the objects |

The checker prints `FILE:LINE: RECORD: CLASS: TEXT`, and exits 0 without findings, 1 with findings, 2 on a fault.

| CLASS | Fault |
| --- | --- |
| `name` | The MIB does not hold the name |
| `module` | The MIB module was not found |
| `object` | Not an object with a value |
| `index` | No index |
| `type` | The record type cannot hold the type, or none is declared and there is no `type=` |
| `read-only` | Output on an object that cannot be written |
| `not-readable` | Input on an object that cannot be read |

It checks the first fault of each record in the order name, access, type. It skips links that are bindings, numbers, or contain macros, and does not check record fields, link grammar, `SCAN`, or subscriptions.

The draft holds an input record when the object is readable and an output record when it is writable:

| Declared type | Input | Output |
| --- | --- | --- |
| `integer` | `longin` | `longout`, `OOPT` every time |
| `unsigned32`, `counter32`, `gauge32`, `timeticks`, `counter64` | `int64in` | `int64out` |
| `octets`, `ipAddress` | `lsi`, `SIZV` 256 | `lso`, `SIZV` 256 |
| `oid` | `lsi`, `SIZV` 128 | `lso`, `SIZV` 128 |

Output records end in `_Set`; names use `$(P)` and links `$(SESSION)`. A table column needs `--index` and appends `_<index>`. For multi-index rows you complete the links. The MIB description goes to `DESC` (40 bytes), short units to `EGU`, and longer units and enumerations to comments. Finish names, scans, and selection, then run the checker.

## Example configuration

The [v2c example](https://github.com/jeonghanlee/snmp3/blob/master/tests/rewrite/config/v2c.json) uses a community file next to it, mode `0600`:

```json
{
    "schema": 1,
    "profiles": [
        {"id": "Community", "version": "2c", "communityFile": "community.txt"}
    ],
    "endpoints": [
        {"id": "Local", "address": "127.0.0.1", "profile": "Community"}
    ],
    "bindings": [
        {"id": "Read", "endpoint": "Local", "oid": "1.3.6.1.2.1.1.3.0", "operation": "get", "valueType": "timeticks"}
    ]
}
```

The [startup example](https://github.com/jeonghanlee/snmp3/blob/master/tests/rewrite/config/startup.cmd) takes `CONFIG_JSON`, `NATIVE_PROBE`, and `WORKER_PATH` from the environment:

```text
on error break
dbLoadDatabase("dbd/snmp3Ioc.dbd")
snmp3Ioc_registerRecordDeviceDriver(pdbbase)
snmp3WorkerPath("$(WORKER_PATH)")
snmp3Load("$(CONFIG_JSON)", "$(NATIVE_PROBE)")
snmp3ConfigReport
dbLoadRecords("tests/rewrite/db/lifecycle.db", "P=Config_")
iocInit
snmp3ConfigReport
```
