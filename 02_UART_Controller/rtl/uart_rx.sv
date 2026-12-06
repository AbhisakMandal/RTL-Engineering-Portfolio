
module uart_rx #(
    parameter integer CLKS_PER_BIT = 5208
)(
    input  logic       clk,
    input  logic       rst_n,
    input  logic       rx_serial,
    output logic [7:0] rx_data,
    output logic       rx_valid
);

    localparam integer COUNT_WIDTH =
        (CLKS_PER_BIT <= 1) ? 1 : $clog2(CLKS_PER_BIT);

    typedef enum logic [1:0] {
        RX_IDLE,
        RX_START,
        RX_DATA,
        RX_STOP
    } state_t;

    state_t state;

    logic [COUNT_WIDTH-1:0] clock_count;
    logic [2:0] bit_index;
    logic [7:0] data_buffer;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= RX_IDLE;
            clock_count <= '0;
            bit_index   <= 3'd0;
            data_buffer <= 8'h00;
            rx_data     <= 8'h00;
            rx_valid    <= 1'b0;
        end
        else begin
            rx_valid <= 1'b0;

            case (state)

                RX_IDLE: begin
                    clock_count <= '0;
                    bit_index   <= 3'd0;

                    if (rx_serial == 1'b0)
                        state <= RX_START;
                end

                RX_START: begin
                    if (clock_count == (CLKS_PER_BIT / 2) - 1) begin
                        clock_count <= '0;

                        if (rx_serial == 1'b0)
                            state <= RX_DATA;
                        else
                            state <= RX_IDLE;
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                RX_DATA: begin
                    if (clock_count == CLKS_PER_BIT - 1) begin
                        clock_count <= '0;
                        data_buffer[bit_index] <= rx_serial;

                        if (bit_index == 3'd7) begin
                            bit_index <= 3'd0;
                            state <= RX_STOP;
                        end
                        else begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                RX_STOP: begin
                    if (clock_count == CLKS_PER_BIT - 1) begin
                        clock_count <= '0;

                        if (rx_serial == 1'b1) begin
                            rx_data  <= data_buffer;
                            rx_valid <= 1'b1;
                        end

                        state <= RX_IDLE;
                    end
                    else begin
                        clock_count <= clock_count + 1'b1;
                    end
                end

                default: begin
                    state       <= RX_IDLE;
                    clock_count <= '0;
                end

            endcase
        end
    end

endmodule
