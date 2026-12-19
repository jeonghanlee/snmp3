# Keep the secrets out of the repository

You scan the history and the working files of a checkout for secret material with `gitleaks`. Keep the directories `<secret_dir>`, `<key_dir>`, and `<ioc_key_dir>` of [Create SNMPv3 localized keys](localized-key-procedure.md), and the configuration that names them, outside every checkout.

## Prerequisites

- The programs `gitleaks`, `git`, and `rsync`.
- A checkout of the repository, named `<checkout>` in the steps.

## Steps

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

## Verification

Each scan ends with the line `no leaks found`; `gitleaks` exits with 0 when it finds no secret and with 1 when it finds one. Record a finding with its file, its line, and its disposition, and replace the secret it names.
