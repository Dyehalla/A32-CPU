module arm_execute32 (
    input  wire        clk,
    input  wire        execute_enable,
    input  wire [31:0] instruction,
    input  wire [31:0] pc,
    input  wire        load_imm,
    input  wire [3:0]  load_addr,
    input  wire [31:0] imm,
    input  wire        reset,
    output wire        valid,
    output wire [31:0] alu_result,
    output wire        zero,
    output wire [3:0]  flags,
    output wire        branch_taken,
    output wire [31:0] branch_offset,
    output wire        pc_write,
    output wire [31:0] pc_write_value
);
    wire reg_write;
    wire update_flags;
    wire [3:0] rn;
    wire [3:0] rm;
    wire [3:0] rd;
    wire [3:0] alu_opcode;
    wire [11:0] operand2;
    wire operand2_immediate;
    wire [31:0] read_a;
    wire [31:0] read_b;
    wire [3:0] current_flags;
    wire [3:0] alu_flags;
    wire shifter_carry;
    wire [3:0] next_flags;
    wire branch;
    wire branch_link;
    wire execute_instruction = execute_enable && !reset && !load_imm && valid;
    wire link_write = execute_instruction && branch && branch_link;
    wire write_enable = load_imm || (execute_instruction && reg_write) || link_write;

    arm_decode decode (
        .instruction(instruction),
        .flags(current_flags),
        .valid(valid),
        .reg_write(reg_write),
        .update_flags(update_flags),
        .rn(rn),
        .rm(rm),
        .rd(rd),
        .alu_opcode(alu_opcode),
        .operand2(operand2),
        .operand2_immediate(operand2_immediate),
        .branch(branch),
        .branch_offset(branch_offset),
        .branch_link(branch_link)
    );

    datapath32 datapath (
        .clk(clk),
        .we(write_enable),
        .load_imm(load_imm),
        .load_addr(load_addr),
        .link_write(link_write),
        .link_value(pc + 32'd4),
        .pc(pc),
        .carry_in(current_flags[1]),
        .rn(rn),
        .rm(rm),
        .rd(rd),
        .imm(imm),
        .alu_opcode(alu_opcode),
        .operand2(operand2),
        .operand2_immediate(operand2_immediate),
        .read_a(read_a),
        .read_b(read_b),
        .alu_result(alu_result),
        .zero(zero),
        .alu_flags(alu_flags),
        .shifter_carry(shifter_carry),
        .pc_write(pc_write),
        .pc_write_value(pc_write_value)
    );

    // Logical operations get C from the barrel shifter and preserve V.
    // Arithmetic operations use the complete NZCV result from the ALU.
    wire logical_op = (alu_opcode == 4'b0000) || // AND
                      (alu_opcode == 4'b1100) || // ORR
                      (alu_opcode == 4'b1101) || // MOV
                      (alu_opcode == 4'b0001);   // EOR

    assign next_flags = logical_op
                      ? {alu_flags[3:2], shifter_carry, current_flags[0]}
                      : alu_flags;

    flags_reg status (
        .clk(clk),
        .reset(reset),
        .write_enable(execute_instruction && update_flags),
        .flags_in(next_flags),
        .flags_out(current_flags)
    );

    assign flags = current_flags;
    assign branch_taken = execute_instruction && branch;
endmodule
