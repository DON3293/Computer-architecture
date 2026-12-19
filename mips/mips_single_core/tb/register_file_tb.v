`timescale 1ns / 1ps

module register_file_tb;

reg clk;
reg reset;
reg reg_write;

reg [4:0] read_reg1;
reg [4:0] read_reg2;
reg [4:0] write_reg;

reg [31:0] write_data;

wire [31:0] read_data1;
wire [31:0] read_data2;

register_file uut (
    .clk(clk),
    .reset(reset),
    .read_reg1(read_reg1),
    .read_reg2(read_reg2),
    .write_reg(write_reg),
    .write_data(write_data),
    .reg_write(reg_write),
    .read_data1(read_data1),
    .read_data2(read_data2)
);

always #5 clk = ~clk;

initial begin

    clk = 0;
    reset = 1;
    reg_write = 0;

    read_reg1 = 0;
    read_reg2 = 0;
    write_reg = 0;
    write_data = 0;

    #10;
    reset = 0;

    #5;
    reg_write = 1;
    write_reg = 1;
    write_data = 100;

    #10;
    write_reg = 2;
    write_data = 200;

    #10;
    reg_write = 0;
    read_reg1 = 1;
    read_reg2 = 2;

    #5;
    $display("Register 1 = %d", read_data1);
    $display("Register 2 = %d", read_data2);

    #10;
    $finish;

end

endmodule