#!/usr/bin/env bash
# One run of one IOC on the units of a site through measure_run.pl, for the comparison of the module with the legacy
# module: the legacy IOC or the module, as a start, a steady run or a hold. A hold keeps the IOC up for a link cut
# or a loss made at a relay and records the AMSG field of every input record beside the run. Everything that belongs
# to one site comes from a site file outside the repository; this program reads no credential file and prints no
# address.
#
# usage: compare_hold.bash SITE_FILE legacy|module start|steady|hold [SECONDS]
#
# The site file holds one "key=value" in each line; a line that begins with "#" is a comment. Keys with "*" repeat.
#   out             directory that receives the run directories
#   targets         targets file of measure_run.pl
#   ca_bin          directory of camonitor of EPICS Base
#   ca_address      address list for the AMSG monitor of a hold, as EPICS_CA_ADDR_LIST
#   record*         LABEL=NAME, the freshness record of a unit (--record of measure_run.pl)
#   listen*         LABEL=ADDRESS:PORT, the listen address of the relay of a unit
#   ioc_env*        NAME=VALUE, set for both IOCs
#   module_inputs, legacy_inputs      list of the input record names of the IOC
#   module_cwd, legacy_cwd            working directory of the IOC
#   module_command, legacy_command    command line of the IOC
#   module_env*, legacy_env*          NAME=VALUE, set for that IOC only
#   module_hash*, legacy_hash*        path whose hash measure_run.pl records
#   credential_base  directory in memory below which measure_run.pl writes the credential file of the legacy module
#   control          optional control directory of the relays (UDP_RELAY_CONTROL of udp_relay.pl)
set -u

readonly EXIT_USAGE=2
readonly START_SECONDS=75
readonly STEADY_SECONDS=300
readonly CONNECT_TRIES=600
readonly CONNECT_STEP=0.2
readonly USAGE="usage: compare_hold.bash SITE_FILE legacy|module start|steady|hold [SECONDS]"

function die {
    printf "compare_hold.bash: %s\n" "$1" >&2
    exit "${2:-1}"
}

# Prints the values of a key of the site file, one in each line.
function site_values {
    local key="$1" line
    while IFS= read -r line; do
        [[ "${line}" == "${key}="* ]] && printf "%s\n" "${line#*=}"
    done < "${SITE}"
    return 0
}

# Prints the single value of a key; the key must be present once.
function site_value {
    local key="$1" values
    mapfile -t values < <(site_values "${key}")
    [[ ${#values[@]} -eq 1 ]] || die "site file: the key ${key} must be given once" "${EXIT_USAGE}"
    printf "%s\n" "${values[0]}"
}

[[ $# -ge 3 && $# -le 4 ]] || die "${USAGE}" "${EXIT_USAGE}"
readonly SITE="$1" KIND="$2" MODE="$3"
[[ -r "${SITE}" ]] || die "cannot read the site file" "${EXIT_USAGE}"
[[ "${KIND}" == legacy || "${KIND}" == module ]] || die "${USAGE}" "${EXIT_USAGE}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly HERE

out="$(site_value out)" || exit "${EXIT_USAGE}"
ca_bin="$(site_value ca_bin)" || exit "${EXIT_USAGE}"
run_dir="${out}/${KIND}-${MODE}-$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "${run_dir}" || die "cannot create the run directory"

command=(perl "${HERE}/measure_run.pl" --targets "$(site_value targets)" --run-dir "${run_dir}/run"
    --camonitor "${ca_bin}/camonitor" --label "compare-${KIND}-${MODE}"
    --inputs "$(site_value "${KIND}_inputs")" --ioc-cwd "$(site_value "${KIND}_cwd")"
    --ioc-cmd "$(site_value "${KIND}_command")")
while IFS= read -r value; do command+=(--record "${value}"); done < <(site_values record)
while IFS= read -r value; do command+=(--listen "${value}"); done < <(site_values listen)
while IFS= read -r value; do command+=(--ioc-env "${value}"); done < <(site_values ioc_env)
while IFS= read -r value; do command+=(--ioc-env "${value}"); done < <(site_values "${KIND}_env")
while IFS= read -r value; do command+=(--hash-path "${value}"); done < <(site_values "${KIND}_hash")
if [[ "${KIND}" == legacy ]]; then
    command+=(--legacy-credentials --credential-base "$(site_value credential_base)")
fi
case "${MODE}" in
    start)  command+=(--check-only --check-seconds "${START_SECONDS}") ;;
    steady) command+=(--seconds "${STEADY_SECONDS}") ;;
    hold)   [[ $# -eq 4 && "$4" =~ ^[0-9]+$ ]] || die "a hold needs its seconds" "${EXIT_USAGE}"
            command+=(--check-only --check-seconds "$4") ;;
    *) die "${USAGE}" "${EXIT_USAGE}" ;;
esac
mapfile -t control < <(site_values control)
[[ ${#control[@]} -eq 0 ]] || export UDP_RELAY_CONTROL="${control[0]}"

"${command[@]}" > "${run_dir}/holder.out" 2> "${run_dir}/holder.err" &
holder=$!
monitor=""
if [[ "${MODE}" == hold ]]; then
    for (( try = 0; try < CONNECT_TRIES; try++ )); do
        grep -q "records connected" "${run_dir}/run/events.log" 2> /dev/null && break
        kill -0 "${holder}" 2> /dev/null || break
        sleep "${CONNECT_STEP}"
    done
    if ! grep -q "records connected" "${run_dir}/run/events.log" 2> /dev/null; then
        wait "${holder}"
        die "the records of the IOC did not connect; see ${run_dir}/holder.err"
    fi
    mapfile -t names < <(sed 's/$/.AMSG/' "$(site_value "${KIND}_inputs")")
    EPICS_CA_ADDR_LIST="$(site_value ca_address)" EPICS_CA_AUTO_ADDR_LIST=NO \
        "${ca_bin}/camonitor" -tsc "${names[@]}" > "${run_dir}/amsg.log" 2>&1 &
    monitor=$!
    printf "ready %s at %s\n" "${run_dir}" "$(date -u +%FT%TZ)"
fi
wait "${holder}"
status=$?
[[ -z "${monitor}" ]] || { kill "${monitor}" 2> /dev/null; wait "${monitor}" 2> /dev/null; }
printf "done %s exit=%d\n" "${run_dir}" "${status}"
exit "${status}"
