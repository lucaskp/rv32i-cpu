module tb_pc_reg; logic clk=0,rst,pc_sel; logic [31:0] target,pc; int err=0;
pc_reg dut(.*); always #5 clk=~clk;
task t(input logic r,s, input logic [31:0] tg, exp, input string what); rst=r;pc_sel=s;target=tg; @(posedge clk); #1
 $display("rst=%b pc_sel=%b target=%3d -> pc=%3d  %-4s %s", r,s,tg,pc, pc===exp?"ok":"FAIL", what); if(pc!==exp) err++; endtask
initial begin
 t(1,0,0,   0,  "reset");
 t(0,0,0,   4,  "pc+4");
 t(0,0,0,   8,  "pc+4");
 t(0,0,0,   12, "pc+4");
 t(0,1,100, 100,"jump to 100");
 t(0,0,0,   104,"continues from 104");
 t(1,1,200, 0,  "reset beats jump");
 if(err==0) $display("PASS: pc_reg tests"); else $display("%0d FAILED", err); $finish;
end endmodule
