#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
# Recompile the correct RTL, not the mutation.
vcs -full64 -sverilog -debug_access+all fifo_sv_tb.sv -o simv_fifo
failures=0
for seed in 1 2 3 4 5; do
    echo "Running seed $seed"
    if ./simv_fifo +ntb_random_seed="$seed" > "seed_${seed}.log" 2>&1 &&
       grep -q '^FINAL RESULT: PASS' "seed_${seed}.log"; then
        grep '^FINAL RESULT: PASS' "seed_${seed}.log"
    else
        echo "Seed $seed failed; inspect seed_${seed}.log" >&2
        failures=$((failures+1))
    fi
done
echo "Regression passed: $((5-failures))/5"
test "$failures" -eq 0
