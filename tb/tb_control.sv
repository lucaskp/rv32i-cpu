module tb_control; logic [6:0] opcode; logic reg_write, alu_src, mem_write, mem_to_reg, branch, jump, jalr; logic [1:0] alu_a_sel; int err=0;
control dut(.*);
// exp = {reg_write, alu_src, mem_write, mem_to_reg, branch, alu_a_sel[1:0], jump, jalr}
task t(input logic [6:0] op, input logic [8:0] exp, input string name); opcode=op; #1
 $display("%-8s %b -> reg_write=%b alu_src=%b mem_write=%b mem_to_reg=%b branch=%b alu_a_sel=%b jump=%b jalr=%b  %s", name, op,
   reg_write, alu_src, mem_write, mem_to_reg, branch, alu_a_sel, jump, jalr,
   {reg_write,alu_src,mem_write,mem_to_reg,branch,alu_a_sel,jump,jalr}===exp?"ok":"FAIL");
 if ({reg_write,alu_src,mem_write,mem_to_reg,branch,alu_a_sel,jump,jalr}!==exp) err++; endtask
initial begin
 t(7'b0110011,9'b100000000,"R-type"); t(7'b0010011,9'b110000000,"addi"); t(7'b0000011,9'b110100000,"lw");
 t(7'b0100011,9'b011000000,"sw"); t(7'b1100011,9'b000010000,"branch"); t(7'b0110111,9'b110001000,"lui");
 t(7'b0010111,9'b110000100,"auipc"); t(7'b1101111,9'b100000010,"jal"); t(7'b1100111,9'b110000011,"jalr");
 t(7'b1111111,9'b000000000,"unknown");
 if(err==0) $display("ALL TESTS PASSED"); else $display("%0d FAILED",err);
end endmodule
