`default_nettype none
module program_counter(input wire clk, reset, input wire [31:0] next_pc, output reg [31:0] pc);
    always @(posedge clk or posedge reset)
        if (reset) pc <= 32'b0; else pc <= next_pc;
endmodule
`default_nettype wire
