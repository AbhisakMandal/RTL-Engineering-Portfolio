
module spi_controller (
    input  logic       clk,
    input  logic       rst_n,

    input  logic       start,
    input  logic       spi_tick,

    input  logic [7:0] tx_data,
    input  logic       miso,

    output logic [7:0] rx_data,

    output logic       sclk,
    output logic       mosi,
    output logic       cs_n,

    output logic       busy,
    output logic       done
);

    typedef enum logic [1:0] {
        IDLE,
        TRANSFER,
        FINISH
    } state_t;

    state_t state;

    logic [7:0] tx_shift;
    logic [7:0] rx_shift;

    logic [2:0] bit_count;
    logic       sample_phase;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state         <= IDLE;
            tx_shift      <= 8'h00;
            rx_shift      <= 8'h00;
            rx_data       <= 8'h00;
            bit_count     <= 3'd0;
            sample_phase  <= 1'b0;

            sclk          <= 1'b0;
            mosi          <= 1'b0;
            cs_n          <= 1'b1;
            busy          <= 1'b0;
            done          <= 1'b0;
        end
        else begin
            done <= 1'b0;

            case (state)

                IDLE: begin
                    sclk         <= 1'b0;
                    cs_n         <= 1'b1;
                    busy         <= 1'b0;
                    sample_phase <= 1'b0;
                    bit_count    <= 3'd0;

                    if (start) begin
                        tx_shift <= tx_data;
                        rx_shift <= 8'h00;
                        mosi     <= tx_data[7];

                        cs_n <= 1'b0;
                        busy <= 1'b1;
                        state <= TRANSFER;
                    end
                end

                TRANSFER: begin
                    if (spi_tick) begin

                        if (!sample_phase) begin
                            // Rising edge: sample MISO.
                            sclk <= 1'b1;

                            rx_shift <= {
                                rx_shift[6:0], miso
                            };

                            sample_phase <= 1'b1;
                        end
                        else begin
                            // Falling edge: prepare next MOSI bit.
                            sclk <= 1'b0;
                            sample_phase <= 1'b0;

                            if (bit_count == 3'd7) begin
                                rx_data <= rx_shift;
                                state <= FINISH;
                            end
                            else begin
                                bit_count <= bit_count + 1'b1;
                                tx_shift <= {
                                    tx_shift[6:0], 1'b0
                                };
                                mosi <= tx_shift[6];
                            end
                        end

                    end
                end

                FINISH: begin
                    sclk <= 1'b0;
                    cs_n <= 1'b1;
                    busy <= 1'b0;
                    done <= 1'b1;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    sclk <= 1'b0;
                    cs_n <= 1'b1;
                    busy <= 1'b0;
                end

            endcase
        end
    end

endmodule
