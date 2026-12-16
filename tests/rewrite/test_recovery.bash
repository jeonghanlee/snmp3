#!/usr/bin/env bash
# Recovery cell: fixture agents are lost and returned while production IOCs keep running. This script starts and
# stops the processes and decides the instants; recovery.pl takes the samples and judges them afterwards.
# Every scenario has its own agents, IOCs and directory, and the scenarios run side by side.
# usage: test_recovery.bash --output NEW_DIRECTORY [--products DIRECTORY] [--only SCENARIO]
# RECOVERY_NO_SYSTEM_FIELD=1 leaves the system information field out of the configurations, for a product that
# does not know the field.
# exit status: 0 every check passed, 1 a check failed, 2 a scenario could not be judged (no results.json is written)

set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly HERE
ROOT="$(cd "${HERE}/../.." && pwd)"
readonly ROOT
readonly TOOL="${HERE}/recovery.pl"
readonly DATABASE="${HERE}/db/recovery.db"
readonly QUEUE_DATABASE="${HERE}/db/recovery-queue.db"
readonly QUEUE_SILENT_DEADLINE_MS=5000
readonly QUEUE_ANSWERING_DEADLINE_MS=50
readonly QUEUE_DELAY_MS=120
readonly UNSENT_SHORT_DEADLINE_MS=1
readonly UNSENT_LONG_DEADLINE_MS=11000
readonly UNSENT_SECONDS=75
readonly DISCOVERY_DEADLINE_MS=11000
readonly DISCOVERY_AWAY_SECONDS=120
readonly DELAY_PROXY="${HERE}/helpers/udp_delay.pl"
readonly AGENT_USER="fixtureUser"
readonly AGENT_VIEW=".1.3.6.1.4.1.53864"
readonly FIRST_ENGINE="8000000001020304"
readonly OTHER_ENGINE="80000000010a0b0c0d"
readonly SECOND_ENGINE="8000000001aabbccdd"
readonly READY_TRIES=1500
readonly PAUSE="0.01"
readonly STOP_TRIES=500
readonly UPTIME_SECONDS=205
readonly BACK_SECONDS=35
readonly AWAY_SAMPLES=3

declare -a CHILDREN=()
declare -A FIFO=()
declare -A IOC_PID=()

function stop_children {
    local pid tries
    for pid in "${CHILDREN[@]:-}"; do
        [[ -n "${pid}" ]] || continue
        kill -CONT "${pid}" 2>/dev/null
        kill -TERM "${pid}" 2>/dev/null || continue
        tries=0
        while kill -0 "${pid}" 2>/dev/null && [[ ${tries} -lt ${STOP_TRIES} ]]; do
            sleep "${PAUSE}"
            tries=$((tries + 1))
        done
        kill -KILL "${pid}" 2>/dev/null
        wait "${pid}" 2>/dev/null
    done
    CHILDREN=()
}

function wait_for_text {
    local file="$1" text="$2" pid="$3" tries=0
    while [[ ${tries} -lt ${READY_TRIES} ]]; do
        if [[ -s "${file}" ]] && grep -q -- "${text}" "${file}"; then
            return 0
        fi
        kill -0 "${pid}" 2>/dev/null || return 1
        sleep "${PAUSE}"
        tries=$((tries + 1))
    done
    return 1
}

# Writes three secret files and the agent configuration that uses them into a new directory; with "same" as the
# second argument the privacy secret is the authentication secret.
function new_secrets {
    local directory="$1" same="${2:-}" name community auth privacy
    mkdir "${directory}" || return 1
    for name in community auth privacy; do
        (umask 077 && od -An -N24 -tx1 /dev/urandom | tr -d ' \n' > "${directory}/${name}" &&
            printf "\n" >> "${directory}/${name}") || return 1
    done
    if [[ "${same}" == "same" ]]; then
        (umask 077 && cp "${directory}/auth" "${directory}/privacy") || return 1
    fi
    read -r community < "${directory}/community"
    read -r auth < "${directory}/auth"
    read -r privacy < "${directory}/privacy"
    (umask 077 && printf "%s\n" \
        "rwcommunity ${community} 127.0.0.1 ${AGENT_VIEW}" \
        "createUser ${AGENT_USER} SHA ${auth} AES ${privacy}" \
        "group nativeGroup usm ${AGENT_USER}" \
        "view nativeView included ${AGENT_VIEW}" \
        "access nativeGroup \"\" usm noauth prefix nativeView nativeView none" > "${directory}/agent.conf") || return 1
}

