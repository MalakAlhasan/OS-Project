#!/bin/bash
# shellcheck disable=SC2154
# =====================================================================
# gantt_chart.sh - displays the order of execution
# ---------------------------------------------------------------------
# Needs:     SEQUENCE[], GANTT_PID[], GANTT_START[], GANTT_END[]
#            (all produced by scheduling.sh)
# Provides:  print_sequence, print_gantt
# =====================================================================

GANTT_MAX_COLS=70      # wrap the chart after this many characters
GANTT_MAX_CELL=8       # widest a single segment is drawn

# The sequence of served processes: P3 -> P2 -> P1
# (a process appears again if it was preempted and resumed later)
print_sequence() {
    local i out=""
    for (( i = 0; i < ${#SEQUENCE[@]}; i++ )); do
        (( i > 0 )) && out+=" -> "
        out+="${SEQUENCE[i]}"
    done
    echo "Sequence of served processes: $out"
}

# prints one row of the chart: $1 = bar line, $2 = time line, $3 = last time
_gantt_flush() {
    printf '%s|\n%s%s\n' "$1" "$2" "$3"
}

# Example:
# |  P3  |   P2   |    P1    | IDLE |
# 0      2        5          10     12
print_gantt() {
    local i label start end dur w lpad rpad cell
    local bar="" times="" used=0 last_end=0

    echo "Gantt Chart:"
    for (( i = 0; i < ${#GANTT_PID[@]}; i++ )); do
        label=${GANTT_PID[i]}
        start=${GANTT_START[i]}
        end=${GANTT_END[i]}
        dur=$(( end - start ))

        w=$dur
        (( w > GANTT_MAX_CELL )) && w=$GANTT_MAX_CELL
        (( w < ${#label} + 2 )) && w=$(( ${#label} + 2 ))
        (( w < ${#start} + 1 )) && w=$(( ${#start} + 1 ))

        # start a new row if this segment does not fit
        if (( used > 0 && used + w + 1 > GANTT_MAX_COLS )); then
            _gantt_flush "$bar" "$times" "$last_end"
            echo
            bar=""; times=""; used=0
        fi

        lpad=$(( (w - ${#label}) / 2 ))
        rpad=$(( w - ${#label} - lpad ))
        printf -v cell '|%*s%s%*s' "$lpad" "" "$label" "$rpad" ""
        bar+=$cell
        printf -v cell '%-*s' $(( w + 1 )) "$start"
        times+=$cell

        used=$(( used + w + 1 ))
        last_end=$end
    done
    _gantt_flush "$bar" "$times" "$last_end"
}
