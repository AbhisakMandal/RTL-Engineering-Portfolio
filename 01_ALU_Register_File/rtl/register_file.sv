
module register_file #(
    parameter WIDTH      = 8,
    parameter ADDR_WIDTH = 3,
    parameter DEPTH      = (1 << ADDR_WIDTH)
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  write_enable,
    input  logic [ADDR_WIDTH-1:0] write_addr,
    input  logic [WIDTH-1:0]      write_data,

    input  logic [ADDR_WIDTH-1:0] read_addr_a,
    input  logic [ADDR_WIDTH-1:0] read_addr_b,

    output logic [WIDTH-1:0]      read_data_a,
    output logic [WIDTH-1:0]      read_data_b
);

    logic [WIDTH-1:0] registers [0:DEPTH-1];

    integer i;

    // Asynchronous active-low reset
    // Synchronous write
    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            for (i = 0; i < DEPTH; i = i + 1) begin
                registers[i] <= '0;
            end

        end
        else if (write_enable) begin

            registers[write_addr] <= write_data;

        end

    end

    // Two asynchronous read ports
    always_comb begin

        read_data_a = registers[read_addr_a];
        read_data_b = registers[read_addr_b];

    end

endmodule
