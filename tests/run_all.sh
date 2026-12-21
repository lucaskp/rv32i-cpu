#!/bin/bash
# Runs every rv32ui test from the official riscv-tests suite on the CPU.
# usage: bash tests/run_all.sh
H=$(cd "$(dirname "$0")" && pwd); RTL=$H/../rtl
RT=${RISCV_TESTS:-$H/riscv-tests}
[ -d "$RT/isa" ] || git clone --depth 1 https://github.com/riscv-software-src/riscv-tests "$RT"
iverilog -g2012 -o "$H/sim" "$RTL/defs.sv" $(ls "$RTL"/*.sv | grep -v defs.sv) "$H/tb_riscv_tests.sv" 2>&1 | grep -v -e sorry
for f in "$RT"/isa/rv32ui/*.S; do
  t=$(basename "$f" .S)
  if RISCV_TESTS=$RT bash "$H/build.sh" "$t" >/dev/null 2>&1; then
    r=$(cd "$H/out/$t" && vvp -n "$H/sim" 2>&1 | grep -E "PASS|FAIL|TIMEOUT" | head -1)
  else r="(does not build with this minimal test environment)"; fi
  printf "%-10s %s\n" "$t" "$r"
done
