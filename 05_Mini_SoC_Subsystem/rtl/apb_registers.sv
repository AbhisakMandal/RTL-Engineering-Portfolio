module apb_registers (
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

    logic [31:0] scratch_reg;

    wire access = psel && penable;

    always_ff @(posedge pclk or negedge preset_n) begin
        if (!preset_n)
            scratch_reg <= 32'h00000000;
        else if (access && pwrite && paddr[3:0] == 4'h0)
            scratch_reg <= pwdata;
    end

    always_comb begin
        prdata  = 32'h00000000;
        pready  = 1'b1;
        pslverr = 1'b0;

        if (access && !pwrite) begin
            case (paddr[3:0])
                4'h0: prdata = scratch_reg;
                4'h4: prdata = 32'h534F4301; // "SOC", version 1
                default: begin
                    prdata  = 32'h00000000;
                    pslverr = 1'b1;
                end
            endcase
        end
        else if (access && pwrite && paddr[3:0] != 4'h0) begin
            pslverr = 1'b1;
        end
    end

endmodule