# Starts an agent and waits for its ready line. Arguments: output file stem, port, family, configuration, engine
# ID or an empty word, then NAME=VALUE environment words. Sets AGENT_PID.
function start_agent {
    local stem="$1" port="$2" family="$3" conf="$4" engine="$5"
    shift 5
    if [[ -n "${engine}" ]]; then
        env "$@" "${PRODUCTS}/snmp3NativeAgent" "${port}" "${family}" "${conf}" "${engine}" \
            > "${stem}.stdout" 2> "${stem}.stderr" &
    else
        env "$@" "${PRODUCTS}/snmp3NativeAgent" "${port}" "${family}" "${conf}" > "${stem}.stdout" 2> "${stem}.stderr" &
    fi
    AGENT_PID=$!
    CHILDREN+=("${AGENT_PID}")
    wait_for_text "${stem}.stdout" '"event":"agent_ready"' "${AGENT_PID}"
}

function stop_agent {
    local pid="$1" tries=0
    kill -TERM "${pid}" 2>/dev/null
    while kill -0 "${pid}" 2>/dev/null && [[ ${tries} -lt ${STOP_TRIES} ]]; do
        sleep "${PAUSE}"
        tries=$((tries + 1))
    done
    kill -0 "${pid}" 2>/dev/null && return 1
    wait "${pid}" 2>/dev/null
    return 0
}

# Starts a proxy of the loopback address of a family in front of an agent port that delays every response by
# QUEUE_DELAY_MS, and waits for its ready line. Arguments: output file stem, agent port, family. Sets PROXY_PORT.
function start_delay_proxy {
    local stem="$1" agent_port="$2" family="$3" pid
    perl "${DELAY_PROXY}" --family "${family}" --agent-port "${agent_port}" --delay-ms "${QUEUE_DELAY_MS}" \
        > "${stem}.stdout" 2> "${stem}.stderr" &
    pid=$!
    CHILDREN+=("${pid}")
    wait_for_text "${stem}.stdout" '"event":"delay_ready"' "${pid}" || return 1
    PROXY_PORT="$(sed -n 's/.*"event":"delay_ready","port":\([0-9]*\).*/\1/p' "${stem}.stdout" | head -n 1)"
    [[ -n "${PROXY_PORT}" ]]
}

# Starts one IOC of a scenario. Arguments: directory, configuration, then one binding prefix per endpoint (A, B),
# or for the queue database a prefix and a deadline in milliseconds joined by a colon (A:5000), or a record prefix,
# a binding prefix and a deadline (C:A:1).
function start_ioc {
    local directory="$1" config="$2" name handle binding
    shift 2
    {
        printf "%s\n" "on error break" "dbLoadDatabase(\"${ROOT}/dbd/snmp3Ioc.dbd\")" \
            "snmp3Ioc_registerRecordDeviceDriver(pdbbase)" "snmp3WorkerPath(\"${PRODUCTS}/snmp3Worker\")" \
            "snmp3Load(\"${config}\",\"${PRODUCTS}/snmp3NativeProbe\")"
        for name in "$@"; do
            if [[ "${name}" == *:*:*:periodic ]]; then
                binding="${name%:periodic}"
                binding="${binding#*:}"
                printf "%s\n" "dbLoadRecords(\"${QUEUE_DATABASE}\",\"P=${name%%:*}_,B=${binding%%:*},D=${binding#*:},SCAN=.5 second\")"
            elif [[ "${name}" == *:*:* ]]; then
                binding="${name#*:}"
                printf "%s\n" "dbLoadRecords(\"${QUEUE_DATABASE}\",\"P=${name%%:*}_,B=${binding%%:*},D=${name##*:}\")"
            elif [[ "${name}" == *:* ]]; then
                printf "%s\n" "dbLoadRecords(\"${QUEUE_DATABASE}\",\"P=${name%%:*}_,B=${name%%:*},D=${name#*:}\")"
            else
                printf "%s\n" "dbLoadRecords(\"${DATABASE}\",\"P=${name}_,B=${name}\")"
            fi
        done
        printf "%s\n" "iocInit"
    } > "${directory}/startup.cmd" || return 1
    mkfifo "${directory}/ioc.stdin" || return 1
    MIBS="" stdbuf -oL "${PRODUCTS}/snmp3Ioc" "${directory}/startup.cmd" \
        < "${directory}/ioc.stdin" > "${directory}/ioc.stdout" 2> "${directory}/ioc.stderr" &
    IOC_PID["${directory}"]=$!
    CHILDREN+=("$!")
    exec {handle}> "${directory}/ioc.stdin"
    FIFO["${directory}"]="${handle}"
    wait_for_text "${directory}/ioc.stderr" "iocRun: All initialization complete" "${IOC_PID["${directory}"]}" || return 1
    perl "${TOOL}" mark "${directory}" ready
}

