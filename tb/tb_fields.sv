// Self-checking test for the decoder: instruction fields and the I/S/B immediates.
// (U and J immediates are in tb_immu.sv and tb_immj.sv.)
module tb_fields;
    logic [31:0] instr, imm_i, imm_s, imm_b, imm_u, imm_j;
    logic [6:0] opcode, funct7; logic [4:0] rd, rs1, rs2; logic [2:0] funct3;
    int errors = 0;
    fields dut (.*);
    task check(input string name, input [31:0] got, input [31:0] exp);
        if (got !== exp) begin $display("FAIL %-34s got %h expected %h", name, got, exp); errors++; end
        else $display("pass %-34s = %h", name, got);
    endtask
    initial begin
        instr = 32'h002081b3; #1;   // add x3, x1, x2
        check("add: opcode", opcode, 7'b0110011); check("add: rd", rd, 3); check("add: rs1", rs1, 1);
        check("add: rs2", rs2, 2); check("add: funct3", funct3, 0); check("add: funct7", funct7, 0);
        instr = 32'h40110233; #1;   // sub x4, x2, x1
        check("sub: funct7", funct7, 7'b0100000); check("sub: rd", rd, 4); check("sub: rs1", rs1, 2);
        instr = 32'h00500093; #1; check("addi x1,x0,5      imm_i", imm_i, 5);
        instr = 32'hfff00093; #1; check("addi x1,x0,-1     imm_i", imm_i, -1);
        instr = 32'h80000093; #1; check("addi x1,x0,-2048  imm_i", imm_i, -2048);
        instr = 32'h7ff00093; #1; check("addi x1,x0,2047   imm_i", imm_i, 2047);
        instr = 32'h0050a423; #1; check("sw x5,8(x1)       imm_s", imm_s, 8);
        instr = 32'hfe612e23; #1; check("sw x6,-4(x2)      imm_s", imm_s, -4);
        instr = 32'h00208463; #1; check("beq x1,x2,8       imm_b", imm_b, 8);
        instr = 32'hfe000ce3; #1; check("beq x0,x0,-8      imm_b", imm_b, -8);
        instr = 32'h7e000fe3; #1; check("beq x0,x0,4094    imm_b", imm_b, 4094);
        instr = 32'h80000063; #1; check("beq x0,x0,-4096   imm_b", imm_b, -4096);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("%0d FAILED", errors);
        $finish;
    end
endmodule
