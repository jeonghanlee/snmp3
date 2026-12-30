#!/usr/bin/env bash
# Tests the tools of docs/snmp-performance/tools that judge a run of measure_run.pl, with no unit and no recorded
# run: the switches of udp_relay.pl between snmpget and the fixture agent, and start_times.pl, return_times.pl,
# reply_intervals.pl and the alarm window of link_check.pl on logs that this test writes with known times.
#
# usage: test_tools.bash --output NEW_DIRECTORY [--products DIRECTORY] [--tools DIRECTORY]
#
# --products names the directory of snmp3NativeAgent (default: bin/<architecture> of the tree); --tools names the
# directory of the tools (default: docs/snmp-performance/tools of the tree), so that a changed copy can be tested.
# Exit status: 0 when every check passed, 1 when one failed, 2 when the test could not run, or when no check failed
# but the damage checks of the relay could not be made (the summary then says INCOMPLETE).
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly HERE
ROOT="$(cd "${HERE}/../.." && pwd)"
readonly ROOT
readonly AGENT_VIEW=".1.3.6.1.4.1.53864"
readonly OBJECT="1.3.6.1.4.1.53864.4.1.0"
readonly LABEL="unit"
readonly READY_TRIES=200
readonly READY_STEP=0.05
readonly DELAY_SECONDS=0.4
readonly DAMAGE_ATTEMPTS=5
# The epoch of 2026-01-01T00:00:00Z, the start of the logs that the test writes.
readonly BASE=1767225600

declare -a CHILDREN=()
declare -i PASSED=0 FAILED=0 INCOMPLETE=0

function cleanup {
    local pid
    for pid in "${CHILDREN[@]}"; do
        kill "${pid}" 2> /dev/null
        wait "${pid}" 2> /dev/null
    done
}
trap cleanup EXIT

function die {
    printf "test_tools: %s\n" "$1" >&2
    exit 2
}

function check {
    local name="$1" actual="$2" expected="$3"
    if [[ "${actual}" == "${expected}" ]]; then
        PASSED+=1
        printf "PASS %s actual=[%s] expected=[%s]\n" "${name}" "${actual}" "${expected}"
    else
        FAILED+=1
        printf "FAIL %s actual=[%s] expected=[%s]\n" "${name}" "${actual}" "${expected}"
    fi
}

function free_port {
    perl -MIO::Socket::INET -e 'my $s = IO::Socket::INET->new(LocalAddr => "127.0.0.1", LocalPort => 0,
        Proto => "udp") or die; print $s->sockport, "\n";'
}

function wait_for_file {
    local file="$1" try
    for (( try = 0; try < READY_TRIES; try++ )); do
        [[ -e "${file}" ]] && return 0
        sleep "${READY_STEP}"
    done
    return 1
}

# Starts a relay to the agent. Arguments: name of the case, then the options of the control directory. Sets
# RELAY_PORT and RELAY_PID; the log is <name>.jsonl.
function start_relay {
    local name="$1"
    shift
    RELAY_PORT="$(free_port)"
    perl "${TOOLS}/udp_relay.pl" --listen "127.0.0.1:${RELAY_PORT}" --peer "127.0.0.1:${AGENT_PORT}" \
        --log "${OUTPUT}/${name}.jsonl" --label "${LABEL}" "$@" > "${OUTPUT}/${name}.summary" \
        2> "${OUTPUT}/${name}.stderr" &
    RELAY_PID=$!
    CHILDREN+=("${RELAY_PID}")
    # The relay opens its log after it has bound its sockets.
    wait_for_file "${OUTPUT}/${name}.jsonl" || die "the relay did not start"
}

function stop_relay {
    kill "${RELAY_PID}" 2> /dev/null
    wait "${RELAY_PID}" 2> /dev/null
}

