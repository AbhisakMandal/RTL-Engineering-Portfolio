`timescale 1ns/1ps

module tb_mini_soc;

    logic clk;
    logic rst_n;

    logic        psel;
    logic        penable;
    logic        pwrite;
    logic [7:0]  paddr;
    logic [31:0] pwdata;
    logic [31:0] prdata;
    logic        pready;
    logic        pslverr;

    logic uart_rx;
    wire  uart_tx;

    wire spi_sclk;
    wire spi_mosi;
    wire spi_cs_n;
    wire spi_miso;

    integer pass_count;

    assign uart_rx  = uart_tx;
    assign spi_miso = spi_mosi;

    mini_soc_top #(
        .CLK_FREQ    (1000000),
        .BAUD_RATE   (100000),
        .SPI_CLK_DIV (4)
    ) dut (
        .pclk     (clk),
        .preset_n (rst_n),

        .psel     (psel),
        .penable  (penable),
        .pwrite   (pwrite),
        .paddr    (paddr),
        .pwdata   (pwdata),

        .prdata   (prdata),
        .pready   (pready),
        .pslverr  (pslverr),

        .uart_rx  (uart_rx),
        .uart_tx  (uart_tx),

        .spi_miso (spi_miso),
        .spi_sclk (spi_sclk),
        .spi_mosi (spi_mosi),
        .spi_cs_n (spi_cs_n)
    );

    always #5 clk = ~clk;

    task automatic apb_write(
        input logic [7:0] address,
        input logic [31:0] data
    );
        begin
            @(negedge clk);
            psel   = 1'b1;
            penable = 1'b0;
            pwrite = 1'b1;
            paddr  = address;
            pwdata = data;

            @(negedge clk);
            penable = 1'b1;

            @(posedge clk);
            #1;

            if (pslverr)
                $display("APB WRITE ERROR at address %h", address);

            @(negedge clk);
            psel    = 1'b0;
            penable = 1'b0;
            pwrite  = 1'b0;
        end
    endtask

    task automatic apb_read(
        input logic [7:0] address,
        output logic [31:0] data
    );
        begin
            @(negedge clk);
            psel    = 1'b1;
            penable = 1'b0;
            pwrite  = 1'b0;
            paddr   = address;
            pwdata  = 32'h00000000;

            @(negedge clk);
            penable = 1'b1;

            // Allow registered FIFO read data to update.
            repeat (2) @(posedge clk);
            #1;

            data = prdata;

            if (pslverr)
                $display("APB READ ERROR at address %h", address);

            @(negedge clk);
            psel    = 1'b0;
            penable = 1'b0;
        end
    endtask

    logic [31:0] read_value;

    initial begin
        clk        = 1'b0;
        rst_n      = 1'b0;
        psel       = 1'b0;
        penable    = 1'b0;
        pwrite     = 1'b0;
        paddr      = 8'h00;
        pwdata     = 32'h00000000;
        pass_count = 0;

        $dumpfile("mini_soc.vcd");
        $dumpvars(0, tb_mini_soc);

        repeat (5) @(posedge clk);
        rst_n = 1'b1;
        repeat (5) @(posedge clk);

        // ------------------------------------------------
        // TEST 1: APB scratch register
        // ------------------------------------------------
        apb_write(8'h30, 32'h1234ABCD);
        apb_read(8'h30, read_value);

        if (read_value == 32'h1234ABCD) begin
            $display("PASS: APB scratch register");
            pass_count = pass_count + 1;
        end
        else
            $display("FAIL: APB scratch register, got %h", read_value);

        // ------------------------------------------------
        // TEST 2: SoC identification register
        // ------------------------------------------------
        apb_read(8'h34, read_value);

        if (read_value == 32'h534F4301) begin
            $display("PASS: SoC identification register");
            pass_count = pass_count + 1;
        end
        else
            $display("FAIL: SoC identification register, got %h", read_value);

        // ------------------------------------------------
        // TEST 3: FIFO write and read
        // ------------------------------------------------
        apb_write(8'h10, 32'h000000A5);
        apb_write(8'h10, 32'h0000003C);

        repeat (4) @(posedge clk);

        apb_read(8'h14, read_value);

        if (read_value[7:0] == 8'hA5) begin
            $display("PASS: FIFO first data");
            pass_count = pass_count + 1;
        end
        else
            $display("FAIL: FIFO first data, got %h", read_value[7:0]);

        apb_read(8'h14, read_value);

        if (read_value[7:0] == 8'h3C) begin
            $display("PASS: FIFO second data");
            pass_count = pass_count + 1;
        end
        else
            $display("FAIL: FIFO second data, got %h", read_value[7:0]);

        // ------------------------------------------------
        // TEST 4: UART loopback
        // ------------------------------------------------
        apb_write(8'h00, 32'h000000A5);

        // At 100 kbaud, allow enough time for a complete frame.
        repeat (1500) @(posedge clk);

        apb_read(8'h04, read_value);

        if (read_value[7:0] == 8'hA5) begin
            $display("PASS: UART loopback");
            pass_count = pass_count + 1;
        end
        else
            $display("FAIL: UART loopback, got %h", read_value[7:0]);

        // ------------------------------------------------
        // TEST 5: SPI loopback
        // ------------------------------------------------
        apb_write(8'h20, 32'h0000003C);

        // Wait for SPI chip select to assert and then release.
        wait (spi_cs_n == 1'b0);
        wait (spi_cs_n == 1'b1);
        repeat (5) @(posedge clk);

        apb_read(8'h24, read_value);

        if (read_value[7:0] == 8'h3C) begin
            $display("PASS: SPI loopback");
            pass_count = pass_count + 1;
        end
        else
            $display("FAIL: SPI loopback, got %h", read_value[7:0]);

        // ------------------------------------------------
        // SUMMARY
        // ------------------------------------------------
        $display("--------------------------------");
        $display("MINI SoC TESTS PASSED: %0d / 6", pass_count);
        $display("--------------------------------");

        if (pass_count == 6)
            $display("ALL MINI SoC TESTS PASSED");
        else
            $display("SOME TESTS FAILED - CHECK OUTPUT");

        #100;
        $finish;
    end

    initial begin
        #1000000;
        $display("ERROR: TESTBENCH TIMEOUT");
        $finish;
    end

endmodule