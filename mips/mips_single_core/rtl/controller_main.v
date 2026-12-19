// =========================================================
// Decodes the opcode field into datapath control signals.
// =========================================================
module control_unit(
    input      [6:0] opcode,
    output reg        reg_write,
    output reg [1:0] alu_src_a,   // 00=rs1  01=PC   10=zero
    output reg        alu_src_b,   // 0=rs2   1=imm
    output reg        mem_write,
    output reg [1:0] result_src,  // 00=ALU  01=MemData 10=PC+4  11=imm(LUI)
    output reg        branch,
    output reg        jump,
    output reg [1:0] alu_op,
    output reg [2:0] imm_src      // selects immediate format for imm_gen
);
    // opcode map
    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011; // addi, slti, andi, ori, xori, slli, srli, srai
    localparam OP_LOAD   = 7'b0000011; // lw
    localparam OP_STORE  = 7'b0100011; // sw
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;

    // imm_src encoding: 000=I 001=S 010=B 011=U 100=J
    always @(*) begin
        // safe defaults (turns into a NOP-ish state on unknown opcode)
        reg_write  = 1'b0;
        alu_src_a  = 2'b00;
        alu_src_b  = 1'b0;
        mem_write  = 1'b0;
        result_src = 2'b00;
        branch     = 1'b0;
        jump       = 1'b0;
        alu_op     = 2'b00;
        imm_src    = 3'b000;

        case (opcode)
            OP_RTYPE: begin
                reg_write = 1'b1; alu_src_a = 2'b00; alu_src_b = 1'b0;
                result_src = 2'b00; alu_op = 2'b10;
            end
            OP_ITYPE: begin
                reg_write = 1'b1; alu_src_a = 2'b00; alu_src_b = 1'b1;
                result_src = 2'b00; alu_op = 2'b10; imm_src = 3'b000;
            end
            OP_LOAD: begin
                reg_write = 1'b1; alu_src_a = 2'b00; alu_src_b = 1'b1;
                result_src = 2'b01; alu_op = 2'b00; imm_src = 3'b000;
            end
            OP_STORE: begin
                mem_write = 1'b1; alu_src_a = 2'b00; alu_src_b = 1'b1;
                alu_op = 2'b00; imm_src = 3'b001;
            end
            OP_BRANCH: begin
                branch = 1'b1; alu_src_a = 2'b00; alu_src_b = 1'b0;
                alu_op = 2'b01; imm_src = 3'b010;
            end
            OP_LUI: begin
                reg_write = 1'b1; result_src = 2'b11; imm_src = 3'b011;
            end
            OP_AUIPC: begin
                reg_write = 1'b1; alu_src_a = 2'b01; alu_src_b = 1'b1;
                result_src = 2'b00; alu_op = 2'b00; imm_src = 3'b011;
            end
            OP_JAL: begin
                reg_write = 1'b1; jump = 1'b1; result_src = 2'b10;
                imm_src = 3'b100;
            end
            OP_JALR: begin
                reg_write = 1'b1; jump = 1'b1; result_src = 2'b10;
                alu_src_a = 2'b00; alu_src_b = 1'b1; alu_op = 2'b00;
                imm_src = 3'b000;
            end
            default: ; // unknown opcode -> everything stays off (NOP)
        endcase
    end
endmodule