# One GET of the object through the relay, without a retry: prints "value" or "none".
function get_through {
    local timeout="$1"
    if snmpget -v2c -c "${COMMUNITY}" -r0 -t"${timeout}" -Oqv "127.0.0.1:${RELAY_PORT}" "${OBJECT}" \
        > /dev/null 2>&1; then
        printf "value\n"
    else
        printf "none\n"
    fi
}

# Counts the lines of a relay log that hold a text.
function lines_with {
    grep -c -- "$2" "${OUTPUT}/$1.jsonl"
}

# A local time text of the base plus seconds, as camonitor -tsc prints it.
function at {
    date -d "@$(perl -e 'printf "%.6f", $ARGV[0] + $ARGV[1]' "${BASE}" "$1")" '+%F %H:%M:%S.%6N'
}

# One field of the JSON object in a file, by a path of keys; "null" for an absent or null value.
function field {
    perl -MJSON::PP -e 'local $/; open(my $in, "<", shift) or die; my $value = decode_json(<$in>);
        for my $key (@ARGV) { $value = ref $value eq "HASH" ? $value->{$key} : undef }
        print defined $value ? (ref $value ? JSON::PP->new->canonical->encode($value) : $value) : "null", "\n";' "$@"
}

# The relay damages only a reply of the length in its switch file, and the length of a reply varies between requests.
# Each attempt arms one length, sends two GETs through a relay of its own and reads the log after that relay has
# stopped. The attempt whose two replies have the armed length is judged; otherwise the first reply length is armed
# next. With no such attempt the checks are not made and the test ends as INCOMPLETE, or as failed when a check failed.
function damage_checks {
    local length="$1" attempt name first second count
    local -a replies
    for (( attempt = 1; attempt <= DAMAGE_ATTEMPTS; attempt++ )); do
        name="damage${attempt}"
        start_relay "${name}" --control "${OUTPUT}/control"
        printf "1 %s\n" "${length}" > "${OUTPUT}/control/damage-${LABEL}"
        first="$(get_through 1)"
        count="$(cat "${OUTPUT}/control/damage-${LABEL}")"
        second="$(get_through 1)"
        rm "${OUTPUT}/control/damage-${LABEL}"
        stop_relay
        mapfile -t replies < <(sed -n 's/.*"dir": "reply", "len": \([0-9]*\).*/\1/p' "${OUTPUT}/${name}.jsonl")
        printf "INFO relay-damage attempt=%d armed=%s replies=[%s]\n" "${attempt}" "${length}" "${replies[*]}"
        if [[ "${replies[*]}" == "${length} ${length}" ]]; then
            check "relay-damage-no-value" "${first}" "none"
            check "relay-damage-count" "${count}" "0 ${length}"
            check "relay-damage-value-after" "${second}" "value"
            check "relay-damage-log" "$(lines_with "${name}" '"damaged": true')" "1"
            return 0
        fi
        length="${replies[0]:-${length}}"
    done
    INCOMPLETE=1
}

function relay_checks {
    local length
    start_relay plain
    check "relay-plain-value" "$(get_through 1)" "value"
    stop_relay
    check "relay-plain-log" "$(lines_with plain '"dir": "request"') $(lines_with plain '"dir": "reply"')" "1 1"
    check "relay-plain-no-switch" "$(lines_with plain 'dropped\|delayed\|damaged')" "0"
    length="$(sed -n 's/.*"dir": "reply", "len": \([0-9]*\).*/\1/p' "${OUTPUT}/plain.jsonl")"

    mkdir "${OUTPUT}/control"
    start_relay drop --control "${OUTPUT}/control"
    : > "${OUTPUT}/control/drop-${LABEL}"
    check "relay-drop-no-value" "$(get_through 1)" "none"
    rm "${OUTPUT}/control/drop-${LABEL}"
    check "relay-drop-value-after" "$(get_through 1)" "value"
    stop_relay
    check "relay-drop-log" "$(lines_with drop '"dropped": true') $(lines_with drop '"dir": "reply"')" "1 1"

    start_relay delay --control "${OUTPUT}/control"
    printf "%s\n" "${DELAY_SECONDS}" > "${OUTPUT}/control/delay-${LABEL}"
    local began ended
    began="$(date +%s.%N)"
    check "relay-delay-value" "$(get_through 2)" "value"
    ended="$(date +%s.%N)"
    rm "${OUTPUT}/control/delay-${LABEL}"
    stop_relay
    check "relay-delay-time" "$(perl -e 'print $ARGV[1] - $ARGV[0] >= $ARGV[2] ? "late" : "at once"' \
        "${began}" "${ended}" "${DELAY_SECONDS}")" "late"
    check "relay-delay-log" "$(lines_with delay "\"delayed\": ${DELAY_SECONDS}")" "1"

    damage_checks "${length}"

    # The control directory of the environment, without the option.
    UDP_RELAY_CONTROL="${OUTPUT}/control" start_relay environment
    : > "${OUTPUT}/control/drop-${LABEL}"
    check "relay-environment-no-value" "$(get_through 1)" "none"
    rm "${OUTPUT}/control/drop-${LABEL}"
    stop_relay
    check "relay-environment-log" "$(lines_with environment '"dropped": true')" "1"
}

