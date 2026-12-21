module tb_immj;
    logic [31:0] instr, imm_i, imm_s, imm_b, imm_u, imm_j; logic [6:0] opcode, funct7; logic [4:0] rd, rs1, rs2; logic [2:0] funct3;
    int errors = 0;
    fields dut (.*);
    task check(input [31:0] i, input [31:0] exp, input string name);
        instr = i; #1;
        if (imm_j !== exp) begin $display("FAIL %-24s got %h expected %h", name, imm_j, exp); errors++; end
        else $display("pass %-24s = %h", name, imm_j);
    endtask
    initial begin
        check(32'h008000ef, 32'h00000008, "jal +8");
        check(32'hffdff0ef, 32'hfffffffc, "jal -4");
        check(32'h018000ef, 32'h00000018, "jal +0x18");
        check(32'h001000ef, 32'h00000800, "jal +0x800 (imm[11])");
        check(32'h7ffff0ef, 32'h000ffffe, "jal max +1MB-2");
        check(32'h800000ef, 32'hfff00000, "jal min -1MB");
        check(32'h346120ef, 32'h00012346, "jal +0x12346 (mixed)");
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("%0d FAILED", errors);
        $finish;
    end
endmodule
