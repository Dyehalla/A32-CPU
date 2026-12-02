module reg8 (
    input wire clk,
    input wire reset,
    input wire enable,
    input wire [7:0] d,
    output logic [7:0] q
);
    always_ff @(posedge clk) begin
        if (reset)
            q <= 8'b0;
        else if (enable)
            q <= d;
    end

endmodule