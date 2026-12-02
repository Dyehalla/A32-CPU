module tb_pc_architecture;
    logic clk = 0;
    logic reset = 1;
    logic enable = 0;
    logic load_imm = 0;
    logic [3:0] load_addr = 0;
    logic [31:0] imm = 0;
    wire [31:0] pc;
    wire [31:0] instruction;
    wire valid;
    wire [31:0] alu_result;
    wire [3:0] flags;

    arm_cpu32 dut (.*);
    always #5 clk = ~clk;

    task automatic preload(input logic [3:0] addr, input logic [31:0] value);
        @(negedge clk);
        load_imm = 1'b1;
        load_addr = addr;
        imm = value;
        @(posedge clk); #1;
    endtask

    initial begin
        // LR is an ordinary r14 register; r15 is represented by the PC.
        @(posedge clk); #1;
        preload(4'd14, 32'h00000020);

        // MOV pc, lr: writeback to r15 must redirect the real PC.
        @(negedge clk);
        reset = 1'b0;
        load_imm = 1'b0;
        enable = 1'b1;
        force dut.rom.instruction = 32'hE1A0F00E;
        #1;
        if (valid !== 1'b1 || alu_result !== 32'h00000020)
            $fatal(1, "MOV pc,lr decode/result failed: valid=%b result=%h", valid, alu_result);
        @(posedge clk); #1;
        if (pc !== 32'h00000020)
            $fatal(1, "MOV pc,lr did not update PC: pc=%h", pc);

        // MOV r0, pc: reading r15 from Operand2 must produce PC+8.
        @(negedge clk);
        force dut.rom.instruction = 32'hE1A0000F;
        #1;
        if (alu_result !== 32'h00000028)
            $fatal(1, "MOV r0,pc did not read PC+8: result=%h", alu_result);
        @(posedge clk); #1;
        if (dut.exec.datapath.regfile.regs[0] !== 32'h00000028 ||
            pc !== 32'h00000024)
            $fatal(1, "MOV r0,pc writeback failed: r0=%h pc=%h",
                   dut.exec.datapath.regfile.regs[0], pc);

        // Rn=PC also uses PC+8: ADD r1, pc, #4 = 0x24+8+4 = 0x30.
        @(negedge clk);
        force dut.rom.instruction = 32'hE28F1004;
        #1;
        if (alu_result !== 32'h00000030)
            $fatal(1, "ADD r1,pc,#4 failed: result=%h", alu_result);
        @(posedge clk); #1;
        if (dut.exec.datapath.regfile.regs[1] !== 32'h00000030)
            $fatal(1, "ADD r1,pc,#4 writeback failed: r1=%h",
                   dut.exec.datapath.regfile.regs[1]);

        release dut.rom.instruction;
        $display("PASS: architectural PC reads, MOV pc,lr, and PC writeback");
        $finish;
    end
endmodule
