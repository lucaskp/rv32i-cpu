# RV32I CPU in SystemVerilog

A single-cycle RV32I CPU I built from scratch in SystemVerilog and verified against the official RISC-V test suite.

**Status:** passes 41 of 42 `rv32ui` tests from the official [riscv-tests](https://github.com/riscv-software-src/riscv-tests) suite (all except `ma_data`, see below).

## Design

**Fetch.** The PC holds the byte address of the current instruction. Instruction memory is organized in 32-bit words, and instructions are always 4-byte aligned, so the bottom two bits of the PC are always 00. The word index is `pc[13:2]`, which covers 4096 words.

**Decode.** The decoder slices the instruction into its fields (opcode, rd, rs1, rs2, funct3, funct7) and builds all five immediate formats (I, S, B, U, J), sign-extended to 32 bits. The control unit turns the opcode into control signals (register write, ALU input selects, memory write, load select, branch, jump), and the ALU control picks the operation from opcode, funct3 and funct7. At the same time, the register file reads the values of rs1 and rs2.

**Execute.** The ALU's first input is rs1's value, the PC (for `auipc`) or zero (for `lui`). Its second input is rs2's value or the immediate. Two control signals pick them. The same ALU computes arithmetic results, load/store addresses (rs1 + offset) and `jalr` targets. Branch comparisons are done separately, in a dedicated branch unit that compares rs1 and rs2.

**Memory.** The ALU result is the memory address. Data memory works on whole 32-bit words: `addr[13:2]` picks the word, and `addr[1:0]` picks the byte within it (little-endian). For loads, `load_ext` takes the word that was read, picks out the right byte or halfword, and sign- or zero-extends it (`lb`/`lh` vs `lbu`/`lhu`). For stores, `store_prep` copies the byte or halfword into every position and generates 4 byte-enable bits, so data memory only overwrites the bytes being stored.

**Writeback.** The value written to rd is the ALU result, the extended load data (`mem_to_reg`), or `pc + 4` for jumps, which saves the return address. Stores and branches don't write a register (`reg_write = 0`). Writes to x0 are ignored, so x0 always reads as 0.

**Next PC.** The next PC is normally `pc + 4`. A branch goes to `pc + imm_b` only if the branch unit says it's taken. `jal` always goes to `pc + imm_j`. `jalr` goes to `rs1 + imm` with bit 0 cleared, which is how a function returns to the address that `jal` saved.

| Module | What it does |
|---|---|
| `rtl/cpu.sv` | Top level: connects everything into the datapath |
| `rtl/pc_reg.sv` | Program counter: next PC is pc + 4 or a branch/jump target |
| `rtl/imem.sv` | Instruction memory (4096 words) |
| `rtl/fields.sv` | Decoder: slices instruction fields, builds the I/S/B/U/J immediates |
| `rtl/control.sv` | Main control unit: control signals from the opcode |
| `rtl/alu_control.sv` | Picks the ALU operation from opcode, funct3 and funct7 |
| `rtl/regfile.sv` | 32 x 32-bit registers, x0 hardwired to 0 |
| `rtl/alu.sv` | ALU: add, sub, and, or, xor, sll, srl, sra, slt, sltu |
| `rtl/branch_unit.sv` | Decides branches: beq, bne, blt, bge, bltu, bgeu |
| `rtl/load_ext.sv` | Picks and sign/zero-extends bytes and halfwords for loads |
| `rtl/store_prep.sv` | Positions store data and makes byte enables for sb/sh/sw |
| `rtl/dmem.sv` | Data memory (4096 words) with per-byte write enables |

**Supported instructions:** all 37 RV32I base computational, load/store, branch and jump instructions
(`lui auipc jal jalr beq bne blt bge bltu bgeu lb lh lw lbu lhu sb sh sw addi slti sltiu xori ori andi slli srli srai add sub sll slt sltu xor srl sra or and`). `fence` runs as a no-op.

## Verification

Two levels of testing:

1. **Unit tests** (`tb/`): a self-checking testbench for each module.
2. **Official compliance tests** (`tests/`): each `rv32ui` test is compiled with the RISC-V GCC toolchain and run on the full CPU in simulation. A minimal test environment (`tests/env/riscv_test.h`) reports pass/fail by storing to address `0x7f0`, which the testbench watches.

Progress on the official suite as instructions were added:

| Step | Tests passing |
|---|---|
| Initial single-cycle core (R/I-type, lw/sw, beq) | 1 |
| + all 6 branches, larger memories | 6 |
| + lui, auipc | 32 |
| + jal, jalr | 35 |
| + lb, lbu, lh, lhu | 37 |
| + sb, sh (byte enables) | 41 |

`ma_data` tests misaligned loads and stores. The RISC-V spec lets an implementation either support these in hardware or trap and handle them in software. This core has no exception support, so it's out of scope for now. `fence_i` needs a full test environment and isn't built here.

### Bugs found along the way

- **Negative immediates turned into subtraction.** `addi` with a negative immediate (e.g. -1024) was computed as a subtraction, because the ALU control read funct7 on an I-type instruction, where those bits are part of the immediate. Fix: only use funct7 to pick SUB for R-type instructions.
- **Weak tests passed a broken design.** A branch unit with 5-bit inputs (instead of 32-bit) passed all the first tests, because every test value was small. Fix: widen the ports, and add tests with large values where only the upper bits differ.
- **A false pass.** `ld_st` and `st_ld` passed while `sb` and `lb` were both wrong: sb wrote the whole word and lb read the whole word, so the two bugs cancelled out. Once loads were fixed, both tests started failing, which exposed the store bug. Fix: byte enables in data memory.

## Running it

Needs [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog`, 12+) and, for the compliance tests, a RISC-V GCC (`riscv64-unknown-elf-gcc`).

```
make unit          # module testbenches
make riscv-tests   # official rv32ui suite (clones riscv-tests on first run)
```

## What's next

I'm building a verification environment with a Python reference model and random instruction tests (cocotb). Then I plan to extend the CPU into a 5-stage pipeline with forwarding and hazard detection, verified by that environment.
