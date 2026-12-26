#!/usr/bin/env bash
# Judges one run of compare_hold.bash with the tools of this directory and prints their results: a start
# (start_times.pl), a steady run (count_errors.pl and the interval of new values of run.json), or a hold with a
# cut of the link of one unit (link_check.pl, interval_stats.pl, reply_intervals.pl and return_times.pl).
#
# usage: compare_judge.bash SITE_FILE legacy|module start RUN_DIRECTORY
#        compare_judge.bash SITE_FILE legacy|module steady RUN_DIRECTORY
#        compare_judge.bash SITE_FILE legacy|module cut RUN_DIRECTORY CUT_LABEL CUT_TIME RESTORE_TIME [SETTLE] [BACK]
#
# The times are UTC, as 2026-12-25T01:04:55.45Z. The site file is the one of compare_hold.bash, with these keys
# beside:
#   unit*                              PREFIX=LABEL, the beginning of the record names of a unit
#   module_records, legacy_records     listing of dbl "" "RTYP DTYP" of the IOC
#   module_support, legacy_support     device support name of its input records
set -u

readonly EXIT_USAGE=2
readonly SETTLE_SECONDS=60
readonly BACK_SECONDS=30
readonly USAGE="usage: compare_judge.bash SITE_FILE legacy|module start|steady|cut RUN_DIRECTORY [LABEL CUT RESTORE]"

function die {
    printf "compare_judge.bash: %s\n" "$1" >&2
    exit "${2:-1}"
}

function site_values {
    local key="$1" line
    while IFS= read -r line; do
        [[ "${line}" == "${key}="* ]] && printf "%s\n" "${line#*=}"
    done < "${SITE}"
    return 0
}

function site_value {
    local key="$1" values
    mapfile -t values < <(site_values "${key}")
    [[ ${#values[@]} -eq 1 ]] || die "site file: the key ${key} must be given once" "${EXIT_USAGE}"
    printf "%s\n" "${values[0]}"
}

# Prints the value of LABEL in the pairs "LABEL=VALUE" of a key, or the prefix of LABEL in the pairs "PREFIX=LABEL".
function of_label {
    local key="$1" label="$2" pair
    while IFS= read -r pair; do
        if [[ "${key}" == unit ]]; then
            [[ "${pair#*=}" == "${label}" ]] && { printf "%s\n" "${pair%%=*}"; return 0; }
        else
            [[ "${pair%%=*}" == "${label}" ]] && { printf "%s\n" "${pair#*=}"; return 0; }
        fi
    done < <(site_values "${key}")
    die "site file: no ${key} for the label ${label}" "${EXIT_USAGE}"
}

[[ $# -ge 4 ]] || die "${USAGE}" "${EXIT_USAGE}"
readonly SITE="$1" KIND="$2" MODE="$3" RUN="$4"
[[ -r "${SITE}" ]] || die "cannot read the site file" "${EXIT_USAGE}"
[[ "${KIND}" == legacy || "${KIND}" == module ]] || die "${USAGE}" "${EXIT_USAGE}"
[[ -d "${RUN}/run" ]] || die "no run directory in ${RUN}" "${EXIT_USAGE}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly HERE

units=()
while IFS= read -r value; do units+=(--unit "${value}"); done < <(site_values unit)
inputs="$(site_value "${KIND}_inputs")" || exit "${EXIT_USAGE}"
status=0

case "${MODE}" in
    start)
        perl "${HERE}/start_times.pl" --run-dir "${RUN}/run" --inputs "${inputs}" "${units[@]}" || status=1
        ;;
    steady)
        perl "${HERE}/count_errors.pl" --records "$(site_value "${KIND}_records")" \
            --device-support "$(site_value "${KIND}_support")" "${units[@]}" --camonitor "${RUN}/run/camonitor.log" \
            --run-json "${RUN}/run/run.json" --phase A --ioc-log "${RUN}/run/ioc.log" || status=1
        perl -MJSON::PP -e '
            local $/; open(my $in, "<", $ARGV[0]) or die "$ARGV[0]: $!\n";
            my $interval = decode_json(<$in>)->{phases}[0]{interval};
            print JSON::PP->new->canonical->encode({ interval_of_new_values => { map {
                $_ => { p50_ms => $interval->{$_}{interval_server_time}{p50_ms},
                        new_values => $interval->{$_}{new_values} } } sort keys %$interval } }), "\n";' \
            "${RUN}/run/run.json" || status=1
        ;;
    cut)
        [[ $# -ge 7 ]] || die "${USAGE}" "${EXIT_USAGE}"
        cut_label="$5"; cut_utc="$6"; restore_utc="$7"; settle="${8:-${SETTLE_SECONDS}}"; back="${9:-${BACK_SECONDS}}"
        cut="$(date -u -d "${cut_utc}" +%s.%N)" || die "not a time: ${cut_utc}" "${EXIT_USAGE}"
        restore="$(date -u -d "${restore_utc}" +%s.%N)" || die "not a time: ${restore_utc}" "${EXIT_USAGE}"
        printf "link_check:\n"
        perl "${HERE}/link_check.pl" --records "$(site_value "${KIND}_records")" \
            --device-support "$(site_value "${KIND}_support")" "${units[@]}" --amsg-log "${RUN}/amsg.log" \
            --cut "${cut}" --restore "${restore}" --cut-unit "${cut_label}" --settle "${settle}" --back "${back}" \
            --alarm-window "${cut},${restore}" || status=1
        printf "return of %s:\n" "${cut_label}"
        perl "${HERE}/return_times.pl" --run-dir "${RUN}/run" --relay "${cut_label}" --cut "${cut}" \
            --restore "${restore}" --record "$(of_label record "${cut_label}")" --inputs "${inputs}" \
            --prefix "$(of_label unit "${cut_label}")" || status=1
        while IFS= read -r pair; do
            label="${pair%%=*}"
            [[ "${label}" == "${cut_label}" ]] && continue
            printf "new values of %s in the cut:\n" "${label}"
            grep "^${pair#*=} " "${RUN}/run/camonitor.log" \
                | perl "${HERE}/interval_stats.pl" --start "$(date -d "@${cut}" '+%F %H:%M:%S.%6N')" \
                    --end "$(date -d "@${restore}" '+%F %H:%M:%S.%6N')" /dev/stdin || status=1
            printf "replies of %s that carry the record:\n" "${label}"
            perl "${HERE}/reply_intervals.pl" --run-dir "${RUN}/run" --relay "${label}" --record "${pair#*=}" \
                --start "${cut}" --end "${restore}" || status=1
        done < <(site_values record)
        ;;
    *) die "${USAGE}" "${EXIT_USAGE}" ;;
esac
exit "${status}"
