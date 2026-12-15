`default_nettype none
module data_memory(input wire clk, reset, mem_write, mem_read,
    input wire [31:0] address, write_data, output wire [31:0] read_data,
    output wire address_valid);
    reg [31:0] mem [0:63];
    integer i;
    assign address_valid=(address[31:8]==24'b0 && address[1:0]==2'b0);
    always @(posedge clk or posedge reset) begin
        if(reset) begin
            for(i=0;i<64;i=i+1) mem[i]<=32'b0;
        end else if(mem_write && address_valid) mem[address[7:2]]<=write_data;
    end
    assign read_data=(mem_read && address_valid) ? mem[address[7:2]] : 32'b0;
endmodule
`default_nettype wire
