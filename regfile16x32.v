module regfile16x32 (
    input wire clk, 
    input wire we,
    input wire [3:0] ra1,
    input wire [3:0] ra2, 
    input wire [3:0] wa, 
    input wire [31:0] wd,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    logic [31:0] regs [0:15];
    always_ff @(posedge clk) begin
        if (we)
            regs[wa] <= wd;
    end

    assign rd1 = regs[ra1];
    assign rd2 = regs[ra2];

endmodule


