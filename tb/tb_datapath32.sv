module tb_datapath32;
    logic clk;
    logic we;
    logic load_imm;
    logic [3:0] load_addr;
    logic carry_in;
    logic [3:0] rn;
    logic [3:0] rm;
    logic [3:0] rd;
    logic [31:0] imm;
    logic [3:0] alu_opcode;
    logic [11:0] operand2;
    wire [31:0] read_a;
    wire [31:0] read_b;
    wire [31:0] alu_result;
    wire zero;

    datapath32 dut (
        .clk(clk),
        .we(we),
        .load_imm(load_imm),
        .load_addr(load_addr),
        .link_write(1'b0),
        .link_value(32'b0),
        .carry_in(carry_in),
        .rn(rn),
        .rm(rm),
        .rd(rd),
        .imm(imm),
        .alu_opcode(alu_opcode),
        .operand2(operand2),
        .operand2_immediate(1'b0),
        .read_a(read_a),
        .read_b(read_b),
        .alu_result(alu_result),
        .zero(zero)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        we = 1'b0;
        load_imm = 1'b0;
        load_addr = 4'd0;
        carry_in = 1'b0;
        rn = 4'd1;
        rm = 4'd2;
        rd = 4'd0;
        imm = 32'b0;
        alu_opcode = 4'b0100;
        operand2 = 12'h002; // Rm=r2, LSL #0

        // Initialize R1 and R2 through the immediate writeback path.
        @(negedge clk);
        we = 1'b1;
        load_imm = 1'b1;
        rd = 4'd1;
        load_addr = 4'd1;
        imm = 32'h12345678;
        @(posedge clk);
        #1;

        @(negedge clk);
        rd = 4'd2;
        load_addr = 4'd2;
        imm = 32'h01020304;
        @(posedge clk);
        #1;

        // ADD R3, R1, R2
        @(negedge clk);
        load_imm = 1'b0;
        rd = 4'd3;
        alu_opcode = 4'b0100;
        #1;
        if (alu_result !== 32'h1336597C)
            $fatal(1, "FAIL: ADD result; got %h expected 1336597C", alu_result);
        @(posedge clk);
        #1;
        @(negedge clk);
        we = 1'b0;
        rn = 4'd3;
        #1;
        if (read_a !== 32'h1336597C)
            $fatal(1, "FAIL: ADD writeback to R3; got %h expected 1336597C", read_a);

        // SUB R4, R1, R2
        @(negedge clk);
        we = 1'b1;
        rn = 4'd1;
        rm = 4'd2;
        rd = 4'd4;
        alu_opcode = 4'b0010;
        #1;
        if (alu_result !== 32'h11325374)
            $fatal(1, "FAIL: SUB result; got %h expected 11325374", alu_result);
        @(posedge clk);
        #1;
        @(negedge clk);
        we = 1'b0;
        rn = 4'd4;
        #1;
        if (read_a !== 32'h11325374)
            $fatal(1, "FAIL: SUB writeback to R4; got %h expected 11325374", read_a);

        // SUB R5, R1, R1 should set the ALU zero output.
        @(negedge clk);
        we = 1'b1;
        rn = 4'd1;
        rm = 4'd1;
        rd = 4'd5;
        alu_opcode = 4'b0010;
        #1;
        if (alu_result !== 32'h00000000 || zero !== 1'b1)
            $fatal(1, "FAIL: zero result; result=%h zero=%b", alu_result, zero);
        @(posedge clk);
        #1;

        $display("PASS: immediate load, register reads, ALU, writeback, and zero flag");
        $finish;
    end
endmodule
