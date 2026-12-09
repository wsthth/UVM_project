#!/bin/bash
# Reproduce the classroom seed comparison using the normal executable.
set -euo pipefail
cd "$(dirname "$0")"
./simv_fifo +ntb_random_seed=1 > test_a.log 2>&1
./simv_fifo +ntb_random_seed=1 > test_b.log 2>&1
./simv_fifo +ntb_random_seed=2 > test_c.log 2>&1
grep 'DRV:' test_a.log > a.txt
grep 'DRV:' test_b.log > b.txt
grep 'DRV:' test_c.log > c.txt
diff -u a.txt b.txt
echo "Same-seed comparison: identical driver logs"
status=0
diff -u a.txt c.txt || status=$?
case "$status" in
    1) echo "Different-seed comparison: differences found" ;;
    0) echo "Different-seed comparison: identical in this run; investigate"; exit 1 ;;
    *) exit "$status" ;;
esac
