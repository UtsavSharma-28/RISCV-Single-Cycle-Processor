`default_nettype none
module alu_control(input wire [1:0] alu_op, input wire [6:0] funct7,
    input wire [2:0] funct3, output reg [3:0] operation, output reg valid);
    always @* begin
        operation=4'b0010; valid=1;
        case(alu_op)
            2'b00: if(funct3 != 3'b010) valid=0; // word load/store
            2'b01: begin operation=4'b0110; if(funct3 != 3'b000) valid=0; end
            2'b11: if(funct3 != 3'b000) valid=0; // ADDI, immediate upper bits not funct7
            2'b10: begin
                case({funct7,funct3})
                    10'b0000000_000: operation=4'b0010;
                    10'b0100000_000: operation=4'b0110;
                    10'b0000000_111: operation=4'b0000;
                    10'b0000000_110: operation=4'b0001;
                    default: valid=0;
                endcase
            end
            default: valid=0;
        endcase
    end
endmodule
`default_nettype wire
