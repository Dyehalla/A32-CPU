module tb_cond_decoder;
    logic [3:0] cond;
    logic [3:0] flags;
    wire execute;

    cond_decoder dut (
        .cond(cond),
        .flags(flags),
        .execute(execute)
    );

    task automatic check(input logic [3:0] cnd, input logic [3:0] flg, input logic expected);
        begin
            cond = cnd;
            flags = flg;
            #1;
            if (execute !== expected)
                $fatal(1, "FAIL cond=%b flags(NZCV)=%b got=%b expected=%b",
                       cnd, flg, execute, expected);
        end
    endtask

    initial begin
        // EQ / NE; Z=1 then Z=0.
        check(4'b0000, 4'b0100, 1'b1);
        check(4'b0001, 4'b0100, 1'b0);
        check(4'b0000, 4'b0000, 1'b0);
        check(4'b0001, 4'b0000, 1'b1);

        // Carry and sign conditions.
        check(4'b0010, 4'b0010, 1'b1); // CS
        check(4'b0011, 4'b0010, 1'b0); // CC
        check(4'b0100, 4'b1000, 1'b1); // MI
        check(4'b0101, 4'b1000, 1'b0); // PL
        check(4'b0110, 4'b0001, 1'b1); // VS
        check(4'b0111, 4'b0001, 1'b0); // VC

        // Compound unsigned and signed comparisons.
        check(4'b1000, 4'b0010, 1'b1); // HI: C=1, Z=0
        check(4'b1001, 4'b0110, 1'b1); // LS: C=1, Z=1
        check(4'b1010, 4'b1001, 1'b1); // GE: N=V=1
        check(4'b1011, 4'b1001, 1'b0); // LT: N=V
        check(4'b1100, 4'b0000, 1'b1); // GT: Z=0, N=V
        check(4'b1101, 4'b0100, 1'b1); // LE: Z=1
        check(4'b1110, 4'b1111, 1'b1); // AL
        check(4'b1111, 4'b1111, 1'b0); // reserved in this core

        $display("PASS: ARM condition decoder");
        $finish;
    end
endmodule
