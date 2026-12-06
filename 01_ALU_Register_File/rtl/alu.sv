
module alu #(
    parameter WIDTH = 8
)(
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic [3:0]       opcode,

    output logic [WIDTH-1:0] result,
    output logic             zero,
    output logic             carry
);

    logic [WIDTH:0] temp;

    always_comb begin

        result = '0;
        carry  = 1'b0;
        temp   = '0;

        case (opcode)

            // ADD
            4'b0000: begin
                temp   = {1'b0, a} + {1'b0, b};
                result = temp[WIDTH-1:0];
                carry  = temp[WIDTH];
            end

            // SUB
            // Carry = 1 means no borrow
            4'b0001: begin
                temp   = {1'b0, a} - {1'b0, b};
                result = temp[WIDTH-1:0];
                carry  = ~temp[WIDTH];
            end

            // AND
            4'b0010: begin
                result = a & b;
            end

            // OR
            4'b0011: begin
                result = a | b;
            end

            // XOR
            4'b0100: begin
                result = a ^ b;
            end

            // NOT
            4'b0101: begin
                result = ~a;
            end

            // Logical left shift
            4'b0110: begin
                if (b < WIDTH) begin
                    temp   = {1'b0, a} << b;
                    result = temp[WIDTH-1:0];
                    carry  = temp[WIDTH];
                end
            end

            // Logical right shift
            4'b0111: begin
                if (b < WIDTH) begin
                    result = a >> b;

                    if (b != 0) begin
                        temp  = {1'b0, a} >> (b - 1'b1);
                        carry = temp[0];
                    end
                end
            end

            // Unsigned less than
            4'b1000: begin
                result = (a < b) ? {{(WIDTH-1){1'b0}}, 1'b1} : '0;
            end

            // Equality
            4'b1001: begin
                result = (a == b) ? {{(WIDTH-1){1'b0}}, 1'b1} : '0;
            end

            default: begin
                result = '0;
                carry  = 1'b0;
            end

        endcase

    end

    assign zero = (result == '0);

endmodule
