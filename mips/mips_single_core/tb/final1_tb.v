`timescale 1ns/1ps
// Self-checking testbench for program.hex (RV32I full test)
module riscv_full_tb;
    reg clk = 0, rst = 1;
    riscv_top DUT (.clk(clk), .rst(rst));
    always #5 clk = ~clk;
    initial begin rst = 1; #12 rst = 0; end

    reg [31:0] expected [0:28];
    integer i, errors;
    initial begin
        expected[0] = 32'h0000000d;
        expected[1] = 32'h00000007;
        expected[2] = 32'h00000002;
        expected[3] = 32'h0000000b;
        expected[4] = 32'h00000009;
        expected[5] = 32'h00000050;
        expected[6] = 32'h00000001;
        expected[7] = 32'hffffffff;
        expected[8] = 32'h00000001;
        expected[9] = 32'h00000000;
        expected[10] = 32'h0000006e;
        expected[11] = 32'h00000002;
        expected[12] = 32'h0000000f;
        expected[13] = 32'h00000005;
        expected[14] = 32'h00000001;
        expected[15] = 32'h00000001;
        expected[16] = 32'h000000a0;
        expected[17] = 32'h00000005;
        expected[18] = 32'hfffffffd;
        expected[19] = 32'h12345000;
        expected[20] = 32'h000010ac;
        expected[21] = 32'h0000000d;
        expected[22] = 32'h00000050;
        expected[23] = 32'h00000000;
        expected[24] = 32'h0000000c;
        expected[25] = 32'h00000150;
        expected[26] = 32'h0000015c;
        expected[27] = 32'h0000000c;
        expected[28] = 32'h0000000f;
    end

    // program needs 101 instructions; run extra cycles for safety
    initial begin
        #(12 + 10*111);
        errors = 0;
        for (i = 0; i < 29; i = i + 1) begin
            if (DUT.DMEM.memory[i] === expected[i])
                $display("PASS mem[%0d] = %h", i, DUT.DMEM.memory[i]);
            else begin
                $display("FAIL mem[%0d] = %h  expected %h", i, DUT.DMEM.memory[i], expected[i]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("ALL 29 CHECKS PASSED");
        else             $display("%0d CHECKS FAILED", errors);
        $finish;
    end
endmodule