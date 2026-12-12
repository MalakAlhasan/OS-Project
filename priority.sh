#!/bin/bash

# 0 = smaller number means higher priority (1 is the highest)
# 1 = bigger number means higher priority
HIGHER_NUMBER_IS_BETTER=0

DONE=()          # DONE[i]=1 when process i has finished
SELECTED=-1      # result: index of chosen process, or -1
NEXT_ARRIVAL=-1  # result: earliest arrival of an unfinished process

# Pick the next process at the given time.
# Rule 1: best priority. Tie: smallest BT (SJF). Tie: earliest AT.
priority_select_next() {
    local now=$1 i key_i key_s
    SELECTED=-1

    for ((i=0; i<${#PID[@]}; i++)); do
        [[ "${DONE[i]}" == "1" ]] && continue   # already finished
        (( AT[i] > now )) && continue           # not arrived yet

        if (( SELECTED == -1 )); then
            SELECTED=$i
            continue
        fi

        key_i=$(( HIGHER_NUMBER_IS_BETTER == 1 ? -PRIORITY[i] : PRIORITY[i] ))
        key_s=$(( HIGHER_NUMBER_IS_BETTER == 1 ? -PRIORITY[SELECTED] : PRIORITY[SELECTED] ))

        if (( key_i < key_s )); then
            SELECTED=$i
        elif (( key_i == key_s )); then
            if (( BT[i] < BT[SELECTED] )); then
                SELECTED=$i
            elif (( BT[i] == BT[SELECTED] && AT[i] < AT[SELECTED] )); then
                SELECTED=$i
            fi
        fi
    done
}

# Used when the CPU is idle: when does the next process arrive?
priority_next_arrival() {
    local i
    NEXT_ARRIVAL=-1
    for ((i=0; i<${#PID[@]}; i++)); do
        [[ "${DONE[i]}" == "1" ]] && continue
        if (( NEXT_ARRIVAL == -1 || AT[i] < NEXT_ARRIVAL )); then
            NEXT_ARRIVAL=${AT[i]}
        fi
    done
}

# Quick test when run directly
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    PID=(P1 P2 P3 P4)
    AT=(0 0 0 20)
    BT=(5 3 4 2)
    PRIORITY=(2 1 1 3)

    t=0
    left=${#PID[@]}
    while (( left > 0 )); do
        priority_select_next $t
        if (( SELECTED == -1 )); then
            priority_next_arrival
            echo "t=$t: CPU idle until $NEXT_ARRIVAL"
            t=$NEXT_ARRIVAL
        else
            echo "t=$t: run ${PID[SELECTED]}"
            t=$(( t + BT[SELECTED] ))
            DONE[SELECTED]=1
            left=$(( left - 1 ))
        fi
    done
fi
