module arm_cpu32 (
    input wire clk,
    input wire reset,
    input wire enable,
    input wire load_imm,
    input wire [3:0] load_addr,
    input wire [31:0] imm,
    output wire [31:0] pc,
    output wire [31:0] instruction,
    output wire valid,
    output wire [31:0] alu_result,
    output wire [3:0] flags
);
    wire branch_taken;
    wire [31:0] branch_offset;
    wire pc_write;
    wire [31:0] pc_write_value;
    wire [31:0] branch_target = pc + 32'd8 + branch_offset;

    pc32 pc_reg (
        .clk(clk),
        .reset(reset),
        .enable(enable && !load_imm),
        .branch(branch_taken),
        .branch_target(branch_target),
        .pc_write(pc_write),
        .pc_write_value(pc_write_value),
        .pc(pc)
    );

    instruction_rom rom (
        .address(pc),
        .instruction(instruction)
    );

    wire zero;
    arm_execute32 exec (
        .clk(clk),
        .execute_enable(enable),
        .instruction(instruction),
        .pc(pc),
        .load_imm(load_imm),
        .load_addr(load_addr),
        .imm(imm),
        .reset(reset),
        .valid(valid),
        .alu_result(alu_result),
        .zero(zero),
        .flags(flags),
        .branch_taken(branch_taken),
        .branch_offset(branch_offset),
        .pc_write(pc_write),
        .pc_write_value(pc_write_value)
    );

endmodule
