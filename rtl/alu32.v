`timescale 1ns/1ps

module alu32 (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_op,
    output reg  [31:0] result,
    output reg         zero
);
    reg [31:0] comb_res;

    always @(*) begin
        case (alu_op)
            4'd0: comb_res = a + b;
            4'd1: comb_res = a - b;
            4'd2: comb_res = a & b;
            4'd3: comb_res = a | b;
            4'd4: comb_res = a ^ b;
            4'd5: comb_res = a << b[4:0];
            4'd6: comb_res = a >> b[4:0];
            4'd7: comb_res = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            default: comb_res = 32'd0;
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            result <= 32'd0; zero <= 1'b1;
        end else begin
            result <= comb_res; zero <= (comb_res == 32'd0);
        end
    end
endmodule
