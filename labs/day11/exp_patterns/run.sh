#!/bin/bash
set -e
cd "$(dirname "$0")"
vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps -debug_access+all day11_uvm_patterns.sv -o simv_uvm -l compile.log
for mode in random zero ones alternate
do
    echo "===== $mode ====="
    mkdir -p "$mode"
    ./simv_uvm +ntb_random_seed=1 +UVM_VERBOSITY=UVM_MEDIUM +PATTERN="$mode" -l "$mode/sim.log"
    mv day11.vcd "$mode/"
    cp wave.tcl "$mode/"
    (cd "$mode" && vcd2fsdb day11.vcd -o day11.fsdb)
    grep -E 'Pattern mode|Submit data=|Compared=|Total received|UVM_ERROR[[:space:]]*:|UVM_FATAL[[:space:]]*:' "$mode/sim.log"
done
echo "All four simulations finished; inspect scoreboard and stimulus content."
