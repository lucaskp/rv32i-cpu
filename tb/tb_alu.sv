// Testbench for the ALU. Some tests are written for you; add your own
// where it says TODO. Thinking up edge cases is a skill interviewers test.
`timescale 1ns/1ps
import defs::*;

module tb_alu;
    logic [31:0] a, b, result;
    alu_op_t     op;
    logic        zero;
    int          errors = 0, tests = 0;

    alu dut (.a(a), .b(b), .op(op), .result(result), .zero(zero));

    task automatic check(input alu_op_t t_op, input logic [31:0] t_a, t_b,
                         input logic [31:0] expected);
        op = t_op; a = t_a; b = t_b;
        #1;  // let combinational logic settle
        tests++;
        if (result !== expected || zero !== (expected == 0)) begin
            $display("FAIL %-8s a=%h b=%h -> result=%h zero=%b (expected %h)",
                     t_op.name(), t_a, t_b, result, zero, expected);
            errors++;
        end
    endtask

    initial begin
        check(ALU_ADD,  32'd5,        32'd7,        32'd12);
        check(ALU_ADD,  32'hFFFFFFFF, 32'd1,        32'd0);        // overflow wraps
        check(ALU_SUB,  32'd5,        32'd7,        32'hFFFFFFFE); // -2
        check(ALU_AND,  32'hF0F0F0F0, 32'hFF00FF00, 32'hF000F000);
        check(ALU_OR,   32'hF0F0F0F0, 32'h0F0F0F0F, 32'hFFFFFFFF);
        check(ALU_XOR,  32'hAAAAAAAA, 32'hAAAAAAAA, 32'd0);
        check(ALU_SLL,  32'd1,        32'd31,       32'h80000000);
        check(ALU_SLL,  32'd1,        32'd33,       32'd2);        // only low 5 bits of b
        check(ALU_SRL,  32'h80000000, 32'd31,       32'd1);
        check(ALU_SRA,  32'h80000000, 32'd31,       32'hFFFFFFFF); // sign fills in
        check(ALU_SLT,  32'hFFFFFFFF, 32'd1,        32'd1);        // -1 < 1 signed
        check(ALU_SLTU, 32'hFFFFFFFF, 32'd1,        32'd0);        // big > 1 unsigned
        // TODO: add at least 5 tests of your own. Ideas: SUB to exactly zero,
        // SRA on a positive number, SLT with equal inputs, shifting by 0.

        if (errors == 0) $display("PASS: %0d ALU tests", tests);
        else             $display("%0d of %0d ALU tests failed", errors, tests);
        $finish;
    end
endmodule
