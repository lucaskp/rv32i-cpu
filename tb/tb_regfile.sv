// Testbench for the register file.
`timescale 1ns/1ps

module tb_regfile;
    logic        clk = 0, we;
    logic [4:0]  raddr1, raddr2, waddr;
    logic [31:0] wdata, rdata1, rdata2;
    int          errors = 0;

    regfile dut (.*);   // .* connects ports to signals with the same names

    always #5 clk = ~clk;

    task automatic write(input logic [4:0] addr, input logic [31:0] data);
        we = 1; waddr = addr; wdata = data;
        @(posedge clk); #1;
        we = 0;
    endtask

    task automatic expect_read(input logic [4:0] addr, input logic [31:0] expected);
        raddr1 = addr; raddr2 = addr; #1;
        if (rdata1 !== expected || rdata2 !== expected) begin
            $display("FAIL x%0d: rdata1=%h rdata2=%h expected=%h",
                     addr, rdata1, rdata2, expected);
            errors++;
        end
    endtask

    initial begin
        we = 0; waddr = 0; wdata = 0;
        write(5'd1,  32'hDEADBEEF);  expect_read(5'd1,  32'hDEADBEEF);
        write(5'd31, 32'h12345678);  expect_read(5'd31, 32'h12345678);
        expect_read(5'd1, 32'hDEADBEEF);           // x1 kept its value
        write(5'd0,  32'hFFFFFFFF);  expect_read(5'd0, 32'd0);  // x0 stays 0
        // No write when we=0: x2 must keep its old value
        write(5'd2, 32'h0000AAAA);
        we = 0; waddr = 5'd2; wdata = 32'hBAD; @(posedge clk); #1;
        expect_read(5'd2, 32'h0000AAAA);
        // TODO: test reading two DIFFERENT registers at once on rdata1/rdata2.

        if (errors == 0) $display("PASS: register file tests");
        else             $display("%0d register file test(s) failed", errors);
        $finish;
    end
endmodule
