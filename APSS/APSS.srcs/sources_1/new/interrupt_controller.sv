module interrupt_controller(
  input  logic        clk_i,
  input  logic        rst_i,
  input  logic        exception_i,
  input  logic        irq_req_i,
  input  logic        mie_i,
  input  logic        mret_i,

  output logic        irq_ret_o,
  output logic [31:0] irq_cause_o,
  output logic        irq_o
);


logic exc_h;
logic irq_h;
logic exc_set;

assign irq_cause_o = 32'h8000_0010;

assign exc_set = exception_i | exc_h;
assign irq_o = (irq_req_i & mie_i) & ~(exc_set | irq_h);
assign irq_ret_o = mret_i & ~exc_set;

logic exc_next;
logic irq_next;

assign exc_next = ~mret_i & exc_set;
assign irq_next = ~(mret_i & ~exc_set) & (irq_h | irq_o);


always_ff @(posedge clk_i) begin
    if (rst_i) begin
        exc_h <= 1'b0;
        irq_h <= 1'b0;
    end else begin
        exc_h <= exc_next;
        irq_h <= irq_next;
    end

end
endmodule