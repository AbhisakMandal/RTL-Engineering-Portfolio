module apb_interconnect (
    input  logic        uart_sel,
    input  logic        fifo_sel,
    input  logic        spi_sel,
    input  logic        regs_sel,

    input  logic [31:0] uart_rdata,
    input  logic [31:0] fifo_rdata,
    input  logic [31:0] spi_rdata,
    input  logic [31:0] regs_rdata,

    input  logic        uart_ready,
    input  logic        fifo_ready,
    input  logic        spi_ready,
    input  logic        regs_ready,

    input  logic        uart_error,
    input  logic        fifo_error,
    input  logic        spi_error,
    input  logic        regs_error,

    output logic [31:0] prdata,
    output logic        pready,
    output logic        pslverr
);

    always_comb begin
        prdata  = 32'h00000000;
        pready  = 1'b1;
        pslverr = 1'b0;

        if (uart_sel) begin
            prdata  = uart_rdata;
            pready  = uart_ready;
            pslverr = uart_error;
        end
        else if (fifo_sel) begin
            prdata  = fifo_rdata;
            pready  = fifo_ready;
            pslverr = fifo_error;
        end
        else if (spi_sel) begin
            prdata  = spi_rdata;
            pready  = spi_ready;
            pslverr = spi_error;
        end
        else if (regs_sel) begin
            prdata  = regs_rdata;
            pready  = regs_ready;
            pslverr = regs_error;
        end
        else begin
            prdata  = 32'h00000000;
            pready  = 1'b1;
            pslverr = 1'b1;
        end
    end

endmodule