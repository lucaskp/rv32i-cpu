import defs::*;
module cpu (input logic clk, input logic rst);
    logic [31:0] pc, instr, target;
    logic [6:0]  opcode, funct7;
    logic [4:0]  rd, rs1, rs2;
    logic [2:0]  funct3;
    logic [31:0] imm_i, imm_s, imm_b, imm_u, imm_j, imm;
    logic        reg_write, alu_src, mem_write, mem_to_reg, branch;
    logic [1:0]  alu_a_sel;
    logic        jump, jalr;
    logic [31:0] load_data;
    logic [3:0]  be;
    alu_op_t     alu_op;
    logic [31:0] rdata1, rdata2, alu_a, alu_b, alu_result, mem_rdata, wb_data, store_data;
    logic        zero, pc_sel, take;

    pc_reg u_pc   (.clk(clk), .rst(rst), .pc_sel(pc_sel), .target(target), .pc(pc));
    imem   u_imem (.addr(pc), .instr(instr));
    fields u_fields (.instr(instr), .opcode(opcode), .rd(rd), .funct3(funct3),
                     .rs1(rs1), .rs2(rs2), .funct7(funct7),
                     .imm_i(imm_i), .imm_s(imm_s), .imm_b(imm_b), .imm_u(imm_u), .imm_j(imm_j));
    control u_ctrl (.opcode(opcode), .reg_write(reg_write), .alu_src(alu_src),
                    .mem_write(mem_write), .mem_to_reg(mem_to_reg), .branch(branch),
                    .alu_a_sel(alu_a_sel), .jump(jump), .jalr(jalr));
    alu_control u_aluc (.opcode(opcode), .funct3(funct3), .funct7(funct7), .alu_op(alu_op));
    regfile u_rf (.clk(clk), .we(reg_write), .raddr1(rs1), .raddr2(rs2), .waddr(rd), .wdata(wb_data),
                  .rdata1(rdata1), .rdata2(rdata2));

    // pick the immediate
    always_comb begin
        imm = imm_i;
        case (opcode)
            7'b0100011:             imm = imm_s;    // S-type
            7'b0110111, 7'b0010111: imm = imm_u;    // lui, auipc
        endcase
    end

    // pick ALU input a
    always_comb begin
        alu_a = rdata1;
        case (alu_a_sel)
            2'b01: alu_a = pc;
            2'b10: alu_a = 32'b0;
        endcase
    end

    assign alu_b = alu_src ? imm : rdata2;
    alu u_alu (.a(alu_a), .b(alu_b), .op(alu_op), .result(alu_result), .zero(zero));
    store_prep u_sp (.funct3(funct3), .byte_off(alu_result[1:0]), .data(rdata2), .wdata(store_data), .be(be));
    dmem u_dmem (.clk(clk), .we(mem_write), .be(be), .addr(alu_result), .wdata(store_data), .rdata(mem_rdata));
    load_ext u_le (.funct3(funct3), .byte_off(alu_result[1:0]), .word(mem_rdata), .result(load_data));

    // writeback: jumps save the return address
    always_comb begin
        wb_data = mem_to_reg ? load_data : alu_result;
        if (jump) wb_data = pc + 4;
    end
    branch_unit u_br (.funct3(funct3), .a(rdata1), .b(rdata2), .take(take));

    // change the PC when a branch is taken or on any jump
    assign pc_sel = (branch && take) || jump;

    // pick the jump target
    //   jalr:   the ALU result (rs1 + imm_i) with bit 0 forced to 0
    //   jal:    pc + imm_j
    //   branch: pc + imm_b
    always_comb begin
        target = pc + imm_b;
        if (jalr)      target = {alu_result[31:1], 1'b0};
        else if (jump) target = pc + imm_j;
    end
endmodule
