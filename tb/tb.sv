module tb;
    logic [3:0] a;
    logic [3:0] b;
    logic carry_in;
    wire [3:0] sum;
    wire carry_out;
    logic [4:0] expected;
    integer ai;
    integer bi;
    integer ci;

    adder4 dut (
        .a(a),
        .b(b),
        .carry_in(carry_in),
        .sum(sum),
        .carry_out(carry_out)
    );

    initial begin
        for (ai = 0; ai < 16; ai = ai + 1) begin
            for (bi = 0; bi < 16; bi = bi + 1) begin
                for (ci = 0; ci < 2; ci = ci + 1) begin
                    a = ai[3:0];
                    b = bi[3:0];
                    carry_in = ci[0];
                    #1;
                    expected = a + b + carry_in;
                    if ({carry_out, sum} !== expected)
                        $fatal(1, "FAIL: a=%h b=%h carry_in=%b got=%b_%h expected=%h",
                               a, b, carry_in, carry_out, sum, expected);
                end
            end
        end

        $display("PASS: all 512 input combinations");
        $finish;
    end
endmodule
