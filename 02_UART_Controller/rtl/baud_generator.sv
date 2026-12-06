
module baud_generator #(
    parameter integer CLK_FREQ  = 50_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input  logic clk,
    input  logic rst_n,
    output logic baud_tick
);

    localparam integer DIVISOR =
        (CLK_FREQ / BAUD_RATE);

    localparam integer COUNT_WIDTH =
        (DIVISOR <= 1) ? 1 : $clog2(DIVISOR);

    logic [COUNT_WIDTH-1:0] count;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count     <= '0;
            baud_tick <= 1'b0;
        end
        else begin
            baud_tick <= 1'b0;

            if (count == DIVISOR - 1) begin
                count     <= '0;
                baud_tick <= 1'b1;
            end
            else begin
                count <= count + 1'b1;
            end
        end
    end

endmodule
