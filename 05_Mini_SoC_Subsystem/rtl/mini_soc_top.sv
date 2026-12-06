module mini_soc_top #(
    parameter integer CLK_FREQ    = 50000000,
    parameter integer BAUD_RATE   = 9600,
    parameter integer SPI_CLK_DIV = 4
)(
    input  logic        pclk,
    input  logic        preset_n,

    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [7:0]  paddr,
    input  logic [31:0] pwdata,

    output logic [31:0] prdata,
    output logic        pready,
    output logic        pslverr,

    input  logic        uart_rx,
    output logic        uart_tx,

    input  logic        spi_miso,
    output logic        spi_sclk,
    output logic        spi_mosi,
    output logic        spi_cs_n
);

    logic uart_sel, fifo_sel, spi_sel, regs_sel;

    logic [31:0] uart_rdata, fifo_rdata, spi_rdata, regs_rdata;
    logic uart_ready, fifo_ready, spi_ready, regs_ready;
    logic uart_error, fifo_error, spi_error, regs_error;

    address_decoder decoder (
        .paddr    (paddr),
        .uart_sel (uart_sel),
        .fifo_sel (fifo_sel),
        .spi_sel  (spi_sel),
        .regs_sel (regs_sel)
    );

    uart_peripheral #(
        .CLK_FREQ  (CLK_FREQ),
        .BAUD_RATE (BAUD_RATE)
    ) uart_unit (
        .pclk     (pclk),
        .preset_n (preset_n),
        .psel     (psel && uart_sel),
        .penable  (penable),
        .pwrite   (pwrite),
        .paddr    (paddr),
        .pwdata   (pwdata),
        .prdata   (uart_rdata),
        .pready   (uart_ready),
        .pslverr  (uart_error),
        .uart_rx  (uart_rx),
        .uart_tx  (uart_tx)
    );

    fifo_peripheral fifo_unit (
        .pclk     (pclk),
        .preset_n (preset_n),
        .psel     (psel && fifo_sel),
        .penable  (penable),
        .pwrite   (pwrite),
        .paddr    (paddr),
        .pwdata   (pwdata),
        .prdata   (fifo_rdata),
        .pready   (fifo_ready),
        .pslverr  (fifo_error)
    );

    spi_peripheral #(
        .SPI_CLK_DIV (SPI_CLK_DIV)
    ) spi_unit (
        .pclk     (pclk),
        .preset_n (preset_n),
        .psel     (psel && spi_sel),
        .penable  (penable),
        .pwrite   (pwrite),
        .paddr    (paddr),
        .pwdata   (pwdata),
        .prdata   (spi_rdata),
        .pready   (spi_ready),
        .pslverr  (spi_error),
        .spi_miso (spi_miso),
        .spi_sclk (spi_sclk),
        .spi_mosi (spi_mosi),
        .spi_cs_n (spi_cs_n)
    );

    apb_registers regs_unit (
        .pclk     (pclk),
        .preset_n (preset_n),
        .psel     (psel && regs_sel),
        .penable  (penable),
        .pwrite   (pwrite),
        .paddr    (paddr),
        .pwdata   (pwdata),
        .prdata   (regs_rdata),
        .pready   (regs_ready),
        .pslverr  (regs_error)
    );

    apb_interconnect apb_bus_mux (
        .uart_sel   (uart_sel),
        .fifo_sel   (fifo_sel),
        .spi_sel    (spi_sel),
        .regs_sel   (regs_sel),

        .uart_rdata (uart_rdata),
        .fifo_rdata (fifo_rdata),
        .spi_rdata  (spi_rdata),
        .regs_rdata (regs_rdata),

        .uart_ready (uart_ready),
        .fifo_ready (fifo_ready),
        .spi_ready  (spi_ready),
        .regs_ready (regs_ready),

        .uart_error (uart_error),
        .fifo_error (fifo_error),
        .spi_error  (spi_error),
        .regs_error (regs_error),

        .prdata     (prdata),
        .pready     (pready),
        .pslverr    (pslverr)
    );

endmodule