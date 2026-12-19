import cpu_pkg::*;

// TODO: cond mux can be optimized
module arm_decoder_ctrl (
    input logic                    clk_i, rst_ni,
    input logic  [CPU_INSTR_W-1:0] instr_i,
    input logic                    instr_vld_i,
    input logic  [CPU_INSTR_W-1:0] cpsr_i,
    output logic [CPU_REGS_L2-1:0] rn_addr_o, rd_addr_o,
    output logic                   wr_reg_o, 
    output logic                   imm_vld_o,
    output logic            [11:0] imm_o,
    output logic                   u_flags_o,
    output logic                   alu_opcode_o
);

    instr_cond_t   cond;
    instr_opcode_t opcode;

    logic        has_imm;
    logic  [1:0] instr_class;

    logic        cond_ok, instr_vld;
    logic        wr_reg, u_flags;

    assign cond        = instr_cond_t'(instr_i[31:28]);
    assign opcode      = instr_opcode_t'(instr_i[24:21); 

    assign rn_addr_o   = instr_i[19:16];
    assign rd_addr_o   = instr_i[15:12];
    assign instr_class = instr_i[27:26];
    assign has_imm     = instr_i[25];
    assign u_flags     = instr_i[20];
    assign imm_o       = instr_i[11:0];

    assign instr_vld = cond_ok & instr_vld_i;
    
    // Enable next modules   
    assign wr_reg_o  = instr_vld & wr_reg;
    assign imm_vld_o = instr_vld & has_imm; 
    assign u_flags_o = instr_vld & u_flags;

    always_comb begin : main decoder
        wr_reg = 1'b0;
        alu_opcode_o = 1'b0;
        if (instr_class == 2'b00) begin
            case ( opcode )
                mov : begin
                    wr_reg = 1'b1;
                    alu_opcode_o = 1'b0;
                end
                mvn : begin
                    wr_reg = 1'b1;
                    alu_opcode_o = 1'b1;
                end
            endcase
        end // Data processing instr 
    end // main_decoder

    always_comb begin : cond_decoder
        case (cond)
            eq : begin
                cond_ok = cpsr_i[CPSR_Z_IDX]; 
            end 
            ne : begin
                cond_ok = ~cpsr_i[CPSR_Z_IDX]; 
            end 
            cs : begin
                cond_ok = cpsr_i[CPSR_C_IDX]; 
            end 
            cc : begin
                cond_ok = ~cpsr_i[CPSR_C_IDX]; 
            end 
            mi : begin
                cond_ok = cpsr_i[CPSR_N_IDX]; 
            end 
            pl : begin
                cond_ok = ~cpsr_i[CPSR_N_IDX]; 
            end 
            vs : begin
                cond_ok = cpsr_i[CPSR_V_IDX]; 
            end 
            vc : begin
                cond_ok = ~cpsr_i[CPSR_V_IDX]; 
            end 
            hi : begin
                cond_ok = ( cpsr_i[CPSR_C_IDX] & ~cpsr_i[CPSR_Z_IDX] );
            end 
            ls : begin
                cond_ok = ( ~cpsr_i[CPSR_C_IDX] | cpsr_i[CPSR_Z_IDX] );
            end 
            ge : begin
                cond_ok = ( cpsr_i[CPSR_N_IDX] == cpsr_i[CPSR_V_IDX] ); 
            end 
            lt : begin
                cond_ok = ( cpsr_i[CPSR_Z_IDX] != cpsr_i[CPSR_V_IDX] ); 
            end 
            gt : begin
                cond_ok = ( cpsr_i[CPSR_Z_IDX] & ( cpsr_i[CPSR_N_IDX] == cpsr_i[CPSR_V_IDX] )); 
            end 
            le : begin
                cond_ok = ( ~cpsr_i[CPSR_Z_IDX] & ( cpsr_i[CPSR_N_IDX] != cpsr_i[CPSR_V_IDX] )); 
            end 
            al : begin
                cond_ok = 1'b1;
            end
            nv : begin
                cond_ok = 1'b0;
            end
        endcase;
    end // cond decoder
endmodule;
