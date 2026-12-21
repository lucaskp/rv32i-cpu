module tb_store_prep;
    logic [2:0] funct3; logic [1:0] byte_off; logic [31:0] data, wdata; logic [3:0] be;
    int errors = 0;
    store_prep dut (.*);
    task check(input [2:0] f, input [1:0] off, input [31:0] exp_w, input [3:0] exp_be, input string name);
        funct3 = f; byte_off = off; #1;
        if (wdata !== exp_w || be !== exp_be) begin
            $display("FAIL %-16s got wdata=%h be=%b, expected wdata=%h be=%b", name, wdata, be, exp_w, exp_be); errors++;
        end else $display("pass %-16s wdata=%h be=%b", name, wdata, be);
    endtask
    initial begin
        data = 32'h1234ABCD;
        check(3'b010, 0, 32'h1234ABCD, 4'b1111, "sw  @+0");
        check(3'b000, 0, 32'hCDCDCDCD, 4'b0001, "sb  @+0");
        check(3'b000, 1, 32'hCDCDCDCD, 4'b0010, "sb  @+1");
        check(3'b000, 2, 32'hCDCDCDCD, 4'b0100, "sb  @+2");
        check(3'b000, 3, 32'hCDCDCDCD, 4'b1000, "sb  @+3");
        check(3'b001, 0, 32'hABCDABCD, 4'b0011, "sh  @+0");
        check(3'b001, 2, 32'hABCDABCD, 4'b1100, "sh  @+2");
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("%0d FAILED", errors);
        $finish;
    end
endmodule
