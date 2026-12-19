module instr_mem #(
    parameter MEM_WORDS = 256
)(
    input [31:0] addr,
    output [31:0] instr
);

    localparam AW = $clog2(MEM_WORDS);

    reg [31:0] mem [0:MEM_WORDS-1];

    initial begin
    
    $readmemh("C:/Users/donjo/OneDrive/Desktop/mips/mips_single_core/sw/program.hex", mem);
end
 

    assign instr = mem[addr[AW+1:2]];

endmodule