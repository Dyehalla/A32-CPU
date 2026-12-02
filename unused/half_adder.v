module half_adder (
    input wire a,
    input wire b,
    output wire sum,
    output wire carry
);

xor_gate xor1 (
    .a(a),
    .b(b),
    .y(sum)
);

and_gate and1 (
    .a(a),
    .b(b),
    .y(carry)
);

endmodule