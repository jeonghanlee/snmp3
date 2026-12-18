# Create and rotate SNMPv3 localized keys

An SNMPv3 profile can hold localized keys instead of passphrases, so that the IOC host holds no passphrase. A localized key is the key of one user on one unit: it is computed from the passphrase and the engine ID of that unit (RFC 3414), and it is valid for that engine ID only. You compute the keys once, on a host that keeps the passphrases, and install only the keys on the IOC host.

Abbreviations on this page: SNMP is the Simple Network Management Protocol, IOC is an EPICS input/output controller, NMC is the network management card of an APC power distribution unit, RFC is a Request for Comments, AMSG is the alarm message field of a record, and COMM/INVALID is the alarm status COMM with the severity INVALID.

## Where the secret files live

| File | Host | Owner and mode |
| --- | --- | --- |
| Authentication and privacy passphrase files | The key host, inside the secret store of the site | The user who runs the key program, `0600` |
| `auth.key` and `priv.key` of a unit | The IOC host, in a directory outside any checkout | The effective IOC user, `0600` |
| The configuration that names the key files | The IOC host | Readable by the effective IOC user |
| Any of the above | A Git repository | Never |

The key files are secrets: a key gives the same access to its unit as the passphrase it was computed from. They give no access to another unit, and they do not reveal the passphrase. An IOC that loads the unit file `iocsh/snmp3Unit.iocsh` prints each of its lines with the macros expanded, so the console shows the key file paths and the key engine ID, though not the keys.

## Prerequisites

- On the key host: the module built at `<checkout>`, so that `<checkout>/bin/linux-x86_64/snmp3LocalizedKey.pl` exists, Perl 5.26 or later with the module `Digest::SHA` (package `perl-Digest-SHA` on Rocky Linux), and the Net-SNMP command `snmpget`.
- The SNMPv3 user name, the security level, and the algorithm set of the user on the unit. Both NMC2 and NMC3 cards accept SHA with AES-128.
- The authentication and privacy passphrases of that user, or the legacy `ver3.txt` file that holds them.
- The numeric address of the unit, reachable from the key host.

## Create the passphrase files from a legacy file

The legacy module reads one SNMPv3 parameter per line of `ver3.txt`: a name, a space or tab, and a value. Names ignore case and can carry the prefix `def`; blank lines and lines that begin with `#` are skipped, and blanks around the value are removed. The steps run on the key host and write each passphrase into its own file with the mode that the key program requires.

1. To create a private directory in the secret store, run:

    ```bash
    mkdir -m 700 <secret_dir>
    ```

    Replace `<secret_dir>` with the absolute path, in the secret store, of a directory that does not exist yet.

2. Copy the legacy file from the IOC host into `<secret_dir>` over the channel that your site uses for secrets. `<ver3_file>` in the steps below is this copy.

3. To show the parameters of the legacy file that are not secret, run:

    ```bash
    grep -iE '^[[:space:]]*(def)?(securityName|securityLevel|authType|privType|context)[[:space:]]' <ver3_file>
    ```

    `securityName` is the `user` of the profile, `securityLevel` its `securityLevel`, `authType` its `authAlgorithm`, `privType` its `privAlgorithm`, and `context` its `contextName`; the legacy value `AES128` is `AES`.

4. To write the authentication passphrase into a file of mode `0600`, run:

    ```bash
    out=<secret_dir>/auth.txt
    (umask 077 && perl -ne 'print "$1\n" if /^\s*(?:def)?authPassPhrase\s+(.*?)\s*$/i' <ver3_file> > "$out")
    ```

5. To write the privacy passphrase into a file of mode `0600`, run:

    ```bash
    out=<secret_dir>/priv.txt
    (umask 077 && perl -ne 'print "$1\n" if /^\s*(?:def)?privPassPhrase\s+(.*?)\s*$/i' <ver3_file> > "$out")
    ```

6. To check that each file holds one line and has mode `0600`, run:

    ```bash
    wc -l <secret_dir>/auth.txt <secret_dir>/priv.txt
    stat -c '%a %U %n' <secret_dir>/auth.txt <secret_dir>/priv.txt
    ```

    Each file holds `1` line and shows `600` with your user name. A file of two lines comes from a legacy file that names the passphrase twice; keep the line that the legacy module used, the last one.

7. Remove the legacy file from the IOC host when no IOC reads it. The legacy module reads it without a permission check.

## Create the passphrase files from passphrases

When you hold the passphrases instead of a legacy file, these steps read each one from the terminal, so it appears on no command line, and write it into its own file on the key host. A passphrase holds 8 to 1024 bytes and no control character.

1. To create a private directory in the secret store, run:

    ```bash
    mkdir -m 700 <secret_dir>
    ```

    Replace `<secret_dir>` with the absolute path, in the secret store, of a directory that does not exist yet.

2. To write the authentication passphrase into a file of mode `0600`, run the command below and type the passphrase at the prompt; the terminal does not show it:

    ```bash
    (umask 077 && IFS= read -rs -p 'Passphrase: ' p && printf '%s\n' "$p" > <secret_dir>/auth.txt)
    ```

