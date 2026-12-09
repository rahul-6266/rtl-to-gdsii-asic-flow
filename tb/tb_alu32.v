`timescale 1ns/1ps

module tb_alu32;
    reg clk = 0, rst_n = 0;
    reg [31:0] a = 0, b = 0;
    reg [3:0] alu_op = 0;
    wire [31:0] result;
    wire zero;

    always #5 clk = ~clk;

    alu32 dut (.clk(clk), .rst_n(rst_n), .a(a), .b(b), .alu_op(alu_op), .result(result), .zero(zero));

    task check_op(input [3:0] op, input [31:0] in_a, input [31:0] in_b, input [31:0] exp_r, input exp_z);
        begin
            @(negedge clk); alu_op = op; a = in_a; b = in_b;
            @(posedge clk); #1;
            if (result !== exp_r || zero !== exp_z) $fatal(1);
        end
    endtask

    initial begin
        $dumpfile("tb_alu32.vcd");
        $dumpvars(0, tb_alu32);
        rst_n = 0; repeat (2) @(posedge clk); @(negedge clk); rst_n = 1;
        check_op(4'd0, 32'd15, 32'd27, 32'd42, 1'b0);
        check_op(4'd1, 32'd50, 32'd50, 32'd0, 1'b1);
        check_op(4'd2, 32'hF0F0_00FF, 32'h0FF0_0F0F, 32'h00F0_000F, 1'b0);
        check_op(4'd4, 32'hAAAA_5555, 32'hFFFF_FFFF, 32'h5555_AAAA, 1'b0);
        check_op(4'd7, -32'sd5, 32'sd3, 32'd1, 1'b0);
        $display("ALL ALU32 ASIC FLOW TESTS PASSED");
        $finish;
    end
endmodule
