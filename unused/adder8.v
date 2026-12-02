module adder8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       carry_in,
    output wire [7:0] sum,
    output wire       carry_out
);

    wire first_carry;

    adder4 a1 (
        .a(a[3:0]),
        .b(b[3:0]),
        .carry_in(carry_in),
        .carry_out(first_carry),
        .sum(sum[3:0])
    );

    adder4 a2 (
        .a(a[7:4]),
        .b(b[7:4]),
        .carry_in(first_carry),
        .carry_out(carry_out),
        .sum(sum[7:4])
    );

    

endmodule

