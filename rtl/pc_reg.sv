module pc_reg (
       input logic clk,
       input logic rst,
       input logic pc_sel,
       input logic [31:0] target,
       output logic [31:0] pc
);
logic [31:0] pc_next;
assign pc_next = pc_sel ? target : pc + 4;
always_ff @(posedge clk) begin 
        if (rst) pc <= 0;
        else pc <= pc_next;
end
endmodule
