module instruction_rom (
    input  wire [31:0] address,
    output logic [31:0] instruction
);
    always_comb begin
        case (address)
            32'h00000000: instruction = 32'hE0813002; // ADD r3, r1, r2
            32'h00000004: instruction = 32'hE0414002; // SUB r4, r1, r2
            32'h00000008: instruction = 32'hE0015002; // AND r5, r1, r2
            32'h0000000C: instruction = 32'hE1816002; // ORR r6, r1, r2
            32'h00000010: instruction = 32'hEAFFFFFC; // B 0x00000008
            default:      instruction = 32'b0;
        endcase
    end
endmodule
