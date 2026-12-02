module tb_branch;
    logic clk;
    logic reset;
    logic enable;
    logic load_imm;
    logic [3:0] load_addr;
    logic [31:0] imm;
    wire [31:0] pc;
    wire [31:0] instruction;
    wire valid;
    wire [31:0] alu_result;
    wire [3:0] flags;

    arm_cpu32 dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .load_imm(load_imm),
        .load_addr(load_addr),
        .imm(imm),
        .pc(pc),
        .instruction(instruction),
        .valid(valid),
        .alu_result(alu_result),
        .flags(flags)
    );

    always #5 clk = ~clk;

    task automatic load_reg(input logic [3:0] addr, input logic [31:0] value);
        begin
            @(negedge clk);
            load_imm = 1'b1;
            load_addr = addr;
            imm = value;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        clk = 1'b0;
        reset = 1'b1;
        enable = 1'b0;
        load_imm = 1'b0;
        load_addr = 4'b0;
        imm = 32'b0;

        @(posedge clk); #1;
        load_reg(4'd1, 32'd9);
        load_reg(4'd2, 32'd4);

        @(negedge clk);
        reset = 1'b0;
        load_imm = 1'b0;
        enable = 1'b1;

        // ROM sequence: 0, 4, 8, C, then B at 10 redirects to 8.
        #1;
        if (pc !== 32'h00000000 || instruction !== 32'hE0813002)
            $fatal(1, "bad initial fetch: pc=%h instruction=%h", pc, instruction);
        @(posedge clk); #1;
        if (pc !== 32'h00000004)
            $fatal(1, "PC after first instruction: %h", pc);
        @(posedge clk); #1;
        if (pc !== 32'h00000008)
            $fatal(1, "PC after second instruction: %h", pc);
        @(posedge clk); #1;
        if (pc !== 32'h0000000C)
            $fatal(1, "PC after third instruction: %h", pc);
        @(posedge clk); #1;
        if (pc !== 32'h00000010 || instruction !== 32'hEAFFFFFC)
            $fatal(1, "branch fetch: pc=%h instruction=%h", pc, instruction);
        @(posedge clk); #1;
        if (pc !== 32'h00000008)
            $fatal(1, "branch target: pc=%h", pc);

        $display("PASS: ARM B target calculation and PC redirect");
        $finish;
    end
endmodule
