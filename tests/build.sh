#!/bin/bash
# Builds one official riscv-test for this CPU: out/<test>/program.hex and data.hex
# usage: bash tests/build.sh <testname>      (needs riscv64-unknown-elf-gcc)
set -e
T=$1; H=$(cd "$(dirname "$0")" && pwd); R=${RISCV_TESTS:-$H/riscv-tests}/isa; O=$H/out/$T; mkdir -p "$O"
riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -nostdlib -nostartfiles -T "$H/link.ld" \
  -I"$H/env" -I"$R/macros/scalar" -o "$O/$T.elf" "$R/rv32ui/$T.S"
riscv64-unknown-elf-objcopy -O binary -j .text "$O/$T.elf" "$O/text.bin"
riscv64-unknown-elf-objcopy -O binary -j .data "$O/$T.elf" "$O/data.bin" 2>/dev/null || : > "$O/data.bin"
python3 -I - "$O" <<'PY'
import sys, struct, os
o = sys.argv[1]
for b, h in (("text.bin", "program.hex"), ("data.bin", "data.hex")):
    p = os.path.join(o, b)
    d = open(p, 'rb').read() if os.path.exists(p) else b''
    d += b'\0' * (-len(d) % 4)
    w = [struct.unpack('<I', d[i:i+4])[0] for i in range(0, len(d), 4)] or [0]
    open(os.path.join(o, h), 'w').write('\n'.join('%08x' % x for x in w) + '\n')
PY
