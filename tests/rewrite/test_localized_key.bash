#!/usr/bin/env bash
# Localized key cell: runs the key program of the module from the products directory against the key localization
# samples of RFC 3414 and checks the key files and the profile fields it writes. It starts no agent and no IOC; the
# keys reach the fixture agent in the cell recovery.
# usage: test_localized_key.bash --output NEW_DIRECTORY [--products DIRECTORY]
# exit status: 0 every check passed, 1 a check failed, 2 the program could not be judged (no results.json is written)

set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly HERE
ROOT="$(cd "${HERE}/../.." && pwd)"
readonly ROOT

function main {
    local output="" products=""
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --output) output="${2:-}"; shift 2 ;;
            --products) products="${2:-}"; shift 2 ;;
            *) printf "usage: test_localized_key.bash --output NEW_DIRECTORY [--products DIRECTORY]\n" >&2; exit 2 ;;
        esac
    done
    [[ -n "${output}" ]] || { printf "test_localized_key: --output is required\n" >&2; exit 2; }
    if [[ -z "${products}" ]]; then
        products="$(printf "%s\n" "${ROOT}"/bin/*/snmp3Ioc)"
        products="${products%/snmp3Ioc}"
    fi
    [[ -f "${products}/snmp3LocalizedKey.pl" ]] ||
        { printf "test_localized_key: key program not found in %s\n" "${products}" >&2; exit 2; }
    mkdir -m 700 "${output}" || { printf "test_localized_key: cannot create %s\n" "${output}" >&2; exit 2; }
    output="$(cd "${output}" && pwd)"
    perl "${HERE}/localized_key.pl" "${products}" "${output}"
    exit $?
}

main "$@"
