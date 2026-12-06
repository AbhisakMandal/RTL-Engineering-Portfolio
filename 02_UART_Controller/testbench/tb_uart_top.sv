
`timescale 1ns/1ps

module tb_uart_top;

    localparam integer CLK_FREQ = 100;
    localparam integer BAUD_RATE = 10;
    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    logic clk;
    logic rst_n;

    logic tx_start;
    logic [7:0] tx_data;

    logic tx_serial;
    logic tx_busy;
    logic tx_done;

    logic [7:0] rx_data;
    logic rx_valid;

    integer pass_count;

    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_serial(tx_serial),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .rx_serial(tx_serial),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    always #5 clk = ~clk;

    task automatic send_byte(input logic [7:0] value);
        begin
            @(negedge clk);
            tx_data  = value;
            tx_start = 1'b1;

            @(negedge clk);
            tx_start = 1'b0;

            wait(rx_valid == 1'b1);

            if (rx_data !== value) begin
                $display("FAIL: Sent %h, received %h",
                         value, rx_data);
                $fatal(1);
            end
            else begin
                pass_count = pass_count + 1;
                $display("PASS: Sent %h, received %h",
                         value, rx_data);
            end

            // Wait until transmitter finishes its stop bit.
            wait(tx_done == 1'b1);

            // Give the transmitter time to return to IDLE.
            @(negedge clk);
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("uart_top.vcd");
        $dumpvars(0, tb_uart_top);

        clk        = 1'b0;
        rst_n      = 1'b0;
        tx_start   = 1'b0;
        tx_data    = 8'h00;
        pass_count = 0;

        repeat(5) @(negedge clk);
        rst_n = 1'b1;

        repeat(5) @(negedge clk);

        send_byte(8'hA5);
        send_byte(8'h3C);
        send_byte(8'hF0);
        send_byte(8'h00);
        send_byte(8'hFF);

        $display("--------------------------------");
        $display("UART TESTS PASSED: %0d", pass_count);
        $display("--------------------------------");

        $finish;
    end

    initial begin
        #100000;
        $display("ERROR: UART testbench timeout");
        $fatal(1);
    end

endmodule
