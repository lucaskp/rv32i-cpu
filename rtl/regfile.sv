module regfile (
        input logic clk,
        input logic we,
        input logic [4:0] raddr1,
        input logic [4:0] raddr2,
        input logic [4:0] waddr,
        input logic [31:0] wdata,
        output logic [31:0] rdata1,
        output logic [31:0] rdata2
);
logic [31:0] regs [31:0];
always_ff @(posedge clk) begin
        if (we && waddr != 0) regs[waddr] <= wdata;
end

assign rdata1 = raddr1 == 0 ? 0 : regs[raddr1];
assign rdata2 = raddr2 == 0  ? 0 : regs[raddr2];

endmodule
