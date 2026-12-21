// Minimal test environment for a bare single-cycle RV32I core (no CSRs, no ecall).
// PASS: store 1 to address 0x7f0.  FAIL: store (testnum<<1)|1 to 0x7f0. Then spin.
#ifndef _ENV_MINIMAL_H
#define _ENV_MINIMAL_H
#define RVTEST_RV64U .macro init; .endm
#define RVTEST_RV32U .macro init; .endm
#define TESTNUM gp
#define RVTEST_CODE_BEGIN .text; .globl _start; _start:
#define RVTEST_CODE_END
#define RVTEST_PASS li gp, 1; sw gp, 0x7f0(x0); beq x0, x0, .;
#define RVTEST_FAIL sll gp, gp, 1; ori gp, gp, 1; sw gp, 0x7f0(x0); beq x0, x0, .;
#define RVTEST_DATA_BEGIN .data; .align 4;
#define RVTEST_DATA_END
#endif
