module tb_arm_execute32;
    logic clk;
    logic execute_enable;
    logic [31:0] instruction;
    logic load_imm;
    logic [3:0] load_addr;
    logic [31:0] imm;
    wire valid;
    wire [31:0] alu_result;
    wire zero;
    wire [3:0] flags;
    wire branch_taken;
    wire [31:0] branch_offset;

    arm_execute32 dut (
        .clk(clk),
        .execute_enable(execute_enable),
        .instruction(instruction),
        .pc(32'b0),
        .reset(1'b0),
        .load_imm(load_imm),
        .load_addr(load_addr),
        .imm(imm),
        .valid(valid),
        .alu_result(alu_result),
        .zero(zero),
        .flags(flags),
        .branch_taken(branch_taken),
        .branch_offset(branch_offset)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        execute_enable = 1'b0;
        instruction = 32'b0;
        load_imm = 1'b0;
        load_addr = 4'b0;
        imm = 32'b0;

        // Initialize r1=5 and r2=3.
        @(negedge clk);
        load_imm = 1'b1;
        load_addr = 4'd1;
        imm = 32'd5;
        @(posedge clk); #1;

        // MOV r4, #7: immediate Operand2 must bypass the register read port.
        @(negedge clk);
        instruction = 32'hE3A04007;
        #1;
        if (valid !== 1'b1 || alu_result !== 32'd7)
            $fatal(1, "FAIL MOV immediate: valid=%b result=%d", valid, alu_result);
        @(posedge clk); #1;

        // ADD r5, r1, #10: immediate Operand2 is usable by arithmetic too.
        @(negedge clk);
        instruction = 32'hE281500A;
        #1;
        if (valid !== 1'b1 || alu_result !== 32'd15)
            $fatal(1, "FAIL ADD immediate: valid=%b result=%d", valid, alu_result);
        @(posedge clk); #1;

        @(negedge clk);
        load_addr = 4'd2;
        imm = 32'd3;
        @(posedge clk); #1;

        @(negedge clk);
        load_addr = 4'd3;
        imm = 32'd0;
        @(posedge clk); #1;

        // ADD r3, r1, r2, LSL #2: 5 + (3 << 2) = 17.
        @(negedge clk);
        load_imm = 1'b0;
        instruction = 32'hE0813102;
        #1;
        if (valid !== 1'b1 || alu_result !== 32'd17 || zero !== 1'b0)
            $fatal(1, "FAIL first instruction: valid=%b result=%d zero=%b", valid, alu_result, zero);
        // With execution disabled, this result must not be written to r3.
        @(posedge clk); #1;

        // Reading r3 in the next ADD must show it was not written while stopped.
        @(negedge clk);
        instruction = 32'hE0834002;
        #1;
        if (alu_result !== 32'd3)
            $fatal(1, "FAIL: r3 changed while execution disabled; result=%h expected 3", alu_result);

        // Enable execution and write 17 to r3.
        @(negedge clk);
        execute_enable = 1'b1;
        instruction = 32'hE0813102;
        @(posedge clk); #1;

        // ADD r4, r3, r2: checks the previous result was written back.
        @(negedge clk);
        instruction = 32'hE0834002;
        #1;
        if (valid !== 1'b1 || alu_result !== 32'd20 || zero !== 1'b0)
            $fatal(1, "FAIL second instruction: valid=%b result=%d zero=%b", valid, alu_result, zero);
        @(posedge clk); #1;

        // MOV register form is now supported.
        @(negedge clk);
        instruction = 32'hE1A03002;
        #1;
        if (valid !== 1'b1 || alu_result !== 32'd3)
            $fatal(1, "FAIL MOV register: valid=%b result=%d", valid, alu_result);

        $display("PASS: decode, shifted operand, ALU, and register writeback");
        $finish;
    end
endmodule
