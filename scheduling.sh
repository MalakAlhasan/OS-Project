#!/bin/bash
# shellcheck disable=SC2154,SC2034
# =====================================================================
# scheduling.sh - CPU simulation engine
# ---------------------------------------------------------------------
# Inputs (globals from input.sh):
#   N, PID[], AT[], BT[], PRIO[]
#
# Uses from priority.sh:
#   pick_process <time>  -> sets SELECTED to the chosen process index,
#                           or -1 when no process is ready (CPU idle)
#
# Outputs (globals for the other modules):
#   CT[]  GANTT_PID[]  GANTT_START[]  GANTT_END[]  SEQUENCE[]
# =====================================================================

REM=()   # remaining burst time of each process

# Adds one time unit (t -> t+1) to the Gantt chart.
# Merges it with the previous segment if it is the same process.
_add_segment() {
    local name=$1 t=$2
    local last=$(( ${#GANTT_PID[@]} - 1 ))

    if (( last >= 0 )) && [[ "${GANTT_PID[last]}" == "$name" ]] && (( GANTT_END[last] == t )); then
        GANTT_END[last]=$(( t + 1 ))
    else
        GANTT_PID+=("$name")
        GANTT_START+=("$t")
        GANTT_END+=("$(( t + 1 ))")
    fi
}

run_scheduling() {
    local i t=0 finished=0 cur

    REM=(); CT=(); GANTT_PID=(); GANTT_START=(); GANTT_END=(); SEQUENCE=()

    for (( i = 0; i < N; i++ )); do
        REM[i]=${BT[i]}
        CT[i]=0
    done

    # Each loop iteration simulates one time unit
    while (( finished < N )); do
        pick_process "$t"
        cur=$SELECTED

        if (( cur == -1 )); then
            _add_segment "IDLE" "$t"
        else
            _add_segment "${PID[cur]}" "$t"
            REM[cur]=$(( REM[cur] - 1 ))
            if (( REM[cur] == 0 )); then
                CT[cur]=$(( t + 1 ))
                finished=$(( finished + 1 ))
            fi
        fi

        t=$(( t + 1 ))
    done

    # Order in which processes were served (IDLE excluded)
    for (( i = 0; i < ${#GANTT_PID[@]}; i++ )); do
        [[ "${GANTT_PID[i]}" != "IDLE" ]] && SEQUENCE+=("${GANTT_PID[i]}")
    done
}
