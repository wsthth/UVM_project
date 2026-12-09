#!/bin/bash
# Expected failure is success for this mutation test.
set -euo pipefail
cd "$(dirname "$0")"
sed -e 's/count == 4/count == 3/' \
    -e 's/"fifo.vcd"/"fifo_bug.vcd"/' fifo_sv_tb.sv > fifo_bug.sv
grep -F 'assign bus.full = (count == 3);' fifo_bug.sv
vcs -full64 -sverilog -debug_access+all fifo_bug.sv -o simv_bug
status=0
./simv_bug > bug.log 2>&1 || status=$?
cat bug.log
if grep -q '^FINAL RESULT: FAIL' bug.log &&
   grep -Eq '^Errors[[:space:]]*=[[:space:]]*[1-9][0-9]*' bug.log; then
    echo "MUTATION TEST: PASS (injected bug detected; simulator exit $status)"
else
    echo "MUTATION TEST: FAIL (expected scoreboard error not found)" >&2
    exit 1
fi
