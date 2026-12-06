module address_decoder (
    input  logic [7:0] paddr,
    output logic       uart_sel,
    output logic       fifo_sel,
    output logic       spi_sel,
    output logic       regs_sel
);

    always_comb begin
        uart_sel = 1'b0;
        fifo_sel = 1'b0;
        spi_sel  = 1'b0;
        regs_sel = 1'b0;

        case (paddr[7:4])
            4'h0: uart_sel = 1'b1; // 0x00-0x0F
            4'h1: fifo_sel = 1'b1; // 0x10-0x1F
            4'h2: spi_sel  = 1'b1; // 0x20-0x2F
            4'h3: regs_sel = 1'b1; // 0x30-0x3F
            default: begin
                uart_sel = 1'b0;
                fifo_sel = 1'b0;
                spi_sel  = 1'b0;
                regs_sel = 1'b0;
            end
        endcase
    end

endmodule