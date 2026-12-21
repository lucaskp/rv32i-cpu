#!/bin/bash
# Runs every module-level testbench in tb/.
# usage: bash tests/run_unit.sh
H=$(cd "$(dirname "$0")/.." && pwd); fail=0
for tb in "$H"/tb/tb_*.sv; do
  n=$(basename "$tb" .sv)
  iverilog -g2012 -o /tmp/$n.vvp "$H/rtl/defs.sv" $(ls "$H"/rtl/*.sv | grep -v -e defs.sv -e cpu.sv) "$tb" 2>&1 | grep -v -e sorry
  out=$(vvp -n /tmp/$n.vvp 2>&1)
  if echo "$out" | grep -qE "ALL TESTS PASSED|^PASS"; then echo "PASS  $n"; else echo "FAIL  $n"; echo "$out" | grep FAIL; fail=1; fi
done
exit $fail
