#!/bin/bash
set -e
cd "$(dirname "$0")"
mode="${1:-normal}"
defs=()
args=()
case "$mode" in
 normal) ;;
 dut_bug) defs=(+define+DUT_BUG); dir=exp_dut_bug ;;
 drop_last) defs=(+define+DROP_LAST); dir=exp_drop_last ;;
 wrong_mon) defs=(+define+DUT_BUG); args=(+WRONG_MON_IF); dir=exp_wrong_mon ;;
 *) echo "Usage: bash run.sh normal|dut_bug|drop_last|wrong_mon [seed]" >&2; exit 2 ;;
esac
seed="${2:-1}"
if [ "$mode" != normal ]; then
 mkdir -p "$dir"
 cp day10_uvm_scoreboard.sv wave.tcl "$dir/"
 cd "$dir"
fi
vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps -debug_access+all "${defs[@]}" day10_uvm_scoreboard.sv -o simv_uvm -l compile.log
./simv_uvm +ntb_random_seed="$seed" +UVM_VERBOSITY=UVM_MEDIUM "${args[@]}" -l sim.log
grep -E 'Compared=|Total received|UVM_ERROR[[:space:]]*:|UVM_FATAL[[:space:]]*:' sim.log
vcd2fsdb day10.vcd -o day10.fsdb
verdi -play wave.tcl &
