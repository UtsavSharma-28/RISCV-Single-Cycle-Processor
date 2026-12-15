`default_nettype none
module pc_plus4(input wire [31:0] pc, output wire [31:0] next_pc);
    assign next_pc = pc + 32'd4;
endmodule
`default_nettype wire
