module dmem (
        input logic clk,
        input logic we,
        input logic [3:0] be,
        input logic [31:0] addr,
        input logic [31:0] wdata,
       output logic [31:0] rdata
);
logic [31:0] mem [0:4095];
always_ff @(posedge clk) begin
        if (we && be[0]) mem[addr[13:2]][7:0]   <= wdata[7:0];
        if (we && be[1]) mem[addr[13:2]][15:8]  <= wdata[15:8];
        if (we && be[2]) mem[addr[13:2]][23:16] <= wdata[23:16];
        if (we && be[3]) mem[addr[13:2]][31:24] <= wdata[31:24];
end
assign rdata = mem[addr[13:2]];
endmodule