# Makes the localized keys of the secrets of a directory for an engine ID with the key program of the products, in
# a new directory that also holds the profile fields the program prints.
function make_keys {
    local directory="$1" secrets="$2" engine="$3" program="${PRODUCTS}/snmp3LocalizedKey.pl"
    # A product directory of a sanitizer build holds no scripts; the key program then comes from its source.
    [[ -f "${program}" ]] || program="${ROOT}/snmp3App/tools/snmp3LocalizedKey.pl"
    mkdir -m 700 "${directory}" || return 1
    perl "${program}" --auth-algorithm SHA --auth-passphrase-file "${secrets}/auth" \
        --priv-algorithm AES --priv-passphrase-file "${secrets}/privacy" --engine-id "${engine}" \
        --output-directory "${directory}" > "${directory}/profile.json"
}

function sample {
    local directory="$1" phase="$2"
    shift 2
    perl "${TOOL}" sample "${directory}" "${directory}/ioc.stdin" "${directory}/ioc.stdout" "${phase}" "$@" \
        >> "${directory}/sample.stdout" 2>> "${directory}/sample.stderr"
}

function mark_all {
    local name="$1" directory
    shift
    for directory in "$@"; do
        perl "${TOOL}" mark "${directory}" "${name}" || return 1
    done
}

function sample_all {
    local phase="$1" targets="$2" directory
    shift 2
    for directory in "$@"; do
        # shellcheck disable=SC2086
        sample "${directory}" "${phase}" ${targets} || return 1
    done
}

# Takes samples of every IOC until the given number of seconds has passed since the call.
function sample_for {
    local seconds="$1" phase="$2" targets="$3" end
    shift 3
    end=$((SECONDS + seconds))
    while [[ ${SECONDS} -lt ${end} ]]; do
        sample_all "${phase}" "${targets}" "$@" || return 1
        sleep 1
    done
}

function finish_iocs {
    local directory handle tries
    for directory in "$@"; do
        handle="${FIFO["${directory}"]}"
        printf "exit\n" >&"${handle}"
        exec {handle}>&-
        tries=0
        while kill -0 "${IOC_PID["${directory}"]}" 2>/dev/null && [[ ${tries} -lt ${STOP_TRIES} ]]; do
            sleep "${PAUSE}"
            tries=$((tries + 1))
        done
    done
}

