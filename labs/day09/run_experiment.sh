#!/bin/bash
# Recreate one classroom mutation in an isolated directory.
set -e
cd "$(dirname "$0")"
case "${1:-}" in
  wrong_if) dir=exp_wrong_if ;;
  dut_bug) dir=exp_dut_bug ;;
  *) echo "Usage: bash run_experiment.sh wrong_if|dut_bug" >&2; exit 2 ;;
esac
mkdir -p "$dir"
cp day9_uvm_env.sv "$dir/"
cd "$dir"
if [ "$dir" = exp_wrong_if ]; then
  sed -i 's/^[[:space:]]*output_if[[:space:]]*$/            input_if/' day9_uvm_env.sv
  grep -A 4 '"uvm_test_top.env.mon"' day9_uvm_env.sv
else
  sed -i "s/txd <= rxd;/txd <= rxd ^ 8'h01;/" day9_uvm_env.sv
  grep -n 'txd.*<=' day9_uvm_env.sv
  grep -A 4 '"uvm_test_top.env.mon"' day9_uvm_env.sv
fi
vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps -debug_access+all day9_uvm_env.sv -o simv_uvm -l compile.log
./simv_uvm +ntb_random_seed=1 +UVM_VERBOSITY=UVM_MEDIUM -l sim.log
grep -E 'Send data|Receive\[|Total received|UVM_ERROR|UVM_FATAL' sim.log
