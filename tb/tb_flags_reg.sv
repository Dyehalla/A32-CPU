module tb_flags_reg;
    logic clk;
    logic reset;
    logic write_enable;
    logic [3:0] flags_in;
    wire [3:0] flags_out;

    flags_reg dut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .flags_in(flags_in),
        .flags_out(flags_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        reset = 1'b0;
        write_enable = 1'b0;
        flags_in = 4'b0;

        @(negedge clk);
        reset = 1'b1;
        @(posedge clk); #1;
        if (flags_out !== 4'b0000)
            $fatal(1, "FAIL reset: flags=%b expected 0000", flags_out);

        @(negedge clk);
        reset = 1'b0;
        write_enable = 1'b1;
        flags_in = 4'b1010;
        @(posedge clk); #1;
        if (flags_out !== 4'b1010)
            $fatal(1, "FAIL write: flags=%b expected 1010", flags_out);

        @(negedge clk);
        write_enable = 1'b0;
        flags_in = 4'b0101;
        @(posedge clk); #1;
        if (flags_out !== 4'b1010)
            $fatal(1, "FAIL hold: flags=%b expected 1010", flags_out);

        @(negedge clk);
        write_enable = 1'b1;
        @(posedge clk); #1;
        if (flags_out !== 4'b0101)
            $fatal(1, "FAIL second write: flags=%b expected 0101", flags_out);

        $display("PASS: flag register reset, write, and hold");
        $finish;
    end
endmodule
