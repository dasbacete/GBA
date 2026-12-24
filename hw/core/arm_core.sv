import cpu_pkg::*;

/* TODO: RAW
 * Signals suspected for RAW:
 * rd_addr <-> any addr;
 * s
 */
module arm_core (
    input logic                  clk_i, rst_ni,
    input logic                  start_i,
    input logic                  end_i,
    gba_bus.master               sys_bus_m );

    logic cpu_en;
    
    logic                   instr_vld_s2p, inc_pc;
    logic                   instr_vld_s2, instr_vld_s3;
    logic                   set_pc;
    logic [CPU_INSTR_W-1:0] instr;
    logic  [CPU_ADDR_W-1:0] pre_pc, pc;
    
    logic  [CPU_DATA_W-1:0] cpsr, spsr;


    logic                   raw_rn, raw_rm, raw_rs;
    logic                   rn_en, rm_en, rs_en;
    logic                   raw, raw_s;

    logic                   rwr_s2, swr_s2;
    logic                   rwr_s3, swr_s3;
    logic                   rwr_s4, swr_s4;
    logic                   c_s2, c_s3, c_s3p, c_s3c, c_s3a;
    logic                   v_s2, v_s3p, v_s3;
    logic [CPU_REGS_L2-1:0] rn_addr, rs_addr, rd_addr_s4; 
    logic [CPU_REGS_L2-1:0] rm_addr, rd_addr_s2, rd_addr_s3; 

    logic [CPU_DATA_W-1:0] rn_data, rs_data; 
    logic [CPU_DATA_W-1:0] rm_data, rd_data_s2; 

    logic                  imm_vld;
    logic [CPU_DATA_W-1:0] immediate; 
    logic            [7:0] rot_key_s2, rot_key_s3;
    logic                  imm_rot_vld;
    logic            [4:0] imm_rot_key;
    logic                  c_in;

    logic [CPU_DATA_W-1:0] alu_op_a_s3p, alu_op_b_s3p, alu_op_b_s3c, alu_res; 
    logic   [CPU_DATA_W:0] alu_op_a_s3, alu_op_b_s3;
    logic [CPU_DATA_W-1:0] alu_op_b_s3s; 
    logic                  rrx_s2, rrx_s3;
    
    logic [CPU_REGS_L2-1:0] inflight_rd [0:0]; // pending stages

    instr_opcode_t opcode_s2, opcode_s3;
    shift_type_t sh_type_s2, sh_type_s3;

    // Is it worth it to check for pulses?
    always_ff @( posedge clk_i ) begin 
        if ( start_i == 1'b1 ) begin
            cpu_en <= 1'b1;
        end
        if ( end_i == 1'b1 ) begin
            cpu_en <= 1'b0;
        end
        if ( rst_ni == 1'b0 ) begin
            cpu_en <= 1'b0;
        end
    end

    /***************************** STAGE 1 - INSTRUCTION FETCH */

    ifetch instruction_fetch_i ( .clk_i        (         clk_i ),
                                 .rst_ni       (        rst_ni ),
                                 .ifetch_en_i  (        cpu_en ),
                                 .stall_i      (           raw ), // TBD
                                 .set_pc_i     (        set_pc ),
                                 .do_fetch_o   (        inc_pc ),
                                 .pc_i         (        pre_pc ),
                                 .pc_o         (            pc ),
                                 .instr_vld_o  ( instr_vld_s2p ),
                                 .instr_o      (         instr ),
                                 .sys_bus_m    (     sys_bus_m ) );

    /************************************************************/

    /***************************** STAGE 2 - INSTRUCTION DECODE */

    decoder decoder_i ( .instr_i       (        instr  ),
                        .instr_vld_i   ( instr_vld_s2p ),
                        .instr_vld_o   (  instr_vld_s2 ),
                        .cpsr_i        (          cpsr ),
                        
                        .rwr_o         (        rwr_s2 ), 
                        .swr_o         (        swr_s2 ),
                        .rd_addr_o     (    rd_addr_s2 ), 
                        .rn_en_o       (         rn_en ),
                        .rn_addr_o     (       rn_addr ), 
                        .rm_addr_o     (       rm_addr ), 
                        .rs_addr_o     (       rs_addr ),
                        
                        .imm_rot_vld_o (   imm_rot_vld ),
                        .rot_key_o     (   imm_rot_key ),
                        
                        .imm_vld_o     (       imm_vld ),
                        .imm_o         (     immediate ),
                        
                        .sh_type_o     (    sh_type_s2 ),
                        .opcode_o      (     opcode_s2 ) );

    //ff_fifo #( .DEPTH (           1 ), // STAGES ID - END
    //           .DW    ( CPU_REGS_L2 ) ) inflight_fifo_i
    //         ( .clk_i    (       clk_i ), 
    //           .rst_ni   (      rst_ni ),
    //           .push_i   (      rwr_s2 ), 
    //           .pop_i    (      rwr_s3 ),
    //           .flush_i  (        1'b0 ),
    //           .regs_o   ( inflight_rd ),
    //           .d_i      (  rd_addr_s2 );
    
    assign rm_en  = ~imm_vld;
    assign rs_en  = ~imm_vld & imm_rot_vld;

    assign raw_rm = (rm_addr == rd_addr_s3) && rm_en;
    assign raw_rs = (rs_addr == rd_addr_s3) && rs_en;
    assign raw_rn = (rn_addr == rd_addr_s3) && rn_en;
    assign raw_s  = (swr_s3 == 1'b1 );
    assign raw    = ( raw_s & ~swr_s4)  | (raw_rn & ~( rwr_s4 & (rd_addr_s4 == rn_addr) ) | (raw_rs & ~(rwr_s4 & rs_addr == rd_addr_s4) ) | (raw_rm & ~(rwr_s4 & rm_addr==rd_addr_s4)) );

    GB_regs regs_i ( .clk_i    (       clk_i ), 
                     .rst_ni   (      rst_ni ),
              
                     .wr_i      (     rwr_s3 ),
                     .be_i      (         '1 ), // TBD
                     .wdata_i   (    alu_res ),
                     .rn_addr_i (    rn_addr ), 
                     .rm_addr_i (    rm_addr ),
                     .rs_addr_i (    rs_addr ),
                     .waddr_i   ( rd_addr_s3 ),
                     .rn_data_o (    rn_data ),
                     .rm_data_o (    rm_data ),
                     .rs_data_o (    rs_data ),
             
                     .en_pc_i   (  inc_pc ),
                     .pc_i      (      pc ),
                     .pc_o      (  pre_pc ),
                     .set_pc_o  (  set_pc ),
             
                     .exc_i     (    1'b0 ), // TBD
                     .wcpsr_i   (      '0 ), // TBD 
                     .wspsr_i   (      '0 ), // TBD
                     .thumb_i   (    1'b0 ), // TBD
                     .s_i       (  swr_s3 ), 
                     .v_i       (    c_s3 ), 
                     .c_i       (    c_s3 ),
                     .cpsr_o    (    cpsr ), 
                     .spsr_o    (    spsr ) );

    assign rrx_s2     = ~imm_vld & ~imm_rot_vld;
    assign c_s2       = cpsr[CPSR_C_IDX];
    assign v_s2       = cpsr[CPSR_V_IDX];
    assign rot_key_s2 = (imm_vld == 1'b1 || imm_rot_vld == 1'b1) ? {3'b0, imm_rot_key } : rs_data[7:0];

    always_ff @( posedge clk_i) begin
        if ( instr_vld_s2 == 1'b1 || instr_vld_s3 == 1'b1 ) begin
            instr_vld_s3 <= instr_vld_s2;
        end
        if ( instr_vld_s2 == 1'b1 ) begin
            sh_type_s3     <= sh_type_s2;
            opcode_s3      <= opcode_s2; 
            alu_op_a_s3p   <= rn_data;
            rot_key_s3     <= rot_key_s2;
            c_s3p          <= c_s2;
            v_s3p          <= v_s2;
            rrx_s3         <= rrx_s2;
            alu_op_b_s3p   <= rm_data;
            if ( imm_vld == 1'b1 ) begin
                alu_op_b_s3p <= immediate;
            end
        end
        if ( rwr_s2 == 1'b1 || rwr_s3 == 1'b1 ) begin
            rwr_s3 <= rwr_s2;
        end
        if ( rwr_s2 == 1'b1 ) begin
            rd_addr_s3 <= rd_addr_s2;
        end
        if ( swr_s2 == 1'b1 || swr_s3 == 1'b1 ) begin
            swr_s3 <= swr_s2;
        end
        if ( rst_ni == 1'b0 ) begin
            rd_addr_s3   <= '1;
            swr_s3       <= 1'b0;
            rwr_s3       <= 1'b0;
            instr_vld_s3 <= 1'b0;
        end
    end
    /************************************************************/

    /***************************** STAGE 3 - INSTRUCTION EXECUTE */

    barrel_shifter bshifter_i ( .c_i        (        c_s3p ),
                                .rrx_i      (       rrx_s3 ),
                                .shift_type (   sh_type_s3 ),
                                .key_i      (   rot_key_s3 ),
                                .data_i     ( alu_op_b_s3p ),
                                .data_o     ( alu_op_b_s3c ),
                                .c_o        (        c_s3c ) );

    // ARITHMETIC LOGIC UNIT
    always_comb begin : alu_decoder
       // 1. Select operands
       c_in        = c_s3p;                    // ADC, SBC and RSC use carry
       alu_op_a_s3 = {1'b0, alu_op_a_s3p};
       alu_op_b_s3 = {1'b0, alu_op_b_s3c};
       case ( opcode_s3 )
           SUB, CMP: begin
               c_in        = 1'b1;
               alu_op_b_s3 = {1'b0, ~alu_op_b_s3c};
           end
           RSB: begin
               c_in        = 1'b1;
               alu_op_a_s3 = {1'b0, alu_op_b_s3c};
               alu_op_b_s3 = {1'b0, ~alu_op_a_s3p};
           end
           ADD, CNM: c_in = 1'b0;
           SBC: alu_op_b_s3 = {1'b0, ~alu_op_b_s3c};
           RSC: begin
               alu_op_a_s3 = {1'b0, alu_op_b_s3c};
               alu_op_b_s3 = {1'b0, ~alu_op_a_s3p};
           end
           default: ;
       endcase

       // 2. Arithmetic result
       {c_s3a, alu_res} = alu_op_a_s3 + alu_op_b_s3 + c_in;
       c_s3 = c_s3a;
       v_s3 = (alu_op_a_s3[31] == alu_op_b_s3[31]) & (alu_res[31] != alu_op_a_s3[31]);

       // 3. Logical operations override it
       case ( opcode_s3 )
           AND, TST, EOR, TEC, ORR, MOV, BIC, MVN: begin
               c_s3 = c_s3c;
               v_s3 = v_s3p;
               case ( opcode_s3 )
                   AND, TST: alu_res = alu_op_a_s3p & alu_op_b_s3c;
                   EOR, TEC: alu_res = alu_op_a_s3p ^ alu_op_b_s3c;
                   ORR:      alu_res = alu_op_a_s3p | alu_op_b_s3c;
                   MOV:      alu_res = alu_op_b_s3c;
                   BIC:      alu_res = alu_op_a_s3p & ~alu_op_b_s3c;
                   MVN:      alu_res = ~alu_op_b_s3c;
                   default: ;
               endcase
           end
           default: ;
       endcase
    end
    
    // lat stage ( to resolve hazzards
    always_ff @( posedge clk_i) begin
        if ( rwr_s3 == 1'b1 || rwr_s4 == 1'b1 ) begin
            rwr_s4 <= rwr_s3;
        end
        if ( rwr_s3 == 1'b1 ) begin
            rd_addr_s4 <= rd_addr_s3;
        end
        if ( rwr_s3 == 1'b1 || rwr_s4 == 1'b1 ) begin
            swr_s4 <= swr_s3;
        end
        if ( rst_ni == 1'b0 ) begin
            rd_addr_s4 <= '0;
            rwr_s4 <= 1'b0;
            swr_s4 <= 1'b0;
        end
    end
    /*************************************************************/
endmodule