# Writes a run directory with known times. Unit U1 is cut from 10 s to 20 s after the base; unit V1 answers.
# U1:A shows an alarm line before its first value, and V1:A an alarm message before the cut, outside the window.
function write_run {
    local run="${OUTPUT}/run" second
    mkdir "${run}"
    printf "%s ioc started\n" "$(date -u -d "@${BASE}" +%FT%T.000000Z)" > "${run}/events.log"
    {
        printf "U1:A <undefined> (%s) 0 UDF INVALID\n" "$(at 0.5)"
        printf "V1:A %s (%s) 7\n" "$(at 0.75)" "$(at 0.75)"
        printf "U1:A %s (%s) 5\n" "$(at 1.25)" "$(at 1.25)"
        printf "U1:B %s (%s) 6\n" "$(at 1)" "$(at 1)"
        printf "U1:A %s (%s) 5 COMM INVALID\n" "$(at 11)" "$(at 11)"
        printf "U1:B %s (%s) 6 COMM INVALID\n" "$(at 11.1)" "$(at 11.1)"
        # V1:A shows no line after the replies at 13 s and 16 s, where its value did not change.
        for second in 10 11 12 14 15.2 17 18 19; do
            printf "V1:A %s (%s) %s\n" "$(at "${second}.011")" "$(at "${second}.011")" "${second%.*}"
        done
        printf "U1:A %s (%s) 8\n" "$(at 21.3)" "$(at 21.3)"
        printf "U1:B %s (%s) 9\n" "$(at 22.7)" "$(at 22.7)"
    } > "${run}/camonitor.log"
    printf "U1:A\nU1:B\nV1:A\n" > "${OUTPUT}/inputs.txt"
    # Two error lines; the echoed command and the comment hold the same words and are not counted.
    printf "\033[0mdbLoadRecords error.db\n# a failed comment\nsnmp3: no reply\nread failed\niocInit\n" \
        > "${run}/ioc.log"
    perl -e 'my ($base, $run) = @ARGV;
        sub line {
            my ($file, $t, $dir, $len, $id) = @_;
            my $latency = $dir eq "reply" ? ", \"latency_ms\": 10.000" : "";
            printf {$file} "{\"t\": %.6f, \"wall\": %.6f, \"dir\": \"%s\", \"len\": %d, \"msgid\": %d%s}\n",
                $t, $base + $t, $dir, $len, $id, $latency;
        }
        open(my $u, ">", "$run/relay-U1.jsonl") or die; my $id = 100;
        line($u, 10.4, "request", 90, ++$id); line($u, 10.5, "reply", 95, $id);
        line($u, $_, "request", 90, ++$id) for 12, 14, 21.0;
        line($u, 21.2, "reply", 95, $id); close $u;
        open(my $v, ">", "$run/relay-V1.jsonl") or die;
        for my $second (10, 11, 12, 13, 14, 15.2, 16, 17, 18, 19) {
            line($v, $second, "request", 100, ++$id); line($v, $second + 0.01, "reply", 110, $id);
            line($v, $second + 0.5, "request", 200, ++$id); line($v, $second + 0.52, "reply", 210, $id);
        }
        close $v;' "${BASE}" "${run}"
    printf 'U1:A, "longin", "snmp3"\nU1:B, "longin", "snmp3"\nV1:A, "longin", "snmp3"\n' > "${OUTPUT}/records.txt"
    {
        printf "U1:A.AMSG %s (%s) \nU1:B.AMSG %s (%s) \nV1:A.AMSG %s (%s) \n" "$(at 1)" "$(at 1)" "$(at 1)" "$(at 1)" \
            "$(at 1)" "$(at 1)"
        printf "V1:A.AMSG %s (%s) no reply COMM INVALID\n" "$(at 3)" "$(at 3)"
        printf "V1:A.AMSG %s (%s) \n" "$(at 4)" "$(at 4)"
        printf "U1:A.AMSG %s (%s) no reply COMM INVALID\n" "$(at 11)" "$(at 11)"
        printf "U1:B.AMSG %s (%s) no reply COMM INVALID\n" "$(at 11.1)" "$(at 11.1)"
        printf "U1:A.AMSG %s (%s) \nU1:B.AMSG %s (%s) \n" "$(at 21.3)" "$(at 21.3)" "$(at 22.7)" "$(at 22.7)"
    } > "${OUTPUT}/amsg.log"
}

