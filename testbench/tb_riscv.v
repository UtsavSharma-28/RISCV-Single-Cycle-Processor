`timescale 1ns/1ps
`default_nettype none
module tb_riscv;
    reg clk=0, reset=1;
    wire [31:0] pc,instruction,alu_result,writeback;
    wire reg_write_commit,mem_write_commit,branch_taken;
    integer cycles=0, checks=0, errors=0;
    riscv_top dut(clk,reset,pc,instruction,alu_result,writeback,reg_write_commit,mem_write_commit,branch_taken);
    always #5 clk=~clk;
    task step;
        input [31:0] expected_pc;
        begin
            @(posedge clk); #1; cycles=cycles+1; checks=checks+1;
            if(pc !== expected_pc) begin
                $display("FAIL cycle %0d: PC=%h expected=%h",cycles,pc,expected_pc); errors=errors+1;
            end
        end
    endtask
    task check_reg;
        input [4:0] index;
        input [31:0] expected;
        begin
            checks=checks+1;
            if(dut.u_regs.regs[index] !== expected) begin
                $display("FAIL cycle %0d: x%0d=%h expected=%h",cycles,index,dut.u_regs.regs[index],expected); errors=errors+1;
            end
        end
    endtask
    task check_mem;
        input [5:0] index;
        input [31:0] expected;
        begin
            checks=checks+1;
            if(dut.u_dmem.mem[index] !== expected) begin
                $display("FAIL cycle %0d: mem[%0d]=%h expected=%h",cycles,index,dut.u_dmem.mem[index],expected); errors=errors+1;
            end
        end
    endtask
    initial begin
        // Inline test program avoids simulator-dependent working directory paths.
        #1;
        dut.u_imem.mem[0] = 32'h00a00093; // addi x1, x0, 10
        dut.u_imem.mem[1] = 32'h01400113; // addi x2, x0, 20
        dut.u_imem.mem[2] = 32'h002081b3; // add x3, x1, x2
        dut.u_imem.mem[3] = 32'h40110233; // sub x4, x2, x1
        dut.u_imem.mem[4] = 32'h0020f2b3; // and x5, x1, x2
        dut.u_imem.mem[5] = 32'h0020e333; // or x6, x1, x2
        dut.u_imem.mem[6] = 32'h00302223; // sw x3, 4(x0)
        dut.u_imem.mem[7] = 32'h00402383; // lw x7, 4(x0)
        dut.u_imem.mem[8] = 32'h00718463; // beq x3, x7, +8
        dut.u_imem.mem[9] = 32'h06300413; // addi x8, x0, 99 (skipped)
        dut.u_imem.mem[10] = 32'hffd00413; // addi x8, x0, -3
        dut.u_imem.mem[11] = 32'h00208463; // beq x1, x2, +8 (not taken)
        dut.u_imem.mem[12] = 32'h00700493; // addi x9, x0, 7
        dut.u_imem.mem[13] = 32'h07b00013; // addi x0, x0, 123 (ignored)
        dut.u_imem.mem[14] = 32'h00200513; // addi x10, x0, 2
        dut.u_imem.mem[15] = 32'hfff50513; // addi x10, x10, -1
        dut.u_imem.mem[16] = 32'h00050463; // beq x10, x0, +8
        dut.u_imem.mem[17] = 32'hfe000ce3; // beq x0, x0, -8
        dut.u_imem.mem[18] = 32'h00802423; // sw x8, 8(x0)
        dut.u_imem.mem[19] = 32'h00802583; // lw x11, 8(x0)
        dut.u_imem.mem[20] = 32'h00100613; // addi x12, x0, 1
        dut.u_imem.mem[21] = 32'h00000000; // unsupported encoding (ignored)
        dut.u_imem.mem[22] = 32'h00900713; // addi x14, x0, 9
        dut.u_imem.mem[23] = 32'h00202703; // lw x14, 2(x0) (misaligned; ignored)
        dut.u_imem.mem[24] = 32'h00302123; // sw x3, 2(x0) (misaligned; ignored)
        dut.u_imem.mem[25] = 32'h00402783; // lw x15, 4(x0)
        dut.u_imem.mem[26] = 32'h00000063; // beq x0, x0, 0 (terminal loop)
        repeat(2) @(negedge clk);
        reset=0;
        check_reg(5'd0,32'd0);
        check_mem(6'd0,32'd0);
        step(32'd4); check_reg(5'd1,32'h0000000a);
        step(32'd8); check_reg(5'd2,32'h00000014);
        step(32'd12); check_reg(5'd3,32'h0000001e);
        step(32'd16); check_reg(5'd4,32'h0000000a);
        step(32'd20); check_reg(5'd5,32'h00000000);
        step(32'd24); check_reg(5'd6,32'h0000001e);
        step(32'd28);
        check_mem(6'd1,32'd30);
        step(32'd32); check_reg(5'd7,32'h0000001e);
        step(32'd40); check_reg(5'd8,32'h00000000);
        step(32'd44); check_reg(5'd8,32'hfffffffd);
        step(32'd48);
        step(32'd52); check_reg(5'd9,32'h00000007);
        step(32'd56); check_reg(5'd0,32'h00000000);
        step(32'd60); check_reg(5'd10,32'h00000002);
        step(32'd64); check_reg(5'd10,32'h00000001);
        step(32'd68);
        step(32'd60);
        step(32'd64); check_reg(5'd10,32'h00000000);
        step(32'd72);
        step(32'd76);
        check_mem(6'd2,32'hfffffffd);
        step(32'd80); check_reg(5'd11,32'hfffffffd);
        step(32'd84); check_reg(5'd12,32'h00000001);
        step(32'd88);
        step(32'd92); check_reg(5'd14,32'h00000009);
        step(32'd96); check_reg(5'd14,32'h00000009);
        step(32'd100);
        check_mem(6'd0,32'd0); check_mem(6'd1,32'd30);
        step(32'd104); check_reg(5'd15,32'h0000001e);
        step(32'd104);
        if(errors==0) $display("PASS: %0d cycles, %0d checks, 0 errors",cycles,checks);
        else $display("FAIL: %0d cycles, %0d checks, %0d errors",cycles,checks,errors);
        $finish;
    end
    initial begin
        #2000;
        $display("FAIL: simulation timeout");
        $finish;
    end
endmodule
`default_nettype wire
