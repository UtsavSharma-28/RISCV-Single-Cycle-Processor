`default_nettype none
module branch_logic(input wire branch, zero, valid, input wire [31:0] target,
    output wire take_branch);
    // RV32I without compressed instructions requires word-aligned branch targets.
    assign take_branch=branch && zero && valid && (target[1:0]==2'b0);
endmodule
`default_nettype wire