3. To write the privacy passphrase into a file of mode `0600`, run the command below and type the passphrase at the prompt. When the unit uses one passphrase for both, type the same one:

    ```bash
    (umask 077 && IFS= read -rs -p 'Passphrase: ' p && printf '%s\n' "$p" > <secret_dir>/priv.txt)
    ```

4. To check that each file holds one line and has mode `0600`, run:

    ```bash
    wc -l <secret_dir>/auth.txt <secret_dir>/priv.txt
    stat -c '%a %U %n' <secret_dir>/auth.txt <secret_dir>/priv.txt
    ```

    Each file holds `1` line and shows `600` with your user name.

## Read the engine ID of the unit

The keys depend on the engine ID of the unit, which the unit returns in the object `snmpEngineID.0` (`1.3.6.1.6.3.10.2.1.1.0`). The steps read it through a Net-SNMP client configuration in the secret store, so that no passphrase appears on a command line. The steps use SHA, AES and `authPriv`; replace them with the algorithm set and the security level of the user. For `authNoPriv`, skip step 3.

1. To start the client configuration with the user and the security level, run:

    ```bash
    (umask 077 && printf 'defSecurityName %s\ndefSecurityLevel authPriv\n' '<user>' > <secret_dir>/snmp.conf)
    ```

    Replace `<user>` with the SNMPv3 user name of the unit.

2. To add the authentication algorithm and passphrase, run:

    ```bash
    printf 'defAuthType %s\ndefAuthPassphrase %s\n' SHA "$(cat <secret_dir>/auth.txt)" >> <secret_dir>/snmp.conf
    ```

3. To add the privacy algorithm and passphrase, run:

    ```bash
    printf 'defPrivType %s\ndefPrivPassphrase %s\n' AES "$(cat <secret_dir>/priv.txt)" >> <secret_dir>/snmp.conf
    ```

4. To read the engine ID, run:

    ```bash
    SNMPCONFPATH=<secret_dir> MIBS= snmpget -v 3 -On <address> 1.3.6.1.6.3.10.2.1.1.0
    ```

    Replace `<address>` with the numeric address of the unit.

    The output names the engine ID as hexadecimal bytes:

    ```text
    .1.3.6.1.6.3.10.2.1.1.0 = Hex-STRING: 80 00 00 00 01 02 03 04
    ```

    The engine ID `<engine_id>` is these digits without the spaces, here `8000000001020304`.

5. To remove the client configuration, run:

    ```bash
    rm <secret_dir>/snmp.conf
    ```

## Make the key files

The key program `snmp3LocalizedKey.pl` reads the passphrase files, writes `auth.key` and `priv.key` into a directory, and prints the profile fields that name them. It accepts a passphrase file only when you own it and it has no group or other permission bits. It accepts the authentication algorithms MD5 and SHA, and the privacy algorithms DES and AES (AES-128).

1. To create the directory of the keys of one unit, run:

    ```bash
    mkdir -m 700 <key_dir>
    ```

    Replace `<key_dir>` with the absolute path, on the key host, of a directory that does not exist yet.

2. To name the program and its passphrase options, run:

    ```bash
    tool=<checkout>/bin/linux-x86_64/snmp3LocalizedKey.pl
    auth=(--auth-algorithm SHA --auth-passphrase-file <secret_dir>/auth.txt)
    priv=(--priv-algorithm AES --priv-passphrase-file <secret_dir>/priv.txt)
    ```

3. To write the keys and the profile fields, run:

    ```bash
    perl "$tool" "${auth[@]}" "${priv[@]}" --engine-id <engine_id> --output-directory <key_dir> > <key_dir>/profile.json
    ```

    For `authNoPriv`, leave out `"${priv[@]}"`. The program exits with 0 when it wrote the keys, 1 when a passphrase file, the directory, or a key file was rejected, and 2 for a command line error. It does not replace an existing key file.

`<key_dir>/profile.json` holds the profile fields as one line of JSON, with the paths of the key files on the key host; shown here over several lines:

```json
{
  "authAlgorithm": "SHA",
  "authKeyFile": "<key_dir>/auth.key",
  "keyEngineId": "<engine_id>",
  "privAlgorithm": "AES",
  "privKeyFile": "<key_dir>/priv.key"
}
```

## Install the keys on the IOC host

The steps place the keys of one unit on the IOC host and name them in its profile.

1. On the IOC host, as the effective IOC user, create the directory of the keys outside any checkout:

    ```bash
    mkdir -m 700 <ioc_key_dir>
    ```

    Replace `<ioc_key_dir>` with the absolute path, on the IOC host, of a directory that does not exist yet.

2. Copy `auth.key` and `priv.key` of `<key_dir>` into `<ioc_key_dir>`, as the effective IOC user, over the channel that your site uses for secrets.

3. To give the key files the mode that the loader requires, run:

    ```bash
    chmod 600 <ioc_key_dir>/auth.key <ioc_key_dir>/priv.key
    ```