# Recovery scenarios: the engine ID of the returned agent is the one the IOCs used before.
function scenario_recover {
    local scenario="$1" base="${OUTPUT}/$1" port ioc iocs directory agent
    local -a directories=()
    new_secrets "${base}/secrets" || return 2
    port="$(perl "${TOOL}" port)" || return 2
    if [[ "${scenario}" != "late" ]]; then
        start_agent "${base}/agent-1" "${port}" 4 "${base}/secrets/agent.conf" "" || return 2
        agent="${AGENT_PID}"
    fi
    iocs="$(perl "${TOOL}" iocs "${scenario}")" || return 2
    for ioc in ${iocs}; do
        directory="${base}/${ioc}"
        mkdir "${directory}" || return 2
        perl "${TOOL}" config "${ioc}" 0 "${directory}/configuration.json" "${base}/secrets" "${port}" || return 2
        start_ioc "${directory}" "${directory}/configuration.json" A || return 2
        directories+=("${directory}")
    done
    if [[ "${scenario}" == "late" ]]; then
        mark_all lost "${directories[@]}" || return 2
        sample_for 15 away "A_" "${directories[@]}" || return 2
        start_agent "${base}/agent-1" "${port}" 4 "${base}/secrets/agent.conf" "" || return 2
        mark_all returned "${directories[@]}" || return 2
    else
        sample_all before "A_" "${directories[@]}" || return 2
        case "${scenario}" in
            boots|same) SECONDS=0; sample_for "${UPTIME_SECONDS}" before "A_" "${directories[@]}" || return 2 ;;
        esac
        if [[ "${scenario}" == "pause" ]]; then
            kill -STOP "${agent}" || return 2
        else
            stop_agent "${agent}" || return 2
        fi
        mark_all lost "${directories[@]}" || return 2
        sample_for 12 away "A_" "${directories[@]}" || return 2
        case "${scenario}" in
            pause) kill -CONT "${agent}" || return 2 ;;
            boots) start_agent "${base}/agent-2" "${port}" 4 "${base}/secrets/agent.conf" "" \
                       SNMP3_FIXTURE_ENGINE_BOOTS=2 || return 2 ;;
            same)  start_agent "${base}/agent-2" "${port}" 4 "${base}/secrets/agent.conf" "" \
                       SNMP3_FIXTURE_ENGINE_BOOTS=1 || return 2 ;;
        esac
        mark_all returned "${directories[@]}" || return 2
    fi
    sample_for "${BACK_SECONDS}" back "A_" "${directories[@]}" || return 2
    finish_iocs "${directories[@]}"
    : > "${base}/complete"
}

# State scenarios: the returned agent has another engine ID and other values; "unverified" also other secrets;
# "keyed" opens with localized keys made for the engine ID of the first agent.
function scenario_state {
    local scenario="$1" base="${OUTPUT}/$1" port directory system=1 secrets ioc=v3d source
    [[ "${RECOVERY_NO_SYSTEM_FIELD:-0}" == "1" ]] && system=0
    new_secrets "${base}/secrets" || return 2
    source="${base}/secrets"
    if [[ "${scenario}" == "keyed" ]]; then
        make_keys "${base}/keys" "${base}/secrets" "${FIRST_ENGINE}" || return 2
        ioc=v3k
        source="${base}/keys"
    fi
    port="$(perl "${TOOL}" port)" || return 2
    start_agent "${base}/agent-1" "${port}" 4 "${base}/secrets/agent.conf" "" || return 2
    directory="${base}/${ioc}"
    mkdir "${directory}" || return 2
    perl "${TOOL}" config "${ioc}" "${system}" "${directory}/configuration.json" "${source}" "${port}" || return 2
    start_ioc "${directory}" "${directory}/configuration.json" A || return 2
    sample "${directory}" before "A_=5" || return 2
    sample "${directory}" before "A_" || return 2
    stop_agent "${AGENT_PID}" || return 2
    perl "${TOOL}" mark "${directory}" lost || return 2
    sample "${directory}" away "A_" || return 2
    secrets="${base}/secrets"
    if [[ "${scenario}" == "unverified" ]]; then
        new_secrets "${base}/secrets-2" || return 2
        secrets="${base}/secrets-2"
    fi
    start_agent "${base}/agent-2" "${port}" 4 "${secrets}/agent.conf" "${OTHER_ENGINE}" SNMP3_FIXTURE_INTEGER=77 || return 2
    perl "${TOOL}" mark "${directory}" returned || return 2
    sample_for "${BACK_SECONDS}" back "A_" "${directory}" || return 2
    sample "${directory}" back "A_=9" || return 2
    sample_for 30 back "A_" "${directory}" || return 2
    finish_iocs "${directory}"
    : > "${base}/complete"
}

