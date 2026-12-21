module tb_dmem;
    logic clk = 0, we; logic [3:0] be; logic [31:0] addr, wdata, rdata;
    int errors = 0;
    dmem dut (.*);
    always #5 clk = ~clk;
    task write(input [31:0] a, input [31:0] d, input [3:0] e);
        addr = a; wdata = d; be = e; we = 1; @(posedge clk); #1; we = 0;
    endtask
    task expect_word(input [31:0] a, input [31:0] exp, input string name);
        addr = a; #1;
        if (rdata !== exp) begin $display("FAIL %-26s got %h expected %h", name, rdata, exp); errors++; end
        else $display("pass %-26s = %h", name, rdata);
    endtask
    initial begin
        we = 0;
        write(32'h100, 32'h80F07F12, 4'b1111); expect_word(32'h100, 32'h80F07F12, "sw full word");
        write(32'h101, 32'hABABABAB, 4'b0010); expect_word(32'h100, 32'h80F0AB12, "sb spot 1 only");
        write(32'h103, 32'h55555555, 4'b1000); expect_word(32'h100, 32'h55F0AB12, "sb spot 3 only");
        write(32'h100, 32'hBEEFBEEF, 4'b0011); expect_word(32'h100, 32'h55F0BEEF, "sh low half only");
        write(32'h102, 32'hCAFECAFE, 4'b1100); expect_word(32'h100, 32'hCAFEBEEF, "sh high half only");
        write(32'h100, 32'hFFFFFFFF, 4'b0000); expect_word(32'h100, 32'hCAFEBEEF, "be=0000 writes nothing");
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("%0d FAILED", errors);
        $finish;
    end
endmodule
