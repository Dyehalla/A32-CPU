module alu8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       carry_in,
    input  wire [1:0] opcode,
    output logic [7:0] result,
    output logic       carry_out
);

    wire [7:0] xor_res;
    wire [7:0] or_res;
    wire [7:0] add_res;
    wire [7:0] and_res;
    wire       carry_res;

    xor8 xor_u (
        .a(a),
        .b(b),
        .y(xor_res)
    );

    or8 or_u (
        .a(a),
        .b(b),
        .y(or_res)
    );

    and8 and_u (
        .a(a),
        .b(b),
        .y(and_res)
    );

    adder8 adder_u (
        .a(a),
        .b(b),
        .carry_in(carry_in),
        .sum(add_res),
        .carry_out(carry_res)
    );

    always_comb begin
        result = 8'b0;
        carry_out = 1'b0;

        case (opcode)
            2'b00: begin
                result = add_res;
                carry_out = carry_res;
            end
            2'b01: result = and_res;
            2'b10: result = or_res;
            2'b11: result = xor_res;
            default: begin
                result = 8'b0;
                carry_out = 1'b0;
            end
        endcase
    end

endmodule