# Two addresses: the unit of the first address returns with another engine ID while the second keeps answering.
function scenario_two {
    local base="${OUTPUT}/two" port_a port_b directory system=1 first
    [[ "${RECOVERY_NO_SYSTEM_FIELD:-0}" == "1" ]] && system=0
    new_secrets "${base}/secrets" || return 2
    port_a="$(perl "${TOOL}" port)" || return 2
    port_b="$(perl "${TOOL}" port)" || return 2
    start_agent "${base}/agent-1" "${port_a}" 4 "${base}/secrets/agent.conf" "" || return 2
    first="${AGENT_PID}"
    start_agent "${base}/agent-B" "${port_b}" 6 "${base}/secrets/agent.conf" "${SECOND_ENGINE}" || return 2
    directory="${base}/v3d"
    mkdir "${directory}" || return 2
    perl "${TOOL}" config v3d "${system}" "${directory}/configuration.json" "${base}/secrets" "${port_a}" "${port_b}" ||
        return 2
    start_ioc "${directory}" "${directory}/configuration.json" A B || return 2
    sample "${directory}" before "A_=5" "B_=5" || return 2
    sample "${directory}" before "A_" "B_" || return 2
    stop_agent "${first}" || return 2
    perl "${TOOL}" mark "${directory}" lost || return 2
    sample "${directory}" away "A_" "B_" || return 2
    start_agent "${base}/agent-2" "${port_a}" 4 "${base}/secrets/agent.conf" "${OTHER_ENGINE}" SNMP3_FIXTURE_INTEGER=77 ||
        return 2
    perl "${TOOL}" mark "${directory}" returned || return 2
    grep -c '"event":"agent_handler","mode":3,' "${base}/agent-B.stdout" > "${base}/agent-B.commits-at-return"
    sample_for "${BACK_SECONDS}" back "A_ B_" "${directory}" || return 2
    sample "${directory}" back "A_" "B_=6" || return 2
    sample "${directory}" back "A_" "B_" || return 2
    finish_iocs "${directory}"
    : > "${base}/complete"
}

# Queue scenario: the requests of the 24 inputs of endpoint A queue on its address while its agent is stopped, and
# the 24 inputs of endpoint B, on a second agent that keeps answering, reach their short deadline before the send.
# The 24 inputs with the prefix C use the bindings of endpoint A with the short deadline, so that after the return
# a request of A that reaches its deadline before the send shows whether the endpoint is silent no more.
# Each agent answers through a proxy that delays every response by QUEUE_DELAY_MS, below the timeout of the profile,
# so that a request waits for its answer while the short deadline of the requests queued behind it passes: these
# end before their send without any of them being active, and the worker of the address is not contained.
function scenario_queue {
    local base="${OUTPUT}/queue" port_a port_b ioc iocs directory agent
    local -a directories=()
    new_secrets "${base}/secrets" || return 2
    port_a="$(perl "${TOOL}" port)" || return 2
    port_b="$(perl "${TOOL}" port)" || return 2
    start_agent "${base}/agent-1" "${port_a}" 4 "${base}/secrets/agent.conf" "" || return 2
    agent="${AGENT_PID}"
    start_agent "${base}/agent-B" "${port_b}" 6 "${base}/secrets/agent.conf" "${SECOND_ENGINE}" || return 2
    start_delay_proxy "${base}/proxy-A" "${port_a}" 4 || return 2
    port_a="${PROXY_PORT}"
    start_delay_proxy "${base}/proxy-B" "${port_b}" 6 || return 2
    port_b="${PROXY_PORT}"
    iocs="$(perl "${TOOL}" iocs queue)" || return 2
    for ioc in ${iocs}; do
        directory="${base}/${ioc}"
        mkdir "${directory}" || return 2
        perl "${TOOL}" config "${ioc}" 0 "${directory}/configuration.json" "${base}/secrets" "${port_a}" "${port_b}" ||
            return 2
        start_ioc "${directory}" "${directory}/configuration.json" "A:${QUEUE_SILENT_DEADLINE_MS}" \
            "B:${QUEUE_ANSWERING_DEADLINE_MS}" "C:A:${QUEUE_ANSWERING_DEADLINE_MS}" || return 2
        directories+=("${directory}")
    done
    sample_all before "A_:queue B_:queue C_:queue" "${directories[@]}" || return 2
    kill -STOP "${agent}" || return 2
    mark_all lost "${directories[@]}" || return 2
    sample_for 12 away "A_:queue B_:queue C_:queue" "${directories[@]}" || return 2
    kill -CONT "${agent}" || return 2
    mark_all returned "${directories[@]}" || return 2
    sample_for "${BACK_SECONDS}" back "A_:queue B_:queue C_:queue" "${directories[@]}" || return 2
    finish_iocs "${directories[@]}"
    : > "${base}/complete"
}

