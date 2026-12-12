#!/bin/bash
# shellcheck disable=SC2154
# =====================================================================
# test.sh - runs the 3 required scenarios and checks the results
# Run:  bash test.sh
# Every scenario prints the full report, then compares the real result
# with the expected result (calculated by hand).
# Tie-break used in all scenarios: SRTF. Lower priority number = higher.
# =====================================================================

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=main.sh
source "$DIR/main.sh"          # loads all modules (main() does not run)

PASSED=0
FAILED=0

check() {   # check <description> <expected> <actual>
    if [[ "$2" == "$3" ]]; then
        echo "  [PASS] $1"
        PASSED=$(( PASSED + 1 ))
    else
        echo "  [FAIL] $1"
        echo "         expected: $2"
        echo "         actual  : $3"
        FAILED=$(( FAILED + 1 ))
    fi
}

# set the global input arrays from space separated strings
load_case() {   # load_case "ids" "arrivals" "bursts" "priorities"
    read -ra PID  <<< "$1"
    read -ra AT   <<< "$2"
    read -ra BT   <<< "$3"
    read -ra PRIO <<< "$4"
    N=${#PID[@]}
}

# "0-2:P3 2-5:P2 ..."
gantt_as_text() {
    local i out=()
    for (( i = 0; i < ${#GANTT_PID[@]}; i++ )); do
        out+=("${GANTT_START[i]}-${GANTT_END[i]}:${GANTT_PID[i]}")
    done
    echo "${out[*]}"
}

# run_scenario <title> <expected gantt> <expected sequence> <CT> <TAT> <WT> <avg WT> <avg TAT>
run_scenario() {
    echo
    echo "#############################################################"
    echo "# $1"
    echo "#############################################################"
    print_input_summary
    run_scheduling
    calculate_metrics
    print_report
    echo
    echo "Checks:"
    check "Gantt chart"       "$2" "$(gantt_as_text)"
    check "Sequence"          "$3" "${SEQUENCE[*]}"
    check "Completion times"  "$4" "${CT[*]}"
    check "Turnaround times"  "$5" "${TAT[*]}"
    check "Waiting times"     "$6" "${WT[*]}"
    check "Average WT"        "$7" "$AVG_WT"
    check "Average TAT"       "$8" "$AVG_TAT"
}

# ---------------------------------------------------------------------
# Scenario 1: all processes arrive at time 0
# P2 and P3 have the SAME priority (1) -> SRTF: P3 (BT 2) goes before P2 (BT 3)
# ---------------------------------------------------------------------
load_case "P1 P2 P3 P4" "0 0 0 0" "5 3 2 4" "2 1 1 3"
run_scenario "Scenario 1: all processes arrive at time 0" \
    "0-2:P3 2-5:P2 5-10:P1 10-14:P4" "P3 P2 P1 P4" \
    "10 5 2 14" "10 5 2 14" "5 2 0 10" "4.25" "7.75"

# ---------------------------------------------------------------------
# Scenario 2: different arrival times (preemption + two ties)
# - P1 is preempted at time 1 by P2 (higher priority)
# - P3 vs P4 (equal priority AND equal remaining time) -> earlier arrival P3
# - P2 vs P5 (equal priority) -> SRTF: P2 (remaining 2) before P5 (4)
# ---------------------------------------------------------------------
load_case "P1 P2 P3 P4 P5" "0 1 2 3 3" "4 3 2 1 4" "3 2 1 1 2"
run_scenario "Scenario 2: different arrival times" \
    "0-1:P1 1-2:P2 2-4:P3 4-5:P4 5-7:P2 7-11:P5 11-14:P1" "P1 P2 P3 P4 P2 P5 P1" \
    "14 7 4 5 11" "14 6 2 2 8" "10 3 0 1 4" "3.60" "6.40"

# ---------------------------------------------------------------------
# Scenario 3: different arrival times + CPU idle (0-2 and 9-12)
# ---------------------------------------------------------------------
load_case "P1 P2 P3 P4" "2 3 4 12" "3 2 2 2" "2 1 1 1"
run_scenario "Scenario 3: different arrival times with idle CPU" \
    "0-2:IDLE 2-3:P1 3-5:P2 5-7:P3 7-9:P1 9-12:IDLE 12-14:P4" "P1 P2 P3 P1 P4" \
    "9 5 7 14" "7 2 3 2" "4 0 1 0" "1.25" "3.50"

# ---------------------------------------------------------------------
# Extra: input validation helpers
# ---------------------------------------------------------------------
echo
echo "#############################################################"
echo "# Extra: input validation"
echo "#############################################################"
is_positive_int 5      && r=ok || r=bad; check "5 is a positive int"        ok  "$r"
is_positive_int 0      && r=bad || r=ok; check "0 is NOT positive"          ok  "$r"
is_positive_int abc    && r=bad || r=ok; check "abc is rejected"            ok  "$r"
is_non_negative_int -3 && r=bad || r=ok; check "-3 is rejected"             ok  "$r"
is_non_negative_int 0  && r=ok || r=bad; check "0 is a valid arrival time"  ok  "$r"
is_non_negative_int 2.5 && r=bad || r=ok; check "2.5 is rejected"           ok  "$r"
is_valid_pid P1        && r=ok || r=bad; check "P1 is a valid id"           ok  "$r"
is_valid_pid "P 1"     && r=bad || r=ok; check "'P 1' (space) is rejected"  ok  "$r"
is_valid_pid idle      && r=bad || r=ok; check "IDLE is reserved"           ok  "$r"

# ---------------------------------------------------------------------
# Extra: full program end to end (typing the input like a user)
# The first answers are wrong on purpose to test the error messages.
# ---------------------------------------------------------------------
echo
echo "#############################################################"
echo "# Extra: main.sh end to end (with wrong answers first)"
echo "#############################################################"
OUT=$(printf '%s\n' abc 2 \
        P1 -1 0 4 2 \
        P1 P2 0 5 1 \
        | bash "$DIR/main.sh")
echo "$OUT" | grep -E "Invalid|already|Sequence|Average"
check "rejects bad input"       "yes" "$(grep -q 'Invalid' <<< "$OUT" && echo yes || echo no)"
check "end to end sequence"     "Sequence of served processes: P2 -> P1" "$(grep 'Sequence' <<< "$OUT")"
check "end to end average WT"   "Average Waiting Time    : 2.50" "$(grep 'Average Waiting' <<< "$OUT")"

echo
echo "================ SUMMARY ================"
echo "Passed: $PASSED   Failed: $FAILED"
(( FAILED == 0 )) && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"
echo "========================================="
(( FAILED == 0 ))
