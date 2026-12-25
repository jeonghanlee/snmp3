# Startup configuration reference

The module loads complete JSON definitions before any binding or IOC initialization. This reference lists the schema 1 fields, the file validation rules, the commands, and the ownership boundary.

## Scope

This page covers the startup configuration of the module: the JSON schema, secret files, the native capability probe, and publication and freeze conditions. It also covers the IOC load and report commands, shell commands, and record links.

**Out of scope:** the behavior of a record request over time (see [Record request behavior](snmp-record-behavior.md)); the record types and alarms (see [Module contract and record support](snmp-rewrite-contract.md)); the queue limits and timers (see [Worker commands, limits and timers](snmp-worker-reference.md)).

Abbreviations on this page: IOC is the input/output controller, the process of the Experimental Physics and Industrial Control System (EPICS) that runs the records. DSET is the device support entry table of a record type. INP and OUT are the input and output link fields of a record. PINI is the process-at-initialization field. JSON is the JavaScript Object Notation, and YAJL is the Yet Another JSON Library that EPICS Base bundles. UTF-8 is the 8-bit Unicode transformation format. USM is the user-based security model of SNMPv3. SNMP is the Simple Network Management Protocol. GET and SET are its read and write operations, and GETBULK reads consecutive objects in one request. An object identifier (OID) names an SNMP object, and a management information base (MIB) module gives names and types to OIDs. DTYP is the device type field of a record. MAC is the media access control address of a unit. APC is the vendor American Power Conversion. SCAN, SIZV, NELM, LINR, OOPT, EGU, and DESC are the record fields for the scan mode, string buffer size, element count, linearization, output execute option, engineering units, and description.

## Runtime boundary of the configuration

The module implements configuration, immutable bindings, owned values, native capability observation, address queues, private inter-process communication (IPC), and supervised native workers. Eleven record DSETs and checked conversion are available through the owned worker path.

Loading the configuration and initializing a device perform no request. The `iocInit` command starts the configured workers. Record and component admission send the application GET and SET requests.

A record selects an existing JSON definition with `DTYP="snmp3"` and `@binding=<id> [deadline_ms=<1..600000>]` on INP or OUT. The key `binding` is mandatory and `deadline_ms` is optional (see [Module contract and record support](snmp-rewrite-contract.md) for the budget without it); both are frozen at initialization.

The `deadline_ms` budget covers queueing, worker relaunch, IPC, and native service from the admission of each request. A request queued behind another keeps the deadline of its own admission. The profile fields `timeoutMs` and `retries` set the native service time of a lost response.

