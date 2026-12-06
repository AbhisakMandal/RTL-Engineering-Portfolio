
module spi_master #(
    parameter integer CLK_DIV = 4
)(
    input  logic       clk,
    input  logic       rst_n,

    input  logic       start,
    input  logic [7:0] tx_data,
    input  logic       miso,

    output logic [7:0] rx_data,

    output logic       sclk,
    output logic       mosi,
    output logic       cs_n,

    output logic       busy,
    output logic       done
);

    logic spi_tick;
    logic spi_clock_unused;

    spi_clock_gen #(
        .CLK_DIV(CLK_DIV)
    ) clock_inst (
        .clk(clk),
        .rst_n(rst_n),
        .enable(busy || start),
        .spi_clk(spi_clock_unused),
        .spi_tick(spi_tick)
    );

    spi_controller controller_inst (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .spi_tick(spi_tick),
        .tx_data(tx_data),
        .miso(miso),
        .rx_data(rx_data),
        .sclk(sclk),
        .mosi(mosi),
        .cs_n(cs_n),
        .busy(busy),
        .done(done)
    );

endmodule
