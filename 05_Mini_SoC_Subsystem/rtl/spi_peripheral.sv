module spi_peripheral #(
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

    input  logic        spi_miso,
    output logic        spi_sclk,
    output logic        spi_mosi,
    output logic        spi_cs_n
);

    logic       spi_start;
    logic [7:0] spi_tx_data;
    logic [7:0] spi_rx_data;
    logic       spi_busy;
    logic       spi_done;

    wire access = psel && penable;

    spi_master #(
        .CLK_DIV(SPI_CLK_DIV)
    ) spi_unit (
        .clk     (pclk),
        .rst_n   (preset_n),
        .start   (spi_start),
        .tx_data (spi_tx_data),
        .miso    (spi_miso),
        .rx_data (spi_rx_data),
        .sclk    (spi_sclk),
        .mosi    (spi_mosi),
        .cs_n    (spi_cs_n),
        .busy    (spi_busy),
        .done    (spi_done)
    );

    always_ff @(posedge pclk or negedge preset_n) begin
        if (!preset_n) begin
            spi_start   <= 1'b0;
            spi_tx_data <= 8'h00;
        end
        else begin
            spi_start <= 1'b0;

            if (access && pwrite && paddr[3:0] == 4'h0 && !spi_busy) begin
                spi_tx_data <= pwdata[7:0];
                spi_start   <= 1'b1;
            end
        end
    end

    always_comb begin
        prdata  = 32'h00000000;
        pready  = 1'b1;
        pslverr = 1'b0;

        if (access && !pwrite) begin
            case (paddr[3:0])
                4'h4: prdata = {24'h0, spi_rx_data};
                4'h8: prdata = {30'h0, spi_done, spi_busy};
                default: begin
                    prdata  = 32'h00000000;
                    pslverr = 1'b1;
                end
            endcase
        end
        else if (access && pwrite && paddr[3:0] != 4'h0) begin
            pslverr = 1'b1;
        end
        else if (access && pwrite && paddr[3:0] == 4'h0 && spi_busy) begin
            pslverr = 1'b1;
        end
    end

endmodule