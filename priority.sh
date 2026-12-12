#!/bin/bash
# shellcheck disable=SC2034,SC2154
# =====================================================================
# priority.sh - decides which process runs next
# ---------------------------------------------------------------------
# Rule 1: the process with the higher priority is selected.
# Rule 2: if priorities are equal -> SRTF (Shortest Remaining Time First,
#         preemptive): the one with the smaller remaining time wins.
#         If the remaining time is also equal, the one that arrived
#         first wins (then the one entered first).
# Only processes that already arrived (AT <= time) and are not finished
# (REM > 0) are candidates. If nobody is ready, the CPU stays idle.
#
# Provides:  pick_process <time>   -> sets SELECTED (index, or -1 = idle)
# Needs:     N, AT[], PRIO[], REM[]   (REM[] is maintained by scheduling.sh)
# =====================================================================

# 1 -> a SMALLER priority number means HIGHER priority (1 is the best)
# 0 -> a BIGGER  priority number means HIGHER priority
LOWER_IS_HIGHER=1

if (( LOWER_IS_HIGHER )); then
    PRIORITY_RULE_TEXT="smaller priority number = higher priority"
else
    PRIORITY_RULE_TEXT="bigger priority number = higher priority"
fi

# true if process $1 has a strictly higher priority than process $2
_has_higher_priority() {
    if (( LOWER_IS_HIGHER )); then
        (( PRIO[$1] < PRIO[$2] ))
    else
        (( PRIO[$1] > PRIO[$2] ))
    fi
}

# SRTF tie-break: true if process $1 beats process $2 (equal priorities)
_wins_tiebreak() {
    (( REM[$1] < REM[$2] )) && return 0
    (( REM[$1] == REM[$2] && AT[$1] < AT[$2] )) && return 0
    return 1
}

pick_process() {
    local t=$1 i best=-1

    for (( i = 0; i < N; i++ )); do
        # skip processes that have not arrived yet or are finished
        (( AT[i] <= t && REM[i] > 0 )) || continue

        if (( best == -1 )); then
            best=$i
        elif _has_higher_priority "$i" "$best"; then
            best=$i
        elif (( PRIO[i] == PRIO[best] )) && _wins_tiebreak "$i" "$best"; then
            best=$i
        fi
    done

    SELECTED=$best
}
