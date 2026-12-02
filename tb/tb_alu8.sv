module tb_alu8;
    logic [7:0] a;
    logic [7:0] b;
    logic [1:0] opcode;
    logic carry_in;
    wire [7:0] result;
    wire carry_out;
    logic [7:0] expected_result;
    logic expected_carry;
    logic [8:0] wide_sum;
    integer ai;
    integer bi;
    integer ci;
    integer opi;

    alu8 dut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .carry_in(carry_in),
        .result(result),
        .carry_out(carry_out)
    );

    initial begin
        for (ai = 0; ai < 256; ai = ai + 1) begin
            for (bi = 0; bi < 256; bi = bi + 1) begin
                for (ci = 0; ci < 2; ci = ci + 1) begin
                    for (opi = 0; opi < 4; opi = opi + 1) begin
                        a = ai[7:0];
                        b = bi[7:0];
                        carry_in = ci[0];
                        opcode = opi[1:0];

                        case (opcode)
                            2'b00: begin
                                wide_sum = {1'b0, a} + {1'b0, b} + carry_in;
                                expected_result = wide_sum[7:0];
                                expected_carry = wide_sum[8];
                            end
                            2'b01: begin
                                expected_result = a & b;
                                expected_carry = 1'b0;
                            end
                            2'b10: begin
                                expected_result = a | b;
                                expected_carry = 1'b0;
                            end
                            2'b11: begin
                                expected_result = a ^ b;
                                expected_carry = 1'b0;
                            end
                        endcase

                        #1;
                        if ((result !== expected_result) || (carry_out !== expected_carry))
                            $fatal(1, "FAIL: op=%b a=%h b=%h cin=%b got=%h/%b expected=%h/%b",
                                   opcode, a, b, carry_in, result, carry_out,
                                   expected_result, expected_carry);
                    end
                end
            end
        end

        $display("PASS: all 524288 ALU input combinations");
        $finish;
    end
endmodule
