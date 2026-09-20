`timescale 1ns / 1ps

module fulladder32(
    input  logic [31:0] a_i,
    input  logic [31:0] b_i,
    input  logic        carry_i,
    output logic [31:0] sum_o,
    output logic        carry_o
);

logic c_0, c_1, c_2, c_3, c_4, c_5, c_6;


fulladder4 fulladder4_0(
    .a_i(a_i[3:0]),
    .b_i(b_i[3:0]),
    .carry_i(carry_i),
    .sum_o(sum_o[3:0]),
    .carry_o(c_0)
);
fulladder4 fulladder4_1(
    .a_i(a_i[7:4]),
    .b_i(b_i[7:4]),
    .carry_i(c_0),
    .sum_o(sum_o[7:4]),
    .carry_o(c_1)
);
fulladder4 fulladder4_2(
    .a_i(a_i[11:8]),
    .b_i(b_i[11:8]),
    .carry_i(c_1),
    .sum_o(sum_o[11:8]),
    .carry_o(c_2)
);
fulladder4 fulladder4_3(
    .a_i(a_i[15:12]),
    .b_i(b_i[15:12]),
    .carry_i(c_2),
    .sum_o(sum_o[15:12]),
    .carry_o(c_3)
);
fulladder4 fulladder4_4(
    .a_i(a_i[19:16]),
    .b_i(b_i[19:16]),
    .carry_i(c_3),
    .sum_o(sum_o[19:16]),
    .carry_o(c_4)
);
fulladder4 fulladder4_5(
    .a_i(a_i[23:20]),
    .b_i(b_i[23:20]),
    .carry_i(c_4),
    .sum_o(sum_o[23:20]),
    .carry_o(c_5)
);
fulladder4 fulladder4_6(
    .a_i(a_i[27:24]),
    .b_i(b_i[27:24]),
    .carry_i(c_5),
    .sum_o(sum_o[27:24]),
    .carry_o(c_6)
);
fulladder4 fulladder4_7(
    .a_i(a_i[31:28]),
    .b_i(b_i[31:28]),
    .carry_i(c_6),
    .sum_o(sum_o[31:28]),
    .carry_o(carry_o)
);









endmodule







