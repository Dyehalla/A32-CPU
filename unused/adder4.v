module adder4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       carry_in,
    output wire [3:0] sum,
    output wire       carry_out
);

    wire [2:0] carries;

    full_adder fa1 (
        .a(a[0]),
        .b(b[0]),
        .carry_in(carry_in),
        .carry_out(carries[0]),
        .sum(sum[0])
    );

    full_adder fa2 (
        .a(a[1]),
        .b(b[1]),
        .carry_in(carries[0]),
        .carry_out(carries[1]),
        .sum(sum[1])
    );

    full_adder fa3 (
        .a(a[2]),
        .b(b[2]),
        .carry_in(carries[1]),
        .carry_out(carries[2]),
        .sum(sum[2])
    );

    full_adder fa4 (
        .a(a[3]),
        .b(b[3]),
        .carry_in(carries[2]),
        .carry_out(carry_out),
        .sum(sum[3])
    );

endmodule

