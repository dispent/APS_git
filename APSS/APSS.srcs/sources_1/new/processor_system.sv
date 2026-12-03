module processor_system(
  input  logic        clk_i,
  input  logic        resetn_i,

  // Входы и выходы периферии
  input  logic [15:0] sw_i,       // Переключатели

  output logic [15:0] led_o,      // Светодиоды

  input  logic        kclk_i,     // Тактирующий сигнал клавиатуры
  input  logic        kdata_i,    // Сигнал данных клавиатуры

  output logic [ 6:0] hex_led_o,  // Вывод семисегментных индикаторов
  output logic [ 7:0] hex_sel_o,  // Селектор семисегментных индикаторов

  input  logic        rx_i,       // Линия приёма по UART
  output logic        tx_o,       // Линия передачи по UART

  output logic [3:0]  vga_r_o,    // Красный канал vga
  output logic [3:0]  vga_g_o,    // Зелёный канал vga
  output logic [3:0]  vga_b_o,    // Синий канал vga
  output logic        vga_hs_o,   // Линия горизонтальной синхронизации vga
  output logic        vga_vs_o    // Линия вертикальной синхронизации vga

);
//лр 13
logic sysclk, rst;
sys_clk_rst_gen divider(.ex_clk_i(clk_i),.ex_areset_n_i(resetn_i),.div_i(5),.sys_clk_o(sysclk), .sys_reset_o(rst));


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

//лр 13
logic [31:0] periph_addr;
logic [255:0] out;
logic [31:0] ram_rd;
logic [31:0] sw_rd;
logic [31:0] led_rd;

assign periph_addr = {8'b0, dmem_addr[23:0]};
assign out = 256'd1 << dmem_addr[31:24];
//kkkk



processor_core core (
    .clk_i (sysclk),
    .rst_i (rst),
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
    .clk_i (sysclk),
    .rst_i (rst),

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
    .mem_ready_i (1'b1)  //lr 13 ( 1 )
  );  

data_mem dmem (
    .clk_i (sysclk),
    .mem_req_i (dmem_req & out[0]), //lr 13
    .write_enable_i (dmem_we),
    .byte_enable_i (dmem_be), //только слова
    .addr_i (periph_addr),   // lr 13 
    .write_data_i (dmem_wd),
    .read_data_o (ram_rd),  //
    .ready_o ()
  );


sw_sb_ctrl sw_ctrl (
    .clk_i               (sysclk),
    .rst_i               (rst),
    .req_i               (dmem_req & out[1]),
    .write_enable_i      (dmem_we),
    .addr_i              (periph_addr),
    .write_data_i        (dmem_wd),
    .read_data_o         (sw_rd),
    .interrupt_request_o (irq_req),
    .interrupt_return_i  (irq_ret),
    .sw_i                (sw_i)
  );
  
  
led_sb_ctrl led_ctrl (
    .clk_i          (sysclk),
    .rst_i          (rst),
    .req_i          (dmem_req & out[2]),
    .write_enable_i (dmem_we),
    .addr_i         (periph_addr),
    .write_data_i   (dmem_wd),
    .read_data_o    (led_rd),
    .led_o          (led_o)
  );
  
  
always_comb begin
    case (dmem_addr[31:24])
      8'h00:   dmem_rd = ram_rd;
      8'h01:   dmem_rd = sw_rd;
      8'h02:   dmem_rd = led_rd;
      default: dmem_rd = 32'b0;
    endcase
  end  







endmodule






