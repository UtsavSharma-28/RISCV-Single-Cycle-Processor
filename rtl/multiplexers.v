`default_nettype none
module mux2_32(input wire select, input wire [31:0] a,b, output wire [31:0] y);
    assign y=select ? b : a;
endmodule
`default_nettype wire
