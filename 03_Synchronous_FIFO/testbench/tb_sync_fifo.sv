
`timescale 1ns/1ps

module tb_sync_fifo;

    localparam integer DATA_WIDTH = 8;
    localparam integer DEPTH = 4;

    logic clk;
    logic rst_n;

    logic write_enable;
    logic [DATA_WIDTH-1:0] write_data;

    logic read_enable;
    logic [DATA_WIDTH-1:0] read_data;

    logic full;
    logic empty;

    logic [2:0] occupancy;

    logic overflow;
    logic underflow;

    integer pass_count;

    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .write_enable(write_enable),
        .write_data(write_data),
        .read_enable(read_enable),
        .read_data(read_data),
        .full(full),
        .empty(empty),
        .occupancy(occupancy),
        .overflow(overflow),
        .underflow(underflow)
    );

    always #5 clk = ~clk;

    task automatic write_byte(input logic [7:0] value);
        begin
            @(negedge clk);
            write_enable = 1'b1;
            write_data = value;

            @(negedge clk);
            write_enable = 1'b0;
        end
    endtask

    task automatic read_and_check(input logic [7:0] expected);
        begin
            @(negedge clk);
            read_enable = 1'b1;

            @(negedge clk);
            read_enable = 1'b0;

            #1;

            if (read_data !== expected) begin
                $display("FAIL: Expected %h, got %h",
                         expected, read_data);
                $fatal(1);
            end
            else begin
                pass_count = pass_count + 1;
                $display("PASS: Read %h", read_data);
            end
        end
    endtask

    initial begin
        $dumpfile("sync_fifo.vcd");
        $dumpvars(0, tb_sync_fifo);

        clk = 0;
        rst_n = 0;
        write_enable = 0;
        write_data = 0;
        read_enable = 0;
        pass_count = 0;

        repeat(3) @(negedge clk);
        rst_n = 1;

        // Check initial empty state.
        #1;
        if (empty !== 1'b1 || full !== 1'b0)
            $fatal(1, "FAIL: Incorrect reset flags");

        pass_count = pass_count + 1;
        $display("PASS: FIFO reset state");

        // Fill FIFO.
        write_byte(8'h11);
        write_byte(8'h22);
        write_byte(8'h33);
        write_byte(8'h44);

        #1;
        if (full !== 1'b1 || occupancy !== 4)
            $fatal(1, "FAIL: FIFO did not become full");

        pass_count = pass_count + 1;
        $display("PASS: FIFO full state");

        // Test overflow protection.
        @(negedge clk);
        write_enable = 1;
        write_data = 8'h55;

        @(negedge clk);
        write_enable = 0;

        #1;
        if (overflow !== 1'b1 || occupancy !== 4)
            $fatal(1, "FAIL: Overflow protection");

        pass_count = pass_count + 1;
        $display("PASS: Overflow protection");

        // Read all values in FIFO order.
        read_and_check(8'h11);
        read_and_check(8'h22);
        read_and_check(8'h33);
        read_and_check(8'h44);

        #1;
        if (empty !== 1'b1 || occupancy !== 0)
            $fatal(1, "FAIL: FIFO did not become empty");

        pass_count = pass_count + 1;
        $display("PASS: FIFO empty state");

        // Test underflow protection.
        @(negedge clk);
        read_enable = 1;

        @(negedge clk);
        read_enable = 0;

        #1;
        if (underflow !== 1'b1 || occupancy !== 0)
            $fatal(1, "FAIL: Underflow protection");

        pass_count = pass_count + 1;
        $display("PASS: Underflow protection");

        $display("--------------------------------");
        $display("FIFO TESTS PASSED: %0d", pass_count);
        $display("--------------------------------");

        $finish;
    end

    initial begin
        #10000;
        $display("ERROR: FIFO testbench timeout");
        $fatal(1);
    end

endmodule
