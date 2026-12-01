module processor_system(
  input  logic clk_i,
  input  logic rst_i
);

logic stall_i;
logic stall_reg;
logic [31:0] instr_addr;
logic [31:0] instr_data;
  
logic [31:0] mem_addr;
logic [31:0] mem_rd;
logic [31:0] mem_wd;
logic mem_req;
logic mem_we;
logic [2:0] mem_size;
  
logic dmem_ready;

assign stall_i = mem_req && !stall_reg;

always_ff @(posedge clk_i) begin
    if (rst_i) begin
      stall_reg <= 1'b0;
    end else begin
      stall_reg <= stall_i;
    end
  end

processor_core core (
    .clk_i (clk_i),
    .rst_i (rst_i),
    .stall_i (stall_i),
    .instr_i (instr_data),
    .mem_rd_i (mem_rd),
    .instr_addr_o (instr_addr),
    .mem_addr_o (mem_addr),
    .mem_size_o (mem_size),
    .mem_req_o (mem_req),
    .mem_we_o (mem_we),
    .mem_wd_o (mem_wd)
  );

instr_mem imem (
    .read_addr_i (instr_addr),
    .read_data_o (instr_data)
  );

data_mem dmem (
    .clk_i (clk_i),
    .mem_req_i (mem_req),
    .write_enable_i (mem_we),
    .byte_enable_i (4'b1111), //только слова
    .addr_i (mem_addr),
    .write_data_i (mem_wd),
    .read_data_o (mem_rd),
    .ready_o (dmem_ready)
  );



endmodule






