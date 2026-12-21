// Shared definitions. A package lets every module use the same names.
package defs;
    // ALU operation codes. These are YOUR internal encoding, not RISC-V's.
    // Later, the decoder will turn RISC-V funct3/funct7 bits into these.
    typedef enum logic [3:0] {
        ALU_ADD  = 4'd0,
        ALU_SUB  = 4'd1,
        ALU_AND  = 4'd2,
        ALU_OR   = 4'd3,
        ALU_XOR  = 4'd4,
        ALU_SLL  = 4'd5,  // shift left logical
        ALU_SRL  = 4'd6,  // shift right logical (fill with 0s)
        ALU_SRA  = 4'd7,  // shift right arithmetic (fill with sign bit)
        ALU_SLT  = 4'd8,  // set if a < b, signed
        ALU_SLTU = 4'd9   // set if a < b, unsigned
    } alu_op_t;
endpackage
