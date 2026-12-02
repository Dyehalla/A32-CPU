module tb_regfile16x32;
    logic clk;
    logic we;
    logic [3:0] ra1;
    logic [3:0] ra2;
    logic [3:0] wa;
    logic [31:0] wd;
    wire [31:0] rd1;
    wire [31:0] rd2;

    regfile16x32 dut (
        .clk(clk),
        .we(we),
        .ra1(ra1),
        .ra2(ra2),
        .wa(wa),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        we = 1'b0;
        ra1 = 4'd0;
        ra2 = 4'd0;
        wa = 4'd0;
        wd = 32'b0;

        @(negedge clk);
        we = 1'b1;
        wa = 4'd5;
        wd = 32'h12345678;
        @(posedge clk);
        #1;

        @(negedge clk);
        wa = 4'd2;
        wd = 32'hA5C03F19;
        @(posedge clk);
        #1;

        @(negedge clk);
        we = 1'b0;
        ra1 = 4'd5;
        ra2 = 4'd2;
        #1;
        if (rd1 !== 32'h12345678 || rd2 !== 32'hA5C03F19)
            $fatal(1, "FAIL: dual read; rd1=%h rd2=%h", rd1, rd2);

        @(negedge clk);
        wa = 4'd5;
        wd = 32'hFFFFFFFF;
        @(posedge clk);
        #1;
        if (rd1 !== 32'h12345678)
            $fatal(1, "FAIL: write occurred while we=0; rd1=%h", rd1);

        @(negedge clk);
        we = 1'b1;
        wd = 32'hDEADBEEF;
        @(posedge clk);
        #1;
        if (rd1 !== 32'hDEADBEEF)
            $fatal(1, "FAIL: overwrite; rd1=%h expected DEADBEEF", rd1);

        ra2 = 4'd5;
        #1;
        if (rd2 !== 32'hDEADBEEF)
            $fatal(1, "FAIL: second read port; rd2=%h expected DEADBEEF", rd2);

        $display("PASS: dual read, clocked write, write disable, and overwrite");
        $finish;
    end
endmodule
