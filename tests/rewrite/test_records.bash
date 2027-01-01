#!/usr/bin/env bash
# Record cell: runs the record test program (snmp3RecordTest, with the actual DSET, the callback path, the worker and the native
# library) against a fixture agent on a loopback port, and records.pl judges what they produced. The cases baseline, shutdown,
# queued-shutdown, edges, accounting, near-deadline, deadline-queue, queued-simm, delayed-simm, retirement-flow, stop-inflight, stop-downstream, alarms, stop-enqueue-failed, policy, live-detach, stop-queued, rebuild, rebuild-maximum, rebuild-drained, rebuild-abandoned, wake-loop and repeat-detach are moved
# so far; the other cases of the former harness test_records.py still run there. The cell starts the fixture agents and the fault proxies of the case,
# writes the configuration, runs the program (through retired_hold.py when the case holds the Retired send of the worker), stops the
# proxies and the agents and judges.
# usage: test_records.bash --output NEW_DIRECTORY [--products DIRECTORY] [--sanitizers] [--case CASE]
# exit status: 0 every check passed, 1 a check failed, 2 the cell could not be judged (a case that is not moved is refused)

set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
readonly HERE
ROOT="$(cd "${HERE}/../.." && pwd -P)"
readonly ROOT
readonly JUDGE="${HERE}/records.pl"
readonly ARCH="linux-x86_64"
readonly AGENT_USER="fixtureUser"
readonly AGENT_NAME="agent-ipv4-1"
readonly AGENT6_NAME="agent-ipv6-2"
readonly READY_SECONDS=5
readonly STOP_SECONDS=8
readonly PROCESS_SECONDS=30
readonly -a CASES=(baseline shutdown queued-shutdown edges accounting near-deadline deadline-queue queued-simm delayed-simm retirement-flow
    stop-inflight stop-downstream alarms stop-enqueue-failed policy live-detach stop-queued rebuild rebuild-maximum rebuild-drained rebuild-abandoned wake-loop repeat-detach reply-time)
readonly -a PROXY_SPECS_DROP=("record-response-drop drop-all")
readonly -a PROXY_SPECS_TIME=("record-response-drop drop-all" "record-response-pass pass" "record-response-delay delay 1000" "record-response-sub-delay delay 1000"
    "record-response-sub-drop drop-all" "record-response-extra extra")
readonly -a PROXY_SPECS_ACCOUNTING=("active-response-delay delay 750" "active-response-drop drop-all")
readonly ACCOUNTING_WINDOWS=7
readonly -a PROXY_SPECS_NEAR=("near-response-delay delay 300")
readonly NEAR_DELAY_MS=300
readonly -a NEAR_MARGINS_MS=(14 16 18 20 22)
readonly NEAR_REPEATS=2
readonly -a PROXY_SPECS_DEADLINE=("queue-response-drop drop-all")
readonly DEADLINE_SAMPLES=3
readonly DEADLINE_SAMPLE_BUDGET_MS=1000
readonly QUEUE_PROCESS_SECONDS=180
readonly STOP_BUDGET_MS=300
readonly WAKE_PROCESS_SECONDS=60
readonly WAKE_CALLBACK_QUEUE=512
readonly -a SIMM_MODES=(normal deadline)
readonly -a SIMM_KINDS=(Ao Longout Int64out Stringout Lso)
readonly -a RETIREMENT_MODES=(normal deadline)
readonly -a RETIREMENT_KINDS=(Ai Longin Int64in Stringin Lsi Waveform)

OUTPUT=""
PRODUCTS="${ROOT}/bin/${ARCH}"
SANITIZERS=0
declare -A AGENT_PIDS=()
declare -a AGENT_NAMES=()
declare -a ENV_RUN=()
declare -a PROXY_NAMES=()
declare -a PROXY_PIDS=()

function die {
    printf "test_records: %s\n" "$1" >&2
    stop_proxies
    stop_agents
    exit 2
}

# Writes a secret file of 48 hexadecimal characters that only the owner can read.
function new_secret {
    local path="$1"
    (umask 077 && od -An -N24 -tx1 /dev/urandom | tr -d ' \n' > "${path}" && printf "\n" >> "${path}") ||
        die "cannot write a secret file"
}

