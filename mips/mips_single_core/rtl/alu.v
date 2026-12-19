// =========================================================
// alu.v - Arithmetic Logic Unit
// Supports base RV32I ops + MUL/DIV (RV32M) for finance math
// =========================================================
module alu #(
    parameter WIDTH = 32
)(
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    input  [3:0]        alu_ctrl,
    output reg [WIDTH-1:0] result,
    output              zero,
    output              lt,      // signed  a < b  (used for BLT/BGE)
    output              ltu      // unsigned a < b (used for BLTU/BGEU)
);
    // ALU control codes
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

    always @(*) begin
        case (alu_ctrl)
            ADD:  result = a + b;
            SUB:  result = a - b;
            AND:  result = a & b;
            OR:   result = a | b;
            XOR:  result = a ^ b;
            SLL:  result = a << b[4:0];
            SRL:  result = a >> b[4:0];
            SRA:  result = $signed(a) >>> b[4:0];
            SLT:  result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            SLTU: result = (a < b) ? 32'd1 : 32'd0;
            MUL:  result = a * b;                 // low 32 bits of product
            DIV:  result = (b == 0) ? 32'hFFFF_FFFF : $signed(a) / $signed(b);
            REM:  result = (b == 0) ? a            : $signed(a) % $signed(b);
            default: result = {WIDTH{1'b0}};
        endcase
    end

    assign zero = (result == {WIDTH{1'b0}});
    assign lt   = ($signed(a) < $signed(b));
    assign ltu  = (a < b);

endmodule
