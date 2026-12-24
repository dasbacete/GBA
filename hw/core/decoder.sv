import cpu_pkg::*;

module decoder (
    input logic  [CPU_INSTR_W-1:0] instr_i,
    input logic                    instr_vld_i,
    input logic  [CPU_INSTR_W-1:0] cpsr_i,
    output logic                   instr_vld_o,
    
    output logic                   rwr_o, swr_o,
    output logic                   rn_en_o,
    output logic [CPU_REGS_L2-1:0] rd_addr_o, rn_addr_o, 
    output logic [CPU_REGS_L2-1:0] rm_addr_o, rs_addr_o,
    
    output logic                   imm_rot_vld_o,
    output logic   [CPU_ROT_W-1:0] rot_key_o,
    
    output logic                   imm_vld_o,
    output logic  [CPU_DATA_W-1:0] imm_o,
    
    output shift_type_t            sh_type_o,
    output instr_opcode_t          opcode_o
);

    logic                   rwr;
    logic [CPU_REGS_L2-1:0] rd_addr, rn_addr, rm_addr, rs_addr;

    logic                   has_imm, s_bit, has_imm_sh;
    logic             [4:0] rot_imm, shift_amm;
    logic             [7:0] imm;
    logic             [3:0] cond;
    instr_opcode_t          opcode;
    shift_type_t            shift_type;

    logic pre_cond, cond_ok;
    logic instr_vld;

    assign cond        = instr_i[INSTR_COND_TOP_IDX:INSTR_COND_BOT_IDX];
    assign opcode      = instr_opcode_t'(instr_i[INSTR_OPC_TOP_IDX:INSTR_OPC_BOT_IDX]); 
    assign has_imm     = instr_i[INSTR_I_IDX];
    assign has_imm_sh  = instr_i[INSTR_I_SH_IDX];
    assign imm         = instr_i[INSTR_IMM_TOP_IDX:INSTR_IMM_BOT_IDX];
    assign rot_imm     = { instr_i[INSTR_ROT_IMM_TOP_IDX:INSTR_ROT_IMM_BOT_IDX], 1'b0};
    assign shift_amm   = instr_i[INSTR_ROT_IMM_TOP_IDX:INSTR_ROT_IMM_BOT_IDX-1];
    assign s_bit       = instr_i[INSTR_S_IDX];
    assign shift_type  = shift_type_t'(instr_i[INSTR_SHIFT_T_TOP_IDX:INSTR_SHIFT_T_BOT_IDX]);

    assign instr_vld = cond_ok & instr_vld_i;
    
    assign instr_vld_o = instr_vld;
    assign rwr       = ~((opcode == TST) || (opcode == TEC) || (opcode == CMP) || (opcode == CNM));
    assign rwr_o     = rwr & instr_vld;
    assign swr_o     = s_bit & instr_vld;
    assign rd_addr_o = instr_i[INSTR_RD_TOP_IDX:INSTR_RD_BOT_IDX];
    assign rn_en_o   = (opcode_o != MOV) && (opcode_o != MVN);
    assign rn_addr_o = instr_i[INSTR_RN_TOP_IDX:INSTR_RN_BOT_IDX];
    assign rm_addr_o = instr_i[INSTR_RM_TOP_IDX:INSTR_RM_BOT_IDX];
    assign rs_addr_o = instr_i[INSTR_RS_TOP_IDX:INSTR_RS_BOT_IDX];
    assign sh_type_o = shift_type;
    assign opcode_o  = opcode;

    assign imm_rot_vld_o = has_imm_sh;
    assign rot_key_o    = has_imm ? rot_imm : shift_amm; 
    assign imm_vld_o    = has_imm;
    assign imm_o        = {24'h0, imm};

    always_comb begin : cond_decoder
        cond_ok = (cond[0]) ? ~pre_cond : pre_cond;
        case (cond[3:1])
            3'b000 : begin
                cond_ok = cpsr_i[CPSR_Z_IDX]; 
            end 
            3'b001 : begin
                cond_ok = cpsr_i[CPSR_C_IDX]; 
            end 
            3'b010 : begin
                cond_ok = cpsr_i[CPSR_N_IDX]; 
            end 
            3'b011 : begin
                cond_ok = cpsr_i[CPSR_V_IDX]; 
            end 
            3'b100 : begin
                cond_ok = ( cpsr_i[CPSR_C_IDX] & ~cpsr_i[CPSR_Z_IDX] );
            end 
            3'b101 : begin
                cond_ok = ( cpsr_i[CPSR_N_IDX] == cpsr_i[CPSR_V_IDX] ); 
            end 
            3'b110 : begin
                cond_ok = ( cpsr_i[CPSR_Z_IDX] & ( cpsr_i[CPSR_N_IDX] == cpsr_i[CPSR_V_IDX] )); 
            end 
            3'b111 : begin
                cond_ok = 1'b1;
            end
        endcase

    end // cond decoder

endmodule
