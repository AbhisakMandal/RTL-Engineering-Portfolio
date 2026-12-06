
module sync_fifo #(
    parameter integer DATA_WIDTH = 8,
    parameter integer DEPTH = 16,
    parameter integer ADDR_WIDTH = $clog2(DEPTH),
    parameter integer COUNT_WIDTH = $clog2(DEPTH + 1)
)(
    input  logic                   clk,
    input  logic                   rst_n,

    input  logic                   write_enable,
    input  logic [DATA_WIDTH-1:0]  write_data,

    input  logic                   read_enable,
    output logic [DATA_WIDTH-1:0]  read_data,

    output logic                   full,
    output logic                   empty,

    output logic [COUNT_WIDTH-1:0] occupancy,

    output logic                   overflow,
    output logic                   underflow
);

    logic [ADDR_WIDTH-1:0] write_pointer;
    logic [ADDR_WIDTH-1:0] read_pointer;

    logic memory_write_enable;

    logic [DATA_WIDTH-1:0] memory_read_data;

    fifo_control #(
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .COUNT_WIDTH(COUNT_WIDTH)
    ) control_inst (
        .clk(clk),
        .rst_n(rst_n),
        .write_enable(write_enable),
        .read_enable(read_enable),
        .write_pointer(write_pointer),
        .read_pointer(read_pointer),
        .full(full),
        .empty(empty),
        .occupancy(occupancy),
        .memory_write_enable(memory_write_enable)
    );

    fifo_memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) memory_inst (
        .clk(clk),
        .write_enable(memory_write_enable),
        .write_address(write_pointer),
        .write_data(write_data),
        .read_address(read_pointer),
        .read_data(memory_read_data)
    );

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            read_data <= '0;
            overflow  <= 1'b0;
            underflow <= 1'b0;
        end
        else begin
            overflow  <= write_enable && full;
            underflow <= read_enable && empty;

            if (read_enable && !empty)
                read_data <= memory_read_data;
        end
    end

endmodule
