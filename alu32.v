module alu32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  opcode, // ARM data-processing instruction[24:21]
    output logic [3:0] flags, // N, Z, C, V
    output logic [31:0] result,
    output logic zero
);
    always_comb begin
        result = 32'b0;
        flags  = 4'b0;

        case (opcode)
            4'b0100: begin // ADD
                {flags[1], result} =
                    {1'b0, a} + {1'b0, b};

                flags[0] = ~(a[31] ^ b[31])
                         &  (result[31] ^ a[31]);
            end

            4'b0010, 4'b1010: begin // SUB / CMP
                result = a - b;

                flags[1] = (a >= b);

                flags[0] = (a[31] ^ b[31])
                         & (result[31] ^ a[31]);
            end

            4'b0000: result = a & b; // AND
            4'b1100: result = a | b; // ORR
            4'b0001: result = a ^ b; // EOR
            4'b1101: result = b;

            default: begin end
        endcase

        flags[3] = result[31];          // N
        flags[2] = (result == 32'b0);   // Z
        zero     = flags[2];
    end
endmodule
