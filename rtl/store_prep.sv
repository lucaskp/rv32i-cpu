// store_prep: gets store data and byte enables ready for dmem.
// Lucao writes the body.
//
// funct3 | instr | wdata sent to dmem          | byte enables (be)
// 000    | sb    | the low byte, copied 4x      | 4'b0001 shifted left by byte_off
// 001    | sh    | the low half, copied 2x      | 4'b0011 shifted left by byte_off
// 010    | sw    | the whole register           | 4'b1111
module store_prep (
    input  logic [2:0]  funct3,
    input  logic [1:0]  byte_off,   // addr[1:0]
    input  logic [31:0] data,       // rs2's value
    output logic [31:0] wdata,      // to dmem
    output logic [3:0]  be          // byte enables: be[i] = 1 means write spot i
);

    always_comb begin
        wdata = data;
        be = 0;
        case (funct3)
            3'b000: begin                       // sb
                wdata = {4{data[7:0]}};
                be    = 4'b0001 << byte_off;
            end
            3'b001: begin                       // sh
                wdata = {2{data[15:0]}};
                be    = 4'b0011 << byte_off;
            end
            3'b010: begin                       // sw
                be    = 4'b1111;
            end
        endcase
    end

endmodule
