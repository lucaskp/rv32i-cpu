import defs::*;
module alu_control (
    input logic [6:0] opcode,
    input logic [2:0] funct3,
    input logic [6:0] funct7,
    output alu_op_t alu_op
);
always_comb begin
alu_op = ALU_ADD;
     case (opcode)
         7'b0000011, 7'b0100011: alu_op = ALU_ADD;
         7'b1100011: alu_op = ALU_SUB;
         7'b0110011, 7'b0010011: begin
          case (funct3)
              3'b000: if (funct7[5] && opcode == 7'b0110011) alu_op = ALU_SUB; else alu_op = ALU_ADD; 
              3'b001: alu_op = ALU_SLL;
              3'b010: alu_op = ALU_SLT;
              3'b011: alu_op = ALU_SLTU;
              3'b100: alu_op = ALU_XOR;
              3'b101: if (funct7[5]) alu_op = ALU_SRA; else alu_op = ALU_SRL;
              3'b110: alu_op = ALU_OR;
              3'b111: alu_op = ALU_AND;
              endcase
          end
    endcase
end
endmodule
