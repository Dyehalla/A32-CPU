module cond_decoder (
    input  wire [3:0] cond,
    input  wire [3:0] flags, // {N, Z, C, V}
    output logic      execute
);
    wire n = flags[3];
    wire z = flags[2];
    wire c = flags[1];
    wire v = flags[0];

    always_comb begin
        case (cond)
            4'b0000: execute = z;                 // EQ
            4'b0001: execute = ~z;                // NE
            4'b0010: execute = c;                 // CS / HS
            4'b0011: execute = ~c;                // CC / LO
            4'b0100: execute = n;                 // MI
            4'b0101: execute = ~n;                // PL
            4'b0110: execute = v;                 // VS
            4'b0111: execute = ~v;                // VC
            4'b1000: execute = c & ~z;            // HI
            4'b1001: execute = ~c | z;            // LS
            4'b1010: execute = (n == v);           // GE
            4'b1011: execute = (n != v);           // LT
            4'b1100: execute = ~z & (n == v);     // GT
            4'b1101: execute = z | (n != v);      // LE
            4'b1110: execute = 1'b1;              // AL
            default: execute = 1'b0;              // 1111 reserved here
        endcase
    end
endmodule
