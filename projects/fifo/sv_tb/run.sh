#!/bin/bash
set -e
cd "$(dirname "$0")"
vcs -full64 -sverilog -debug_access+all fifo_sv_tb.sv -o simv_fifo -l compile.log
./simv_fifo -l sim.log
vcd2fsdb fifo.vcd -o fifo.fsdb
verdi -sv fifo_sv_tb.sv -top tb -play wave.tcl &
