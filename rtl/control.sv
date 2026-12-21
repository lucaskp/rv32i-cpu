module control (
        input logic [6:0] opcode,
        output logic reg_write,
        output logic alu_src,
        output logic mem_write,
        output logic mem_to_reg,
        output logic branch,
        output logic [1:0] alu_a_sel,
        output logic jump,
        output logic jalr
);

always_comb begin
     reg_write = 0;
     alu_src = 0;
     mem_write = 0;
     mem_to_reg = 0;
     branch = 0;
     alu_a_sel = 0;
     jump = 0;
     jalr = 0;

     case (opcode)
          7'b0110011: begin
               reg_write = 1;
               end
         7'b0010011: begin
               reg_write = 1;
               alu_src = 1;
               end
          7'b0000011: begin
               reg_write = 1;
               alu_src = 1;
               mem_to_reg = 1;
               end
          7'b0100011: begin
               alu_src = 1;
               mem_write = 1;
               end
           7'b1100011: begin
               branch = 1;
               end
           7'b0110111: begin
               reg_write = 1;
               alu_src = 1;
               alu_a_sel = 2'b10;
               end
           7'b0010111: begin
               reg_write = 1;
               alu_src = 1;
               alu_a_sel = 1;
               end
           7'b1101111: begin
               reg_write = 1;
               jump = 1;
               end
           7'b1100111: begin
               reg_write = 1;
               alu_src = 1;
               jump = 1;
               jalr = 1;
               end

           endcase
end

endmodule
