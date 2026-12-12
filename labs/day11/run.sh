#!/bin/bash
set -e
cd "$(dirname "$0")"
vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps -debug_access+all day11_uvm_sequence.sv -o simv_uvm -l compile.log
./simv_uvm +ntb_random_seed=1 +UVM_VERBOSITY=UVM_MEDIUM -l sim.log
vcd2fsdb day11.vcd -o day11.fsdb
grep -E '\[SEQ\]|\[DRV\]|\[TEST\]|\[SCB\]' sim.log
grep -E 'Compared=|Total received|UVM_ERROR[[:space:]]*:|UVM_FATAL[[:space:]]*:' sim.log
verdi -play wave.tcl &
