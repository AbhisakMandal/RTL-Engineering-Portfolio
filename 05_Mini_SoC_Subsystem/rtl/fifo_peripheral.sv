
module fifo_peripheral (
    input  logic        pclk,
    input  logic        preset_n,

    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [7:0]  paddr,
    input  logic [31:0] pwdata,

    output logic [31:0] prdata,
    output logic        pready,
    output logic        pslverr
);

    logic       fifo_write;
    logic       fifo_read;
    logic       access_seen;

    logic [7:0] fifo_wdata;
    logic [7:0] fifo_rdata;

    logic       fifo_full;
    logic       fifo_empty;
    logic [4:0] fifo_occupancy;
    logic       fifo_overflow;
    logic       fifo_underflow;

    wire access = psel && penable;

    sync_fifo fifo_unit (
        .clk          (pclk),
        .rst_n        (preset_n),
        .write_enable (fifo_write),
        .write_data   (fifo_wdata),
        .read_enable  (fifo_read),
        .read_data    (fifo_rdata),
        .full         (fifo_full),
        .empty        (fifo_empty),
        .occupancy    (fifo_occupancy),
        .overflow     (fifo_overflow),
        .underflow    (fifo_underflow)
    );

    // Generate exactly one FIFO operation per APB access.
    always_ff @(posedge pclk or negedge preset_n) begin
        if (!preset_n) begin
            fifo_write <= 1'b0;
            fifo_read  <= 1'b0;
            fifo_wdata <= 8'h00;
            access_seen <= 1'b0;
        end
        else begin
            fifo_write <= 1'b0;
            fifo_read  <= 1'b0;

            if (!access) begin
                access_seen <= 1'b0;
            end
            else if (!access_seen) begin
                access_seen <= 1'b1;

                if (pwrite && paddr[3:0] == 4'h0 && !fifo_full) begin
                    fifo_wdata <= pwdata[7:0];
                    fifo_write <= 1'b1;
                end

                if (!pwrite && paddr[3:0] == 4'h4 && !fifo_empty) begin
                    fifo_read <= 1'b1;
                end
            end
        end
    end

    always_comb begin
        prdata  = 32'h00000000;
        pready  = 1'b1;
        pslverr = 1'b0;

        if (access && !pwrite) begin
            case (paddr[3:0])
                4'h4: prdata = {24'h0, fifo_rdata};
                4'h8: prdata = {30'h0, fifo_empty, fifo_full};
                4'hC: prdata = {27'h0, fifo_occupancy};

                default: begin
                    prdata  = 32'h00000000;
                    pslverr = 1'b1;
                end
            endcase
        end
        else if (access && pwrite && paddr[3:0] != 4'h0) begin
            pslverr = 1'b1;
        end
        else if (access && pwrite && paddr[3:0] == 4'h0 && fifo_full) begin
            pslverr = 1'b1;
        end
        else if (access && !pwrite && paddr[3:0] == 4'h4 && fifo_empty) begin
            pslverr = 1'b1;
        end
    end

endmodule
