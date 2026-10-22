`timescale 1ns / 1ps

module lab_04_tb_CYBERcobra();

  logic [31:0]  OUT;
  logic         clk;
  logic         rst;
  logic [15:0]  sw_i;

  CYBERcobra DUT(
    .clk_i(clk),
    .rst_i(rst),
    .sw_i (sw_i),
    .out_o(OUT)
  );

  initial clk <= 0;
  always #5ns clk = ~clk;

  initial begin
    $display("Test has been started");

    sw_i = 16'd4;
    rst = 1'b1;
    repeat(2) @(posedge clk);
    rst = 1'b0;
    repeat(10) @(posedge clk);
    $display("sw_i = %0d | OUT = %0d (Expected: 1)", sw_i, OUT);

    sw_i = 16'd6;
    rst = 1'b1;
    repeat(2) @(posedge clk);
    rst = 1'b0;
    repeat(10) @(posedge clk);
    $display("sw_i = %0d | OUT = %0d (Expected: 0)", sw_i, OUT);

    sw_i = 16'd8;
    rst = 1'b1;
    repeat(2) @(posedge clk);
    rst = 1'b0;
    repeat(10) @(posedge clk);
    $display("sw_i = %0d | OUT = %0d (Expected: 1)", sw_i, OUT);

    sw_i = 16'd0;
    rst = 1'b1;
    repeat(2) @(posedge clk);
    rst = 1'b0;
    repeat(10) @(posedge clk);
    $display("sw_i = %0d | OUT = %0d (Expected: 0)", sw_i, OUT);

    sw_i = 16'd15;
    rst = 1'b1;
    repeat(2) @(posedge clk);
    rst = 1'b0;
    repeat(10) @(posedge clk);
    $display("sw_i = %0d | OUT = %0d (Expected: 0)", sw_i, OUT);

    sw_i = 16'd16;
    rst = 1'b1;
    repeat(2) @(posedge clk);
    rst = 1'b0;
    repeat(10) @(posedge clk);
    $display("sw_i = %0d | OUT = %0d (Expected: 1)", sw_i, OUT);

    $display("\nThe test is over.");
    $finish;
  end

endmodule