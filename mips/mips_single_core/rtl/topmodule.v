module riscv_top #(parameter MEM_WORDS = 256)(input clk,input rst);
reg[31:0] pc;
wire[31:0] pc_next;
wire[31:0] pc_plus4;
wire[31:0] pc_target;
wire  pc_src;

assign pc_plus4 = pc+32'd4;


always@(posedge clk or posedge rst )begin
if (rst) pc<=32'd0;
else  pc<=pc_next;
end

assign pc_next = pc_src ? pc_target : pc_plus4;

wire [31:0] instr;
instr_mem #(.MEM_WORDS(MEM_WORDS)) IMEM (.addr(pc),.instr(instr));

wire [6:0] opcode = instr[6:0];
    wire [4:0] rd     = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1    = instr[19:15];
    wire [4:0] rs2    = instr[24:20];
    wire [6:0] funct7 = instr[31:25];


 wire        reg_write;
    wire [1:0] alu_src_a_sel;
    wire        alu_src_b_sel;
    wire        mem_write;
    wire [1:0] result_src;
    wire        branch;
    wire        jump;
    wire [1:0] alu_op;
    wire [2:0] imm_src;


control_unit CTRL (
        .opcode(opcode), .reg_write(reg_write),
        .alu_src_a(alu_src_a_sel), .alu_src_b(alu_src_b_sel),
        .mem_write(mem_write), .result_src(result_src),
        .branch(branch), .jump(jump), .alu_op(alu_op), .imm_src(imm_src)
    );

    wire [3:0] alu_ctrl;
    alu_control ALUCTRL (
        .alu_op(alu_op), .funct3(funct3), .funct7(funct7),
        .opcode5(opcode[5]), .alu_ctrl(alu_ctrl)
    );

    

// ---------------- Register file ----------------
wire [31:0] rd1, rd2, result;
register_file RF (
    .clk        (clk),
    .reset      (rst),        // top-level rst drives the register file reset
    .read_reg1  (rs1),
    .read_reg2  (rs2),
    .write_reg  (rd),
    .write_data (result),
    .reg_write  (reg_write),
    .read_data1 (rd1),
    .read_data2 (rd2)
);



wire [31:0] imm_ext;
    imm_gen IMMGEN (.instr(instr), .imm_src(imm_src), .imm_ext(imm_ext));


reg [31:0] alu_a;
    always @(*) begin
        case (alu_src_a_sel)
            2'b00: alu_a = rd1;   // rs1
            2'b01: alu_a = pc;    // AUIPC / branch/jal target base
            2'b10: alu_a = 32'b0; // LUI-style zero base
            default: alu_a = rd1;
        endcase
    end
    wire [31:0] alu_b = alu_src_b_sel ? imm_ext : rd2;

    wire [31:0] alu_result;
    wire        alu_zero, alu_lt, alu_ltu;
    alu ALU (
        .a(alu_a), .b(alu_b), .alu_ctrl(alu_ctrl),
        .result(alu_result), .zero(alu_zero), .lt(alu_lt), .ltu(alu_ltu)
    );
reg branch_taken;
always @(*) begin
        case (funct3)
            3'b000: branch_taken = alu_zero;          // BEQ
            3'b001: branch_taken = ~alu_zero;         // BNE
            3'b100: branch_taken = alu_lt;            // BLT
            3'b101: branch_taken = ~alu_lt;           // BGE
            3'b110: branch_taken = alu_ltu;           // BLTU
            3'b111: branch_taken = ~alu_ltu;          // BGEU
            default: branch_taken = 1'b0;
        endcase
    end
    assign pc_src    = jump | (branch & branch_taken);
    assign pc_target = (opcode == 7'b1100111) ? alu_result /*JALR*/
                                                : (pc + imm_ext);       // JAL/branch

        // ---------------- Data memory ----------------
    wire [31:0] mem_rdata;
    data_memory DMEM (
        .clk        (clk),
        .mem_write  (mem_write),
        .address    (alu_result),
        .write_data (rd2),
        .read_data  (mem_rdata)
    );

    // ---------------- Writeback mux ----------------
    reg [31:0] result_r;
    always @(*) begin
        case (result_src)
            2'b00: result_r = alu_result;
            2'b01: result_r = mem_rdata;
            2'b10: result_r = pc_plus4;
            2'b11: result_r = imm_ext;   // LUI
            default: result_r = alu_result;
        endcase
    end
    assign result = result_r;

endmodule







