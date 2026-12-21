// Runs one official riscv-test on the CPU. Run from a folder holding program.hex and data.hex.
// The test signals the result by storing to address 0x7f0: 1 = PASS, (n<<1)|1 = failed test case n.
`timescale 1ns/1ps
module tb_riscv_tests;
  logic clk = 0, rst;
  cpu dut (.clk(clk), .rst(rst));
  always #5 clk = ~clk;
  int cycles = 0;
  initial begin
    $readmemh("data.hex", dut.u_dmem.mem, 1024);   // .data is linked at 0x1000 = word 1024
    rst = 1; @(posedge clk); #1 rst = 0;
  end
  always @(posedge clk) if (!rst) begin
    cycles++;
    if (dut.mem_write && dut.alu_result == 32'h7f0) begin
      if (dut.rdata2 == 1) $display("PASS (%0d cycles)", cycles);
      else                 $display("FAIL at test case %0d (pc=%0d)", dut.rdata2 >> 1, dut.pc);
      $finish;
    end
    if (cycles > 20000) begin $display("TIMEOUT (pc=%0d, instr=%h)", dut.pc, dut.instr); $finish; end
  end
endmodule
