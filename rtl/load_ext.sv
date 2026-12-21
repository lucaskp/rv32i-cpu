// load_ext: picks the right byte or halfword out of the 32-bit word
// that dmem returns, and extends it to 32 bits.
// Lucao writes the body.
//
// funct3 | instr | result
// 000    | lb    | 1 byte,  sign-extended
// 001    | lh    | 2 bytes, sign-extended
// 010    | lw    | the whole word
// 100    | lbu   | 1 byte,  zero-extended
// 101    | lhu   | 2 bytes, zero-extended
//
// byte_off = addr[1:0] says WHICH byte in the word (0 = bits [7:0], 1 = [15:8], ...)
module load_ext (
    input  logic [2:0]  funct3,
    input  logic [1:0]  byte_off,
    input  logic [31:0] word,      // what dmem read
    output logic [31:0] result     // what goes to the register
);

    logic [7:0]  b;     // the chosen byte
    logic [15:0] h;     // the chosen halfword

    always_comb begin
        // 1. pick the byte
        case (byte_off)
            2'd0:  b = word[7:0];
            2'b01: b = word[15:8];
            2'b10: b = word[23:16];
            2'b11: b = word[31:24];
        endcase

        // 2. pick the half
        h = byte_off[1] ? word[31:16] : word[15:0];

        // 3. build the result
        result = word;             // default = lw
        case (funct3)
            3'b000: result = {{24{b[7]}}, b};    // lb:  sign-extend b
            3'b001: result = {{16{h[15]}}, h};   // lh:  sign-extend h
            3'b100: result = {{24{1'b0}}, b};    // lbu: zero-extend b
            3'b101: result = {{16{1'b0}}, h};    // lhu: zero-extend h
        endcase
    end

endmodule
