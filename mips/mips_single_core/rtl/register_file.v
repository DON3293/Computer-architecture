module register_file (
    input clk,
    input reset,

    // Read addresses
    input [4:0] read_reg1,
    input [4:0] read_reg2,

    // Write address and data
    input [4:0] write_reg,
    input [31:0] write_data,

    // Write enable
    input reg_write,                        //reg_write

    // Read outputs
    output [31:0] read_data1,
    output [31:0] read_data2
);

    // 32 registers, each 32 bits
    reg [31:0] registers [31:0];

    integer i;

    // Reset and write operation
    always @(posedge clk or posedge reset)
    begin
        if (reset)
        begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;
        end

        else if (reg_write && write_reg != 5'b00000)
        begin
            registers[write_reg] <= write_data;
        end
    end

    // Two asynchronous read ports
    assign read_data1 = registers[read_reg1];
    assign read_data2 = registers[read_reg2];

endmodule
