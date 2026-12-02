module tb_arm_decode;
    logic [31:0] instruction;
    logic [3:0] flags;
    wire valid;
    wire reg_write;
    wire update_flags;
    wire [3:0] rn, rm, rd;
    wire [3:0] alu_opcode;
    wire [11:0] operand2;
    wire operand2_immediate;
    wire branch;
    wire [31:0] branch_offset;
    wire branch_link;

    arm_decode dut (
        .instruction(instruction), .flags(flags), .valid(valid),
        .reg_write(reg_write), .update_flags(update_flags),
        .rn(rn), .rm(rm), .rd(rd), .alu_opcode(alu_opcode),
        .operand2(operand2), .operand2_immediate(operand2_immediate),
        .branch(branch), .branch_offset(branch_offset), .branch_link(branch_link)
    );

    task automatic check_decode(
        input logic [31:0] instr,
        input logic [3:0] flg,
        input logic exp_valid,
        input logic exp_write,
        input logic exp_update_flags,
        input logic [3:0] exp_rn,
        input logic [3:0] exp_rm,
        input logic [3:0] exp_rd,
        input logic [3:0] exp_alu,
        input logic [11:0] exp_operand2
    );
        begin
            instruction = instr;
            flags = flg;
            #1;
            if (valid !== exp_valid || reg_write !== exp_write ||
                update_flags !== exp_update_flags || rn !== exp_rn ||
                rm !== exp_rm || rd !== exp_rd || alu_opcode !== exp_alu ||
                operand2 !== exp_operand2)
                $fatal(1, "FAIL instr=%h flags=%b valid=%b write=%b flags_we=%b rn=%h rm=%h rd=%h alu=%b op2=%h",
                       instr, flg, valid, reg_write, update_flags, rn, rm, rd, alu_opcode, operand2);
        end
    endtask

    initial begin
        // AL register-operand instructions, flags initially clear.
        check_decode(32'hE0813002, 4'b0000, 1, 1, 0, 1, 2, 3, 4'b0100, 12'h002); // ADD
        check_decode(32'hE0414002, 4'b0000, 1, 1, 0, 1, 2, 4, 4'b0010, 12'h002); // SUB
        check_decode(32'hE0015002, 4'b0000, 1, 1, 0, 1, 2, 5, 4'b0000, 12'h002); // AND
        check_decode(32'hE1816002, 4'b0000, 1, 1, 0, 1, 2, 6, 4'b1100, 12'h002); // ORR
        check_decode(32'hE0217002, 4'b0000, 1, 1, 0, 1, 2, 7, 4'b0001, 12'h002); // EOR

        // Immediate shifts are preserved in Operand2.
        check_decode(32'hE0813082, 4'b0000, 1, 1, 0, 1, 2, 3, 4'b0100, 12'h082); // LSL #1
        check_decode(32'hE08130A2, 4'b0000, 1, 1, 0, 1, 2, 3, 4'b0100, 12'h0A2); // LSR #1
        check_decode(32'hE08130C2, 4'b0000, 1, 1, 0, 1, 2, 3, 4'b0100, 12'h0C2); // ASR #1
        check_decode(32'hE08130E2, 4'b0000, 1, 1, 0, 1, 2, 3, 4'b0100, 12'h0E2); // ROR #1

        // S bit requests flag update.
        check_decode(32'hE0913002, 4'b0000, 1, 1, 1, 1, 2, 3, 4'b0100, 12'h002); // ADDS

        // CMP updates flags through SUB but does not write a destination register.
        check_decode(32'hE1510002, 4'b0000, 1, 0, 1, 1, 2, 0, 4'b1010, 12'h002); // CMP
        check_decode(32'hE1410002, 4'b0000, 0, 0, 0, 0, 0, 0, 4'b0000, 12'h000); // S=0: not CMP

        // EQ passes when Z=1 and fails when Z=0.
        check_decode(32'h00813002, 4'b0100, 1, 1, 0, 1, 2, 3, 4'b0100, 12'h002);
        check_decode(32'h00813002, 4'b0000, 0, 0, 0, 0, 0, 0, 4'b0000, 12'h000);

        // Unsupported condition/class/format must be inert.
        check_decode(32'hF0813002, 4'b0000, 0, 0, 0, 0, 0, 0, 4'b0000, 12'h000);
        check_decode(32'hE2813002, 4'b0000, 1, 1, 0, 1, 0, 3, 4'b0100, 12'h002); // ADD r3,r1,#2
        if (operand2_immediate !== 1'b1)
            $fatal(1, "FAIL immediate Operand2 was not selected");
        check_decode(32'hE3A00005, 4'b0000, 1, 1, 0, 0, 0, 0, 4'b1101, 12'h005); // MOV r0,#5
        check_decode(32'hE0813012, 4'b0000, 0, 0, 0, 0, 0, 0, 4'b0000, 12'h000); // register-controlled shift
        check_decode(32'hE1A03002, 4'b0000, 1, 1, 0, 0, 2, 3, 4'b1101, 12'h002); // MOV r3,r2

        // Branch offsets are signed word offsets based on the architectural PC+8.
        instruction = 32'hEA000000;
        flags = 4'b0000;
        #1;
        if (valid !== 1'b1 || branch !== 1'b1 || branch_offset !== 32'h00000000)
            $fatal(1, "FAIL B zero offset: valid=%b branch=%b offset=%h", valid, branch, branch_offset);

        instruction = 32'hEAFFFFFC;
        #1;
        if (valid !== 1'b1 || branch !== 1'b1 || branch_offset !== 32'hFFFFFFF0)
            $fatal(1, "FAIL B negative offset: valid=%b branch=%b offset=%h", valid, branch, branch_offset);

        instruction = 32'h0A000000; // BEQ, Z=0: condition fails
        #1;
        if (valid !== 1'b0 || branch !== 1'b0)
            $fatal(1, "FAIL conditional branch gating: valid=%b branch=%b", valid, branch);

        $display("PASS: ARM register-operand instruction decode and condition gating");
        $finish;
    end
endmodule
