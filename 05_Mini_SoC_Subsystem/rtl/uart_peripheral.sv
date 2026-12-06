module uart_peripheral #(
    parameter integer CLK_FREQ = 50000000,
    parameter integer BAUD_RATE = 9600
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
    output logic        uart_tx
);

    logic       tx_start;
    logic [7:0] tx_data;
    logic       tx_busy;
    logic       tx_done;

    logic [7:0] rx_data;
    logic       rx_valid;

    wire access = psel && penable;

    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_unit (
        .clk       (pclk),
        .rst_n     (preset_n),
        .tx_start  (tx_start),
        .tx_data   (tx_data),
        .tx_serial (uart_tx),
        .tx_busy   (tx_busy),
        .tx_done   (tx_done),
        .rx_serial (uart_rx),
        .rx_data   (rx_data),
        .rx_valid  (rx_valid)
    );

    always_ff @(posedge pclk or negedge preset_n) begin
        if (!preset_n) begin
            tx_start <= 1'b0;
            tx_data  <= 8'h00;
        end
        else begin
            tx_start <= 1'b0;

            if (access && pwrite && paddr[3:0] == 4'h0 && !tx_busy) begin
                tx_data  <= pwdata[7:0];
                tx_start <= 1'b1;
            end
        end
    end

    always_comb begin
        prdata  = 32'h00000000;
        pready  = 1'b1;
        pslverr = 1'b0;

        if (access && !pwrite) begin
            case (paddr[3:0])
                4'h4: prdata = {24'h0, rx_data};
                4'h8: prdata = {29'h0, rx_valid, tx_done, tx_busy};
                default: begin
                    prdata  = 32'h00000000;
                    pslverr = 1'b1;
                end
            endcase
        end
        else if (access && pwrite && paddr[3:0] != 4'h0) begin
            pslverr = 1'b1;
        end
        else if (access && pwrite && paddr[3:0] == 4'h0 && tx_busy) begin
            pslverr = 1'b1;
        end
    end

endmodule