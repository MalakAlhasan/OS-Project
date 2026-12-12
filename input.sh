#!/bin/bash
# shellcheck disable=SC2034
# =====================================================================
# input.sh - read and validate the processes entered by the user
# ---------------------------------------------------------------------
# Provides:
#   read_input           asks the user for the processes
#   print_input_summary  prints the processes that were entered
#
# Fills these global arrays/variables (used by every other module):
#   N        number of processes
#   PID[]    process ids        AT[]   arrival times
#   BT[]     burst times        PRIO[] priorities
# =====================================================================

MAX_VALUE_DIGITS=5     # AT / BT / priority can have at most 5 digits

# whole number >= 0 (digits only, at most MAX_VALUE_DIGITS digits)
is_non_negative_int() {
    [[ $1 =~ ^[0-9]+$ ]] && (( ${#1} <= MAX_VALUE_DIGITS ))
}

# whole number > 0
is_positive_int() {
    is_non_negative_int "$1" && (( 10#$1 > 0 ))
}

# 1-8 letters/digits/_/-  ("IDLE" is reserved for the Gantt chart)
is_valid_pid() {
    [[ $1 =~ ^[A-Za-z0-9_-]{1,8}$ ]] && [[ ${1^^} != "IDLE" ]]
}

# is this id already used by a previous process?
pid_exists() {
    local x
    for x in "${PID[@]}"; do
        [[ $x == "$1" ]] && return 0
    done
    return 1
}

# reads one line into ANSWER (trimmed, Windows \r removed)
_ask() {
    printf '%s' "$1"
    if ! IFS= read -r ANSWER; then
        printf '\nError: unexpected end of input.\n' >&2
        exit 1
    fi
    ANSWER=${ANSWER//$'\r'/}
    ANSWER="${ANSWER#"${ANSWER%%[![:space:]]*}"}"
    ANSWER="${ANSWER%"${ANSWER##*[![:space:]]}"}"
}

read_input() {
    local i
    N=0; PID=(); AT=(); BT=(); PRIO=()

    while true; do
        _ask "Enter the number of processes: "
        if is_positive_int "$ANSWER"; then
            N=$(( 10#$ANSWER ))
            break
        fi
        echo "  Invalid input: enter a whole number greater than 0."
    done

    for (( i = 0; i < N; i++ )); do
        echo
        echo "--- Process $(( i + 1 )) of $N ---"

        while true; do
            _ask "  Process ID (1-8 letters/digits, e.g. P1): "
            if ! is_valid_pid "$ANSWER"; then
                echo "  Invalid ID: use 1-8 letters, digits, _ or - (and not IDLE)."
            elif pid_exists "$ANSWER"; then
                echo "  This ID is already used. Enter a different one."
            else
                PID[i]=$ANSWER
                break
            fi
        done

        while true; do
            _ask "  Arrival Time (0 or more): "
            if is_non_negative_int "$ANSWER"; then
                AT[i]=$(( 10#$ANSWER )); break
            fi
            echo "  Invalid input: enter a whole number >= 0 (max $MAX_VALUE_DIGITS digits)."
        done

        while true; do
            _ask "  Burst Time (greater than 0): "
            if is_positive_int "$ANSWER"; then
                BT[i]=$(( 10#$ANSWER )); break
            fi
            echo "  Invalid input: enter a whole number > 0 (max $MAX_VALUE_DIGITS digits)."
        done

        while true; do
            _ask "  Priority (0 or more): "
            if is_non_negative_int "$ANSWER"; then
                PRIO[i]=$(( 10#$ANSWER )); break
            fi
            echo "  Invalid input: enter a whole number >= 0 (max $MAX_VALUE_DIGITS digits)."
        done
    done
}

print_input_summary() {
    local i
    echo
    echo "Processes entered:"
    printf '%-8s %4s %4s %9s\n' "PID" "AT" "BT" "Priority"
    printf '%-8s %4s %4s %9s\n' "--------" "----" "----" "---------"
    for (( i = 0; i < N; i++ )); do
        printf '%-8s %4d %4d %9d\n' "${PID[i]}" "${AT[i]}" "${BT[i]}" "${PRIO[i]}"
    done
}
