module csr_controller(

  input  logic        clk_i,
  input  logic        rst_i,
  input  logic        trap_i,

  input  logic [ 2:0] opcode_i,

  input  logic [11:0] addr_i,
  input  logic [31:0] pc_i,
  input  logic [31:0] mcause_i,
  input  logic [31:0] rs1_data_i,
  input  logic [31:0] imm_data_i,
  input  logic        write_enable_i,

  output logic [31:0] read_data_o,
  output logic [31:0] mie_o,
  output logic [31:0] mepc_o,
  output logic [31:0] mtvec_o
);

import csr_pkg::*;

logic [31:0] mie_reg;
logic [31:0] mtvec_reg;
logic [31:0] mscratch_reg;
logic [31:0] mepc_reg;
logic [31:0] mcause_reg;

assign mie_o = mie_reg;
assign mtvec_o = mtvec_reg;
assign mepc_o = mepc_reg;

always_comb begin
    case (addr_i)
        MIE_ADDR: read_data_o = mie_reg;
        MTVEC_ADDR: read_data_o = mtvec_reg;
        MSCRATCH_ADDR: read_data_o = mscratch_reg;
        MEPC_ADDR: read_data_o = mepc_reg;
        MCAUSE_ADDR: read_data_o = mcause_reg;
        default: read_data_o = 32'b0;  
    endcase
end

//demult
logic [4:0] en;

always_comb begin
    en = 5'b0;
    case (addr_i)
        MIE_ADDR: en[0] = write_enable_i;
        MTVEC_ADDR: en[1] = write_enable_i;
        MSCRATCH_ADDR: en[2] = write_enable_i;
        MEPC_ADDR: en[3] = write_enable_i;
        MCAUSE_ADDR: en[4] = write_enable_i;
        default: en = 5'b0;
    endcase
end


logic [31:0] csr_wd;
always_comb begin
    case (opcode_i)
        CSR_RW: csr_wd = rs1_data_i;
        CSR_RS: csr_wd = rs1_data_i | read_data_o;
        CSR_RC: csr_wd = ~rs1_data_i & read_data_o;
        CSR_RWI: csr_wd = imm_data_i;
        CSR_RSI: csr_wd = imm_data_i | read_data_o;
        CSR_RCI: csr_wd = ~imm_data_i & read_data_o;
        default: csr_wd = 32'b0;
    endcase
end


logic [31:0] mepc_next;
logic [31:0] mcause_next;
assign mepc_next = trap_i ? pc_i : csr_wd; //trap trap маза маза
assign mcause_next = trap_i ? mcause_i : csr_wd;

always_ff @(posedge clk_i) begin
    if (rst_i) begin
        mie_reg <= 32'b0;
        mtvec_reg <= 32'b0;
        mscratch_reg <= 32'b0;
        mepc_reg <= 32'b0;
        mcause_reg <= 32'b0;
    end else begin
        if (en[0]) mie_reg <= csr_wd;
        if (en[1]) mtvec_reg <= csr_wd;
        if (en[2]) mscratch_reg <= csr_wd;
        if (en[3] | trap_i) mepc_reg <= mepc_next;
        if (en[4] | trap_i) mcause_reg <= mcause_next;
    end
end



endmodule