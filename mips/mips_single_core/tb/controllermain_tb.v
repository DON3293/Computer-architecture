// =========================================================
// control_unit_tb.v
// Self-checking testbench for control_unit
// Run (Icarus):  iverilog -o tb control_unit.v control_unit_tb.v && vvp tb
// =========================================================
`timescale 1ns/1ps

module control_unit_tb;

    // DUT signals
    reg  [6:0] opcode;
    wire       reg_write;
    wire [1:0] alu_src_a;
    wire       alu_src_b;
    wire       mem_write;
    wire [1:0] result_src;
    wire       branch;
    wire       jump;
    wire [1:0] alu_op;
    wire [2:0] imm_src;

    // DUT
    control_unit dut (
        .opcode     (opcode),
        .reg_write  (reg_write),
        .alu_src_a  (alu_src_a),
        .alu_src_b  (alu_src_b),
        .mem_write  (mem_write),
        .result_src (result_src),
        .branch     (branch),
        .jump       (jump),
        .alu_op     (alu_op),
        .imm_src    (imm_src)
    );

    // Opcodes
    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;

    integer pass_count = 0;
    integer fail_count = 0;

    // Packed view of all outputs (14 bits)
    wire [13:0] actual = {reg_write, alu_src_a, alu_src_b, mem_write,
                          result_src, branch, jump, alu_op, imm_src};

    // Apply an opcode and compare every output against expected values
    task check;
        input [8*8-1:0] name;
        input [6:0]     op;
        input           e_reg_write;
        input [1:0]     e_alu_src_a;
        input           e_alu_src_b;
        input           e_mem_write;
        input [1:0]     e_result_src;
        input           e_branch;
        input           e_jump;
        input [1:0]     e_alu_op;
        input [2:0]     e_imm_src;
        reg [13:0] expected;
        begin
            opcode   = op;
            expected = {e_reg_write, e_alu_src_a, e_alu_src_b, e_mem_write,
                        e_result_src, e_branch, e_jump, e_alu_op, e_imm_src};
            #5;
            if (actual === expected) begin
                pass_count = pass_count + 1;
                $display("PASS  %-8s op=%b", name, op);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL  %-8s op=%b", name, op);
                $display("      got : rw=%b asa=%b asb=%b mw=%b rs=%b br=%b jmp=%b aop=%b imm=%b",
                         reg_write, alu_src_a, alu_src_b, mem_write,
                         result_src, branch, jump, alu_op, imm_src);
                $display("      want: rw=%b asa=%b asb=%b mw=%b rs=%b br=%b jmp=%b aop=%b imm=%b",
                         e_reg_write, e_alu_src_a, e_alu_src_b, e_mem_write,
                         e_result_src, e_branch, e_jump, e_alu_op, e_imm_src);
            end
        end
    endtask

    integer i;

    initial begin
        $dumpfile("control_unit_tb.vcd");
        $dumpvars(0, control_unit_tb);

        $display("---- control_unit test start ----");

        //     name      opcode    rw  asa   asb mw  rs    br  jmp aop   imm
        check("R-type",  OP_RTYPE,  1, 2'b00, 0, 0, 2'b00, 0, 0, 2'b10, 3'b000);
        check("I-type",  OP_ITYPE,  1, 2'b00, 1, 0, 2'b00, 0, 0, 2'b10, 3'b000);
        check("LOAD",    OP_LOAD,   1, 2'b00, 1, 0, 2'b01, 0, 0, 2'b00, 3'b000);
        check("STORE",   OP_STORE,  0, 2'b00, 1, 1, 2'b00, 0, 0, 2'b00, 3'b001);
        check("BRANCH",  OP_BRANCH, 0, 2'b00, 0, 0, 2'b00, 1, 0, 2'b01, 3'b010);
        check("LUI",     OP_LUI,    1, 2'b00, 0, 0, 2'b11, 0, 0, 2'b00, 3'b011);
        check("AUIPC",   OP_AUIPC,  1, 2'b01, 1, 0, 2'b00, 0, 0, 2'b00, 3'b011);
        check("JAL",     OP_JAL,    1, 2'b00, 0, 0, 2'b10, 0, 1, 2'b00, 3'b100);
        check("JALR",    OP_JALR,   1, 2'b00, 1, 0, 2'b10, 0, 1, 2'b00, 3'b000);

        // Unknown opcodes must behave as NOP (all outputs 0)
        check("UNK-0",   7'b0000000, 0, 2'b00, 0, 0, 2'b00, 0, 0, 2'b00, 3'b000);
        check("UNK-1s",  7'b1111111, 0, 2'b00, 0, 0, 2'b00, 0, 0, 2'b00, 3'b000);
        check("UNK-sys", 7'b1110011, 0, 2'b00, 0, 0, 2'b00, 0, 0, 2'b00, 3'b000); // SYSTEM, unsupported

        // Exhaustive sweep: no output may be X/Z for any of the 128 opcodes,
        // and mem_write / branch / jump must never be asserted together.
        for (i = 0; i < 128; i = i + 1) begin
            opcode = i[6:0];
            #2;
            if (^actual === 1'bx) begin
                fail_count = fail_count + 1;
                $display("FAIL  X/Z on outputs for op=%b", opcode);
            end else if ((mem_write + branch + jump) > 1) begin
                fail_count = fail_count + 1;
                $display("FAIL  conflicting controls for op=%b", opcode);
            end else begin
                pass_count = pass_count + 1;
            end
        end

        $display("---- done: %0d passed, %0d failed ----", pass_count, fail_count);
        if (fail_count == 0) $display("ALL TESTS PASSED");
        else                 $display("SOME TESTS FAILED");
        $finish;
    end

endmodule