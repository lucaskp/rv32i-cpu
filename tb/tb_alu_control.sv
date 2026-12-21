import defs::*;
module tb; logic [6:0] opcode, funct7; logic [2:0] funct3; alu_op_t alu_op; int err=0;
alu_control dut(.*);
function string nm(input logic [3:0] v); case(v) 0:nm="ADD";1:nm="SUB";2:nm="AND";3:nm="OR";4:nm="XOR";5:nm="SLL";6:nm="SRL";7:nm="SRA";8:nm="SLT";9:nm="SLTU";default:nm="?"; endcase endfunction
task t(input logic [6:0] op, input logic [2:0] f3, input logic [6:0] f7, input logic [3:0] exp, input string name); opcode=op; funct3=f3; funct7=f7; #1
 $display("%-6s -> %-4s %s", name, nm(alu_op), alu_op===exp?"ok":"FAIL"); if(alu_op!==exp) err++; endtask
localparam R=7'b0110011, I=7'b0010011;
initial begin
 t(R,0,0,0,"add"); t(R,0,7'h20,1,"sub"); t(R,1,0,5,"sll"); t(R,2,0,8,"slt"); t(R,3,0,9,"sltu");
 t(R,4,0,4,"xor"); t(R,5,0,6,"srl"); t(R,5,7'h20,7,"sra"); t(R,6,0,3,"or"); t(R,7,0,2,"and");
 t(7'b0000011,2,0,0,"lw"); t(7'b0100011,2,0,0,"sw"); t(7'b1100011,0,0,1,"beq"); t(I,0,0,0,"addi 5"); t(I,0,7'h60,0,"addi -1024");
 if(err==0) $display("PASS: %0d tests", 15); else $display("%0d FAILED",err);
end endmodule
