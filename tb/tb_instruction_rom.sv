module tb_instruction_rom;
    logic [31:0] address;
    wire [31:0] instruction;

    instruction_rom dut (
        .address(address),
        .instruction(instruction)
    );

    task automatic check_word(input logic [31:0] addr, input logic [31:0] expected);
        begin
            address = addr;
            #1;
            if (instruction !== expected)
                $fatal(1, "FAIL address=%h got instruction=%h expected=%h",
                       addr, instruction, expected);
        end
    endtask

    initial begin
        check_word(32'h00000000, 32'hE0813002); // ADD r3, r1, r2
        check_word(32'h00000004, 32'hE0414002); // SUB r4, r1, r2
        check_word(32'h00000008, 32'hE0015002); // AND r5, r1, r2
        check_word(32'h0000000C, 32'hE1816002); // ORR r6, r1, r2
        check_word(32'h00000010, 32'hEAFFFFFC); // B 0x00000008
        check_word(32'h00000014, 32'h00000000); // Empty ROM location
        check_word(32'h00000100, 32'h00000000); // Out-of-range address

        $display("PASS: instruction ROM address decoding");
        $finish;
    end
endmodule
