module memory #(
    parameter WORDS = 256
) (
    input  wire        clk,
    input  wire        write_enable,
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    output wire [31:0] read_data
);
    logic [31:0] memory [0:WORDS-1];
    assign read_data = memory[address[9:2]];

    always_ff @(posedge clk) begin
        if (write_enable)
            memory[address[9:2]] <= write_data;
    end

endmodule