module arm_decode (
    input  wire [31:0] instruction,
    input  wire [3:0]  flags, // {N, Z, C, V}
    output logic       valid,
    output logic       reg_write,
    output logic       update_flags,
    output logic [3:0] rn,
    output logic [3:0] rm,
    output logic [3:0] rd,
    output logic [3:0] alu_opcode,
    output logic [11:0] operand2,
    output logic        operand2_immediate,
    output logic        branch,
    output logic [31:0] branch_offset,
    output logic        branch_link
);
    wire condition_passed;

    cond_decoder condition_check (
        .cond(instruction[31:28]),
        .flags(flags),
        .execute(condition_passed)
    );

    always_comb begin
        // Safe defaults: unsupported or failed-condition instruction does nothing.
        valid       = 1'b0;
        reg_write   = 1'b0;
        update_flags = 1'b0;
        rn          = 4'b0;
        rm          = 4'b0;
        rd          = 4'b0;
        alu_opcode  = 4'b0000;
        operand2    = 12'b0;
        operand2_immediate = 1'b0;
        branch      = 1'b0;
        branch_offset = 32'b0;
        branch_link = 1'b0;

        if (condition_passed) begin
            if (instruction[27:25] == 3'b101) begin
                // B/BL{cond}: signed imm24, word aligned; PC+8 is the base.
                valid = 1'b1;
                branch = 1'b1;
                branch_offset = {{6{instruction[23]}}, instruction[23:0], 2'b0};
                branch_link = instruction[24];
            end else if (instruction[27:26] == 2'b00 &&
                         (instruction[25] == 1'b1 || instruction[4] == 1'b0)) begin
                // Data Processing with register or immediate Operand2.
                case (instruction[24:21])
                    4'b0100, // ADD
                    4'b0010, // SUB
                    4'b0000, // AND
                    4'b1100, // ORR
                    4'b1101, // MOV
                    4'b0001: begin // EOR
                        valid = 1'b1;
                        reg_write = 1'b1;
                    end
                    // CMP requires S=1 and never writes a destination register.
                    4'b1010: valid = instruction[20];
                    default: begin end
                endcase

                if (valid) begin
                    alu_opcode   = instruction[24:21];
                    update_flags = instruction[20];
                    rn           = instruction[19:16];
                    rd           = instruction[15:12];
                    rm           = instruction[3:0];
                    operand2     = instruction[11:0];
                    operand2_immediate = instruction[25];
                    if (instruction[25])
                        rm = 4'b0;
                end
            end
        end
    end
endmodule
