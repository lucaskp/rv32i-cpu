module tb_branch_unit;
    logic [2:0] funct3; logic [31:0] a, b; logic take;
    int errors = 0;
    branch_unit dut (.*);
    task check(input [2:0] f, input [31:0] x, input [31:0] y, input exp, input string name);
        funct3 = f; a = x; b = y; #1;
        if (take !== exp) begin
            $display("FAIL %-28s got take=%b expected %b", name, take, exp); errors++;
        end else $display("pass %s", name);
    endtask
    initial begin
        check(3'b000, 5, 5, 1, "beq  5 == 5");
        check(3'b000, 5, 6, 0, "beq  5 vs 6");
        check(3'b001, 5, 6, 1, "bne  5 != 6");
        check(3'b001, 7, 7, 0, "bne  7 vs 7");
        check(3'b100, -1, 1, 1, "blt  -1 < 1 (signed)");
        check(3'b100, 1, -1, 0, "blt  1 vs -1 (signed)");
        check(3'b101, 3, 3, 1, "bge  3 >= 3");
        check(3'b101, -5, 2, 0, "bge  -5 vs 2 (signed)");
        check(3'b110, 1, 32'hFFFFFFFF, 1, "bltu 1 < 0xFFFFFFFF");
        check(3'b110, 32'hFFFFFFFF, 1, 0, "bltu 0xFFFFFFFF vs 1");
        check(3'b111, 32'hFFFFFFFF, 1, 1, "bgeu 0xFFFFFFFF >= 1");
        check(3'b111, 0, 1, 0, "bgeu 0 vs 1");
        check(3'b010, 5, 5, 0, "unused funct3 -> not taken");
        // big values: only the upper bits differ
        check(3'b000, 32'h00000020, 0, 0, "beq  0x20 vs 0");
        check(3'b001, 32'h12340000, 0, 1, "bne  0x12340000 != 0");
        check(3'b110, 32'h00000100, 1, 0, "bltu 0x100 vs 1");
        check(3'b100, 32'h80000000, 1, 1, "blt  most-negative < 1");
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("%0d FAILED", errors);
        $finish;
    end
endmodule
