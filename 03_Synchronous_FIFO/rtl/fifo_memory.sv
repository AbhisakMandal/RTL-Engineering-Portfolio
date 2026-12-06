
module fifo_memory #(
    parameter integer DATA_WIDTH = 8,
    parameter integer DEPTH = 16,
    parameter integer ADDR_WIDTH = $clog2(DEPTH)
)(
    input  logic                  clk,
    input  logic                  write_enable,
    input  logic [ADDR_WIDTH-1:0] write_address,
    input  logic [DATA_WIDTH-1:0] write_data,
    input  logic [ADDR_WIDTH-1:0] read_address,
    output logic [DATA_WIDTH-1:0] read_data
);

    logic [DATA_WIDTH-1:0] memory [0:DEPTH-1];

    // Synchronous write
    always_ff @(posedge clk) begin
        if (write_enable)
            memory[write_address] <= write_data;
    end

    // Combinational read
    always_comb begin
        read_data = memory[read_address];
    end

endmodule