Choose `deadline_ms` with worker recovery in mind. [Record request behavior](snmp-record-behavior.md#recovery-time-after-a-containment) explains recovery conditions, expiry before dispatch, and the limits of a pending put. Queue limits must cover two generations of each record handle that can hold a successor. The [charge formulas](snmp-worker-reference.md#charge-formulas-for-a-request) give the sizing rule.

## Strict JSON and root fields

The parser uses YAJL bundled with EPICS Base 7.0.10. It explicitly disables
JSON5 and comments. Duplicate keys, trailing data, invalid UTF-8, malformed
input, unknown fields, and wrong types fail the entire load.
Input bytes and decoded string values/keys must form valid Unicode scalar
encodings. Overlong sequences, encoded surrogate code points, unpaired
surrogate escapes, and values above U+10FFFF are rejected. Valid escaped
surrogate pairs are accepted.

Integer options require unsigned decimal JSON integers. Values such as `1.0`,
`1e3`, `true`, and `"1"` are rejected. JSON strings have no macro or environment
expansion. Strings used by the schema reject bytes below 32 and byte 127.

| Root field | Required type | Constraint |
| --- | --- | --- |
| `schema` | Integer | Exactly `1` |
| `profiles` | Array of objects | At most 4096 definitions |
| `endpoints` | Array of objects | At most 4096 definitions |
| `bindings` | Array of objects | At most 4096 definitions |

All arrays are required; empty arrays are valid. The input limit is 1 MiB
(1048576 bytes), including whitespace. Nesting is limited to 32 containers;
each JSON array or object is limited to 4096 entries.

Definition IDs contain 1-64 ASCII bytes from `A-Z`, `a-z`, `0-9`, `_`, `-`, and
`.`. IDs must be unique within their definition array. References resolve only
within the complete candidate; a missing referenced ID rejects the candidate.

## Profile fields and defaults

| Field | Type | Default or requirement |
| --- | --- | --- |
| `id` | String | Required definition ID |
| `version` | String | Required: `"1"`, `"2c"`, or `"3"` |
| `timeoutMs` | Integer | Default 1000; range 1-60000 |
| `retries` | Integer | Default 3; range 0-10 |
| `maxVarbinds` | Integer | Default 32; range 1-1024 |
| `maxMessageSize` | Integer | Default 1472; range 484-65507 |
| `checkRanges` | Boolean | Default `true` |

Version 1 and 2c require `communityFile`. They reject every v3 field listed
below. The native adapter uses timeout, retry and batch settings.

`maxMessageSize` is the upper limit, in bytes, of the message size of a worker
session. When a session
opens, the worker reads `snmpEngineMaxMessageSize.0` of the unit (SNMP-FRAMEWORK-MIB) with one GET, for every
version, and the session uses the lower of the value read and `maxMessageSize`, never less than
484, the lowest size that a profile or the library accepts. A unit that does not report the value
(no reply, an error, an exception, or a value that is not a positive integer) leaves
`maxMessageSize`, and the read never fails the open. An SNMPv3 request for objects carries the size used as
`msgMaxSize`, and the unit sizes its reply against it. A version 1 or 2c message has no size field,
so the size used has no effect on the wire for those versions. The value read is shown in the runtime report and in a state record, see
[Record request behavior](snmp-record-behavior.md). The request itself must fit:
with the Net-SNMP agent of the tests and a size of 484, requests of 484 bytes
and more got no reply while requests of 467 bytes and less were answered; the
APC units were not run this way. `maxVarbinds` is the
upper bound of one request; the scheduler lowers the number of values per
request of an address when the unit rejects a request as too large, as
described in [Record request behavior](snmp-record-behavior.md).

Version 3 rejects `communityFile`. It requires `user` and `securityLevel`.
The `user` string contains 1-32 UTF-8 bytes; `contextName` defaults to empty
and permits at most 255 UTF-8 bytes.

| `securityLevel` | Required fields | Rejected unused fields |
| --- | --- | --- |
| `noAuthNoPriv` | `user`, `securityLevel` | All auth and privacy fields |
| `authNoPriv` | Also `authAlgorithm`, and `authSecretFile` or `authKeyFile` | Privacy fields |
| `authPriv` | Also `authAlgorithm`, `privAlgorithm`, and `authSecretFile` with `privSecretFile` or `authKeyFile` with `privKeyFile` | None |

Algorithm strings must exactly match a name advertised by the selected native
probe. There is no fallback to another algorithm. The probe is observed for
every successful load, including version 1, version 2c, and empty configurations.

Optional v3 fields are `contextName`, `securityEngineId`, and `contextEngineId`.
An explicit engine ID is 5-32 bytes encoded as contiguous hexadecimal digits.
Hexadecimal case is ignored; `0x` and `0X` prefixes are accepted. Empty,
odd-length, non-hexadecimal, all-zero, and all-FF IDs are rejected.

Omitting `securityEngineId` declares native discovery when the separate adapter
opens a session. Omitting `contextEngineId` declares inheritance from the native
resolved security engine ID. Security and context IDs remain distinct owned
byte arrays.

A profile holds its secrets in one of two forms: passphrase files
(`authSecretFile`, `privSecretFile`) or localized key files (`authKeyFile`,
`privKeyFile`) with `keyEngineId`, the engine ID the keys were made for, in the
form of an explicit engine ID above. A localized key is valid for one unit, so
the loader rejects:

- a profile that holds a passphrase file and a key file
  (`passphrase and key forms rejected`);
- a key profile without `keyEngineId` (`key engine ID absent`), or with
  `securityEngineId` (`securityEngineId with keys rejected`);
- a second endpoint that names a key profile (`key profile shared by endpoints`).

The worker discovers the engine ID of the unit before it opens a session of a
key profile, and sends no GET or SET when it differs from `keyEngineId`; the
endpoint is then `unverified`. [Create SNMPv3 localized
keys](localized-key-procedure.md) describes how the key files are made.

## Endpoint fields and references

| Field | Type | Default or requirement |
| --- | --- | --- |
| `id` | String | Required definition ID |
| `address` | String | Required numeric IPv4 or IPv6 address |
| `port` | Integer | Default 161; range 1-65535 |
| `profile` | String | Required existing profile ID |

The module normalizes numeric addresses with `inet_pton` and `inet_ntop`.
Hostnames, IPv6 scope suffixes, and transport-prefixed strings are rejected.
Address and port are stored separately. Multiple endpoints can retain distinct
profile and context identities for the same address.

## Binding fields and value types

| Field | Type | Default or requirement |
| --- | --- | --- |
| `id` | String | Required definition ID |
| `endpoint` | String | Required existing endpoint ID |
| `group` | String | Optional group label, 1-64 characters from the definition ID alphabet |
| `oid` | String | Required numeric dotted OID |
| `operation` | String | Required `get` or `set` |
| `valueType` | String | Required type from the table below |
| `capacity` | Integer | Default 1; bounded by value type |
| `systemInfo` | Boolean | Default `false`; allowed on a `get` binding only. Marks system information of the unit (firmware revision, name, MAC address, status), the only values read and shown after the unit at the address shows another engine ID; see [Record request behavior](snmp-record-behavior.md) |

An OID has 2-128 unsigned 32-bit arcs. A leading dot is
optional. The first arc is 0, 1, or 2; the second is at most 39 when the first
is 0 or 1. Empty arcs, negative values, and symbolic names are rejected.

A group is the set of bindings that carry the same `group` label. The loader
rejects a configuration in which a group:

- contains a `set` binding;
- spans two endpoints;
- has more bindings than the `maxVarbinds` of the profile of its endpoint;
- would need a request or a largest response above the 2 MiB IPC data limit.

The label is kept with the binding definition. The worker protocol does not
carry it.

The configuration has no setting for GETBULK. The worker sends a request as one
GETBULK when its bindings are read bindings of an SNMPv2c or SNMPv3 endpoint
and consecutive instances of one column: the object identifiers are the same
but for the last arc, which rises by one from each binding to the next, and the
last arc of the first binding is not 0. A group of the 24 outlets of one column
is read this way. Every other read request, a group that mixes columns among
them, and every read request of an SNMPv1 endpoint is sent as one GET; a write
is sent as one SET. See
[Record request behavior](snmp-record-behavior.md) for the replies and for the count of
these requests.

| `valueType` | Capacity limit | Owned value representation |
| --- | --- | --- |
| `integer` | 1 | Signed 64-bit integer |
| `unsigned32`, `counter32`, `gauge32`, `timeticks` | 1 | Unsigned 32-bit value with distinct tag |
| `counter64` | 1 | Unsigned 64-bit value |
| `octets` | 1-1048576 bytes | Owned byte vector, including NUL |
| `oid` | 1-128 arcs | Owned unsigned 32-bit arc vector |
| `ipAddress` | 1 | Four-byte IPv4 value |
| `opaqueFloat` | 1 | Float32 with retained bit pattern |
| `opaqueDouble` | 1 | Float64 with retained bit pattern |

Capacity is binding metadata; it does not create an EPICS waveform or define
record conversion policy. The Value API also represents `NoSuchObject`,
`NoSuchInstance`, and `EndOfMibView` exception tags. These response tags are
not configurable binding value types. Checked accessors reject mismatched tags.

## Secret files and permissions

`communityFile`, `authSecretFile`, and `privSecretFile` contain raw secret bytes,
not JSON strings. A relative path resolves against the directory of the
configuration file after `realpath` resolution. An absolute path is accepted.
The configuration file can be a symlink; the secret file's final path component
cannot be a symlink.

Each secret is opened once with `O_NOFOLLOW`, `O_CLOEXEC`, and `O_NONBLOCK`.
The module checks the opened descriptor with `fstat` and reads that descriptor.
The file must be regular, owned by the effective IOC user, and readable by that
user. Group and other permission bits must all be zero; mode `0600` satisfies
this requirement. Directories, FIFOs, missing files, and unreadable files fail.

The file size limit is 1026 bytes, allowing a 1024-byte passphrase plus CRLF.
One final LF, with an optional preceding CR, is removed. Remaining control
bytes, NUL, and DEL are rejected. Community length is 1-255 bytes; authentication
and privacy passphrases contain 8-1024 bytes after newline removal.

`authKeyFile` and `privKeyFile` are opened and checked the same way. Each holds
a localized key of 16 to 64 bytes as an even number of hexadecimal digits, with
one optional final line end; other content fails with `key content rejected`.

The immutable configuration owns the actual secret bytes. Reports and module
errors do not include secrets or parser input snippets. Locked memory and
complete zeroization are outside this implementation's guarantees.

### Where the secret files live

The table lists where each secret file of a profile with localized keys lives. The key host is the host that keeps the passphrases and computes the keys with the key program `snmp3LocalizedKey.pl`; see [Create SNMPv3 localized keys](localized-key-procedure.md).

| File | Host | Owner and mode |
| --- | --- | --- |
| Authentication and privacy passphrase files | The key host, inside the secret store of the site | The user who runs the key program, `0600` |
| `auth.key` and `priv.key` of a unit | The IOC host, in a directory outside any checkout | The effective IOC user, `0600` |
| The configuration that names the key files | The IOC host | Readable by the effective IOC user |
| Any of the above | A Git repository | Never |

The key files are secrets: a key gives the same access to its unit as the passphrase it was computed from. They give no access to another unit, and they do not reveal the passphrase. An IOC that loads the unit file `iocsh/snmp3Unit.iocsh` prints each of its lines with the macros expanded, so the console shows the key file paths and the key engine ID, though not the keys.

## Native capability probe boundary

`snmp3NativeProbe --capabilities` emits schema-1 JSON containing the native
version and authentication/privacy entries with `name`, `type`, and `oid`.
The separate executable links Net-SNMP; the IOC and support library remain
Base-only. Build-time selection uses `NET_SNMP_CONFIG`, defaulting to
`net-snmp-config`.

The probe enumerates native APIs after `sc_init`. It advertises authentication
only after a real `sc_hash` succeeds, and privacy only after a real `sc_encrypt`
succeeds. It reads no Net-SNMP user configuration and opens no SNMP session.
Its advertised catalogue depends on the selected installed native library.

`snmp3Load` requires an absolute probe path. It launches the probe with
`posix_spawn`, without a shell or secret arguments, and bounds stdout to 64 KiB
and execution to five seconds. Child failure, invalid output, excessive output,
or timeout rejects the complete candidate; the module waits for child cleanup.
Probe stdin and stderr use `/dev/null`.

The probe runs with the environment list of the worker and with no other variable: `PATH=/usr/bin:/bin`, `LANG=C`,
`LC_ALL=C` and `LD_LIBRARY_PATH`, whose value is the sorted, unique directories of the worker's libraries as `ldd`
reports them, joined by `:`. A sanitizer qualification run adds two sanitizer options to the worker only. Call
`snmp3WorkerPath` before `snmp3Load`. A load while no worker path is set, or with a
worker for which `ldd` fails, is rejected before the probe starts. After a successful load or the first `snmp3Session` a different worker path is
rejected, so the catalogue always comes from the worker that starts.

The configuration retains the probe path, version, algorithm types, and OIDs.
The separate native adapter compares that complete canonical catalogue with its
shared native implementation before discovery/session open. The schema holds no binary identity. The
[native transport reference](https://github.com/jeonghanlee/snmp3/blob/master/docs/snmp-native-transport.md) defines process-lifetime
USM compatibility and native representation restrictions.

## Publication and freeze conditions

`snmp3Load(config, nativeProbe)` validates a candidate outside the Config
state mutex. It publishes the entire candidate and increments revision under
one mutex after checking frozen state again. Failure preserves the exact
published snapshot and revision. Successful loads before freeze replace all
definitions; they never merge them. A later load must name the same probe.

The initial snapshot is empty with revision 0 and `frozen=0`. The Base `AtIocBuild`
hook, which `iocInit` reaches through `iocBuild`, completes the sessions and fixes
all definitions. The first successful
module API `Config::bind(id)` freezes all settings and returns a binding that
owns its configuration. A failed lookup does not freeze. The Base
`AfterFinishDevSup` hook also freezes before module readiness and initial PINI.
Both `iocBuild` and `iocInit` reach this hook.

`snmp3Stop` freezes configuration even before IOC initialization, then closes admission, contains workers
and joins the servicing thread. Unsettled ownership remains IncompleteStopped. Stop, isolated database cleanup, and another database
activation never permit reload. A fresh IOC process is required to use different
definitions. No operator reset, bind, freeze, or replacement command exists.

## IOC commands and reports

| Command | Result |
| --- | --- |
| `snmp3Load(config, nativeProbe)` | Whole-file load or IOC shell error |
| `snmp3ConfigReport` | Revision, frozen flag, and definition counts |

The worker reference lists the other commands with their limits: [Operator commands of the IOC](snmp-worker-reference.md#operator-commands-of-the-ioc) for `snmp3WorkerPath`, `snmp3QueueLimit`, and `snmp3Stop`, and [Report commands of the IOC](snmp-worker-reference.md#report-commands-of-the-ioc) for `snmp3Report` and `snmp3RuntimeReport`.

The configuration report contains numbers only:

```
snmp3 config: revision=1 frozen=1 profiles=1 endpoints=1 bindings=1
```

Load failure calls `iocshSetError(1)`. A startup script beginning with `on error
break` stops at that failed command and makes the IOC exit with status 1.
Base's default Continue policy can execute later commands and return success;
that exit status does not make the rejected load successful.

## Configuration by shell commands

Shell commands can replace or add to the definitions of a file. A session holds a unit under a name, options set its profile fields, and a record names its object in its link instead of a binding.

```text
snmp3WorkerPath("<worker_path>")
snmp3ProbePath("<native_probe>")
snmp3Session PDU1 192.0.2.1 version=2c communityFile=<file>
snmp3Session PDU2 [2001:db8::1]:1161 version=3 user=<user> securityLevel=authPriv authAlgorithm=SHA authSecretFile=<file> privAlgorithm=AES privSecretFile=<file>
snmp3Options PDU* timeoutMs=2000 retries=1
snmp3Subscription PDU1Fast PDU1 1000
snmp3Show PDU* 1
```

| Command | Contract |
| --- | --- |
| `snmp3ProbePath(absolutePath)` | The native probe, named before the first session. A second call with another path, and a `snmp3Load` with another probe, are rejected |
| `snmp3Session name address [options]` | Defines a session. `name` follows the rules of a definition ID. `address` is numeric, alone or with a port: `192.0.2.1`, `192.0.2.1:161`, `2001:db8::1`, `[2001:db8::1]:161`; without a port it is 161. The options are those of `snmp3Options`. At most 4096 sessions |
| `snmp3Options pattern [options]` | Sets options of every session whose name matches the pattern (`*` and `?`) and exists when the command runs; a session defined later is not touched. A pattern that matches no session is rejected |
| `snmp3Subscription name session periodMs` | Defines a subscription: a set of read objects of one session that the module reads by itself every `periodMs` milliseconds, 100 to 3600000. A name is defined once among sessions and subscriptions. At most 4096 subscriptions. See [Records that process on a reply](snmp-record-behavior.md#records-that-process-on-a-reply) |
| `snmp3Mib path [system]` | Names a directory or one file of MIB modules of the IOC. With the word `system` as second argument the path is a directory that replaces the directories of the system for this IOC. At most 64 places. See [Objects by MIB name](#objects-by-mib-name) |
| `snmp3Show pattern verbosity` | Prints one `snmp3 session:` line per matching session and one `snmp3 subscription:` line per matching subscription; with verbosity 1 the lines hold the values, one `snmp3 object:` line follows a session for each object a record defined on it, with `subscription=<name>` when the record reads through one, and the `snmp3 mib:` lines follow. No secret content is printed |

An option is one word `name=value`. The names, defaults, ranges and rules are those of the profile fields above: `version`, `timeoutMs`, `retries`, `maxVarbinds`, `maxMessageSize`, `checkRanges` (`true` or `false`), `communityFile`, `user`, `securityLevel`, `authAlgorithm`, `authSecretFile`, `privAlgorithm`, `privSecretFile`, `authKeyFile`, `privKeyFile`, `keyEngineId`, `contextName`, `securityEngineId`, `contextEngineId`. A secret file is named by its path and must meet the rules of [Secret files and permissions](#secret-files-and-permissions). Every value belongs to one session; none applies to the whole IOC.

A failed command prints `snmp3: <reason>`. Each option is checked when its command runs: an unknown name, a value outside its range, an algorithm the probe does not report, or a secret file that is rejected fails the command. When `iocInit` begins, a session missing `version`, a community session with an SNMPv3 field, or an SNMPv3 session missing required security fields is skipped, and the IOC prints `snmp3: session <name>: <reason>`. `iocInit` then completes without that session and counts as a failed command. In a startup file that begins with `on error break`, no later line runs after a failed command, and a failed `iocInit` makes the IOC exit with status 1.

A file and commands can be used together. `snmp3Load` exposes each file endpoint as a session under its `id`, so `snmp3Options` acts on those endpoints too. An endpoint modified by `snmp3Options` receives its own profile copy, while other endpoints sharing the original profile keep the file values. An option that the profile of a file endpoint cannot take is rejected at the command and leaves the values of the file. A name is defined once: a session under the name of an endpoint of the file, or a file with an endpoint under the name of a session, is rejected with `name defined twice`. Every definition by command or file is closed when `iocInit` begins; a command after that is rejected with `configuration frozen`.

A record names a session and its object, by a numeric identifier or by a name of a MIB:

```text
record(longin, "<record_name>") {
    field(DTYP, "snmp3")
    field(INP, "@PDU1 1.3.6.1.2.1.1.3.0 type=timeticks")
}
```

| Word of the link | Meaning |
| --- | --- |
| first word | Name of a session, or of a subscription for an input record with `SCAN` set to `I/O Intr` |
| second word | Numeric dotted object identifier, or `MODULE::name.index` (see [Objects by MIB name](#objects-by-mib-name)) |
| `type=<type>` | A value type of the table in [Binding fields and value types](#binding-fields-and-value-types). Required with a numeric identifier. With a name it is optional and then decides the type in place of the MIB |
| `deadline_ms=<ms>` | Optional deadline budget, 1 to 600000 ms. Without it the budget is `2 x timeoutMs x (retries + 1) + 1000` ms of the session, at most 600000 ms |
| `group=<label>` | Optional group label of an input record; the rules of a declared group apply. Not accepted on a record of a subscription |
| `systemInfo` | Optional mark of an input record as system information of the unit |
| `first` | Optional mark of a record of a subscription: the record is read at the front of each round and in the first request after a silence of the unit (see [Values that must return early](snmp-record-behavior.md#values-that-must-return-early)). At most 4 records of a subscription, and not more than `maxVarbinds` |

An input record reads the object and an output record writes it. Value capacity comes from the record: 40 characters for `stringin` or `stringout`, `SIZV` for `lsi` or `lso`, and `NELM` for `waveform`. A record rejected at initialization defines no object.

### One startup file per unit

An IOC that serves several units loads the unit file `iocsh/snmp3Unit.iocsh` of the installed module once per unit with `iocshLoad`, before `iocInit`. Each load defines one session and one subscription; a later load leaves the units of earlier loads defined. The file serves one form of unit: SNMPv3 at `authPriv` with localized keys. A unit of another form is defined by `snmp3Session` directly. The commands that name the worker and the probe run once in the startup script, before the first load.

| Macro | Value |
| --- | --- |
| `UNIT` | Session name of the unit |
| `ADDRESS` | Numeric address, alone or with a port |
| `SNMP_USER` | USM user name |
| `AUTH_ALGORITHM`, `PRIV_ALGORITHM` | Algorithms the probe reports |
| `AUTH_KEY_FILE`, `PRIV_KEY_FILE` | Localized key files, by the rules of [Secret files and permissions](#secret-files-and-permissions) |
| `KEY_ENGINE_ID` | Engine ID the keys are localized to |
| `PERIOD_MS` | Read period of the subscription, 100 to 3600000 |
| `SUBSCRIPTION` | Optional subscription name; `<UNIT>Read` without it |
| `REPORT` | Optional; given empty (`REPORT=`) it prints the configuration report after the definitions of that load |

Every macro without a default is required. A macro that a load does not give takes the value of an environment variable of the same name when one exists; give every required macro in each load. The unit file begins with `on error break`, so a failing line, such as one with a macro that is not given, ends the load and fails the `iocshLoad`. In a startup script that begins with `on error break`, no later line runs and the IOC exits with status 1 before `iocInit`.

```text
snmp3WorkerPath("<worker_path>")
snmp3ProbePath("<native_probe>")
iocshLoad("$(SNMP3)/iocsh/snmp3Unit.iocsh", "UNIT=PDU1,ADDRESS=192.0.2.1,SNMP_USER=<user>,AUTH_ALGORITHM=SHA,AUTH_KEY_FILE=<file>,PRIV_ALGORITHM=AES,PRIV_KEY_FILE=<file>,KEY_ENGINE_ID=<engine_id>,PERIOD_MS=1000")
iocshLoad("$(SNMP3)/iocsh/snmp3Unit.iocsh", "UNIT=PDU2,ADDRESS=192.0.2.2,SNMP_USER=<user>,AUTH_ALGORITHM=SHA,AUTH_KEY_FILE=<file>,PRIV_ALGORITHM=AES,PRIV_KEY_FILE=<file>,KEY_ENGINE_ID=<engine_id>,PERIOD_MS=1000,REPORT=")
```

The records of a unit name its subscription:

```text
record(longin, "<record_name>") {
    field(DTYP, "snmp3")
    field(SCAN, "I/O Intr")
    field(INP, "@PDU1Read 1.3.6.1.2.1.1.3.0 type=timeticks")
}
```

### Objects by MIB name

A link can name its object as `MODULE::name.index`, with the index written out: `.0` for a scalar, and the index of the row for a column of a table.

This startup line adds a site MIB directory:

```text
snmp3Mib /path/to/site/mibs
```

This record link names the MIB object:

```text
record(longin, "<record_name>") {
    field(DTYP, "snmp3")
    field(INP, "@PDU1 PowerNet-MIB::rPDULoadStatusLoad.1")
}
```

The MIB gives the numeric identifier, the value type and the access of the object when the IOC initializes. It is used for nothing else: a value is never kept or compared as text, and an IOC whose links use numbers reads no MIB.

| Declared in the MIB | Value type |
| --- | --- |
| `INTEGER`, `Integer32` | `integer` |
| `Unsigned32` | `unsigned32` |
| `Counter32` | `counter32` |
| `Gauge32` | `gauge32` |
| `TimeTicks` | `timeticks` |
| `Counter64` | `counter64` |
| `OCTET STRING`, `BITS`, and a textual convention on them | `octets` |
| `OBJECT IDENTIFIER` | `oid` |
| `IpAddress` | `ipAddress` |
| anything else | none; the link must carry `type=` |

A module is looked for in three places, and the first place that holds it is used:

1. the places the IOC names with `snmp3Mib`, in the order of the commands;
2. the `mibs` directory of the module installation, which holds a note and no MIB file as shipped;
3. the directories of the system: the ones built into the Net-SNMP library, or the one directory given with `snmp3Mib <path> system`.

A MIB that imports other modules finds them in the same places. No environment variable chooses a place. Of the directories built into the library only the absolute ones are used, so a directory under the home of the user is not read.

A record is rejected at initialization with `snmp3: record initialization rejected: <record>` when its name does not resolve, names no value object (a table, group, notification, or identity), or lacks an index. Rejection also occurs when the record type cannot hold the object type, when an output writes a read-only object, or when an input reads a non-readable object (`not-accessible`, `accessible-for-notify`, or `write-only`). A unit that does not follow its MIB in this is reached with the numeric identifier, which reads no MIB. Before that rejection, the IOC prints one diagnostic line per fault, and then continues with the other records:

| Fault | Line |
| --- | --- |
| Missing module | `snmp3: MIB module <MODULE> not found` |
| Unknown name | `snmp3: MIB name <text> not resolved` |
| Node without a value | `snmp3: MIB name <text> is no object with a value` |
| Missing index | `snmp3: MIB name <text> carries no index of an instance` |

All names of an IOC, at most 16384, are resolved in one run of the probe when `iocInit` begins. That run is bounded to 8 MiB of output and 30 seconds. `snmp3Show <pattern> 1` reports what was used:

```text
snmp3 object: session=PDU1 id=link.1 oid=1.3.6.1.4.1.318.1.1.12.2.3.1.1.2.1 type=gauge32 operation=get group=none systemInfo=0 name=PowerNet-MIB::rPDULoadStatusLoad.1 typeSource=mib
snmp3 mib: place=ioc path=/path/to/site/mibs
snmp3 mib: place=module path=<install>/mibs
snmp3 mib: place=system path=<directories>
snmp3 mib: module=PowerNet-MIB place=ioc file=/path/to/site/mibs/PowerNet-MIB
snmp3 mib: probeStarts=1
```

| Line or field | Meaning |
| --- | --- |
| `name=`, `typeSource=` | On the line of an object given by name: the name, and `mib` when the MIB gave the type or `link` when `type=` of the link decided. An object given by number has neither field |
| `snmp3 mib: place=<place> path=` | The places in the order they are searched |
| `snmp3 mib: module=<MODULE> place=<place> file=` | One line per module that was read, a named one or one it imports, with the place and file it came from |
| `snmp3 mib: probeStarts=<n>` | How many times the probe was started for names since the IOC started: 0 for an IOC without names |

### Checking and drafting a database

Two Perl programs work on a database and MIB files before an IOC starts, and contact no unit. They are installed beside `snmp3NativeProbe`, in `bin/<arch>`, and find it there; `--probe` names another one.

| Program | What it does |
| --- | --- |
| `snmp3MibCheck.pl [--probe PATH] [--mib PLACE]... [--system DIR] DATABASE...` | Reads the records with `DTYP` `snmp3` whose link names an object as `MODULE::name.index`, resolves the names in one run of the probe, and prints one line for each record the IOC would reject because of its MIB name, its access or its type |
| `snmp3MibDraft.pl [--probe PATH] [--mib PLACE]... [--system DIR] [--index FIRST..LAST] MODULE::name...` | Writes the draft of a database for the objects named, without an index, on the standard output |

`--mib` takes a directory or a file as `snmp3Mib` does, and the first place that holds a module is used. The `mibs` directory of the installation comes after the places given and before the system directories. `--system` is the system directory of `snmp3Mib <path> system`.

The checker prints `FILE:LINE: RECORD: CLASS: TEXT` for a record with a fault, and a summary on the standard error. The record name is printed as it stands in the database, with its macros.

| CLASS | Fault |
| --- | --- |
| `name` | The MIB does not hold the name |
| `module` | No place holds the MIB module of the name |
| `object` | The name is no object with a value: a table, a group, a notification, an identity |
| `index` | The name carries no index of an instance |
| `type` | The record type cannot hold the type the MIB declares, or the MIB declares none and the link carries no `type=` |
| `read-only` | An output record on an object that cannot be written |
| `not-readable` | An input record on an object that cannot be read |

A record has one line, for the first rule it breaks, in the order the IOC applies them: the name, the access, the type. The exit status is 0 without findings, 1 with findings, and 2 for a fault of the call or of the probe. A link that is a binding, a number, or holds a macro is not checked, and neither is a record whose `DTYP` is written as a macro. A comment is skipped, and unquoted names and values are read per database grammar. The checker does not inspect record fields (`LINR`, `OOPT`, `SIZV`, waveform), link grammar, `SCAN`, or subscriptions. A record that passes the checker can be rejected at IOC initialization for those rules.

The draft holds, for each object, an input record when the access allows reading and an output record when it allows writing. The value type chooses the record type:

| Declared type | Input record | Output record |
| --- | --- | --- |
| `integer` | `longin` | `longout` with `OOPT` set to every time |
| `unsigned32`, `counter32`, `gauge32`, `timeticks`, `counter64` | `int64in` | `int64out` |
| `octets`, `ipAddress` | `lsi` with `SIZV` 256 | `lso` with `SIZV` 256 |
| `oid` | `lsi` with `SIZV` 128 | `lso` with `SIZV` 128 |

An output record is named `<name>_Set`. The names carry the macro `$(P)` and the links the macro `$(SESSION)`, the name of the session. A scalar object is written with the instance `.0`. A table column requires `--index` (one number or a range) and appends `_<index>` before `_Set`, producing `rPDU2OutletSwitchedControlCommand_1` and `rPDU2OutletSwitchedControlCommand_1_Set` for index 1. For multi-index or non-numeric table rows, the draft emits only the single given arc, and the author completes the links. The description of the MIB becomes `DESC`, on one line and cut to 40 UTF-8 bytes without splitting a character. Units of at most 15 bytes become `EGU`, while longer units and enumeration labels stay in comments above the record. Those comments follow `# <name>: read-only, integer, units 0.1 degrees Celsius` and `# states: 1 = off, 2 = on`. The draft is a starting text: the author finishes record names, scans, and selection, then validates the database with the checker.

The draft reads the MIB through `snmp3NativeProbe --describe SYSTEM PLACES NAME...`, using the same place syntax as `--resolve` (`-` for built-in system directories or no places). It prints schema-1 JSON with `system`, `names`, `missing`, and `modules`. Each `MODULE::name` entry reports either `error` (`module`, `name`, or `object`) or object metadata: `kind` (`scalar` or `column`), `oid`, `type`, `access`, `description`, `units`, and ordered `enums` (`value`, `label`).

## Configuration and startup examples

The shipped [v2c example](https://github.com/jeonghanlee/snmp3/blob/master/tests/rewrite/config/v2c.json) uses a disposable
community file in its own directory. Supply an existing mode-0600 secret file
owned by the IOC user. The JSON contains no actual credential:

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

The shipped [startup example](https://github.com/jeonghanlee/snmp3/blob/master/tests/rewrite/config/startup.cmd) runs from the
checkout root. Set `CONFIG_JSON` to the prepared configuration path and
`NATIVE_PROBE` to the absolute probe path and `WORKER_PATH` to the absolute
actual worker product through the IOC environment.
Ordinary Base expansion applies to these IOC arguments:

```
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

The standard longin PINI fixture processes constant 42. It demonstrates Base
startup ordering, not SNMP I/O. Reports show revision 1 with one profile,
endpoint, and binding, changing from unfrozen to frozen before PINI.
The [verification runner](https://github.com/jeonghanlee/snmp3/blob/master/tests/rewrite/README.md) executes this exact shipped
startup file and JSON example with generated disposable secrets.
