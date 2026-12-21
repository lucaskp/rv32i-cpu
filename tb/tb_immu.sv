module tb_immu; logic [31:0] imm_j;
    logic [31:0] instr, imm_i, imm_s, imm_b, imm_u; logic [6:0] opcode, funct7; logic [4:0] rd, rs1, rs2; logic [2:0] funct3;
    int errors = 0;
    fields dut (.*);
    task check(input [31:0] i, input [31:0] exp, input string name);
        instr = i; #1;
        if (imm_u !== exp) begin $display("FAIL %s: got %h expected %h", name, imm_u, exp); errors++; end
        else $display("pass %s = %h", name, imm_u);
    endtask
    initial begin
        check(32'h123450B7, 32'h12345000, "lui x1, 0x12345");
        check(32'h800000B7, 32'h80000000, "lui x1, 0x80000");
        check(32'h00001097, 32'h00001000, "auipc x1, 0x1");
        check(32'hFFFFF137, 32'hFFFFF000, "lui x2, 0xFFFFF");
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("%0d FAILED", errors);
        $finish;
    end
endmodule
