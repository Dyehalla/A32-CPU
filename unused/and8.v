module and8 (
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [7:0] y
);
    and_gate and0 (
        .a(a[0]),
        .b(b[0]),
        .y(y[0])
    );
    and_gate and1 (
        .a(a[1]),
        .b(b[1]),
        .y(y[1])
    );
    and_gate and2 (
        .a(a[2]),
        .b(b[2]),
        .y(y[2])
    );
    and_gate and3 (
        .a(a[3]),
        .b(b[3]),
        .y(y[3])
    );
    and_gate and4 (
        .a(a[4]),
        .b(b[4]),
        .y(y[4])
    );
    and_gate and5 (
        .a(a[5]),
        .b(b[5]),
        .y(y[5])
    );
    and_gate and6 (
        .a(a[6]),
        .b(b[6]),
        .y(y[6])
    );
    and_gate and7 (
        .a(a[7]),
        .b(b[7]),
        .y(y[7])
    );

endmodule

