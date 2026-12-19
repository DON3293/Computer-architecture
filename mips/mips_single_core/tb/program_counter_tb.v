`timescale 1ns / 1ps

module program_counter_tb;

    reg clk;
    reg reset;

    wire [31:0] pc;
    wire [31:0] pc_plus4;

    program_counter uut (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .pc_plus4(pc_plus4)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        #1;
        $display("Reset: PC = %d, PC+4 = %d", pc, pc_plus4);

        #9;
        reset = 0;

        repeat (5) begin
            @(posedge clk);
            #1;
            $display("PC = %d, PC+4 = %d", pc, pc_plus4);
        end

        $finish;
    end

endmodule