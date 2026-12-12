#!/bin/bash
# =====================================================================
# main.sh - CPU Scheduling Simulation (Priority Scheduling + SRTF tie-break)
# Run:  bash main.sh
# =====================================================================

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=input.sh
source "$DIR/input.sh"
# shellcheck source=priority.sh
source "$DIR/priority.sh"
# shellcheck source=scheduling.sh
source "$DIR/scheduling.sh"
# shellcheck source=calculations.sh
source "$DIR/calculations.sh"
# shellcheck source=gantt_chart.sh
source "$DIR/gantt_chart.sh"

# shows every result of the simulation (used by main and by test.sh)
print_report() {
    echo
    echo "================ RESULTS ================"
    print_sequence
    echo
    print_gantt
    echo
    print_results_table
    echo
    print_averages
    echo "========================================="
}

main() {
    echo "========================================="
    echo "   CPU Scheduling Simulation"
    echo "   Priority Scheduling (tie-break: SRTF)"
    echo "   Rule: $PRIORITY_RULE_TEXT"
    echo "========================================="
    echo

    read_input
    print_input_summary
    run_scheduling
    calculate_metrics
    print_report
}

# run only when executed directly (test.sh sources this file instead)
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
