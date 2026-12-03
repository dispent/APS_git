module sw_sb_ctrl(
/*
    Часть интерфейса модуля, отвечающая за подключение к системной шине
*/
  input  logic        clk_i,
  input  logic        rst_i,
  input  logic        req_i,
  input  logic        write_enable_i,
  input  logic [31:0] addr_i,
  input  logic [31:0] write_data_i,  // не используется, добавлен для
                                     // совместимости с системной шиной
  output logic [31:0] read_data_o,

/*
    Часть интерфейса модуля, отвечающая за отправку запросов на прерывание
    процессорного ядра
*/

  output logic        interrupt_request_o,
  input  logic        interrupt_return_i,

/*
    Часть интерфейса модуля, отвечающая за подключение к периферии
*/
  input logic [15:0]  sw_i
);

logic [15:0] sw_prev;
logic        irq_req;

assign interrupt_request_o = irq_req;


always_ff @(posedge clk_i) begin
    if (rst_i) begin
        sw_prev <= 16'b0;
        irq_req <= 1'b0;
    end else begin
        sw_prev <= sw_i;
        if (sw_i != sw_prev) begin
            irq_req <= 1'b1;
        end else if (interrupt_return_i) begin
            irq_req <= 1'b0;
        end
    end
end

always_ff @(posedge clk_i) begin
    if (rst_i) begin
        read_data_o <= 32'b0;
    end else if (req_i && !write_enable_i && (addr_i == 32'h0000_0000)) begin
        read_data_o <= {16'b0, sw_i};
    end
end

endmodule




