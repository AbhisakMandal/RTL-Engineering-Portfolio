
module alu_top #(
    parameter WIDTH      = 8,
    parameter ADDR_WIDTH = 3
)(
    input  logic                  clk,
    input  logic                  rst_n,

    // External register loading
    input  logic                  load_enable,
    input  logic [ADDR_WIDTH-1:0] load_addr,
    input  logic [WIDTH-1:0]      load_data,

    // ALU result writeback
    input  logic                  write_enable,
    input  logic [ADDR_WIDTH-1:0] write_addr,

    // Read addresses
    input  logic [ADDR_WIDTH-1:0] read_addr_a,
    input  logic [ADDR_WIDTH-1:0] read_addr_b,

    // ALU operation
    input  logic [3:0] opcode,

    // Outputs
    output logic [WIDTH-1:0] read_data_a,
    output logic [WIDTH-1:0] read_data_b,
    output logic [WIDTH-1:0] alu_result,
    output logic             zero,
    output logic             carry
);

    logic                  rf_write_enable;
    logic [ADDR_WIDTH-1:0] rf_write_addr;
    logic [WIDTH-1:0]      rf_write_data;

    // Select register file write source
    always_comb begin

        rf_write_enable = 1'b0;
        rf_write_addr   = '0;
        rf_write_data   = '0;

        if (load_enable) begin

            rf_write_enable = 1'b1;
            rf_write_addr   = load_addr;
            rf_write_data   = load_data;

        end
        else if (write_enable) begin

            rf_write_enable = 1'b1;
            rf_write_addr   = write_addr;
            rf_write_data   = alu_result;

        end

    end

    // Register file
    register_file #(
        .WIDTH(WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_register_file (

        .clk(clk),
        .rst_n(rst_n),

        .write_enable(rf_write_enable),
        .write_addr(rf_write_addr),
        .write_data(rf_write_data),

        .read_addr_a(read_addr_a),
        .read_addr_b(read_addr_b),

        .read_data_a(read_data_a),
        .read_data_b(read_data_b)

    );

    // ALU
    alu #(
        .WIDTH(WIDTH)
    ) u_alu (

        .a(read_data_a),
        .b(read_data_b),
        .opcode(opcode),

        .result(alu_result),
        .zero(zero),
        .carry(carry)

    );

endmodule
