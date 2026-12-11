
#!/bin/bash

# Arrays to store process information
PID=()
AT=()
BT=()
PRIORITY=()

input_collect_processes() {

    echo "Enter number of processes:"
    read n

    while ! [[ "$n" =~ ^[1-9][0-9]*$ ]]; do
        echo "Invalid number! Try again:"
        read n
    done

    for ((i=0; i<n; i++))
    do
        echo "Process $((i+1))"

        # Process ID
        read -p "Enter Process ID: " pid

        while [[ -z "$pid" ]]; do
            echo "ID cannot be empty!"
            read -p "Enter Process ID: " pid
        done

        # Check duplicate ID
        duplicate=0

        for old_id in "${PID[@]}"
        do
            if [[ "$pid" == "$old_id" ]]; then
                duplicate=1
            fi
        done

        while [[ $duplicate -eq 1 ]]; do
            echo "This ID already exists!"
            read -p "Enter another ID: " pid

            duplicate=0
            for old_id in "${PID[@]}"
            do
                if [[ "$pid" == "$old_id" ]]; then
                    duplicate=1
                fi
            done
        done

        # Arrival Time
        read -p "Enter Arrival Time: " at

        while ! [[ "$at" =~ ^[0-9]+$ ]]; do
            echo "Invalid Arrival Time!"
            read -p "Enter Arrival Time: " at
        done

        # Burst Time
        read -p "Enter Burst Time: " bt

        while ! [[ "$bt" =~ ^[1-9][0-9]*$ ]]; do
            echo "Burst Time must be greater than zero!"
            read -p "Enter Burst Time: " bt
        done

        # Priority
        read -p "Enter Priority: " priority

        while ! [[ "$priority" =~ ^[0-9]+$ ]]; do
            echo "Invalid Priority!"
            read -p "Enter Priority: " priority
        done

        # Store process information
        PID+=("$pid")
        AT+=("$at")
        BT+=("$bt")
        PRIORITY+=("$priority")

    done

    echo "All processes entered successfully!"
}

# Run directly for testing, but don't run automatically when sourced
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    input_collect_processes

    echo "----- Process Information -----"

    for ((i=0; i<${#PID[@]}; i++))
    do
        echo "${PID[i]} | AT=${AT[i]} | BT=${BT[i]} | Priority=${PRIORITY[i]}"
    done
fi

