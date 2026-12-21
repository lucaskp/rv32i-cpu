module tb_load_ext;
    logic [2:0] funct3; logic [1:0] byte_off; logic [31:0] word, result;
    int errors = 0;
    load_ext dut (.*);
    task check(input [2:0] f, input [1:0] off, input [31:0] exp, input string name);
        funct3 = f; byte_off = off; #1;
        if (result !== exp) begin $display("FAIL %-22s got %h expected %h", name, result, exp); errors++; end
        else $display("pass %-22s = %h", name, result);
    endtask
    initial begin
        word = 32'h80F07F12;   // bytes, low to high: 12, 7F, F0, 80
        check(3'b010, 0, 32'h80F07F12, "lw");
        check(3'b000, 0, 32'h00000012, "lb  byte 0 (0x12)");
        check(3'b000, 1, 32'h0000007F, "lb  byte 1 (0x7F)");
        check(3'b000, 2, 32'hFFFFFFF0, "lb  byte 2 (0xF0) neg");
        check(3'b000, 3, 32'hFFFFFF80, "lb  byte 3 (0x80) neg");
        check(3'b100, 2, 32'h000000F0, "lbu byte 2 (0xF0)");
        check(3'b100, 3, 32'h00000080, "lbu byte 3 (0x80)");
        check(3'b001, 0, 32'h00007F12, "lh  half 0 (0x7F12)");
        check(3'b001, 2, 32'hFFFF80F0, "lh  half 1 (0x80F0) neg");
        check(3'b101, 2, 32'h000080F0, "lhu half 1 (0x80F0)");
        check(3'b101, 0, 32'h00007F12, "lhu half 0 (0x7F12)");
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("%0d FAILED", errors);
        $finish;
    end
endmodule
