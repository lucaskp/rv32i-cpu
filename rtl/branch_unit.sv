module branch_unit (
        input logic [2:0] funct3,
        input logic [31:0] a, b,
        output logic take
);

always_comb begin
       take = 0;
       case(funct3)
            3'b000: take = a == b;
            3'b001: take = a != b;
            3'b100: take = $signed(a) < $signed(b);
            3'b101: take = $signed(a) >= $signed(b);
            3'b110: take = a < b;
            3'b111: take = a >= b;
            endcase
end
endmodule
