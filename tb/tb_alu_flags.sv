module tb_alu_flags;
    logic [31:0] a;
    logic [31:0] b;
    logic [3:0] opcode;
    wire [31:0] result;
    wire zero;
    wire [3:0] flags; // {N,Z,C,V}

    alu32 dut (
        .a(a), .b(b), .opcode(opcode),
        .result(result), .zero(zero), .flags(flags)
    );

    task automatic check(
        input logic [31:0] lhs,
        input logic [31:0] rhs,
        input logic [3:0] op,
        input logic [31:0] expected_result,
        input logic [3:0] expected_flags
    );
        begin
            a = lhs;
            b = rhs;
            opcode = op;
            #1;
            if (result !== expected_result || flags !== expected_flags ||
                zero !== expected_flags[2])
                $fatal(1, "FAIL a=%h b=%h op=%b result=%h flags=%b zero=%b expected result=%h flags=%b",
                       lhs, rhs, op, result, flags, zero, expected_result, expected_flags);
        end
    endtask

    initial begin
        // ADD: signed overflow, unsigned carry, and zero result.
        check(32'h7FFFFFFF, 32'h00000001, 4'b0100, 32'h80000000, 4'b1001);
        check(32'hFFFFFFFF, 32'h00000001, 4'b0100, 32'h00000000, 4'b0110);

        // SUB: negative result and signed overflow.
        check(32'h00000000, 32'h00000001, 4'b0010, 32'hFFFFFFFF, 4'b1000);
        check(32'h80000000, 32'h00000001, 4'b0010, 32'h7FFFFFFF, 4'b0011);
        check(32'h00000007, 32'h00000007, 4'b0010, 32'h00000000, 4'b0110);

        // CMP uses its own ARM opcode with the same arithmetic semantics.
        check(32'h00000000, 32'h00000001, 4'b1010, 32'hFFFFFFFF, 4'b1000);
        check(32'h80000000, 32'h00000001, 4'b1010, 32'h7FFFFFFF, 4'b0011);
        check(32'h00000007, 32'h00000007, 4'b1010, 32'h00000000, 4'b0110);

        $display("PASS: ALU ADD/SUB result and NZCV flags");
        $finish;
    end
endmodule