function measure_checks {
    local run="${OUTPUT}/run" out="${OUTPUT}/measure" cut restore
    mkdir "${out}"
    cut="$(perl -e 'print $ARGV[0] + 10' "${BASE}")"
    restore="$(perl -e 'print $ARGV[0] + 20' "${BASE}")"

    perl "${TOOLS}/start_times.pl" --run-dir "${run}" --inputs "${OUTPUT}/inputs.txt" --unit U1:=U1 --unit V1:=V1 \
        > "${out}/start.json" 2> "${out}/start.err"
    check "start-exit" "$?" "0"
    check "start-unit-after-alarm" "$(field "${out}/start.json" units U1 all_valid_s)" "1.25"
    check "start-unit-other" "$(field "${out}/start.json" units V1 all_valid_s)" "0.75"
    check "start-counts" \
        "$(field "${out}/start.json" units U1 inputs) $(field "${out}/start.json" units U1 valid)" "2 2"
    check "start-error-lines" \
        "$(field "${out}/start.json" log error_lines) $(field "${out}/start.json" log lines)" "2 5"

    perl "${TOOLS}/return_times.pl" --run-dir "${run}" --relay U1 --cut "${cut}" --settle 2 --restore "${restore}" \
        --record U1:A --inputs "${OUTPUT}/inputs.txt" --prefix U1: > "${out}/return.json" 2> "${out}/return.err"
    check "return-exit" "$?" "0"
    check "return-first-reply" "$(field "${out}/return.json" first_reply_after_restore_s)" "1.2"
    check "return-record" "$(field "${out}/return.json" record_valid_after_restore_s) $(field "${out}/return.json" \
        record_valid_after_first_reply_s)" "1.3 0.1"
    check "return-all-inputs" "$(field "${out}/return.json" all_inputs_valid_after_first_reply_s) $(field \
        "${out}/return.json" inputs_valid)" "1.5 2"
    check "return-replies-in-cut" "$(field "${out}/return.json" replies_in_cut)" "0"

    perl "${TOOLS}/reply_intervals.pl" --run-dir "${run}" --relay V1 --record V1:A --start "${cut}" \
        --end "$(perl -e 'print $ARGV[0] + 19.5' "${BASE}")" > "${out}/replies.json" 2> "${out}/replies.err"
    check "replies-exit" "$?" "0"
    check "replies-request" "$(field "${out}/replies.json" request_length) $(field "${out}/replies.json" replies)" \
        "100 10"
    check "replies-lines" "$(field "${out}/replies.json" record_lines)" "8"
    check "replies-interval" "$(field "${out}/replies.json" interval_ms p50) $(field "${out}/replies.json" \
        interval_ms max)" "1000 1200"

    local common=(perl "${TOOLS}/link_check.pl" --records "${OUTPUT}/records.txt" --device-support snmp3
        --unit U1:=U1 --unit V1:=V1 --amsg-log "${OUTPUT}/amsg.log" --cut "${cut}" --restore "${restore}"
        --cut-unit U1 --settle 2 --back 5)
    "${common[@]}" > "${out}/link.json" 2> "${out}/link.err"
    local plain=$?
    "${common[@]}" --alarm-window "${cut},${restore}" > "${out}/link-window.json" 2> "${out}/link-window.err"
    check "window-same-exit" "$? ${plain}" "0 0"
    check "window-absent-without-option" "$(field "${out}/link.json" alarm_window)" "null"
    check "window-records" "$(field "${out}/link-window.json" alarm_window records_in_alarm)" '{"U1":2,"V1":0}'
    check "window-same-checks" "$(field "${out}/link-window.json" checks)" "$(field "${out}/link.json" checks)"
}

