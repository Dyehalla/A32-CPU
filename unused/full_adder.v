module full_adder (
    input  wire a,
    input  wire b,
    input  wire carry_in,
    output wire sum,
    output wire carry_out
);

    wire sum_ab;
    wire carry_ab;
    wire carry_abc;

    half_adder ha1 (
        .a(a),
        .b(b),
        .sum(sum_ab),
        .carry(carry_ab)
    );

    half_adder ha2 (
        .a(sum_ab),
        .b(carry_in),
        .sum(sum),
        .carry(carry_abc)
    );

    or_gate carry_merge (
        .a(carry_ab),
        .b(carry_abc),
        .y(carry_out)
    );

endmodule
