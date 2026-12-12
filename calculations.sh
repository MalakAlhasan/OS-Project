#!/bin/bash
# shellcheck disable=SC2034,SC2154
# =====================================================================
# calculations.sh - time metrics for every process
# ---------------------------------------------------------------------
#   TAT (Turnaround Time) = CT  - AT
#   WT  (Waiting Time)    = TAT - BT
#   Average = sum / N     (printed with 2 decimals)
#
# Needs:     N, PID[], AT[], BT[], PRIO[], CT[]   (CT[] from scheduling.sh)
# Provides:  calculate_metrics   -> fills TAT[], WT[], AVG_WT, AVG_TAT
#            print_results_table, print_averages
# =====================================================================

# integer division with 2 decimals, rounded (no bc/awk needed): 17 4 -> 4.25
_divide() {
    local scaled=$(( ($1 * 1000 / $2 + 5) / 10 ))
    printf '%d.%02d' $(( scaled / 100 )) $(( scaled % 100 ))
}

calculate_metrics() {
    local i sum_tat=0 sum_wt=0
    TAT=(); WT=()

    for (( i = 0; i < N; i++ )); do
        TAT[i]=$(( CT[i] - AT[i] ))
        WT[i]=$(( TAT[i] - BT[i] ))
        sum_tat=$(( sum_tat + TAT[i] ))
        sum_wt=$(( sum_wt + WT[i] ))
    done

    AVG_TAT=$(_divide "$sum_tat" "$N")
    AVG_WT=$(_divide "$sum_wt" "$N")
}

print_results_table() {
    local i
    echo "Process details:"
    printf '%-8s %4s %4s %9s %5s %5s %5s\n' "PID" "AT" "BT" "Priority" "CT" "TAT" "WT"
    printf '%-8s %4s %4s %9s %5s %5s %5s\n' "--------" "----" "----" "---------" "-----" "-----" "-----"
    for (( i = 0; i < N; i++ )); do
        printf '%-8s %4d %4d %9d %5d %5d %5d\n' \
            "${PID[i]}" "${AT[i]}" "${BT[i]}" "${PRIO[i]}" "${CT[i]}" "${TAT[i]}" "${WT[i]}"
    done
}

print_averages() {
    echo "Average Waiting Time    : $AVG_WT"
    echo "Average Turnaround Time : $AVG_TAT"
}
