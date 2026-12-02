module pc32 (
    input  wire        clk,
    input  wire        reset,
    input  wire        enable,
    input  wire        branch,
    input  wire [31:0] branch_target,
    input  wire        pc_write,
    input  wire [31:0] pc_write_value,
    output logic [31:0] pc
);
    always_ff @(posedge clk) begin
        if (reset)
            pc <= 32'b0;
        else if (enable) begin
            if (branch)
                pc <= branch_target;
            else if (pc_write)
                pc <= pc_write_value;
            else
                pc <= pc + 32'd4;
        end
    end
endmodule
