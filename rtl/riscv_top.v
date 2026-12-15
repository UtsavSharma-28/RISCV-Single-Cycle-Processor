`default_nettype none
module riscv_top #(parameter INIT_FILE="test_program.mem") (
    input wire clk, reset,
    output wire [31:0] pc, instruction, alu_result, writeback,
    output wire reg_write_commit, mem_write_commit, branch_taken);
    wire [31:0] next_pc, pc4, target, r1, r2, imm, alu_b, mem_data;
    wire reg_write, mem_read, mem_write, mem_to_reg, alu_src, branch;
    wire opcode_valid, function_valid, valid, zero, addr_valid;
    wire [1:0] alu_op;
    wire [3:0] operation;
    assign valid=opcode_valid && function_valid;
    assign reg_write_commit=!reset && valid && reg_write && (!mem_read || addr_valid) && (instruction[11:7]!=0);
    assign mem_write_commit=!reset && valid && mem_write && addr_valid;
    program_counter u_pc(clk,reset,next_pc,pc);
    pc_plus4 u_pc4(pc,pc4);
    instruction_memory #(.INIT_FILE(INIT_FILE)) u_imem(pc,instruction);
    register_file u_regs(clk,reset,reg_write_commit,instruction[19:15],instruction[24:20],instruction[11:7],writeback,r1,r2);
    immediate_generator u_imm(instruction,imm);
    control_unit u_ctrl(instruction[6:0],reg_write,mem_read,mem_write,mem_to_reg,alu_src,branch,alu_op,opcode_valid);
    alu_control u_aluctrl(alu_op,instruction[31:25],instruction[14:12],operation,function_valid);
    mux2_32 u_alu_mux(alu_src,r2,imm,alu_b);
    alu u_alu(r1,alu_b,operation,alu_result,zero);
    data_memory u_dmem(clk,reset,mem_write_commit,mem_read && valid,alu_result,r2,mem_data,addr_valid);
    mux2_32 u_wb_mux(mem_to_reg,alu_result,mem_data,writeback);
    adder u_target(pc,imm,target);
    branch_logic u_branch(branch,zero,valid && !reset,target,branch_taken);
    mux2_32 u_pc_mux(branch_taken,pc4,target,next_pc);
endmodule
`default_nettype wire
