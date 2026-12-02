module processor_system(
  input  logic clk_i,
  input  logic rst_i
);


logic [31:0] instr_addr;
logic [31:0] instr_data;

//со стороны ядра
logic stall_i;  
logic [31:0] mem_addr;
logic [31:0] mem_rd;
logic [31:0] mem_wd;
logic mem_req;
logic mem_we;
logic [2:0] mem_size;

logic irq_req; // lr11
logic irq_ret; // lr11

//со стороны памяти
logic dmem_req;
logic dmem_we;
logic [3:0] dmem_be;
logic [31:0] dmem_addr;
logic [31:0] dmem_wd;
logic [31:0] dmem_rd;
logic dmem_ready;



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
    .mem_wd_o (mem_wd),
    .irq_req_i (irq_req),  // lr11
    .irq_ret_o (irq_ret)   // lr11
  );

instr_mem imem (
    .read_addr_i (instr_addr),
    .read_data_o (instr_data)
  );
  
lsu lsu_inst (
    .clk_i (clk_i),
    .rst_i (rst_i),

    //сторона ядра
    .core_req_i (mem_req),
    .core_we_i (mem_we),
    .core_size_i (mem_size),
    .core_addr_i (mem_addr),
    .core_wd_i (mem_wd),
    .core_rd_o (mem_rd),
    .core_stall_o (stall_i),

    //сторона памяти
    .mem_req_o (dmem_req),
    .mem_we_o (dmem_we),
    .mem_be_o (dmem_be),
    .mem_addr_o (dmem_addr),
    .mem_wd_o (dmem_wd),
    .mem_rd_i (dmem_rd),
    .mem_ready_i (dmem_ready)
  );  

data_mem dmem (
    .clk_i (clk_i),
    .mem_req_i (dmem_req),
    .write_enable_i (dmem_we),
    .byte_enable_i (dmem_be), //только слова
    .addr_i (dmem_addr),
    .write_data_i (dmem_wd),
    .read_data_o (dmem_rd),
    .ready_o (dmem_ready)
  );



endmodule






