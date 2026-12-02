module counter8 (
    input wire clk,
    input wire reset,
    input wire enable,
    output wire [7:0] q
);
    wire [7:0] next_value;

    assign next_value = q + 8'd1;

    reg8 state (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .d(next_value),
        .q(q)
    );

endmodule