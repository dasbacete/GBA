import cpu_pkg::*;

// ALU & Write back missing
module idecode (
    input logic                    clk_i, rst_ni,
    input logic                    instr_vld_i,
    input logic  [CPU_INSTR_W-1:0] instr_i,
    output logic                   wr_pc_o,
    input logic   [CPU_ADDR_W-1:0] PC_i,
    output logic  [CPU_ADDR_W-1:0] PC_o,
    output logic                   imm_vld_o,
    output logic            [11:0] imm_o,
    output logic                   u_flag_o,
    output logic                   wr_reg_o,
    output logic [CPU_REGS_L2-1:0] rd_addr_o,
    output logic                   alu_opcode_o,
    input logic                    wr_regs_i,
    input logic   [CPU_DATA_W-1:0] wr_data_i,
    input logic  [CPU_REGS_L2-1:0] rd_addr_i,
    input logic [CPU_DATA_W/8-1:0] wr_be_i,
    input logic                    u_flags_i,
    output logic                   u_flags_o,
    input logic                    c_flag_i,
    input logic                    v_flag_i,
    output logic                   cpu_bsy_o );

    logic                   id_instr_vld;
    logic             [3:0] rd_addr, rn_addr;
    logic                   wr_reg, alu_opcode;
    logic                   imm_vld, u_flags;
    logic            [11:0] imm;
    logic [CPU_INSTR_W-1:0] cpsr;

    logic                   raw_dep;

    arm_decoder_ctrl decoder_i (
        .clk_i        (       clk_i ), 
        .rst_ni       (      rst_ni ),
        .instr_i      (     instr_i ),
        .instr_vld_i  ( instr_vld_i ),
        .cpsr_i       (        cpsr ),
        .rn_addr_o    (     rn_addr ), 
        .rd_addr_o    (     rd_addr ),
        .wr_reg_o     (      wr_reg ),
        .imm_vld_o    (     imm_vld ),
        .imm_o        (         imm ),
        .u_flags_o    (     u_flags ),
        .alu_opcode_o (  alu_opcode )
    );

    GB_regs regs_i ( 
        .clk_i      (     clk_i ), 
        .rst_ni     (    rst_ni ),
        .wr_i       ( wr_regs_i ),
        .be_i       (   wr_be_i ),
        .wdata_i    ( wr_data_i ),
        .raddr_i    (   rn_addr ),
        .waddr_i    ( rd_addr_i ),
        .rdata_o    ( ),
        .wr_pc_o    (   wr_pc_o ),
        .pc_i       (      PC_i ),
        .pc_o       (      PC_o ),
        .u_flags_i  ( u_flags_i ),
        .c_i        (  c_flag_i ), 
        .v_i        (  v_flag_i ),
        .excp_i     ( 1'b0 ),
        .rst_excp_i ( 1'b0 ),
        .cpsr_o      ( cpsr ),
        .spsr_o     ( ) );

    /** Trigger RAW **/
    always_ff @(posedge clk_i) begin
        if ( u_flags_i == 1'b1 ) begin
            raw_dep <= 1'b1;
        end
        if ( raw_dep == 1'b1 && instr_vld_i == 1'b1) begin
            raw_dep <= 1'b0;
        end
        if ( rst_ni == 1'b0 ) begin
            raw_dep <= 1'b0;
        end
    end
    assign cpu_bsy_o = raw_dep;
    /*****************/

    /** Pipeline **/
    always_ff @(posedge clk_i) begin
        if ( wr_reg_o == 1'b1 || wr_reg == 1'b1 ) begin
            wr_reg_o <= wr_reg;
            alu_opcode_o <= alu_opcode;
        end
        if ( wr_reg == 1'b1 ) begin
            rd_addr_o <= rd_addr;
        end
        if ( imm_vld_o == 1'b1 || imm_vld == 1'b1 ) begin
            imm_vld_o <= imm_vld;
        end
        if ( imm_vld == 1'b1 ) begin
            imm_o <= imm;
        end
        if ( u_flags_o == 1'b1 || u_flags == 1'b1 ) begin
            u_flags_o <= u_flags;
        end
        if ( rst_ni == 1'b0 ) begin
            wr_reg_o <= 1'b0;
            u_flags_o <= 1'b0;
            imm_vld_o <= 1'b0;
        end
    end

endmodule