OUTPUT=""
PRODUCTS=""
TOOLS="${ROOT}/docs/snmp-performance/tools"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --output) OUTPUT="${2:-}"; shift 2 ;;
        --products) PRODUCTS="${2:-}"; shift 2 ;;
        --tools) TOOLS="${2:-}"; shift 2 ;;
        *) printf "usage: test_tools.bash --output NEW_DIRECTORY [--products DIRECTORY] [--tools DIRECTORY]\n" >&2
           exit 2 ;;
    esac
done
[[ -n "${OUTPUT}" ]] || die "--output is required"
if [[ -z "${PRODUCTS}" ]]; then
    PRODUCTS="$(printf "%s\n" "${ROOT}"/bin/*/snmp3NativeAgent)"
    PRODUCTS="${PRODUCTS%/snmp3NativeAgent}"
fi
[[ -x "${PRODUCTS}/snmp3NativeAgent" ]] || die "snmp3NativeAgent not found in ${PRODUCTS}"
command -v snmpget > /dev/null || die "snmpget of Net-SNMP is needed"
mkdir "${OUTPUT}" || die "cannot create ${OUTPUT}"
OUTPUT="$(cd "${OUTPUT}" && pwd)"

umask 077
COMMUNITY="$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')"
printf "rwcommunity %s 127.0.0.1 %s\n" "${COMMUNITY}" "${AGENT_VIEW}" > "${OUTPUT}/agent.conf"
AGENT_PORT="$(free_port)"
"${PRODUCTS}/snmp3NativeAgent" "${AGENT_PORT}" 4 "${OUTPUT}/agent.conf" > "${OUTPUT}/agent.stdout" \
    2> "${OUTPUT}/agent.stderr" &
CHILDREN+=($!)
for (( try = 0; try < READY_TRIES; try++ )); do
    grep -q '"event":"agent_ready"' "${OUTPUT}/agent.stdout" 2> /dev/null && break
    sleep "${READY_STEP}"
done
grep -q '"event":"agent_ready"' "${OUTPUT}/agent.stdout" || die "the fixture agent did not start"

relay_checks
write_run
measure_checks
verdict=PASS
[[ ${INCOMPLETE} -eq 0 ]] || verdict=INCOMPLETE
[[ ${FAILED} -eq 0 ]] || verdict=FAIL
printf "%s: %d passed, %d failed\n" "${verdict}" "${PASSED}" "${FAILED}"
[[ ${INCOMPLETE} -eq 0 ]] || printf "test_tools: no attempt of relay-damage had replies of the armed length\n" >&2
[[ ${FAILED} -eq 0 ]] || exit 1
[[ ${INCOMPLETE} -eq 0 ]] || exit 2
