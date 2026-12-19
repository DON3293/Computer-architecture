`timescale 1ns / 1ps

module alu_tb;

    // Inputs
    reg [31:0] a;
    reg [31:0] b;
    reg [3:0] alu_ctrl;

    // Outputs
    wire [31:0] result;
    wire zero;
    wire lt;
    wire ltu;

    // ALU operation codes
    localparam ADD  = 4'b0000;
    localparam SUB  = 4'b0001;
    localparam AND  = 4'b0010;
    localparam OR   = 4'b0011;
    localparam XOR  = 4'b0100;
    localparam SLL  = 4'b0101;
    localparam SRL  = 4'b0110;
    localparam SRA  = 4'b0111;
    localparam SLT  = 4'b1000;
    localparam SLTU = 4'b1001;
    localparam MUL  = 4'b1010;
    localparam DIV  = 4'b1011;
    localparam REM  = 4'b1100;

    // Instantiate ALU
    alu uut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero),
        .lt(lt),
        .ltu(ltu)
    );

    initial begin

        // Initial values
        a = 0;
        b = 0;
        alu_ctrl = 0;

        // ADD
        #10;
        a = 32'd10;
        b = 32'd5;
        alu_ctrl = ADD;
        #10;
        $display("ADD: %0d + %0d = %0d", a, b, result);

        // SUB
        a = 32'd10;
        b = 32'd10;
        alu_ctrl = SUB;
        #10;
        $display("SUB: %0d - %0d = %0d, ZERO = %b", a, b, result, zero);

        // AND
        a = 32'h0000000C;
        b = 32'h0000000A;
        alu_ctrl = AND;
        #10;
        $display("AND: %h", result);

        // OR
        alu_ctrl = OR;
        #10;
        $display("OR: %h", result);

        // XOR
        alu_ctrl = XOR;
        #10;
        $display("XOR: %h", result);

        // SLL
        a = 32'd5;
        b = 32'd2;
        alu_ctrl = SLL;
        #10;
        $display("SLL: %0d", result);

        // SRL
        a = 32'd20;
        b = 32'd2;
        alu_ctrl = SRL;
        #10;
        $display("SRL: %0d", result);

        // SRA
        a = -32'sd16;
        b = 32'd2;
        alu_ctrl = SRA;
        #10;
        $display("SRA: %0d", $signed(result));

        // SLT - Signed comparison
        a = -32'sd5;
        b = 32'd3;
        alu_ctrl = SLT;
        #10;
        $display("SLT: %0d < %0d = %0d",
                 $signed(a), $signed(b), result);

        // SLTU - Unsigned comparison
        a = 32'hFFFFFFFF;
        b = 32'd1;
        alu_ctrl = SLTU;
        #10;
        $display("SLTU: %0d < %0d = %0d", a, b, result);

        // MUL
        a = 32'd10;
        b = 32'd5;
        alu_ctrl = MUL;
        #10;
        $display("MUL: %0d * %0d = %0d", a, b, result);

        // DIV
        a = 32'd20;
        b = 32'd4;
        alu_ctrl = DIV;
        #10;
        $display("DIV: %0d / %0d = %0d", a, b, $signed(result));

        // REM
        a = 32'd17;
        b = 32'd5;
        alu_ctrl = REM;
        #10;
        $display("REM: %0d %% %0d = %0d", a, b, $signed(result));

        // DIVISION BY ZERO
        a = 32'd20;
        b = 32'd0;
        alu_ctrl = DIV;
        #10;
        $display("DIV BY ZERO: %h", result);

        // REMAINDER BY ZERO
        alu_ctrl = REM;
        #10;
        $display("REM BY ZERO: %0d", result);

        // Direct signed and unsigned comparison outputs
        a = 32'hFFFFFFFF;
        b = 32'd1;
        alu_ctrl = ADD;
        #10;
        $display("SIGNED LT = %b, UNSIGNED LT = %b", lt, ltu);

        #10;
        $finish;

    end

endmodule