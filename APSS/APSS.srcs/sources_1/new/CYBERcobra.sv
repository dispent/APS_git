
module CYBERcobra (
  input  logic         clk_i,
  input  logic         rst_i,
  input  logic [15:0]  sw_i,
  output logic [31:0]  out_o
);


logic J;
logic B;
logic [1:0] WS;
logic [4:0] ALUop;
logic [4:0] RA1;
logic [4:0] RA2;
logic [7:0] offset;
logic [4:0] WA;
logic [22:0] RF_const;

logic [31:0] pc_reg;
logic [31:0] pc_next;
logic [31:0] pc_adder_b;

logic [31:0] instr;

logic [31:0] alu_res;
logic alu_flag;

logic WE;
logic [31:0] WD;
logic [31:0] RD1;
logic [31:0] RD2;
 
logic en;
logic [31:0] offset_ext;
logic [31:0] const_ext;




assign J = instr[31];
assign B = instr[30];
assign WS = instr[29:28];
assign ALUop = instr[27:23];
assign RA1 = instr[22:18];
assign RA2 = instr[17:13];
assign offset = instr[12:5];
assign WA = instr[4:0];
assign RF_const = instr[27:5];

assign out_o = RD1;


//память инстр
instr_mem imem(
    .read_addr_i (pc_reg),
    .read_data_o (instr)
);

alu alu(
    .a_i (RD1),
    .b_i (RD2),
    .alu_op_i (ALUop),
    .flag_o (alu_flag),
    .result_o (alu_res)
    );
    
register_file rf(
    .clk_i (clk_i),
    .write_enable_i (WE),
    .write_addr_i (WA),
    .read_addr1_i (RA1),
    .read_addr2_i (RA2),
    .write_data_i (WD),
    .read_data1_o (RD1),
    .read_data2_o (RD2)
);


fulladder32 PC(
    .a_i (pc_reg),
    .b_i (pc_adder_b),
    .carry_i (1'b0),
    .sum_o (pc_next),
    .carry_o ()
    );



//РС и его логика
always_ff @(posedge clk_i) begin
    if (rst_i) begin
        pc_reg <= 32'b0;
    end else begin 
        pc_reg <= pc_next;
        end
end

assign en = J | (B & alu_flag);
assign offset_ext = { {22 {offset[7]}}, offset, 2'b00};
assign pc_adder_b = en ? offset_ext : 32'd4;


//запись в рег
assign WE = ~(J | B); //0 если какаято инструкция
assign const_ext = { {9 {RF_const[22]}}, RF_const};

always_comb begin
    case(WS)
        2'b00: WD = const_ext;
        2'b01: WD = alu_res;
        2'b10: WD = {16'b0, sw_i};
       
        default: WD = 32'b0;
    endcase
end






endmodule
