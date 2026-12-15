`default_nettype none
module register_file(input wire clk, reset, write_en,
    input wire [4:0] rs1, rs2, rd, input wire [31:0] write_data,
    output wire [31:0] read_data1, read_data2);
    reg [31:0] regs [0:31];
    integer i;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i=0;i<32;i=i+1) regs[i] <= 32'b0;
        end else if (write_en && rd != 5'b0) regs[rd] <= write_data;
    end
    assign read_data1 = (rs1 == 0) ? 32'b0 : regs[rs1];
    assign read_data2 = (rs2 == 0) ? 32'b0 : regs[rs2];
endmodule
`default_nettype wire
