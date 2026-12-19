import cpu_pkg::*;

module arm_core (
    input logic                  clk_i, rst_ni,
    input logic                  start_i,
    gba_bus.master               sys_bus_m );

    logic                    cpu_bsy;
    logic                    instr_vld;
    logic  [CPU_INSTR_W-1:0] instr;
    logic                    wr_pc;
    logic   [CPU_ADDR_W-1:0] pc_rd, pc_wr;
    logic                    imm_vld;
    logic             [11:0] imm_raw;
    logic              [7:0] imm;
    logic              [3:0] imm_rot;
    logic  [CPU_REGS_L2-1:0] rd_addr;
    logic                    u_flag, wr_reg;
    logic                    v_flag, c_flag;
    logic                    alu_opcode;
    logic   [CPU_DATA_W-1:0] wr_data;
    logic [CPU_DATA_W/8-1:0] wr_be;
    ctrl_t                   ctrl;
    
    assign ctrl.cpu_start = start_i;
    assign ctrl.cpu_bsy = cpu_bsy;
    assign wr_be = 4'b111;

    ifetch fetch_i (
        .clk_i       (     clk_i ),
        .rst_ni      (    rst_ni ),
        .ctrl_i      (    ctrl_i ),
        .set_pc_i    (     wr_pc ),
        .pc_i        (     pc_wr ),
        .instr_vld_o ( instr_vld ),
        .instr_o     (     instr ),
        .pc_o        (        pc ),
        .sys_bus_m   ( sys_bus_m ) );

    idecode decode_i (
        .clk_i        (      clk_i ), 
        .rst_ni       (     rst_ni ),
        .instr_vld_i  (  instr_vld ),
        .instr_i      (      instr ),
        .wr_pc_o      (      wr_pc )
        .PC_i         (      pc_rd ),
        .PC_o         (      pc_wr ),
        .imm_vld_o    (    imm_vld ),
        .imm_o        (    imm_raw ),
        .u_flag_o     (     u_flag ),
        .wr_reg_o     (     wr_reg ),
        .rd_addr_o    (    rd_addr ),
        .alu_opcode_o ( alu_opcode ),
        .wr_reg_i     (     wr_reg ),
        .wr_data_i    (    wr_data ),
        .rd_addr_i    (    rd_addr ),
        .wr_be_i      (      wr_be ),
        .u_flags_i    (    u_flags ),
        .c_flag_i     (     c_flag ),
        .v_flag_i     (     v_flag ),
        .cpu_busy_o   (     id_bsy ) );

    
    assign imm     = imm_raw[7:0];
    assign imm_rot = imm_raw[11:8];
    assign c_flag  = 1'b0;
    assign v_flag  = 1'b0;

    always_comb begin
        if ( imm_vld == 1'b1 ) begin
            if ( alu_opcode == 1'b1 ) begin
                wr_data = ror32({24'b0, imm}, {imm_rot, 1'b0});
            end else begin
                wr_data = ror32(~{24'b0, imm}, {imm_rot, 1'b0});
            end 
        end 
    end

endmodule;
