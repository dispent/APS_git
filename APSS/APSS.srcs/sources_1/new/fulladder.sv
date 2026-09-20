`timescale 1ns / 1ps

module fulladder(
    input  logic a_i,
    input  logic b_i,
    input  logic carry_i,
    output logic sum_o,
    output logic carry_o
);

logic AxorB;
logic AxorBxorCarry;

logic AandB;
logic AandCarry;
logic BandCarry;
logic AandBoraAandCarry;

assign AxorB = a_i ^ b_i;
assign AxorBxorCarry = AxorB ^ carry_i;

assign AandB = a_i & b_i;
assign AandCarry = a_i & carry_i;
assign BandCarry = b_i & carry_i;
assign AandBoraAandCarry = AandCarry | AandB;

assign sum_o = AxorBxorCarry;
assign carry_o = AandBoraAandCarry | BandCarry;






endmodule






