module tb_flags_integration;
    logic clk;
    logic reset;
    logic execute_enable;
    logic [31:0] instruction;
    logic load_imm;
    logic [3:0] load_addr;
    logic [31:0] imm;
    wire valid;
    wire [31:0] alu_result;
    wire zero;
    wire [3:0] flags;

    arm_execute32 dut (
        .clk(clk),
        .execute_enable(execute_enable),
        .instruction(instruction),
        .pc(32'b0),
        .load_imm(load_imm),
        .load_addr(load_addr),
        .imm(imm),
        .reset(reset),
        .valid(valid),
        .alu_result(alu_result),
        .zero(zero),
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
        execute_enable = 1'b0;
        instruction = 32'b0;
        load_imm = 1'b0;
        load_addr = 4'b0;
        imm = 32'b0;

        // Reset the status register, then preload r1=5, r2=3, and r3=99.
        @(posedge clk); #1;
        load_reg(4'd1, 32'd5);
        load_reg(4'd2, 32'd3);
        load_reg(4'd3, 32'd99);
        load_reg(4'd5, 32'd0);
        load_reg(4'd6, 32'h7FFFFFFF);
        load_reg(4'd7, 32'h00000001);
        load_reg(4'd8, 32'hFFFFFFFF);
        load_reg(4'd9, 32'h80000001);

        @(negedge clk);
        reset = 1'b0;
        load_imm = 1'b0;
        execute_enable = 1'b1;

        // CMP r1, r1: result=0, flags=NZCV=0110, r3 must remain 99.
        instruction = 32'hE1510001;
        #1;
        if (valid !== 1'b1 || alu_result !== 32'd0)
            $fatal(1, "CMP decode/result failed: valid=%b result=%h", valid, alu_result);
        @(posedge clk); #1;
        if (flags !== 4'b0110 || dut.datapath.regfile.regs[3] !== 32'd99)
            $fatal(1, "CMP flags/writeback failed: flags=%b r3=%h", flags, dut.datapath.regfile.regs[3]);

        // ADDEQ r4, r1, r2: executes because Z=1, result=8, S=0.
        @(negedge clk);
        instruction = 32'h00814002;
        #1;
        if (valid !== 1'b1 || alu_result !== 32'd8)
            $fatal(1, "ADDEQ failed: valid=%b result=%d flags=%b", valid, alu_result, flags);
        @(posedge clk); #1;
        if (dut.datapath.regfile.regs[4] !== 32'd8 || flags !== 4'b0110)
            $fatal(1, "ADDEQ write/flag preservation failed: flags=%b r4=%h", flags, dut.datapath.regfile.regs[4]);

        // ADDNE r5, r1, r2: condition fails and must not write r5.
        @(negedge clk);
        instruction = 32'h10815002;
        #1;
        if (valid !== 1'b0 || alu_result !== 32'd0)
            $fatal(1, "ADDNE condition gating failed: valid=%b result=%d flags=%b", valid, alu_result, flags);
        @(posedge clk); #1;
        if (dut.datapath.regfile.regs[5] !== 32'd0 || flags !== 4'b0110)
            $fatal(1, "ADDNE changed state: flags=%b r5=%h", flags, dut.datapath.regfile.regs[5]);

        // ADDS r10,r6,r7: signed overflow sets V before logical operations.
        @(negedge clk);
        instruction = 32'hE096A007;
        @(posedge clk); #1;
        if (flags !== 4'b1001 || dut.datapath.regfile.regs[10] !== 32'h80000000)
            $fatal(1, "ADDS flags/result failed: flags=%b", flags);

        // ANDS r11,r8,r9,LSR #1: shifter sets C; logical operation preserves V.
        @(negedge clk);
        instruction = 32'hE018B0A9;
        @(posedge clk); #1;
        if (flags !== 4'b0011 || dut.datapath.regfile.regs[11] !== 32'h40000000)
            $fatal(1, "ANDS flags/result failed: flags=%b", flags);

        // ORRS r12,r8,r9: LSL #0 preserves C as well as V.
        @(negedge clk);
        instruction = 32'hE198C009;
        @(posedge clk); #1;
        if (flags !== 4'b1011 || dut.datapath.regfile.regs[12] !== 32'hFFFFFFFF)
            $fatal(1, "ORRS flags/result failed: flags=%b", flags);

        // EORS r12,r8,r8: zero result, preserving C and V.
        @(negedge clk);
        instruction = 32'hE038C008;
        @(posedge clk); #1;
        if (flags !== 4'b0111 || dut.datapath.regfile.regs[12] !== 32'h00000000)
            $fatal(1, "EORS flags/result failed: flags=%b", flags);

        $display("PASS: CMP, condition gating, arithmetic and logical NZCV using ARM opcodes");
        $finish;
    end
endmodule
