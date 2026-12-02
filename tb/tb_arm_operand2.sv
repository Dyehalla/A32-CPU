module tb_arm_operand2;
    logic [11:0] operand2;
    logic [31:0] rm_value;
    logic carry_in;
    logic immediate;
    wire [31:0] value;
    wire carry_out;

    arm_operand2 dut (
        .operand2(operand2),
        .rm_value(rm_value),
        .carry_in(carry_in),
        .immediate(immediate),
        .value(value),
        .carry_out(carry_out)
    );

    task automatic check(
        input logic [11:0] op2,
        input logic [31:0] rm,
        input logic cin,
        input logic [31:0] expected_value,
        input logic expected_carry
    );
        begin
            operand2 = op2;
            rm_value = rm;
            carry_in = cin;
            immediate = 1'b0;
            #1;
            if (value !== expected_value || carry_out !== expected_carry)
                $fatal(1, "FAIL op2=%h rm=%h cin=%b got value=%h carry=%b expected value=%h carry=%b",
                       op2, rm, cin, value, carry_out, expected_value, expected_carry);
        end
    endtask

    task automatic check_immediate(
        input logic [11:0] op2,
        input logic cin,
        input logic [31:0] expected_value,
        input logic expected_carry
    );
        begin
            operand2 = op2;
            rm_value = 32'b0;
            carry_in = cin;
            immediate = 1'b1;
            #1;
            if (value !== expected_value || carry_out !== expected_carry)
                $fatal(1, "FAIL immediate op2=%h got value=%h carry=%b expected value=%h carry=%b",
                       op2, value, carry_out, expected_value, expected_carry);
        end
    endtask

    initial begin
        // Immediate shifts: [11:7]=amount, [6:5]=type, [4]=0, [3:0]=Rm.
        check(12'h003, 32'h00000005, 1'b0, 32'h00000005, 1'b0); // LSL #0
        check(12'h183, 32'h00000005, 1'b0, 32'h00000028, 1'b0); // LSL #3
        check(12'h0A3, 32'h80000000, 1'b0, 32'h40000000, 1'b0); // LSR #1
        check(12'h0C3, 32'h80000001, 1'b0, 32'hC0000000, 1'b1); // ASR #1
        check(12'h0E3, 32'h80000001, 1'b0, 32'hC0000000, 1'b1); // ROR #1
        check(12'h063, 32'h00000003, 1'b1, 32'h80000001, 1'b1); // RRX
        check_immediate(12'h005, 1'b1, 32'h00000005, 1'b1); // #5, rotate 0
        check_immediate(12'h101, 1'b0, 32'h40000000, 1'b0); // #1 ROR #2
        check_immediate(12'h801, 1'b0, 32'h00010000, 1'b0); // #1 ROR #16
        $display("PASS: ARM Operand2 immediate shifts");
        $finish;
    end
endmodule