# Unsent scenario: on one address, the 24 inputs S process every 0.5 s with a deadline of 1 ms, so that a deadline
# can pass between the dispatch of a batch and its send to the worker, and the 24 inputs L share the queue with a
# deadline of 11000 ms. The agent keeps answering; the inputs L are read in every sample.
function scenario_unsent {
    local base="${OUTPUT}/unsent" port directory
    new_secrets "${base}/secrets" || return 2
    port="$(perl "${TOOL}" port)" || return 2
    start_agent "${base}/agent-1" "${port}" 4 "${base}/secrets/agent.conf" "" || return 2
    directory="${base}/v2c"
    mkdir "${directory}" || return 2
    perl "${TOOL}" config v2c 0 "${directory}/configuration.json" "${base}/secrets" "${port}" || return 2
    start_ioc "${directory}" "${directory}/configuration.json" "S:A:${UNSENT_SHORT_DEADLINE_MS}:periodic" \
        "L:A:${UNSENT_LONG_DEADLINE_MS}" || return 2
    sample_for "${UNSENT_SECONDS}" run "S_:queue L_:queue" "${directory}" || return 2
    finish_iocs "${directory}"
    : > "${base}/complete"
}

# Discovery scenario: a session of localized keys with the timeout and retry of the units loses its agent for
# DISCOVERY_AWAY_SECONDS. A worker that is started again asks the unit for its engine ID before it opens the session;
# the address keeps its worker only when that wait ends within the deadline of the requests the worker holds.
function scenario_discovery {
    local base="${OUTPUT}/discovery" port directory agent
    new_secrets "${base}/secrets" || return 2
    make_keys "${base}/keys" "${base}/secrets" "${FIRST_ENGINE}" || return 2
    port="$(perl "${TOOL}" port)" || return 2
    start_agent "${base}/agent-1" "${port}" 4 "${base}/secrets/agent.conf" "" || return 2
    agent="${AGENT_PID}"
    directory="${base}/v3k-unit"
    mkdir "${directory}" || return 2
    perl "${TOOL}" config v3k-unit 0 "${directory}/configuration.json" "${base}/keys" "${port}" || return 2
    start_ioc "${directory}" "${directory}/configuration.json" "A:${DISCOVERY_DEADLINE_MS}" || return 2
    sample_for 10 before "A_:queue" "${directory}" || return 2
    kill -STOP "${agent}" || return 2
    perl "${TOOL}" mark "${directory}" lost || return 2
    sample_for "${DISCOVERY_AWAY_SECONDS}" away "A_:queue" "${directory}" || return 2
    kill -CONT "${agent}" || return 2
    perl "${TOOL}" mark "${directory}" returned || return 2
    sample_for 30 back "A_:queue" "${directory}" || return 2
    finish_iocs "${directory}"
    : > "${base}/complete"
}

