
`timescale 1ns/1ps

module tb_fifo_back_to_back;

    logic clk = 0;
    logic rst_n = 0;
    logic write_enable = 0;
    logic read_enable = 0;
    logic [7:0] write_data = 0;
    logic [7:0] read_data;

    logic full, empty, overflow, underflow;
    logic [2:0] occupancy;

    sync_fifo #(
        .DATA_WIDTH(8),
        .DEPTH(4)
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

    task automatic push(input logic [7:0] value);
        begin
            @(negedge clk);
            write_enable = 1;
            write_data = value;

            @(negedge clk);
            write_enable = 0;
        end
    endtask

    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1;

        push(8'h11);
        push(8'h22);
        push(8'h33);

        // Keep read_enable asserted for consecutive clock cycles.
        @(negedge clk);
        read_enable = 1;

        @(posedge clk);
        #1;
        if (read_data !== 8'h11)
            $fatal(1, "FAIL: First read expected 11, got %h", read_data);

        @(posedge clk);
        #1;
        if (read_data !== 8'h22)
            $fatal(1, "FAIL: Second read expected 22, got %h", read_data);

        $display("PASS: Consecutive FIFO reads");
        $finish;
    end

    initial begin
        #1000;
        $fatal(1, "FAIL: Testbench timeout");
    end

endmodule