# Ends the agents with SIGTERM, the last started first, waits for each and keeps its exit status and whether it had to be killed in
# OUTPUT/NAME.stop.
function stop_agents {
    local index name pid status forced started alive
    for ((index = ${#AGENT_NAMES[@]} - 1; index >= 0; index--)); do
        name="${AGENT_NAMES[${index}]}"
        pid="${AGENT_PIDS[${name}]}"
        status=0
        forced=0
        kill -TERM "${pid}" 2> /dev/null
        started=${SECONDS}
        while [[ $((SECONDS - started)) -lt ${STOP_SECONDS} ]]; do
            alive="$(ps -o stat= -p "${pid}" 2> /dev/null)"
            [[ -n "${alive}" && "${alive}" != Z* ]] || break
            sleep 0.01
        done
        alive="$(ps -o stat= -p "${pid}" 2> /dev/null)"
        if [[ -n "${alive}" && "${alive}" != Z* ]]; then
            kill -KILL "${pid}" 2> /dev/null
            forced=1
        fi
        wait "${pid}" 2> /dev/null || status=$?
        printf "%s\t%s\n" "${status}" "${forced}" > "${OUTPUT}/${name}.stop"
    done
    AGENT_NAMES=()
    AGENT_PIDS=()
}

# Starts a fixture agent of the address family FAMILY (4 or 6) under the name NAME (by default the first agent of the family 4) and
# waits until it says that it is ready. Returns 0 when it is ready.
# usage: start_agent [NAME FAMILY]
function start_agent {
    local name="${1:-${AGENT_NAME}}" family="${2:-4}" port community auth privacy started pid
    port="$(perl "${JUDGE}" port "${family}")" || die "no free UDP port"
    new_secret "${OUTPUT}/${name}-community"
    new_secret "${OUTPUT}/${name}-auth"
    new_secret "${OUTPUT}/${name}-privacy"
    read -r community < "${OUTPUT}/${name}-community"
    read -r auth < "${OUTPUT}/${name}-auth"
    read -r privacy < "${OUTPUT}/${name}-privacy"
    (umask 077 && printf "%s\n" \
        "com2sec nativeComV4 127.0.0.1 ${community}" \
        "com2sec6 nativeComV6 ::1 ${community}" \
        "group nativeCommunityGroup v1 nativeComV4" \
        "group nativeCommunityGroup v2c nativeComV4" \
        "group nativeCommunityGroup v1 nativeComV6" \
        "group nativeCommunityGroup v2c nativeComV6" \
        "access nativeCommunityGroup \"\" any noauth exact nativeView nativeView none" \
        "createUser ${AGENT_USER} SHA ${auth} AES ${privacy}" \
        "group nativeGroup usm ${AGENT_USER}" \
        "view nativeView included .1.3.6.1.4.1.53864" \
        "view nativeView included .1.3.6.1.6.3.10.2.1.4" \
        "access nativeGroup \"\" usm noauth prefix nativeView nativeView none" \
        "createUser independentFixtureUser SHA ${auth} AES ${privacy}" \
        "group nativeGroup usm independentFixtureUser" > "${OUTPUT}/${name}.conf") || die "cannot write the agent configuration"
    "${ENV_RUN[@]}" "${PRODUCTS}/snmp3NativeAgent" "${port}" "${family}" "${OUTPUT}/${name}.conf" \
        > "${OUTPUT}/${name}.stdout" 2> "${OUTPUT}/${name}.stderr" &
    pid=$!
    AGENT_PIDS[${name}]="${pid}"
    AGENT_NAMES+=("${name}")
    printf "%s\n" "${port}" > "${OUTPUT}/${name}.port"
    printf "0\n" > "${OUTPUT}/${name}.ready"
    started=${SECONDS}
    while [[ $((SECONDS - started)) -lt ${READY_SECONDS} ]] && kill -0 "${pid}" 2> /dev/null; do
        if grep -q '"event":"agent_ready"' "${OUTPUT}/${name}.stdout" 2> /dev/null; then
            printf "1\n" > "${OUTPUT}/${name}.ready"
            perl "${JUDGE}" sockets "${pid}" "${port}" "${OUTPUT}/${name}.sockets.json" ||
                die "cannot read the sockets of the agent"
            return 0
        fi
        sleep 0.01
    done
    return 1
}

# Ends the fault proxies, the last started first, each with SIGTERM, and keeps the exit status and whether it had to be killed in
# OUTPUT/NAME.stop and a receipt in OUTPUT/NAME.receipt.json.
function stop_proxies {
    local index name pid status forced started alive
    for ((index = ${#PROXY_PIDS[@]} - 1; index >= 0; index--)); do
        name="${PROXY_NAMES[${index}]}"
        pid="${PROXY_PIDS[${index}]}"
        status=0
        forced=0
        kill -TERM "${pid}" 2> /dev/null
        started=${SECONDS}
        while [[ $((SECONDS - started)) -lt ${STOP_SECONDS} ]]; do
            alive="$(ps -o stat= -p "${pid}" 2> /dev/null)"
            [[ -n "${alive}" && "${alive}" != Z* ]] || break
            sleep 0.01
        done
        alive="$(ps -o stat= -p "${pid}" 2> /dev/null)"
        if [[ -n "${alive}" && "${alive}" != Z* ]]; then
            kill -KILL "${pid}" 2> /dev/null
            forced=1
        fi
        wait "${pid}" 2> /dev/null || status=$?
        printf "%s\t%s\n" "${status}" "${forced}" > "${OUTPUT}/${name}.stop"
        printf '{"pid": %s, "returncode": %s, "forced_cleanup": %s}\n' "${pid}" "${status}" "$([[ ${forced} -eq 1 ]] && printf true || printf false)" \
            > "${OUTPUT}/${name}.receipt.json"
    done
    PROXY_PIDS=()
    PROXY_NAMES=()
}

# Starts one fault proxy of the loopback address in front of the agent and waits until it announces its port. Returns 0 when it is ready.
# The mode controlled reads the response mode that the program writes to OUTPUT/response-mode.txt.
# usage: start_proxy NAME MODE [DELAY_MS [FAMILY [AGENT]]]
function start_proxy {
    local name="$1" mode="$2" delay="${3:-}" family="${4:-4}" agent="${5:-${AGENT_NAME}}" agent_port started port
    local -a extra=() control=()
    agent_port="$(< "${OUTPUT}/${agent}.port")"
    [[ -z "${delay}" ]] || extra=(--delay-ms "${delay}")
    [[ "${mode}" != controlled ]] || control=("SNMP3_RECORD_FAULT_CONTROL=${OUTPUT}/response-mode.txt")
    "${ENV_RUN[@]}" "${control[@]}" python3 "${ROOT}/tests/rewrite/helpers/udp_fault.py" --family "${family}" --agent-port "${agent_port}" \
        --mode "${mode}" "${extra[@]}" > "${OUTPUT}/${name}.stdout" 2> "${OUTPUT}/${name}.stderr" &
    PROXY_NAMES+=("${name}")
    PROXY_PIDS+=($!)
    printf "0\n" > "${OUTPUT}/${name}.ready"
    started=${SECONDS}
    while [[ $((SECONDS - started)) -lt ${READY_SECONDS} ]] && kill -0 "${PROXY_PIDS[-1]}" 2> /dev/null; do
        if port="$(perl "${JUDGE}" faultport "${OUTPUT}/${name}.stdout")"; then
            printf "%s\n" "${port}" > "${OUTPUT}/${name}.port"
            printf "1\n" > "${OUTPUT}/${name}.ready"
            return 0
        fi
        sleep 0.01
    done
    return 1
}

# Starts the fault proxies that the case needs. Returns 1 when one of them is not ready.
function start_proxies {
    local case="$1" spec
    local -a specs=()
    if [[ "${case}" == retirement-flow ]]; then
        # The controlled proxy in front of the first agent carries the source requests; the second agent, of the family 6, and
        # the proxy in front of it carry the independent address that proves progress while the source is held.
        printf "pass\n" > "${OUTPUT}/response-mode.txt"
        start_proxy retirement-response controlled "" 4 "${AGENT_NAME}" || return 1
        start_agent "${AGENT6_NAME}" 6 || return 1
        start_proxy retirement-progress pass "" 6 "${AGENT6_NAME}" || return 1
        return 0
    fi
    case "${case}" in
        accounting | queued-simm | delayed-simm) specs=("${PROXY_SPECS_ACCOUNTING[@]}") ;;
        near-deadline) specs=("${PROXY_SPECS_NEAR[@]}") ;;
        reply-time) specs=("${PROXY_SPECS_TIME[@]}") ;;
        deadline-queue | stop-queued | rebuild | rebuild-maximum) specs=("${PROXY_SPECS_DEADLINE[@]}") ;;
        alarms | stop-inflight | stop-downstream | stop-enqueue-failed | policy | live-detach | wake-loop | repeat-detach) specs=("${PROXY_SPECS_DROP[@]}") ;;
    esac
    for spec in "${specs[@]}"; do
        # shellcheck disable=SC2086
        start_proxy ${spec} || return 1
    done
    return 0
}

# Runs the record test program once under retired_hold.py, which holds the Retired sends of its worker, and returns its exit status.
# Output goes to OUTPUT/TAG.stdout and OUTPUT/TAG.stderr, the receipt of the hold to OUTPUT/TAG.retired.json. The entry runs without the
# loader trace, so that only the program adds libraries to TAG.stderr; env executes the program in the same process, so the worker is
# still a child of the process that the entry traces for. 124 is the status of a program that the entry had to kill.
# usage: run_held TAG MARKER WINDOWS SECONDS CASE [NAME=VALUE...]
function run_held {
    local tag="$1" marker="$2" windows="$3" seconds="$4" case="$5"
    shift 5
    python3 "${ROOT}/tests/rewrite/helpers/retired_hold.py" --marker "${marker}" --worker "${PRODUCTS}/snmp3Worker" \
        --windows "${windows}" --receipt "${OUTPUT}/${tag}.retired.json" --timeout "${seconds}" -- \
        "${ENV_RUN[@]}" "$@" "SNMP3_RETIRED_HOLD=${marker}" \
        "${PRODUCTS}/snmp3RecordTest" "${OUTPUT}/records.json" "${PRODUCTS}/snmp3NativeProbe" "${PRODUCTS}/snmp3Worker" \
        "${ROOT}/dbd/snmp3RecordTest.dbd" "${ROOT}/tests/rewrite/db/records.db" "${ROOT}/tests/rewrite/db/record-output.db" \
        "${OUTPUT}/workers.stderr" "${case}" < /dev/null > "${OUTPUT}/${tag}.stdout" 2> "${OUTPUT}/${tag}.stderr"
}

# Keeps the exit status of the execution TAG and whether the bound had to end it (124 or 137) in OUTPUT/TAG.rc.
function write_rc {
    local tag="$1" status="$2"
    if [[ ${status} -eq 124 || ${status} -eq 137 ]]; then
        printf "%s\t1\n" "${status}" > "${OUTPUT}/${tag}.rc"
    else
        printf "%s\t0\n" "${status}" > "${OUTPUT}/${tag}.rc"
    fi
}

# Runs the record test program of the case once and keeps its status. The case accounting holds the Retired sends of the worker.
function run_program {
    local case="$1" status=0
    local -a command=("${PRODUCTS}/snmp3RecordTest" "${OUTPUT}/records.json" "${PRODUCTS}/snmp3NativeProbe" "${PRODUCTS}/snmp3Worker"
        "${ROOT}/dbd/snmp3RecordTest.dbd" "${ROOT}/tests/rewrite/db/records.db" "${ROOT}/tests/rewrite/db/record-output.db"
        "${OUTPUT}/workers.stderr" "${case}")
    if [[ "${case}" == accounting ]]; then
        run_held records "${OUTPUT}/hold-accounting" "${ACCOUNTING_WINDOWS}" "${PROCESS_SECONDS}" "${case}" \
            "SNMP3_RECORD_DELAY_TRACE=${OUTPUT}/active-response-delay.stdout" || status=$?
    elif [[ "${case}" == reply-time ]]; then
        timeout -s KILL "${PROCESS_SECONDS}" "${ENV_RUN[@]}" "SNMP3_TIME_COMMANDS=${OUTPUT}/record-time.cmd" \
            "SNMP3_TIME_DROP_TRACE=${OUTPUT}/record-response-drop.stdout" \
            "SNMP3_TIME_DELAY_TRACE=${OUTPUT}/record-response-delay.stdout" \
            "${command[@]}" < /dev/null > "${OUTPUT}/records.stdout" 2> "${OUTPUT}/records.stderr" || status=$?
    elif [[ "${case}" == delayed-simm ]]; then
        timeout -s KILL "${PROCESS_SECONDS}" "${ENV_RUN[@]}" "SNMP3_RECORD_DELAY_TRACE=${OUTPUT}/active-response-delay.stdout" \
            "${command[@]}" < /dev/null > "${OUTPUT}/records.stdout" 2> "${OUTPUT}/records.stderr" || status=$?
    else
        timeout -s KILL "${PROCESS_SECONDS}" "${ENV_RUN[@]}" "${command[@]}" \
            < /dev/null > "${OUTPUT}/records.stdout" 2> "${OUTPUT}/records.stderr" || status=$?
    fi
    write_rc records "${status}"
}

# The case near-deadline: one execution of the program for each margin and each repeat, each with the budget of the delay of the
# proxy plus the margin and with one held Retired send.
function run_near {
    local repeat margin tag status
    for ((repeat = 1; repeat <= NEAR_REPEATS; repeat++)); do
        for margin in "${NEAR_MARGINS_MS[@]}"; do
            tag="records-near-${margin}ms-${repeat}"
            status=0
            run_held "${tag}" "${OUTPUT}/hold-near-${margin}ms-${repeat}" 1 "${QUEUE_PROCESS_SECONDS}" near-deadline \
                "SNMP3_RECORD_DELAY_TRACE=${OUTPUT}/near-response-delay.stdout" "SNMP3_RECORD_QUEUE_BINDING=NearFloatWrite" \
                "SNMP3_RECORD_BUDGET_MS=$((NEAR_DELAY_MS + margin))" || status=$?
            write_rc "${tag}" "${status}"
        done
    done
}

# The number of lines that the fault proxy queue-response-drop has written so far.
function queue_proxy_lines {
    local path="${OUTPUT}/queue-response-drop.stdout" lines=0
    [[ ! -f "${path}" ]] || lines="$(wc -l < "${path}")"
    printf "%s\n" "${lines}"
}

# One execution of the program for the case deadline-queue, with the record budget BUDGET (ms) and the trial name TRIAL, and with one
# held Retired send. The lines of the fault proxy before and after it go to OUTPUT/TAG.proxy-lines, so that the judge counts the SET
# requests that the proxy traced during it.
# usage: run_queue_trial TAG TRIAL BUDGET
function run_queue_trial {
    local tag="$1" trial="$2" budget="$3" before after status=0
    before="$(queue_proxy_lines)"
    run_held "${tag}" "${OUTPUT}/hold-${tag#records-}" 1 "${QUEUE_PROCESS_SECONDS}" deadline-queue \
        "SNMP3_RECORD_DELAY_TRACE=${OUTPUT}/queue-response-drop.stdout" "SNMP3_RECORD_QUEUE_BINDING=QueueFloatWrite" \
        "SNMP3_RECORD_BUDGET_MS=${budget}" "SNMP3_RECORD_TRIAL=${trial}" || status=$?
    write_rc "${tag}" "${status}"
    after="$(queue_proxy_lines)"
    printf "%s %s\n" "${before}" "${after}" > "${OUTPUT}/${tag}.proxy-lines"
}

# The case deadline-queue: three executions that sample the relaunch of the worker after its containment, then one with a budget below
# and one with a budget above the interval that they measured. The judge computes the two budgets from the output of the samples.
function run_deadline {
    local sample below above
    for ((sample = 1; sample <= DEADLINE_SAMPLES; sample++)); do
        run_queue_trial "records-sample-${sample}" "sample-${sample}" "${DEADLINE_SAMPLE_BUDGET_MS}"
    done
    read -r below above < <(perl "${JUDGE}" budgets "${OUTPUT}") || die "cannot read the budgets of the trials"
    run_queue_trial records-below below "${below}"
    run_queue_trial records-above above "${above}"
}

# The cases stop-queued, rebuild and rebuild-maximum: one execution of the program without a held Retired send. The lines of the fault proxy before and after it
# go to OUTPUT/records.proxy-lines, so that the judge counts the SET requests that the proxy traced during it.
# usage: run_stop_queued CASE
function run_stop_queued {
    local case="$1" before after status=0
    local -a command=("${PRODUCTS}/snmp3RecordTest" "${OUTPUT}/records.json" "${PRODUCTS}/snmp3NativeProbe" "${PRODUCTS}/snmp3Worker"
        "${ROOT}/dbd/snmp3RecordTest.dbd" "${ROOT}/tests/rewrite/db/records.db" "${ROOT}/tests/rewrite/db/record-output.db"
        "${OUTPUT}/workers.stderr" "${case}")
    before="$(queue_proxy_lines)"
    timeout -s KILL "${QUEUE_PROCESS_SECONDS}" "${ENV_RUN[@]}" "SNMP3_RECORD_DELAY_TRACE=${OUTPUT}/queue-response-drop.stdout" \
        "SNMP3_RECORD_QUEUE_BINDING=QueueFloatWrite" "SNMP3_RECORD_BUDGET_MS=${STOP_BUDGET_MS}" "${command[@]}" \
        < /dev/null > "${OUTPUT}/records.stdout" 2> "${OUTPUT}/records.stderr" || status=$?
    write_rc records "${status}"
    after="$(queue_proxy_lines)"
    printf "%s %s\n" "${before}" "${after}" > "${OUTPUT}/records.proxy-lines"
}

# The case wake-loop: one execution of the program with the database that the judge wrote with the configuration and with a callback
# queue that holds the completions of all its records.
function run_wake {
    local case="$1" status=0
    command -v gdb > /dev/null || die "the case ${case} needs gdb"
    local -a command=("${PRODUCTS}/snmp3RecordTest" "${OUTPUT}/records.json" "${PRODUCTS}/snmp3NativeProbe" "${PRODUCTS}/snmp3Worker"
        "${ROOT}/dbd/snmp3RecordTest.dbd" "${ROOT}/tests/rewrite/db/records.db" "${ROOT}/tests/rewrite/db/record-output.db"
        "${OUTPUT}/workers.stderr" "${case}")
    timeout -s KILL "${WAKE_PROCESS_SECONDS}" "${ENV_RUN[@]}" "SNMP3_WAKE_DB=${OUTPUT}/record-wake.db" \
        "SNMP3_CALLBACK_QUEUE=${WAKE_CALLBACK_QUEUE}" "${command[@]}" \
        < /dev/null > "${OUTPUT}/records.stdout" 2> "${OUTPUT}/records.stderr" || status=$?
    write_rc records "${status}"
    run_loop_order "${case}"
}

# A second execution of the program of the case wake-loop with gdb attached, which records the order in which the
# servicing thread calls Requests::service() and waits. The timing of the first execution stays without a debugger.
# The program runs in the foreground, as in the first execution; attach_loop_order runs beside it. The record of gdb
# goes to OUTPUT/loop-order.gdb; an execution without events leaves the check that reads it failed.
function run_loop_order {
    local case="$1" attacher directory="${OUTPUT}/loop-order"
    mkdir -m 700 "${directory}" || die "cannot create ${directory}"
    attach_loop_order "${directory}" &
    attacher=$!
    timeout -s KILL "${WAKE_PROCESS_SECONDS}" "${ENV_RUN[@]}" "SNMP3_WAKE_DB=${OUTPUT}/record-wake.db" \
        "SNMP3_CALLBACK_QUEUE=${WAKE_CALLBACK_QUEUE}" "${PRODUCTS}/snmp3RecordTest" "${OUTPUT}/records.json" \
        "${PRODUCTS}/snmp3NativeProbe" "${PRODUCTS}/snmp3Worker" "${ROOT}/dbd/snmp3RecordTest.dbd" \
        "${ROOT}/tests/rewrite/db/records.db" "${ROOT}/tests/rewrite/db/record-output.db" "${directory}/workers.stderr" \
        "${case}" < /dev/null > "${directory}/records.stdout" 2> "${directory}/records.stderr"
    wait "${attacher}"
}

# Attaches gdb to the program that writes into DIRECTORY, after its worker has written its first line: an attach during
# the startup of the runtime would hold the preflight of the worker past its bound.
# usage: attach_loop_order DIRECTORY
function attach_loop_order {
    local directory="$1" try program=""
    for ((try = 0; try < 600; try++)); do
        [[ ! -s "${directory}/workers.stderr" ]] || program="$(pgrep -n -f "snmp3RecordTest .*${directory}/workers[.]stderr")"
        [[ -z "${program}" ]] || break
        sleep 0.05
    done
    [[ -n "${program}" ]] || return 0
    timeout -s KILL "${WAKE_PROCESS_SECONDS}" gdb -nx -q -batch -p "${program}" \
        -x "${ROOT}/tests/rewrite/helpers/loop_order.gdb" < /dev/null > "${OUTPUT}/loop-order.gdb" 2>&1
}

# The case queued-simm: one execution of the program for each mode and each output record kind. A normal execution holds one Retired
# send and the delayed fault proxy traces its SET requests; a deadline execution holds none and the dropping fault proxy traces them.
function run_simm {
    local mode kind tag status trace
    local -a command
    for mode in "${SIMM_MODES[@]}"; do
        for kind in "${SIMM_KINDS[@]}"; do
            tag="records-${mode}-${kind}"
            status=0
            trace="active-response-drop"
            [[ "${mode}" != normal ]] || trace="active-response-delay"
            if [[ "${mode}" == normal ]]; then
                run_held "${tag}" "${OUTPUT}/hold-${kind}" 1 "${PROCESS_SECONDS}" queued-simm "SNMP3_SIMM_MODE=${mode}" \
                    "SNMP3_SIMM_KIND=${kind}" "SNMP3_RECORD_DELAY_TRACE=${OUTPUT}/${trace}.stdout" || status=$?
            else
                command=("${PRODUCTS}/snmp3RecordTest" "${OUTPUT}/records.json" "${PRODUCTS}/snmp3NativeProbe" "${PRODUCTS}/snmp3Worker"
                    "${ROOT}/dbd/snmp3RecordTest.dbd" "${ROOT}/tests/rewrite/db/records.db" "${ROOT}/tests/rewrite/db/record-output.db"
                    "${OUTPUT}/workers.stderr" queued-simm)
                timeout -s KILL "${PROCESS_SECONDS}" "${ENV_RUN[@]}" "SNMP3_SIMM_MODE=${mode}" "SNMP3_SIMM_KIND=${kind}" \
                    "SNMP3_RECORD_DELAY_TRACE=${OUTPUT}/${trace}.stdout" "${command[@]}" \
                    < /dev/null > "${OUTPUT}/${tag}.stdout" 2> "${OUTPUT}/${tag}.stderr" || status=$?
            fi
            write_rc "${tag}" "${status}"
        done
    done
}

# The case retirement-flow: one execution of the program for each mode and each input record kind. A normal execution holds one Retired
# send; both kinds trace the requests of the controlled proxy in OUTPUT/retirement-response.stdout.
function run_retirement {
    local mode kind tag status
    local -a command environment
    for mode in "${RETIREMENT_MODES[@]}"; do
        for kind in "${RETIREMENT_KINDS[@]}"; do
            tag="records-${mode}-${kind}"
            status=0
            environment=("SNMP3_RETIREMENT_MODE=${mode}" "SNMP3_RETIREMENT_KIND=${kind}"
                "SNMP3_RECORD_FAULT_CONTROL=${OUTPUT}/response-mode.txt" "SNMP3_RECORD_DELAY_TRACE=${OUTPUT}/retirement-response.stdout")
            if [[ "${mode}" == normal ]]; then
                run_held "${tag}" "${OUTPUT}/hold-${kind}" 1 "${PROCESS_SECONDS}" retirement-flow "${environment[@]}" || status=$?
            else
                command=("${PRODUCTS}/snmp3RecordTest" "${OUTPUT}/records.json" "${PRODUCTS}/snmp3NativeProbe" "${PRODUCTS}/snmp3Worker"
                    "${ROOT}/dbd/snmp3RecordTest.dbd" "${ROOT}/tests/rewrite/db/records.db" "${ROOT}/tests/rewrite/db/record-output.db"
                    "${OUTPUT}/workers.stderr" retirement-flow)
                timeout -s KILL "${PROCESS_SECONDS}" "${ENV_RUN[@]}" "${environment[@]}" "${command[@]}" \
                    < /dev/null > "${OUTPUT}/${tag}.stdout" 2> "${OUTPUT}/${tag}.stderr" || status=$?
            fi
            write_rc "${tag}" "${status}"
        done
    done
}

# The cases that run the program in more than one mode: one execution of the program for each mode, with the mode in the variable
# VARIABLE and the files of the execution under records-MODE.
# usage: run_modes CASE VARIABLE MODE...
function run_modes {
    local case="$1" variable="$2" mode status
    local -a command
    shift 2
    for mode in "$@"; do
        status=0
        command=("${PRODUCTS}/snmp3RecordTest" "${OUTPUT}/records.json" "${PRODUCTS}/snmp3NativeProbe" "${PRODUCTS}/snmp3Worker"
            "${ROOT}/dbd/snmp3RecordTest.dbd" "${ROOT}/tests/rewrite/db/records.db" "${ROOT}/tests/rewrite/db/record-output.db"
            "${OUTPUT}/workers.stderr" "${case}")
        timeout -s KILL "${PROCESS_SECONDS}" "${ENV_RUN[@]}" "${variable}=${mode}" "${command[@]}" \
            < /dev/null > "${OUTPUT}/records-${mode}.stdout" 2> "${OUTPUT}/records-${mode}.stderr" || status=$?
        write_rc "records-${mode}" "${status}"
    done
}

# Runs one case. Sets the status that the judge returns in CASE_STATUS.
function run_case {
    local case="$1" port aborted=0
    printf "%s\n" "${PRODUCTS}" > "${OUTPUT}/products.txt"
    if start_agent && start_proxies "${case}"; then
        port="$(< "${OUTPUT}/${AGENT_NAME}.port")"
        perl "${JUDGE}" config "${OUTPUT}" "${port}" "${case}" || die "cannot write the configuration"
        case "${case}" in
            near-deadline) run_near ;;
            deadline-queue) run_deadline ;;
            queued-simm) run_simm ;;
            retirement-flow) run_retirement ;;
            stop-downstream) run_modes "${case}" SNMP3_RECORD_RELEASE stop shutdown ;;
            stop-enqueue-failed) run_modes "${case}" SNMP3_RECORD_RELEASE within late after ;;
            wake-loop) run_wake "${case}" ;;
            stop-queued | rebuild | rebuild-maximum) run_stop_queued "${case}" ;;
            live-detach) run_modes "${case}" SNMP3_RECORD_PHASE live drain ;;
            *) run_program "${case}" ;;
        esac
    else
        aborted=1
    fi
    [[ ${aborted} -eq 0 ]] || : > "${OUTPUT}/aborted"
    stop_proxies
    stop_agents
    CASE_STATUS=0
    perl "${JUDGE}" judge "${OUTPUT}" "${case}" || CASE_STATUS=$?
}

