
module spi_clock_gen #(
    parameter integer CLK_DIV = 4
)(
    input  logic clk,
    input  logic rst_n,
    input  logic enable,
    output logic spi_clk,
    output logic spi_tick
);

    localparam integer COUNT_WIDTH =
        (CLK_DIV <= 1) ? 1 : $clog2(CLK_DIV);

    logic [COUNT_WIDTH-1:0] count;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count    <= '0;
            spi_clk  <= 1'b0;
            spi_tick <= 1'b0;
        end
        else begin
            spi_tick <= 1'b0;

            if (!enable) begin
                count   <= '0;
                spi_clk <= 1'b0;
            end
            else if (count == CLK_DIV - 1) begin
                count    <= '0;
                spi_clk  <= ~spi_clk;
                spi_tick <= 1'b1;
            end
            else begin
                count <= count + 1'b1;
            end
        end
    end

endmodule
