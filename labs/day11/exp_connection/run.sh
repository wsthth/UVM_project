#!/bin/bash
set -e
cd "$(dirname "$0")"
vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps -debug_access+all day11_uvm_connection.sv -o simv_uvm -l compile.log
for mode in normal disconnect guarded
do
    echo "===== $mode ====="
    mkdir -p "$mode"
    args=()
    case "$mode" in
        normal) args=(+CHECK_LINK) ;;
        disconnect) args=(+DISCONNECT) ;;
        guarded) args=(+DISCONNECT +CHECK_LINK) ;;
    esac
    rm -f day11.vcd
    rm -f "$mode/day11.vcd" "$mode/day11.fsdb"
    if ./simv_uvm +ntb_random_seed=1 +UVM_VERBOSITY=UVM_MEDIUM "${args[@]}" -l "$mode/sim.log"; then
        status=0
    else
        status=$?
    fi
    printf '%s\n' "$status" > "$mode/exit_status.txt"
    if [ -s day11.vcd ]; then
        mv day11.vcd "$mode/"
        cp wave.tcl "$mode/"
        (cd "$mode" && vcd2fsdb day11.vcd -o day11.fsdb) || echo "Waveform conversion failed: $mode"
    fi
    grep -Ei '\[LINK\]|\[TEST\]|\[SEQ\]|\[DRV\]|\[SCB\]|UVM_ERROR|UVM_FATAL|null|fatal|timeout|error' "$mode/sim.log" || true
    echo "Simulator exit status: $status"
done
echo "All connection experiments finished; inspect each log for expected behavior."
