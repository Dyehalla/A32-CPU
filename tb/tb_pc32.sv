module tb_pc32;
    logic clk;
    logic reset;
    logic enable;
    logic branch;
    logic [31:0] branch_target;
    logic pc_write;
    logic [31:0] pc_write_value;
    wire [31:0] pc;

    pc32 dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .branch(branch),
        .branch_target(branch_target),
        .pc_write(pc_write),
        .pc_write_value(pc_write_value),
        .pc(pc)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        reset = 1'b0;
        enable = 1'b0;
        branch = 1'b0;
        branch_target = 32'b0;
        pc_write = 1'b0;
        pc_write_value = 32'b0;

        @(negedge clk);
        reset = 1'b1;
        @(posedge clk); #1;
        if (pc !== 32'h00000000)
            $fatal(1, "FAIL reset: pc=%h", pc);

        @(negedge clk);
        reset = 1'b0;
        enable = 1'b1;
        @(posedge clk); #1;
        if (pc !== 32'h00000004)
            $fatal(1, "FAIL first increment: pc=%h", pc);

        @(posedge clk); #1;
        if (pc !== 32'h00000008)
            $fatal(1, "FAIL second increment: pc=%h", pc);

        @(negedge clk);
        branch = 1'b1;
        branch_target = 32'h12345678;
        @(posedge clk); #1;
        if (pc !== 32'h12345678)
            $fatal(1, "FAIL branch: pc=%h", pc);

        @(negedge clk);
        branch = 1'b0;
        @(posedge clk); #1;
        if (pc !== 32'h1234567C)
            $fatal(1, "FAIL increment after branch: pc=%h", pc);

        @(negedge clk);
        enable = 1'b0;
        @(posedge clk); #1;
        if (pc !== 32'h1234567C)
            $fatal(1, "FAIL hold while disabled: pc=%h", pc);

        @(negedge clk);
        enable = 1'b1;
        branch = 1'b1;
        branch_target = 32'hFFFFFFFC;
        @(posedge clk); #1;
        if (pc !== 32'hFFFFFFFC)
            $fatal(1, "FAIL high branch target: pc=%h", pc);

        @(negedge clk);
        branch = 1'b0;
        @(posedge clk); #1;
        if (pc !== 32'h00000000)
            $fatal(1, "FAIL 32-bit wraparound: pc=%h", pc);

        @(negedge clk);
        reset = 1'b1;
        enable = 1'b0;
        @(posedge clk); #1;
        if (pc !== 32'h00000000)
            $fatal(1, "FAIL reset priority: pc=%h", pc);

        $display("PASS: 32-bit PC reset, increment, branch, hold, and wraparound");
        $finish;
    end
endmodule