function main {
    local output="" selected=baseline case any=0
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --output) output="${2:-}"; shift 2 ;;
            --products) PRODUCTS="$(cd "${2:-}" 2> /dev/null && pwd -P)" || die "--products must name a directory"; shift 2 ;;
            --sanitizers) SANITIZERS=1; shift ;;
            --case) selected="${2:-}"; shift 2 ;;
            *) die "usage: test_records.bash --output NEW_DIRECTORY [--products DIRECTORY] [--sanitizers] [--case CASE]" ;;
        esac
    done
    [[ -n "${output}" ]] || die "--output is required"
    [[ ! -e "${output}" ]] || die "--output must be a new directory"
    for case in "${CASES[@]}"; do
        [[ "${case}" != "${selected}" ]] || any=1
    done
    [[ ${any} -eq 1 ]] || die "case ${selected} is not moved to this cell; test_records.py runs it"
    mkdir -m 700 "${output}" || die "cannot create ${output}"
    OUTPUT="$(cd "${output}" && pwd -P)"
    for case in snmp3RecordTest snmp3Worker snmp3NativeAgent snmp3NativeProbe; do
        [[ -x "${PRODUCTS}/${case}" ]] || die "product ${case} not found in ${PRODUCTS}"
    done
    cd "${ROOT}" || die "cannot enter the checkout"
    ENV_RUN=(env -u LD_PRELOAD -u LD_AUDIT -u LD_DEBUG_OUTPUT -u LD_LIBRARY_PATH MIBS= LD_DEBUG=libs)
    if [[ ${SANITIZERS} -eq 1 ]]; then
        ENV_RUN+=(ASAN_OPTIONS=detect_leaks=0:abort_on_error=1 UBSAN_OPTIONS=halt_on_error=1:print_stacktrace=1)
    fi
    run_case "${selected}"
    [[ ${CASE_STATUS} -le 1 ]] || die "the judge could not read the observations of ${selected}"
    exit "${CASE_STATUS}"
}

main "$@"
