#!/bin/bash
set -e
cd "$(dirname "$0")"
vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps -debug_access+all day9_uvm_env.sv -o simv_uvm -l compile.log
./simv_uvm +ntb_random_seed=1 +UVM_VERBOSITY=UVM_MEDIUM -l sim.log
vcd2fsdb day9.vcd -o day9.fsdb
verdi -play wave.tcl &
