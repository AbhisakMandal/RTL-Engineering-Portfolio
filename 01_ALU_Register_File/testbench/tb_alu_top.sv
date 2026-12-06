
`timescale 1ns/1ps

module tb_alu_top;

    localparam WIDTH = 8;
    localparam ADDR_WIDTH = 3;

    logic clk;
    logic rst_n;

    logic load_enable;
    logic [ADDR_WIDTH-1:0] load_addr;
    logic [WIDTH-1:0] load_data;

    logic write_enable;
    logic [ADDR_WIDTH-1:0] write_addr;

    logic [ADDR_WIDTH-1:0] read_addr_a;
    logic [ADDR_WIDTH-1:0] read_addr_b;

    logic [3:0] opcode;

    logic [WIDTH-1:0] read_data_a;
    logic [WIDTH-1:0] read_data_b;
    logic [WIDTH-1:0] alu_result;

    logic zero;
    logic carry;

    integer pass_count = 0;

    alu_top #(
        .WIDTH(WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (

        .clk(clk),
        .rst_n(rst_n),

        .load_enable(load_enable),
        .load_addr(load_addr),
        .load_data(load_data),

        .write_enable(write_enable),
        .write_addr(write_addr),

        .read_addr_a(read_addr_a),
        .read_addr_b(read_addr_b),

        .opcode(opcode),

        .read_data_a(read_data_a),
        .read_data_b(read_data_b),
        .alu_result(alu_result),

        .zero(zero),
        .carry(carry)

    );

    // Clock generation: 10 ns period
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Load one register
    task automatic load_register(
        input logic [2:0] address,
        input logic [7:0] data
    );
        begin

            @(negedge clk);

            load_enable = 1'b1;
            load_addr = address;
            load_data = data;

            @(negedge clk);

            load_enable = 1'b0;

        end
    endtask

    // Check ALU result and flags
    task automatic check_operation(
        input logic [3:0] operation,
        input logic [7:0] expected_result,
        input logic expected_carry,
        input logic expected_zero
    );
        begin

            opcode = operation;
            #1;

            if (
                alu_result !== expected_result ||
                carry !== expected_carry ||
                zero !== expected_zero
            ) begin

                $display("FAIL: opcode=%b", operation);

                $display(
                    "Expected result=%h carry=%b zero=%b",
                    expected_result,
                    expected_carry,
                    expected_zero
                );

                $display(
                    "Actual result=%h carry=%b zero=%b",
                    alu_result,
                    carry,
                    zero
                );

                $fatal(1, "ALU operation failed");

            end

            pass_count = pass_count + 1;

            $display(
                "PASS: opcode=%b result=%h carry=%b zero=%b",
                operation,
                alu_result,
                carry,
                zero
            );

        end
    endtask

    initial begin

        $dumpfile("alu_register_file.vcd");
        $dumpvars(0, tb_alu_top);

        // Initial values
        rst_n = 1'b0;

        load_enable = 1'b0;
        load_addr = '0;
        load_data = '0;

        write_enable = 1'b0;
        write_addr = '0;

        read_addr_a = '0;
        read_addr_b = '0;

        opcode = '0;

        // Apply reset
        repeat (2) @(negedge clk);

        rst_n = 1'b1;

        @(negedge clk);

        $display("\n===== REGISTER LOADING =====");

        // Load register values
        load_register(3'd1, 8'hF0);
        load_register(3'd2, 8'h30);
        load_register(3'd3, 8'h02);
        load_register(3'd4, 8'h00);
        load_register(3'd5, 8'h10);

        $display("Register loading completed.");

        // Select A=F0 and B=30
        read_addr_a = 3'd1;
        read_addr_b = 3'd2;

        #1;

        if (read_data_a !== 8'hF0 ||
            read_data_b !== 8'h30)
            $fatal(1, "Register read failed");

        pass_count = pass_count + 1;
        $display("PASS: Register read");

        $display("\n===== ALU OPERATIONS =====");

        // ADD: F0 + 30 = 120
        check_operation(4'b0000, 8'h20, 1'b1, 1'b0);

        // SUB: F0 - 30 = C0
        check_operation(4'b0001, 8'hC0, 1'b1, 1'b0);

        // AND
        check_operation(4'b0010, 8'h30, 1'b0, 1'b0);

        // OR
        check_operation(4'b0011, 8'hF0, 1'b0, 1'b0);

        // XOR
        check_operation(4'b0100, 8'hC0, 1'b0, 1'b0);

        // NOT
        check_operation(4'b0101, 8'h0F, 1'b0, 1'b0);

        // Shift left: F0 << 2 = C0
        read_addr_b = 3'd3;
        #1;

        check_operation(4'b0110, 8'hC0, 1'b1, 1'b0);

        // Shift right: F0 >> 2 = 3C
        check_operation(4'b0111, 8'h3C, 1'b0, 1'b0);

        // Unsigned less than: F0 < 30 is false
        read_addr_b = 3'd2;
        #1;

        check_operation(4'b1000, 8'h00, 1'b0, 1'b1);

        // Unsigned less than: 10 < 30 is true
        read_addr_a = 3'd5;
        #1;

        check_operation(4'b1000, 8'h01, 1'b0, 1'b0);

        // Equality: F0 == F0
        read_addr_a = 3'd1;
        read_addr_b = 3'd1;
        #1;

        check_operation(4'b1001, 8'h01, 1'b0, 1'b0);

        // Equality: F0 == 30 is false
        read_addr_b = 3'd2;
        #1;

        check_operation(4'b1001, 8'h00, 1'b0, 1'b1);

        $display("\n===== ALU WRITEBACK =====");

        // Select F0 and 30, perform addition
        read_addr_a = 3'd1;
        read_addr_b = 3'd2;
        opcode = 4'b0000;

        #1;

        // Write result 20 into register 6
        @(negedge clk);

        write_enable = 1'b1;
        write_addr = 3'd6;

        @(negedge clk);

        write_enable = 1'b0;

        // Read register 6
        read_addr_a = 3'd6;
        read_addr_b = 3'd4;

        #1;

        if (read_data_a !== 8'h20)
            $fatal(1, "ALU writeback failed");

        pass_count = pass_count + 1;

        $display("PASS: ALU result writeback");

        $display("\n================================");
        $display("ALL TESTS PASSED");
        $display("Total passed checks: %0d", pass_count);
        $display("================================");

        #10;
        $finish;

    end

endmodule
