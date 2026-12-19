module program_counter (
    input clk,
    input reset,
    output reg [31:0] pc,
    output wire [31:0] pc_plus4
);

    // PC register
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            pc <= 32'b0;
        else
            pc <= pc_plus4;
    end

    // PC + 4 adder
    assign pc_plus4 = pc + 32'd4;

endmodule