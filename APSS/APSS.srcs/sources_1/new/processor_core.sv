module processor_core (
  input  logic        clk_i,
  input  logic        rst_i,

  input  logic        stall_i,
  input  logic [31:0] instr_i,
  input  logic [31:0] mem_rd_i,
  input  logic        irq_req_i,   // lr11

  output logic [31:0] instr_addr_o,
  output logic [31:0] mem_addr_o,
  output logic [ 2:0] mem_size_o,
  output logic        mem_req_o,
  output logic        mem_we_o,
  output logic [31:0] mem_wd_o, 
  output logic        irq_ret_o    // lr11
);



logic [1:0] a_sel;
logic [2:0] b_sel;
logic [4:0] alu_op;
logic [2:0] csr_op;
logic csr_we;
logic gpr_we;
logic [1:0] wb_sel;
logic illegal_instr;
logic branch;
logic jal;
logic jalr;
logic mret;


logic [31:0] pc_reg; 
logic [31:0] pc_next;
logic [31:0] pc_plus_4;

logic [31:0] imm_i;
logic [31:0] imm_s;
logic [31:0] imm_b;
logic [31:0] imm_u;
logic [31:0] imm_j;

logic [31:0] rd1, rd2;
logic [31:0] alu_a, alu_b;
logic [31:0] alu_res;
logic alu_flag;

logic [31:0] wb_data;
logic [31:0] jalr_target;



// для ЛР 11
logic mem_req;
logic mem_we;

logic irq;
logic trap;
logic [31:0] irq_cause;
logic [31:0] mcause;
logic [31:0] mie;
logic [31:0] mepc;
logic [31:0] mtvec;

logic [31:0] csr_wd;
logic [31:0] imm_z;
// f



assign instr_addr_o = pc_reg;
assign mem_addr_o = alu_res;
assign mem_wd_o = rd2;


//LR 11
assign trap = irq | illegal_instr;
assign mcause = illegal_instr ? 32'h0000_0002 : irq_cause;
assign mem_req_o = mem_req & ~trap;
assign mem_we_o = mem_we & ~trap;
//fff

assign imm_i = {{20{instr_i[31]}}, instr_i[31:20]};
assign imm_s = {{20{instr_i[31]}}, instr_i[31:25], instr_i[11:7]};
assign imm_b = {{19{instr_i[31]}}, instr_i[31], instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};
assign imm_u = {instr_i[31:12], 12'b0 };
assign imm_j = {{11{instr_i[31]}}, instr_i[31], instr_i[19:12], instr_i[20], instr_i[30:21], 1'b0};
assign imm_z = {27'b0, instr_i[19:15]};  // LR11


decoder core_decoder (
    .fetched_instr_i (instr_i),
    .a_sel_o (a_sel),
    .b_sel_o (b_sel),
    .alu_op_o (alu_op),
    .csr_op_o (csr_op),
    .csr_we_o (csr_we),
    .mem_req_o (mem_req),  // _o убрано lr 11
    .mem_we_o (mem_we),   // _o 
    .mem_size_o (mem_size_o),
    .gpr_we_o (gpr_we),
    .wb_sel_o (wb_sel),
    .illegal_instr_o (illegal_instr),
    .branch_o (branch),
    .jal_o (jal),
    .jalr_o (jalr),
    .mret_o (mret)
  );

register_file rf (
    .clk_i (clk_i),
    .write_enable_i (gpr_we & ~(trap | stall_i)),   // lr 11
    .write_addr_i (instr_i[11:7]),  //rd
    .read_addr1_i (instr_i[19:15]), //rs1
    .read_addr2_i (instr_i[24:20]), //rs2
    .write_data_i (wb_data),
    .read_data1_o (rd1),
    .read_data2_o (rd2)
  );
 
 
alu alu_inst (
    .a_i (alu_a),
    .b_i (alu_b),
    .alu_op_i (alu_op),
    .flag_o (alu_flag),
    .result_o (alu_res)
  );
  
  fulladder32 pc_adder (
    .a_i (pc_reg),
    .b_i (32'd4),
    .carry_i (1'b0),
    .sum_o (pc_plus_4),
    .carry_o ()
  );
  
  
  
// llllllllllllllllllrrrrrrrrrrrrrrrrrrrrr111111111111111111111111111111111
csr_controller csr (
    .clk_i (clk_i),
    .rst_i (rst_i),
    .trap_i (trap),
    .opcode_i (csr_op),
    .addr_i (instr_i[31:20]),
    .pc_i (pc_reg),
    .mcause_i (mcause),
    .rs1_data_i (rd1),
    .imm_data_i (imm_z),
    .write_enable_i (csr_we & ~trap),
    .read_data_o (csr_wd),
    .mie_o (mie),
    .mepc_o (mepc),
    .mtvec_o (mtvec)
);

interrupt_controller irq_ctrl (
    .clk_i       (clk_i),
    .rst_i       (rst_i),
    .exception_i (illegal_instr),
    .irq_req_i   (irq_req_i),
    .mie_i       (mie[16]),
    .mret_i      (mret),
    .irq_ret_o   (irq_ret_o),
    .irq_cause_o (irq_cause),
    .irq_o       (irq)
 );
//////LLLLrrrrr111



 
always_comb begin //mux a
    case (a_sel)
      2'b00:   alu_a = rd1;
      2'b01:   alu_a = pc_reg;
      2'b10:   alu_a = 32'b0;
      default: alu_a = rd1;
    endcase
  end 
  
always_comb begin //mux b
    case (b_sel)
      3'b000:  alu_b = rd2;
      3'b001:  alu_b = imm_i;
      3'b010:  alu_b = imm_u;
      3'b011:  alu_b = imm_s;
      3'b100:  alu_b = 32'd4;
      default: alu_b = rd2;
    endcase
  end
  
  
always_comb begin
    case (wb_sel)
      2'b00: wb_data = alu_res;
      2'b01: wb_data = mem_rd_i;
      2'b10: wb_data = csr_wd;    //lr11
      default: wb_data = alu_res;
    endcase
  end
//младший сброшен в 0 для 
assign jalr_target = (rd1 + imm_i) & ~32'b1;  
 
always_comb begin
    if (trap) begin      //lr 11
        pc_next = mtvec;
    end else if (mret) begin  //lr 11
        pc_next = mepc;
    end else if (jalr) begin
      pc_next = jalr_target;
    end else if (jal) begin
      pc_next = pc_reg + imm_j;
    end else if (branch && alu_flag) begin
      pc_next = pc_reg + imm_b;
    end else begin
      pc_next = pc_plus_4;
    end
  end
  
  
always_ff @(posedge clk_i) begin
    if (rst_i) begin
      pc_reg <= 32'b0;
    end else if (!stall_i) begin
      pc_reg <= pc_next;
    end
  end  







endmodule