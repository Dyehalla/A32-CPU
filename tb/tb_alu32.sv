module tb_alu32;
    logic [31:0] a;
    logic [31:0] b;
    logic [3:0] opcode;
    wire [31:0] result;
    wire zero;
    wire [3:0] flags;
    logic [31:0] expected_result;
    logic [31:0] test_a [0:7];
    logic [31:0] test_b [0:7];
    logic [3:0] test_opcode [0:5];
    integer vi;
    integer oi;

    alu32 dut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .flags(flags),
        .result(result),
        .zero(zero)
    );

    initial begin
        test_opcode[0] = 4'b0100; // ADD
        test_opcode[1] = 4'b0010; // SUB
        test_opcode[2] = 4'b0000; // AND
        test_opcode[3] = 4'b1100; // ORR
        test_opcode[4] = 4'b0001; // EOR
        test_opcode[5] = 4'b1010; // CMP
        test_a[0] = 32'h00000000; test_b[0] = 32'h00000000;
        test_a[1] = 32'hFFFFFFFF; test_b[1] = 32'h00000001;
        test_a[2] = 32'h7FFFFFFF; test_b[2] = 32'h00000001;
        test_a[3] = 32'h80000000; test_b[3] = 32'h80000000;
        test_a[4] = 32'h12345678; test_b[4] = 32'h01020304;
        test_a[5] = 32'hAAAAAAAA; test_b[5] = 32'h55555555;
        test_a[6] = 32'h0000000F; test_b[6] = 32'h0000000F;
        test_a[7] = 32'hDEADBEEF; test_b[7] = 32'hCAFEBABE;

        for (vi = 0; vi < 8; vi = vi + 1) begin
            for (oi = 0; oi < 6; oi = oi + 1) begin
                a = test_a[vi];
                b = test_b[vi];
                opcode = test_opcode[oi];

                case (opcode)
                    4'b0100: expected_result = a + b;
                    4'b0010, 4'b1010: expected_result = a - b;
                    4'b0000: expected_result = a & b;
                    4'b1100: expected_result = a | b;
                    4'b0001: expected_result = a ^ b;
                    default: expected_result = 32'b0;
                endcase

                #1;
                if (result !== expected_result || zero !== (expected_result == 32'b0))
                    $fatal(1, "FAIL: op=%b a=%h b=%h got=%h zero=%b expected=%h zero=%b",
                           opcode, a, b, result, zero, expected_result,
                           (expected_result == 32'b0));
            end
        end

        $display("PASS: 48 directed ALU32 cases using ARM opcodes");
        $finish;
    end
endmodule
