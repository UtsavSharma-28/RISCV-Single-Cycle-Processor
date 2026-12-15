`default_nettype none
module instruction_memory #(parameter INIT_FILE = "") (
    input wire [31:0] address, output wire [31:0] instruction);
    reg [31:0] mem [0:63];
    integer i;
    initial begin
        for (i=0;i<64;i=i+1) mem[i] = 32'h00000013; // ADDI x0,x0,0
        if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
    end
    // 64 words, byte addresses 0..252. Asynchronous read.
    assign instruction = (address[31:8] == 24'b0 && address[1:0] == 2'b0)
                       ? mem[address[7:2]] : 32'b0;
endmodule
`default_nettype wire
