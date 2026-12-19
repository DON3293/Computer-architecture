module data_memory (
    input clk,
    input mem_write,
    input [31:0] address,
    input [31:0] write_data,
    output [31:0] read_data
);

    // 256 words, each 32 bits
    reg [31:0] memory [0:255];  //upto 4gb

    // Memory write operation
    always @(posedge clk)
    begin
        if (mem_write)
            memory[address[9:2]] <= write_data;
    end

    // Memory read operation
    assign read_data = memory[address[9:2]];

endmodule