module tb_branch_link;
    logic clk = 0;
    logic reset = 1;
    logic enable = 0;
    logic load_imm = 0;
    logic [3:0] load_addr = 0;
    logic [31:0] imm = 0;
    wire [31:0] pc, instruction, alu_result;
    wire valid;
    wire [3:0] flags;

    arm_cpu32 dut (.*);
    always #5 clk = ~clk;

    task automatic preload(input logic [3:0] addr, input logic [31:0] value);
        @(negedge clk);
        load_imm = 1;
        load_addr = addr;
        imm = value;
        @(posedge clk); #1;
    endtask

    task automatic check_state(input logic [31:0] expected_pc,
                               input logic [31:0] expected_lr,
                               input logic [3:0] expected_flags);
        if (pc !== expected_pc ||
            dut.exec.datapath.regfile.regs[14] !== expected_lr ||
            flags !== expected_flags)
            $fatal(1, "pc=%h lr=%h flags=%b expected pc=%h lr=%h flags=%b",
                   pc, dut.exec.datapath.regfile.regs[14], flags,
                   expected_pc, expected_lr, expected_flags);
        if (dut.exec.datapath.regfile.regs[0] !== 32'd7)
            $fatal(1, "Unexpected write to r0");
    endtask

    initial begin
        // Inject instructions at the ROM output to test the real CPU wiring
        // without changing the default demonstration program.
        force dut.rom.instruction = 32'hEB000000; // BL, target PC+8
        preload(0, 7);
        preload(3, 99);
        preload(14, 32'hDEADBEEF);
        @(negedge clk);
        reset = 0;
        load_imm = 0;
        @(posedge clk); #1;
        check_state(0, 32'hDEADBEEF, 0); // stopped BL must not write LR

        @(negedge clk);
        enable = 1;
        load_imm = 1;
        // External load has priority and stalls the pending BL, including PC.
        preload(3, 123);
        check_state(0, 32'hDEADBEEF, 0);
        if (dut.exec.datapath.regfile.regs[3] !== 123)
            $fatal(1, "External preload did not select load_addr/imm");
        preload(14, 32'hABCDEF00);
        check_state(0, 32'hABCDEF00, 0);

        @(negedge clk);
        load_imm = 0;
        @(posedge clk); #1;
        check_state(8, 4, 0); // PC and LR change together

        @(negedge clk);
        force dut.rom.instruction = 32'hEAFFFFFE; // B to self
        @(posedge clk); #1;
        check_state(8, 4, 0); // B must not touch LR

        @(negedge clk);
        force dut.rom.instruction = 32'hE1500000; // CMP r0,r0
        @(posedge clk); #1;
        check_state(12, 4, 4'b0110);

        @(negedge clk);
        force dut.rom.instruction = 32'h1B000000; // BLNE, Z=1: skipped
        @(posedge clk); #1;
        check_state(16, 4, 4'b0110);

        @(negedge clk);
        force dut.rom.instruction = 32'h0B000001; // BLEQ, PC=0x10 -> 0x1c
        @(posedge clk); #1;
        check_state(28, 20, 4'b0110);

        @(negedge clk);
        force dut.rom.instruction = 32'hEBFFFFF7; // BL backwards to 0
        @(posedge clk); #1;
        check_state(0, 32, 4'b0110);

        @(negedge clk);
        reset = 1; // enabled BL must not write LR during reset
        @(posedge clk); #1;
        check_state(0, 32, 0);

        @(negedge clk);
        reset = 0;
        force dut.rom.instruction = 32'hE0803000; // ADD r3,r0,r0
        @(posedge clk); #1;
        check_state(4, 32, 0);
        if (dut.exec.datapath.regfile.regs[3] !== 14)
            $fatal(1, "ALU writeback did not select rd/result");

        release dut.rom.instruction;
        $display("PASS: BL writeback, conditions, B, preload, enable, reset and ALU writeback");
        $finish;
    end
endmodule
