module decoder (
  input  logic [31:0]  fetched_instr_i,
  output logic [1:0]   a_sel_o,
  output logic [2:0]   b_sel_o,
  output logic [4:0]   alu_op_o,
  output logic [2:0]   csr_op_o,
  output logic         csr_we_o,
  output logic         mem_req_o,
  output logic         mem_we_o,
  output logic [2:0]   mem_size_o,
  output logic         gpr_we_o,
  output logic [1:0]   wb_sel_o,
  output logic         illegal_instr_o,
  output logic         branch_o,
  output logic         jal_o,
  output logic         jalr_o,
  output logic         mret_o
);
  import decoder_pkg::*;
  import csr_pkg::*;
  import alu_opcodes_pkg::*;
  
  
  logic [7:0] funct7;
  logic [2:0] funct3;
  logic [4:0] opcode;
  logic [1:0] lsb;
  
  assign lsb = fetched_instr_i[1:0];
  assign opcode = fetched_instr_i[6:2];
  assign funct3 = fetched_instr_i[14:12];
  assign funct7 = fetched_instr_i[31:25];
  
always_comb begin
    a_sel_o = OP_A_RS1;
    b_sel_o = OP_B_RS2;
    alu_op_o = ALU_ADD;
    csr_op_o = CSR_RW;
    csr_we_o = 1'b0;
    mem_req_o = 1'b0;
    mem_we_o = 1'b0;
    mem_size_o = LDST_B;
    gpr_we_o = 1'b0;
    wb_sel_o = WB_EX_RESULT;
    illegal_instr_o = 1'b0;
    branch_o = 1'b0;
    jal_o = 1'b0;
    jalr_o = 1'b0;
    mret_o = 1'b0;

    if (lsb != 2'b11) begin
        illegal_instr_o = 1'b1;
    end else begin
    
        case (opcode) 
        
        OP_OPCODE: begin 
            a_sel_o = OP_A_RS1;
            b_sel_o = OP_B_RS2;
            wb_sel_o = WB_EX_RESULT;
            gpr_we_o = 1'b1;
        
        case ({funct7, funct3})
            {7'b0000000, 3'b000}: alu_op_o = ALU_ADD;
            {7'b0100000, 3'b000}: alu_op_o = ALU_SUB;
            {7'b0000000, 3'b001}: alu_op_o = ALU_SLL;
            {7'b0000000, 3'b010}: alu_op_o = ALU_SLTS;
            {7'b0000000, 3'b011}: alu_op_o = ALU_SLTU;
            {7'b0000000, 3'b100}: alu_op_o = ALU_XOR;
            {7'b0000000, 3'b101}: alu_op_o = ALU_SRL;
            {7'b0100000, 3'b101}: alu_op_o = ALU_SRA;
            {7'b0000000, 3'b110}: alu_op_o = ALU_OR;
            {7'b0000000, 3'b111}: alu_op_o = ALU_AND;
            default: begin
                illegal_instr_o = 1'b1;
                gpr_we_o = 1'b0;
            end
        endcase
        end
        
        OP_IMM_OPCODE: begin
            a_sel_o = OP_A_RS1;
            b_sel_o = OP_B_IMM_I;
            wb_sel_o = WB_EX_RESULT;
            gpr_we_o = 1'b1;
            
            case(funct3)
                3'b000: alu_op_o = ALU_ADD; 
                3'b010: alu_op_o = ALU_SLTS;
                3'b011: alu_op_o = ALU_SLTU;
                3'b100: alu_op_o = ALU_XOR;
                3'b110: alu_op_o = ALU_OR;
                3'b111: alu_op_o = ALU_AND;
        
                3'b001: begin
                if (funct7 == 7'b0000000) alu_op_o = ALU_SRL;
                else begin
                    illegal_instr_o = 1'b1;
                    gpr_we_o = 1'b0;
                end 
                end
                
                3'b101: begin
                if (funct7 == 7'b0000000) alu_op_o = ALU_SRL;
                else if (funct7 == 7'b0100000) alu_op_o = ALU_SRA;
                else begin
                    illegal_instr_o = 1'b1;
                    gpr_we_o = 1'b0;
                end 
                end
                
                default: begin
                    illegal_instr_o = 1'b1;
                    gpr_we_o = 1'b0;
                end
           endcase   
        end
        
        LUI_OPCODE: begin 
          a_sel_o  = OP_A_ZERO;
          b_sel_o  = OP_B_IMM_U;
          alu_op_o = ALU_ADD;
          wb_sel_o = WB_EX_RESULT;
          gpr_we_o = 1'b1;
        end
        
        LOAD_OPCODE: begin
          a_sel_o = OP_A_RS1;
          b_sel_o = OP_B_IMM_I;
          alu_op_o = ALU_ADD;
          mem_req_o = 1'b1;
          mem_we_o = 1'b0;
          wb_sel_o = WB_LSU_DATA;
          gpr_we_o = 1'b1;
          
          case (funct3)
            3'b000: mem_size_o = LDST_B;
            3'b001: mem_size_o = LDST_H;  
            3'b010: mem_size_o = LDST_W;  
            3'b100: mem_size_o = LDST_BU; 
            3'b101: mem_size_o = LDST_HU; 
            default: begin
              illegal_instr_o = 1'b1;
              mem_req_o = 1'b0;
              gpr_we_o = 1'b0;
            end
          endcase
        end
        
        
        STORE_OPCODE: begin
          a_sel_o = OP_A_RS1;
          b_sel_o = OP_B_IMM_S;
          alu_op_o = ALU_ADD;
          mem_req_o = 1'b1;
          mem_we_o = 1'b1;
          
          case (funct3)
            3'b000: mem_size_o = LDST_B;
            3'b001: mem_size_o = LDST_H;
            3'b010: mem_size_o = LDST_W;
            
          default: begin
            illegal_instr_o = 1'b1;
            mem_req_o = 1'b0;
            mem_we_o = 1'b0;
         end
         endcase
       end
       
       BRANCH_OPCODE:begin 
        a_sel_o = OP_A_RS1;
        b_sel_o = OP_B_RS2;   
        branch_o = 1'b1;
        
        case(funct3)
            3'b000: alu_op_o = ALU_EQ;
            3'b001: alu_op_o = ALU_NE; 
            3'b100: alu_op_o = ALU_LTS; 
            3'b101: alu_op_o = ALU_GES; 
            3'b110: alu_op_o = ALU_LTU; 
            3'b111: alu_op_o = ALU_GEU; 
            default: begin
                illegal_instr_o = 1'b1;
                branch_o = 1'b0;
            end
        endcase
       end 
       
       JAL_OPCODE: begin
        a_sel_o = OP_A_CURR_PC;
        b_sel_o = OP_B_INCR;
        alu_op_o = ALU_ADD;
        wb_sel_o = WB_EX_RESULT;
        gpr_we_o = 1'b1;
        jal_o = 1'b1;
      end
      
      JALR_OPCODE: begin
      if (funct3 == 3'b000) begin
        a_sel_o = OP_A_CURR_PC;
        b_sel_o = OP_B_INCR;
        alu_op_o = ALU_ADD;
        wb_sel_o = WB_EX_RESULT;
        gpr_we_o = 1'b1;
        jalr_o = 1'b1;
      end else illegal_instr_o = 1'b1;
      end
      
      AUIPC_OPCODE: begin 
        a_sel_o = OP_A_CURR_PC;
        b_sel_o = OP_B_IMM_U;
        alu_op_o = ALU_ADD;
        wb_sel_o = WB_EX_RESULT;
        gpr_we_o = 1'b1;
      end
      
      MISC_MEM_OPCODE: begin
      if (funct3 != 3'b000) begin
        illegal_instr_o = 1'b1;
        end
      end
      
      
      
      SYSTEM_OPCODE: begin
        case(funct3)
            3'b000: begin 
            if (fetched_instr_i == 32'b00110000001000000000000001110011) begin
            mret_o = 1'b1; //ECALL и EBREAK выставляют 1 
              end else begin
                illegal_instr_o = 1'b1;
              end
            end
            
            3'b001: begin // csrrw
              csr_op_o = CSR_RW;
              csr_we_o = 1'b1;
              gpr_we_o = 1'b1;
              wb_sel_o = WB_CSR_DATA;
            end
            3'b010: begin // csrrs
              csr_op_o = CSR_RS;
              csr_we_o = 1'b1;
              gpr_we_o = 1'b1;
              wb_sel_o = WB_CSR_DATA;
            end
            3'b011: begin // csrrc
              csr_op_o = CSR_RC;
              csr_we_o = 1'b1;
              gpr_we_o = 1'b1;
              wb_sel_o = WB_CSR_DATA;
            end
            3'b101: begin // csrrwi
              csr_op_o = CSR_RWI;
              csr_we_o = 1'b1;
              gpr_we_o = 1'b1;
              wb_sel_o = WB_CSR_DATA;
            end
            3'b110: begin // csrrsi
              csr_op_o = CSR_RSI;
              csr_we_o = 1'b1;
              gpr_we_o = 1'b1;
              wb_sel_o = WB_CSR_DATA;
            end
            3'b111: begin // csrrci
              csr_op_o = CSR_RCI;
              csr_we_o = 1'b1;
              gpr_we_o = 1'b1;
              wb_sel_o = WB_CSR_DATA;
            end
            
            default: illegal_instr_o = 1'b1;
          endcase
        end
        
      default: illegal_instr_o = 1'b1;
      
                
      
      
      
        endcase
    end


end 
  














endmodule