module tb_adder8;
    logic [7:0] a;
    logic [7:0] b;
    logic carry_in;
    wire [7:0] sum;
    wire carry_out;
    logic [8:0] expected;
    integer ai;
    integer bi;
    integer ci;

    adder8 dut (
        .a(a),
        .b(b),
        .carry_in(carry_in),
        .sum(sum),
        .carry_out(carry_out)
    );

    initial begin
        for (ai = 0; ai < 256; ai = ai + 1) begin
            for (bi = 0; bi < 256; bi = bi + 1) begin
                for (ci = 0; ci < 2; ci = ci + 1) begin
                    a = ai[7:0];
                    b = bi[7:0];
                    carry_in = ci[0];
                    #1;
                    expected = {1'b0, a} + {1'b0, b} + carry_in;
                    if ({carry_out, sum} !== expected)
                        $fatal(1, "FAIL: a=%h b=%h carry_in=%b got=%b_%h expected=%h",
                               a, b, carry_in, carry_out, sum, expected);
                end
            end
        end

        $display("PASS: all 131072 input combinations");
        $finish;
    end
endmodule
