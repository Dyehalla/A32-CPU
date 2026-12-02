module tb_arm_cpu32;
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

    initial begin
        clk = 1'b0;
        reset = 1'b0;
        enable = 1'b0;
        load_imm = 1'b0;
        load_addr = 4'b0;
        imm = 32'b0;

        // Initialize r1=9 and r2=4 while keeping the CPU stopped.
        @(negedge clk);
        reset = 1'b1;
        load_imm = 1'b1;
        load_addr = 4'd1;
        imm = 32'd9;
        @(posedge clk); #1;

        @(negedge clk);
        reset = 1'b0;
        load_addr = 4'd2;
        imm = 32'd4;
        @(posedge clk); #1;

        // Fetch/execute ROM[0]: ADD r3, r1, r2 = 13.
        @(negedge clk);
        load_imm = 1'b0;
        enable = 1'b1;
        #1;
        if (pc !== 32'h0 || instruction !== 32'hE0813002 ||
            valid !== 1'b1 || alu_result !== 32'd13)
            $fatal(1, "FAIL at PC=0: pc=%h instr=%h valid=%b result=%d", pc, instruction, valid, alu_result);
        @(posedge clk); #1;

        // Next cycle fetches ROM[4]: SUB r4, r1, r2 = 5.
        if (pc !== 32'h4)
            $fatal(1, "FAIL PC increment: pc=%h", pc);
        #1;
        if (instruction !== 32'hE0414002 || valid !== 1'b1 || alu_result !== 32'd5)
            $fatal(1, "FAIL at PC=4: pc=%h instr=%h valid=%b result=%d", pc, instruction, valid, alu_result);

        $display("PASS: PC fetches ROM instructions and CPU executes them");
        $finish;
    end
endmodule
