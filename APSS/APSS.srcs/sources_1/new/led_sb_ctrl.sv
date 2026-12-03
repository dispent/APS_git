module led_sb_ctrl#(
  // 10_000_000 = 1 сек при 10 МГц для симуляции 10_000
  parameter int BLINK_HALF_PERIOD = 10_000_000
)(
/*
    Часть интерфейса модуля, отвечающая за подключение к системной шине
*/
  input  logic        clk_i,
  input  logic        rst_i,
  input  logic        req_i,
  input  logic        write_enable_i,
  input  logic [31:0] addr_i,
  input  logic [31:0] write_data_i,
  output logic [31:0] read_data_o,

/*
    Часть интерфейса модуля, отвечающая за подключение к периферии
*/
  output logic [15:0] led_o
);

logic [15:0]  led_val;
logic         led_mode;
logic [24:0] blink_cnt;
logic        led_rst;

localparam int BLINK_FULL_PERIOD = 2 * BLINK_HALF_PERIOD;

assign led_rst = req_i && write_enable_i && (addr_i == 32'h0000_0024) && (write_data_i == 32'd1);

always_ff @(posedge clk_i) begin
    if (rst_i || led_rst) begin
        led_val   <= 16'b0;
        led_mode  <= 1'b0;
        blink_cnt <= 25'd0;
    end else begin
        if (req_i && write_enable_i) begin
            case (addr_i)
                32'h0000_0000: led_val  <= write_data_i[15:0];
                32'h0000_0004: led_mode <= write_data_i[0];
                default: ;
            endcase
        end

        if (led_mode) begin
            if (blink_cnt == BLINK_FULL_PERIOD - 1)
                blink_cnt <= 25'd0;
            else
                blink_cnt <= blink_cnt + 25'd1;
        end else begin
            blink_cnt <= 25'd0;
        end
    end
end

assign led_o = (led_mode && (blink_cnt >= BLINK_HALF_PERIOD)) ? 16'b0 : led_val;

//0x00 и 0x04 RW; 0x24 только W игнор
always_ff @(posedge clk_i) begin
    if (rst_i) begin
        read_data_o <= 32'b0;
    end else if (req_i && !write_enable_i) begin
        case (addr_i)
            32'h0000_0000: read_data_o <= {16'b0, led_val};
            32'h0000_0004: read_data_o <= {31'b0, led_mode};
            default: ;
        endcase
    end
end

endmodule