4. In the configuration, give the profile of the unit the fields of `profile.json`, with the paths on the IOC host and no `authSecretFile`, `privSecretFile`, or `securityEngineId`:

    ```json
    {
      "id": "<profile_id>",
      "version": "3",
      "user": "<user>",
      "securityLevel": "authPriv",
      "authAlgorithm": "SHA",
      "authKeyFile": "<ioc_key_dir>/auth.key",
      "privAlgorithm": "AES",
      "privKeyFile": "<ioc_key_dir>/priv.key",
      "keyEngineId": "<engine_id>"
    }
    ```

    Replace `<profile_id>` with the `id` of the profile. A profile of this form serves one endpoint. The loader rejects a profile that also holds a passphrase file, and a second endpoint that names the profile. A session of `snmp3Session` takes the same fields as options. An IOC of several units loads `iocsh/snmp3Unit.iocsh` once per unit, with the key files and the engine ID as the macros `AUTH_KEY_FILE`, `PRIV_KEY_FILE`, and `KEY_ENGINE_ID`; see [One startup file per unit](snmp-rewrite-config.md#one-startup-file-per-unit).

5. Restart the IOC. The configuration is read once at startup.

## Rotate the passphrases

A rotation replaces the passphrases of the user on the unit and the keys of the unit together.

1. Write the new passphrases into new files of a new `<secret_dir>`, as in [Create the passphrase files from passphrases](#create-the-passphrase-files-from-passphrases).
2. Change the passphrases of the user on the unit through its management interface.
3. Make the keys into a new `<key_dir>`, as in [Read the engine ID of the unit](#read-the-engine-id-of-the-unit) and [Make the key files](#make-the-key-files). The engine ID does not change with the passphrases.
4. Install the keys into a new `<ioc_key_dir>`, set the new paths in the configuration, and restart the IOC, as in [Install the keys on the IOC host](#install-the-keys-on-the-ioc-host).
5. After the IOC reads the unit, remove the old key directory from the IOC host and the old passphrase files from the secret store.

Between steps 2 and 4, the unit does not answer the old keys, and every record of the unit is COMM/INVALID with the AMSG text `no reply` or `deadline before send`.

## Make new keys after an engine ID change

A replaced card, or a card reset to its defaults, has another engine ID, and the keys of the old engine ID do not work with it. The worker reads the engine ID of the unit before it opens a session with localized keys and sends no GET or SET under another engine ID. The endpoint goes to the state `unverified`, and the IOC writes one line to its log:

```text
snmp3 engine: endpoint=<endpoint_id> state=unverified previous=<hex> current=<hex> authenticated=0 time=<utc_time>
```

The state lasts until the IOC restarts with keys for the new engine ID. A restart with the old keys returns to the same state, because the worker compares the engine ID again at the start.

1. When the card lost its users, create the user with its passphrases and algorithm set on the unit again.
2. Read the engine ID and make the keys into a new `<key_dir>`, as in [Read the engine ID of the unit](#read-the-engine-id-of-the-unit) and [Make the key files](#make-the-key-files).
3. Install the keys with the new `keyEngineId`, and restart the IOC, as in [Install the keys on the IOC host](#install-the-keys-on-the-ioc-host).

[Another engine ID at the address](snmp-record-behavior.md#another-engine-id-at-the-address) describes the records and the report in this state.

## Keep the secrets out of the repository

Keep `<secret_dir>`, `<key_dir>`, `<ioc_key_dir>`, and the configuration that names them outside every checkout. The scans below find secret material in what the repository holds; `gitleaks` exits with 0 when it finds none and with 1 when it finds one.

1. To scan every commit of the history, run:

    ```bash
    gitleaks git --redact --no-banner <checkout>
    ```

    Replace `<checkout>` with the absolute path of the checkout root.

2. To copy the files that a commit would hold, the tracked files and the files that are neither tracked nor ignored, run in `<checkout>`:

    ```bash
    mkdir <tree_dir>
    git ls-files -z --cached --others --exclude-standard | rsync -a --from0 --files-from=- ./ <tree_dir>/
    ```

    Replace `<tree_dir>` with the absolute path of a directory that does not exist yet.

3. To scan that copy, run:

    ```bash
    gitleaks dir --redact --no-banner <tree_dir>
    ```

Each scan ends with the line `no leaks found`. Record a finding with its file, its line, and its disposition, and replace the secret it names.

## Verification

To show the state of each endpoint, run `snmp3RuntimeReport` in the IOC shell. An endpoint whose unit has the engine ID of its keys shows `state=normal` in these lines of the report:

```text
snmp3 peer: address=<address_index> state=normal
snmp3 endpoint: id=<endpoint_id> address=<address_index> state=normal
```

The state does not show that the keys match the passphrases of the user on the unit; the records do. With matching keys, the records of the unit read without alarm. Keys of other passphrases leave every record of the unit COMM/INVALID with the AMSG text `no reply` or `deadline before send`, while the endpoint shows `state=normal`. The [startup configuration reference](snmp-rewrite-config.md#profile-fields-and-defaults) lists the fields of a profile and the rules for key files.
