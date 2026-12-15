`default_nettype none
module alu(input wire [31:0] a,b, input wire [3:0] operation,
    output reg [31:0] result, output wire zero);
    always @* begin
        case(operation)
            4'b0000: result=a&b;
            4'b0001: result=a|b;
            4'b0010: result=a+b;
            4'b0110: result=a-b;
            default: result=32'b0;
        endcase
    end
    assign zero = (result == 32'b0);
endmodule
`default_nettype wire
