module flags_reg (
    input  wire       clk,
    input  wire       reset,
    input  wire       write_enable,
    input  wire [3:0] flags_in,
    output logic [3:0] flags_out
);
    always_ff @(posedge clk) begin
        if (reset)
            flags_out <= 4'b0;
        else if (write_enable)
            flags_out <= flags_in;
    end
endmodule