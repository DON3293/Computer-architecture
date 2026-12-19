`timescale 1ns / 1ps

module data_memory_tb;

reg clk;
reg mem_write;
reg [31:0] address;
reg [31:0] write_data;

wire [31:0] read_data;

// Module instantiation
data_memory uut (
    .clk(clk),
    .mem_write(mem_write),
    .address(address),
    .write_data(write_data),
    .read_data(read_data)
);

// Clock generation
always #5 clk = ~clk;

initial begin

    // Initialize signals
    clk = 0;
    mem_write = 0;
    address = 0;
    write_data = 0;

    // TEST 1: Write 100 to address 0
    #10;
    mem_write = 1;
    address = 32'd0;
    write_data = 32'd100;

    #10;
    mem_write = 0;

    // TEST 2: Read address 0
    #5;
    $display("Address 0 = %d", read_data);

    // TEST 3: Write 200 to address 4
    #5;
    mem_write = 1;
    address = 32'd4;
    write_data = 32'd200;

    #10;
    mem_write = 0;

    // TEST 4: Read address 4
    #5;
    $display("Address 4 = %d", read_data);

    // TEST 5: Write 300 to address 8
    #5;
    mem_write = 1;
    address = 32'd8;
    write_data = 32'd300;

    #10;
    mem_write = 0;

    // TEST 6: Read address 8
    #5;
    $display("Address 8 = %d", read_data);

    #10;
    $finish;

end

endmodule