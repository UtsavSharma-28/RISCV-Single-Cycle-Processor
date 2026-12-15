`default_nettype none
module control_unit(input wire [6:0] opcode,
    output reg reg_write, mem_read, mem_write, mem_to_reg, alu_src, branch,
    output reg [1:0] alu_op, output reg opcode_valid);
    always @* begin
        reg_write=0; mem_read=0; mem_write=0; mem_to_reg=0; alu_src=0; branch=0;
        alu_op=2'b00; opcode_valid=1;
        case(opcode)
            7'b0110011: begin reg_write=1; alu_op=2'b10; end // R-type
            7'b0010011: begin reg_write=1; alu_src=1; alu_op=2'b11; end // ADDI
            7'b0000011: begin reg_write=1; mem_read=1; mem_to_reg=1; alu_src=1; end // LW
            7'b0100011: begin mem_write=1; alu_src=1; end // SW
            7'b1100011: begin branch=1; alu_op=2'b01; end // BEQ
            default: opcode_valid=0;
        endcase
    end
endmodule
`default_nettype wire
