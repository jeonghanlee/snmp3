# snmp3

EPICS Base device support (7.0.10 or a later 7.0 release) for SNMPv1, SNMPv2c, and SNMPv3 (USM).

`snmp3` separates EPICS record processing from Net-SNMP. The IOC process links only EPICS Base (`libsnmp3`, `libsnmp3Wire`), while one supervised worker process per device address (`snmp3Worker`, `libsnmp3Native`) runs Net-SNMP over framed inter-process communication (IPC). A slow or unreachable device cannot stall the IOC or other device addresses.

## Capabilities

- **Process-isolated transport**: One `snmp3Worker` process and Net-SNMP single session per numeric device address, with bounded per-address FIFO queues, request deadlines, and exact worker reaping on containment or shutdown.
- **Record support (`DTYP="snmp3"`)**: Eleven typed device support entry tables (`ai`, `ao`, `longin`, `longout`, `int64in`, `int64out`, `stringin`, `stringout`, `lsi`, `lso`, `waveform`) with checked ASN-to-record conversion, explicit `AMSG` error reporting, and no cached polling.
- **Module state records (`DTYP="snmp3 state"`)**: Installable databases (`snmp3Runtime.db`, `snmp3Endpoint.db`) exposing runtime state, endpoint engine ID state, batch limit, batch splits, unit message size, and GETBULK counts via periodic scan or `I/O Intr`.
- **Flexible configuration**: Strict schema-1 JSON (`snmp3Load`) or IOC shell commands (`snmp3Session`, `snmp3Options`, `snmp3Subscription`, `snmp3Mib`, `snmp3Show`), with MIB name resolution executed out-of-process by `snmp3NativeProbe`.
- **Reply-driven acquisition and table reads**: Subscriptions drive `SCAN="I/O Intr"` records on reply arrival; consecutive column instances on SNMPv2c/SNMPv3 endpoints are read as one `GETBULK`.
- **Adaptive sizing and recovery**: Reads `snmpEngineMaxMessageSize.0` on session open, halves per-address batch size on `tooBig` or unreadable rejections, recovers automatically when a unit returns with the same engine ID, and locks out writes when a responder presents a different engine ID.
- **SNMPv3 localized keys and CLI tools**: Supports localized keys (`authKeyFile`, `privKeyFile`, `keyEngineId`) so no passphrase resides on the IOC host. Ships `snmp3LocalizedKey.pl`, `snmp3MibCheck.pl`, and `snmp3MibDraft.pl`.

## Prerequisites

- Linux `x86_64` (verified on Debian 13 and Rocky Linux 8.10)
- EPICS Base 7.0.10 or a later 7.0 release, built for `linux-x86_64`
- Net-SNMP 5.8 or 5.9 development headers and `net-snmp-config` (`libsnmp-dev` on Debian, `net-snmp-devel` on Rocky Linux)
- C++ compiler (C++14 or newer), GNU Make, Perl 5.26+ (`Digest::SHA` for `snmp3LocalizedKey.pl`), and Git

## Quick Build

Point `configure/RELEASE.local` to your EPICS Base installation and build from the repository root:

```bash
printf 'EPICS_BASE = %s\n' '<base_dir>' > configure/RELEASE.local
make -j4
```

Replace `<base_dir>` with the absolute path to that EPICS Base. For tag-based installation and end-to-end verification against the bundled fixture agent, follow [Install the module from a release tag](docs/installation-procedure.md).

## Installed Artifacts

| Directory | Contents |
| --- | --- |
| `bin/linux-x86_64/` | `snmp3Ioc`, `snmp3Worker`, `snmp3NativeProbe`, `snmp3MibCheck.pl`, `snmp3MibDraft.pl`, `snmp3LocalizedKey.pl`, and native test binaries |
| `lib/linux-x86_64/` | `libsnmp3.so.1`, `libsnmp3Wire.so.1`, `libsnmp3Native.so.1` (with `.so` symlinks, `SHRLIB_VERSION = 1`) |
| `dbd/` | `snmp3.dbd`, `snmp3Ioc.dbd` |
| `db/` | `snmp3Runtime.db`, `snmp3Endpoint.db` |
| `mibs/` | Module MIB search directory (installs `README` only and no MIB files; standard MIBs come from the IOC or system) |

## Documentation

The full documentation book is written with mdBook under [docs/](docs/SUMMARY.md) and built by `.github/workflows/docs.yml`:

- **Start here**: [Introduction](docs/introduction.md) and [The operating problems behind snmp3](docs/why-snmp3.md)
- **Procedures**: [Install from a release tag](docs/installation-procedure.md), [Configure at startup](docs/configure-procedure.md), [Start the IOC and check workers](docs/start-ioc-procedure.md), and [Create SNMPv3 localized keys](docs/localized-key-procedure.md)
- **References**: [Startup configuration](docs/snmp-rewrite-config.md), [Module contract and record support](docs/snmp-rewrite-contract.md), [Worker commands, limits and timers](docs/snmp-worker-reference.md), and [Native result outcomes and value types](docs/snmp-native-reference.md)
- **Release history**: [CHANGELOG.md](CHANGELOG.md)

To build the HTML book locally into `public/`, follow [Build the documentation book](docs/book-build.md).

## Verification

The test suite under [tests/rewrite/](tests/rewrite/README.md) runs real IOC, worker, native agent, sanitizer (`ASan`, `UBSan`, `TSan`), mutation-control, and sustained-load checks through `tests/rewrite/run_matrix.py`.

## License

MIT License. See [LICENSE](LICENSE).
