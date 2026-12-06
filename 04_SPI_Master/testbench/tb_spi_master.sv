
`timescale 1ns/1ps

module tb_spi_master;

    localparam integer CLK_DIV = 2;

    logic clk;
    logic rst_n;

    logic start;
    logic [7:0] tx_data;

    logic [7:0] rx_data;

    logic sclk;
    logic mosi;
    logic cs_n;

    logic busy;
    logic done;

    integer pass_count;

    spi_master #(
        .CLK_DIV(CLK_DIV)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .tx_data(tx_data),
        .miso(mosi),
        .rx_data(rx_data),
        .sclk(sclk),
        .mosi(mosi),
        .cs_n(cs_n),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    task automatic transfer_byte(input logic [7:0] value);
        begin
            @(negedge clk);
            tx_data = value;
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;

            wait(done == 1'b1);
            #1;

            if (rx_data !== value) begin
                $display(
                    "FAIL: Sent %h, received %h",
                    value, rx_data
                );
                $fatal(1);
            end
            else begin
                pass_count = pass_count + 1;
                $display(
                    "PASS: Sent %h, received %h",
                    value, rx_data
                );
            end

            @(negedge clk);
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("spi_master.vcd");
        $dumpvars(0, tb_spi_master);

        clk = 1'b0;
        rst_n = 1'b0;
        start = 1'b0;
        tx_data = 8'h00;
        pass_count = 0;

        repeat(5) @(negedge clk);
        rst_n = 1'b1;

        repeat(3) @(negedge clk);

        transfer_byte(8'hA5);
        transfer_byte(8'h3C);
        transfer_byte(8'hF0);
        transfer_byte(8'h00);
        transfer_byte(8'hFF);

        $display("--------------------------------");
        $display("SPI TESTS PASSED: %0d", pass_count);
        $display("--------------------------------");

        $finish;
    end

    initial begin
        #10000;
        $display("ERROR: SPI testbench timeout");
        $fatal(1);
    end

endmodule
