module tb_reg8;
    logic clk;
    logic reset;
    logic enable;
    logic [7:0] d;
    wire [7:0] q;

    reg8 dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .d(d),
        .q(q)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        reset = 1'b0;
        enable = 1'b0;
        d = 8'h00;

        @(negedge clk);
        reset = 1'b1;
        @(posedge clk);
        #1;
        if (q !== 8'h00)
            $fatal(1, "FAIL: reset did not clear q; got %h", q);

        @(negedge clk);
        reset = 1'b0;
        enable = 1'b1;
        d = 8'hA5;
        @(posedge clk);
        #1;
        if (q !== 8'hA5)
            $fatal(1, "FAIL: enabled write; got %h expected A5", q);

        @(negedge clk);
        enable = 1'b0;
        d = 8'h5A;
        @(posedge clk);
        #1;
        if (q !== 8'hA5)
            $fatal(1, "FAIL: q changed while enable=0; got %h expected A5", q);

        @(negedge clk);
        enable = 1'b1;
        @(posedge clk);
        #1;
        if (q !== 8'h5A)
            $fatal(1, "FAIL: enabled write after hold; got %h expected 5A", q);

        @(negedge clk);
        reset = 1'b1;
        d = 8'hFF;
        @(posedge clk);
        #1;
        if (q !== 8'h00)
            $fatal(1, "FAIL: reset priority; got %h expected 00", q);

        $display("PASS: reset, enabled write, hold, and reset priority");
        $finish;
    end
endmodule
