
module fifo_control #(
    parameter integer DEPTH = 16,
    parameter integer ADDR_WIDTH = $clog2(DEPTH),
    parameter integer COUNT_WIDTH = $clog2(DEPTH + 1)
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  write_enable,
    input  logic                  read_enable,

    output logic [ADDR_WIDTH-1:0] write_pointer,
    output logic [ADDR_WIDTH-1:0] read_pointer,

    output logic                  full,
    output logic                  empty,

    output logic [COUNT_WIDTH-1:0] occupancy,

    output logic                  memory_write_enable
);

    logic do_write;
    logic do_read;

    assign full  = (occupancy == DEPTH);
    assign empty = (occupancy == 0);

    assign do_write = write_enable && !full;
    assign do_read  = read_enable && !empty;

    assign memory_write_enable = do_write;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            write_pointer <= '0;
            read_pointer  <= '0;
            occupancy     <= '0;
        end
        else begin

            if (do_write) begin
                if (write_pointer == DEPTH - 1)
                    write_pointer <= '0;
                else
                    write_pointer <= write_pointer + 1'b1;
            end

            if (do_read) begin
                if (read_pointer == DEPTH - 1)
                    read_pointer <= '0;
                else
                    read_pointer <= read_pointer + 1'b1;
            end

            case ({do_write, do_read})
                2'b10: occupancy <= occupancy + 1'b1;
                2'b01: occupancy <= occupancy - 1'b1;
                default: occupancy <= occupancy;
            endcase

        end
    end

endmodule
