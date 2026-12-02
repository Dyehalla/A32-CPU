module datapath32 (
    input  wire        clk,
    input  wire        we,
    input  wire        load_imm,
    input  wire [3:0]  load_addr,
    input  wire        link_write,
    input  wire [31:0] link_value,
    input  wire [31:0] pc,
    input  wire        carry_in,
    input  wire [3:0]  rn,
    input  wire [3:0]  rm,
    input  wire [3:0]  rd,
    input  wire [31:0] imm,
    input  wire [3:0]  alu_opcode,
    input  wire [11:0] operand2,
    input  wire        operand2_immediate,
    output wire [31:0] read_a,
    output wire [31:0] read_b,
    output wire [31:0] alu_result,
    output wire        zero,
    output wire [3:0]  alu_flags,
    output wire        shifter_carry,
    output wire        pc_write,
    output wire [31:0] pc_write_value
);
    // All register writeback sources share the same address/data selection.
    wire [3:0] write_addr = load_imm   ? load_addr :
                            link_write ? 4'd14 : rd;
    wire register_write = we && (write_addr != 4'd15);
    logic [31:0] write_data;
    logic carry_out;
    wire [31:0] rm_final;
    wire [31:0] raw_read_a;
    wire [31:0] raw_read_b;

    regfile16x32 regfile (
        .clk(clk),
        .we(register_write),
        .ra1(rn),
        .ra2(rm),
        .wa(write_addr),
        .wd(write_data),
        .rd1(raw_read_a),
        .rd2(raw_read_b)
    );

    // In ARM state the architectural PC read by a data-processing
    // instruction is the current instruction address plus 8.
    assign read_a = (rn == 4'd15) ? pc + 32'd8 : raw_read_a;
    assign read_b = (rm == 4'd15) ? pc + 32'd8 : raw_read_b;

    arm_operand2 op2 (
        .operand2(operand2),
        .rm_value(read_b),
        .carry_in(carry_in),
        .immediate(operand2_immediate),
        .value(rm_final),
        .carry_out(carry_out)
    );

    alu32 alu (
        .a(read_a),
        .b(rm_final),
        .opcode(alu_opcode),
        .flags(alu_flags),
        .result(alu_result),
        .zero(zero)
    );

    assign shifter_carry = carry_out;
    assign pc_write = we && !load_imm && (rd == 4'd15);
    assign pc_write_value = write_data;

    always_comb begin
        if (load_imm)
            write_data = imm;
        else if (link_write)
            write_data = link_value;
        else
            write_data = alu_result;
    end

endmodule
