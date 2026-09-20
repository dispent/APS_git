`timescale 1ns / 1ps

module fulladder4(
    input  logic [3:0] a_i,
    input  logic [3:0] b_i,
    input  logic       carry_i,
    output logic [3:0] sum_o,
    output logic       carry_o
);

logic c_0, c_1, c_2;

    // подключение модуля 1
fulladder fulladder_0(
    .a_i(a_i[0]),
    .b_i(b_i[0]),
    .carry_i(carry_i),
    .sum_o(sum_o[0]),
    .carry_o(c_0)
);
    // подключение модуля 2
fulladder fulladder_1(
    .a_i(a_i[1]),
    .b_i(b_i[1]),
    .carry_i(c_0),
    .sum_o(sum_o[1]),
    .carry_o(c_1)
);
    // подключение модуля 3
fulladder fulladder_2(
    .a_i(a_i[2]),
    .b_i(b_i[2]),
    .carry_i(c_1),
    .sum_o(sum_o[2]),
    .carry_o(c_2)
);
    // подключение модуля 4
fulladder fulladder_3(
    .a_i(a_i[3]),
    .b_i(b_i[3]),
    .carry_i(c_2),
    .sum_o(sum_o[3]),
    .carry_o(carry_o)
);






endmodule