# Access scenarios of localized keys against one agent that stays: "keyed-one" keys of one passphrase for both
# secrets, "keyed-wrong" keys of other passphrases, and "keyed-engine" keys made for another engine ID.
function scenario_access {
    local scenario="$1" base="${OUTPUT}/$1" port directory system=1 same="" secrets engine="${FIRST_ENGINE}"
    [[ "${RECOVERY_NO_SYSTEM_FIELD:-0}" == "1" ]] && system=0
    [[ "${scenario}" == "keyed-one" ]] && same=same
    new_secrets "${base}/secrets" "${same}" || return 2
    secrets="${base}/secrets"
    if [[ "${scenario}" == "keyed-wrong" ]]; then
        new_secrets "${base}/secrets-2" || return 2
        secrets="${base}/secrets-2"
    fi
    [[ "${scenario}" == "keyed-engine" ]] && engine="${OTHER_ENGINE}"
    make_keys "${base}/keys" "${secrets}" "${engine}" || return 2
    port="$(perl "${TOOL}" port)" || return 2
    start_agent "${base}/agent-1" "${port}" 4 "${base}/secrets/agent.conf" "" || return 2
    directory="${base}/v3k"
    mkdir "${directory}" || return 2
    perl "${TOOL}" config v3k "${system}" "${directory}/configuration.json" "${base}/keys" "${port}" || return 2
    start_ioc "${directory}" "${directory}/configuration.json" A || return 2
    sample "${directory}" before "A_=5" || return 2
    sample_for 5 before "A_" "${directory}" || return 2
    finish_iocs "${directory}"
    : > "${base}/complete"
}

function run_scenario {
    local scenario="$1" status=0
    mkdir "${OUTPUT}/${scenario}" || return 2
    trap stop_children EXIT
    case "${scenario}" in
        pause|late|boots|same) scenario_recover "${scenario}" || status=$? ;;
        changed|unverified|keyed) scenario_state "${scenario}" || status=$? ;;
        keyed-one|keyed-wrong|keyed-engine) scenario_access "${scenario}" || status=$? ;;
        two) scenario_two || status=$? ;;
        queue) scenario_queue || status=$? ;;
        unsent) scenario_unsent || status=$? ;;
        discovery) scenario_discovery || status=$? ;;
        *) status=2 ;;
    esac
    stop_children
    return "${status}"
}

function main {
    local scenario scenarios only=""
    local -a jobs=()
    OUTPUT=""
    PRODUCTS=""
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --output) OUTPUT="${2:-}"; shift 2 ;;
            --products) PRODUCTS="${2:-}"; shift 2 ;;
            --only) only="${2:-}"; shift 2 ;;
            *) printf "usage: test_recovery.bash --output NEW_DIRECTORY [--products DIRECTORY] [--only SCENARIO]\n" >&2
               exit 2 ;;
        esac
    done
    [[ -n "${OUTPUT}" ]] || { printf "test_recovery: --output is required\n" >&2; exit 2; }
    if [[ -z "${PRODUCTS}" ]]; then
        PRODUCTS="$(printf "%s\n" "${ROOT}"/bin/*/snmp3Ioc)"
        PRODUCTS="${PRODUCTS%/snmp3Ioc}"
    fi
    [[ -x "${PRODUCTS}/snmp3Ioc" && -x "${PRODUCTS}/snmp3NativeAgent" ]] ||
        { printf "test_recovery: products not found in %s\n" "${PRODUCTS}" >&2; exit 2; }
    mkdir -m 700 "${OUTPUT}" || { printf "test_recovery: cannot create %s\n" "${OUTPUT}" >&2; exit 2; }
    OUTPUT="$(cd "${OUTPUT}" && pwd)"
    scenarios="$(perl "${TOOL}" scenarios)" || exit 2
    [[ -z "${only}" ]] || scenarios="${only}"
    for scenario in ${scenarios}; do
        (run_scenario "${scenario}") > "${OUTPUT}/${scenario}.stdout" 2> "${OUTPUT}/${scenario}.stderr" &
        jobs+=("$!")
    done
    wait "${jobs[@]}"
    # A run of one scenario judges that scenario alone.
    # shellcheck disable=SC2086
    perl "${TOOL}" judge "${OUTPUT}" ${only}
    exit $?
}

main "$@"
