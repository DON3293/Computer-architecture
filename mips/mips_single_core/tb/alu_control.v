// =========================================================
// alu_control.v
// Turns (ALUOp, funct3, funct7, opcode5) into the 4-bit
// signal the ALU actually needs.
//
// opcode5 = instr[5]  -> 1 for R-type (0110011), 0 for
// I-type ALU-immediate (0010011). This disambiguates
// ADDI (always ADD) from SUB/MUL, which only exist as
// R-type encodings.
// =========================================================
module alu_control(
    input      [1:0] alu_op,
    input      [2:0] funct3,
    input      [6:0] funct7,
    input             opcode5,
    output reg [3:0] alu_ctrl
);
    wire is_alt = funct7[5];              // SUB/SRA style variant bit
    wire is_m   = (funct7 == 7'b0000001); // RV32M (MUL/DIV/REM) - R-type only

    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = 4'b0000; // loads/stores/AUIPC/JAL -> ADD
            2'b01: alu_ctrl = 4'b0001; // branches -> SUB (for beq/bne compare)
            2'b10: begin               // R-type / I-type ALU ops
                case (funct3)
                    3'b000: alu_ctrl = (opcode5 & is_m)              ? 4'b1010 : // MUL
                                        (opcode5 & is_alt)            ? 4'b0001 : // SUB
                                                                          4'b0000;  // ADD/ADDI
                    3'b001: alu_ctrl = 4'b0101; // SLL / SLLI
                    3'b010: alu_ctrl = 4'b1000; // SLT / SLTI
                    3'b011: alu_ctrl = 4'b1001; // SLTU / SLTIU
                    3'b100: alu_ctrl = (opcode5 & is_m) ? 4'b1011 : 4'b0100; // DIV / XOR,XORI
                    3'b101: alu_ctrl = is_alt            ? 4'b0111 : 4'b0110; // SRA / SRL (imm too)
                    3'b110: alu_ctrl = (opcode5 & is_m) ? 4'b1100 : 4'b0011; // REM / OR,ORI
                    3'b111: alu_ctrl = 4'b0010; // AND / ANDI
                    default: alu_ctrl = 4'b0000;
                endcase
            end
            default: alu_ctrl = 4'b0000;
        endcase
    end
endmodule
