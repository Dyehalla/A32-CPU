module arm_operand2 (
    input  wire [11:0] operand2,
    input  wire [31:0] rm_value,
    input  wire        carry_in,
    input  wire        immediate,
    output logic [31:0] value,
    output logic        carry_out
);
    wire [4:0] shift_amount = operand2[11:7];
    wire [1:0] shift_type = operand2[6:5];
    wire [4:0] rotate_amount = {operand2[11:8], 1'b0};
    wire [31:0] immediate_value = {24'b0, operand2[7:0]};

    always_comb begin
        if (immediate) begin
            // ARM immediate Operand2 is imm8 rotated right by 2*rotate_imm.
            if (rotate_amount == 0)
                value = immediate_value;
            else
                value = (immediate_value >> rotate_amount) |
                        (immediate_value << (32 - rotate_amount));

            // With no rotation ARM preserves C; otherwise C is result[31].
            carry_out = (rotate_amount == 0) ? carry_in : value[31];
        end else begin
            value = rm_value;
            carry_out = carry_in;

            case (shift_type)
            2'b00: begin // LSL
                if (shift_amount == 0) begin
                    value = rm_value;
                    carry_out = carry_in;
                end else begin
                    value = rm_value << shift_amount;
                    carry_out = rm_value[32 - shift_amount];
                end
            end

            2'b01: begin // LSR
                if (shift_amount == 0) begin // ARM encoding LSR #0 means shift by 32
                    value = 32'b0;
                    carry_out = rm_value[31];
                end else begin
                    value = rm_value >> shift_amount;
                    carry_out = rm_value[shift_amount - 1];
                end
            end

            2'b10: begin // ASR
                if (shift_amount == 0) begin // ARM encoding ASR #0 means shift by 32
                    value = {32{rm_value[31]}};
                    carry_out = rm_value[31];
                end else begin
                    value = $signed(rm_value) >>> shift_amount;
                    carry_out = rm_value[shift_amount - 1];
                end
            end

            2'b11: begin // ROR; amount zero encodes RRX
                if (shift_amount == 0) begin
                    value = {carry_in, rm_value[31:1]};
                    carry_out = rm_value[0];
                end else begin
                    value = (rm_value >> shift_amount) | (rm_value << (32 - shift_amount));
                    carry_out = rm_value[shift_amount - 1];
                end
            end

            default: begin
                value = rm_value;
                carry_out = carry_in;
            end
            endcase
        end
    end
endmodule
