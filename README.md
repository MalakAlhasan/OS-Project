# CPU Scheduling Simulation (Bash)

Operating Systems final project - Alexandria University (SIM), Spring 2026/2027.

The program simulates **preemptive Priority Scheduling**. When two or more
ready processes have the **same priority**, it breaks the tie with
**SRTF** (Shortest Remaining Time First, preemptive).

## Project structure

| File | Responsibility |
|------|----------------|
| `main.sh` | Entry point. Loads all modules and runs the whole flow |
| `input.sh` | Reads the processes from the user and validates every value |
| `priority.sh` | Decides which process runs next (priority + SRTF tie-break) |
| `scheduling.sh` | Simulates the CPU time unit by unit (including idle time) |
| `calculations.sh` | Computes TAT, WT and the averages, prints the results table |
| `gantt_chart.sh` | Prints the served sequence and the Gantt chart |
| `test.sh` | Runs the 3 required scenarios and checks the results automatically |

## How to run

```bash
bash main.sh     # interactive program
bash test.sh     # runs all test scenarios (prints PASS / FAIL)
```

Use **Git Bash** or **WSL** on Windows (not Command Prompt).

For each process the program asks for: **Process ID, Arrival Time (AT),
Burst Time (BT), Priority**.

Validation: the number of processes and BT must be > 0; AT and Priority must
be >= 0; all numbers must be whole numbers (max 5 digits); IDs are 1-8
letters/digits/`_`/`-`, must be unique, and `IDLE` is reserved. A wrong value
shows an error and the question is asked again.

## Scheduling rules

1. At every time unit, among the processes that **already arrived** and are
   **not finished**, the one with the **highest priority** runs.
   In this project **a smaller number means a higher priority** (1 is the best).
   To reverse it, set `LOWER_IS_HIGHER=0` at the top of `priority.sh`.
2. If priorities are equal -> **SRTF**: the process with the smaller remaining
   time runs. If that is also equal, the process that arrived first runs.
3. The algorithm is **preemptive**: the decision is repeated every time unit,
   so a newly arrived process with a higher priority takes the CPU immediately.
4. If no process has arrived yet (or all arrived processes are finished) the CPU
   stays **idle** and `IDLE` appears in the Gantt chart.

Formulas: `TAT = CT - AT`, `WT = TAT - BT`, `Average = sum / number of processes`.

## How the modules talk to each other (global variables)

```
input.sh        -> N, PID[], AT[], BT[], PRIO[]
priority.sh     -> pick_process <time>  sets SELECTED (process index, or -1 = idle)
                   (reads REM[] which scheduling.sh maintains)
scheduling.sh   -> run_scheduling  sets CT[], GANTT_PID[], GANTT_START[],
                                        GANTT_END[], SEQUENCE[]
calculations.sh -> calculate_metrics  sets TAT[], WT[], AVG_TAT, AVG_WT
gantt_chart.sh  -> print_sequence, print_gantt
```

Flow in `main.sh`:
`read_input` -> `run_scheduling` -> `calculate_metrics` -> print everything.

## Example (Scenario 1 - all arrive at 0)

| PID | AT | BT | Priority |
|-----|----|----|----------|
| P1 | 0 | 5 | 2 |
| P2 | 0 | 3 | 1 |
| P3 | 0 | 2 | 1 |
| P4 | 0 | 4 | 3 |

P2 and P3 have the same priority, so SRTF picks P3 (BT 2) before P2 (BT 3).

```
Sequence of served processes: P3 -> P2 -> P1 -> P4

| P3 | P2 | P1  | P4 |
0    2    5     10   14

PID        AT   BT  Priority    CT   TAT    WT
P1          0    5         2    10    10     5
P2          0    3         1     5     5     2
P3          0    2         1     2     2     0
P4          0    4         3    14    14    10

Average Waiting Time    : 4.25
Average Turnaround Time : 7.75
```

## Test scenarios (`test.sh`)

| # | Scenario | What it demonstrates |
|---|----------|----------------------|
| 1 | All processes arrive at time 0 | Tie between P2/P3 solved by SRTF |
| 2 | Different arrival times | Preemption by priority; ties solved by SRTF and by arrival order |
| 3 | Different arrival times + idle CPU | `IDLE` at 0-2 and 9-12 |

Each scenario prints the full report and compares it with the values
calculated by hand. There are also checks for the input validation and an
end-to-end run of `main.sh`.

## Team work

| Member | Files |
|--------|-------|
| 1 | `input.sh` |
| 2 | `priority.sh` |
| 3 | `scheduling.sh` |
| 4 | `calculations.sh` |
| 5 | `gantt_chart.sh`, `test.sh` |

## Troubleshooting

- `command not found` on every line -> the file has Windows line endings (CRLF).
  Change it to **LF** (bottom-right corner of VS Code). The included
  `.gitattributes` keeps `.sh` files as LF in Git.
- `bash is not recognized` -> you are in Command Prompt. Open **Git Bash**.
