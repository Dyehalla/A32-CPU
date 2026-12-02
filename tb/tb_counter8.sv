module tb_counter8;
    logic clk;
    logic reset;
    logic enable;
    wire [7:0] q;
    integer i;

    counter8 dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .q(q)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        reset = 1'b0;
        enable = 1'b0;

        @(negedge clk);
        reset = 1'b1;
        @(posedge clk);
        #1;
        if (q !== 8'd0)
            $fatal(1, "FAIL: reset; got %h expected 00", q);

        @(negedge clk);
        reset = 1'b0;
        enable = 1'b1;

        for (i = 1; i <= 257; i = i + 1) begin
            @(posedge clk);
            #1;
            if (q !== i[7:0])
                $fatal(1, "FAIL: count step %0d; got %h expected %h",
                       i, q, i[7:0]);
        end

        @(negedge clk);
        enable = 1'b0;
        @(posedge clk);
        #1;
        if (q !== 8'd1)
            $fatal(1, "FAIL: hold while disabled; got %h expected 01", q);

        @(negedge clk);
        reset = 1'b1;
        enable = 1'b1;
        @(posedge clk);
        #1;
        if (q !== 8'd0)
            $fatal(1, "FAIL: reset priority; got %h expected 00", q);

        $display("PASS: reset, increment, 255-to-0 wraparound, hold, and reset priority");
        $finish;
    end
endmodule
