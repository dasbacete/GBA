import cpu_pkg::*;

module GB_regs ( input  logic                    clk_i, rst_ni,
                 
                 input logic                     wr_i,
                 input logic  [CPU_DATA_W/8-1:0] be_i,
                 input logic    [CPU_DATA_W-1:0] wdata_i,
                 input logic   [CPU_REGS_L2-1:0] rn_addr_i,
                 input logic   [CPU_REGS_L2-1:0] rm_addr_i,
                 input logic   [CPU_REGS_L2-1:0] rs_addr_i,
                 input logic   [CPU_REGS_L2-1:0] waddr_i,
                 output logic   [CPU_DATA_W-1:0] rn_data_o,
                 output logic   [CPU_DATA_W-1:0] rm_data_o,
                 output logic   [CPU_DATA_W-1:0] rs_data_o,
                
                 input logic                     en_pc_i,
                 output logic                    set_pc_o,
                 input logic    [CPU_ADDR_W-1:0] pc_i,
                 output logic   [CPU_ADDR_W-1:0] pc_o,
                
                 input logic                     exc_i,
                 input logic                     wcpsr_i, wspsr_i,
                 input logic                     thumb_i,
                 input logic                     s_i, v_i, c_i,
                 output logic   [CPU_DATA_W-1:0] cpsr_o, spsr_o );

    logic [CPU_DATA_W-1:0]  gp_regs [0:CPU_GP_REGS-1];
    logic [CPU_DATA_W-1:0]  rd_regs [0:CPU_GP_REGS-1];
    logic [CPU_DATA_W-1:0] fiq_regs [0:CPU_FIQ_REGS-1];
    logic [CPU_DATA_W-1:0] svc_regs [0:CPU_SVC_REGS-1];
    logic [CPU_DATA_W-1:0] irq_regs [0:CPU_IRQ_REGS-1];
    logic [CPU_DATA_W-1:0] abt_regs [0:CPU_ABT_REGS-1];
    logic [CPU_DATA_W-1:0] und_regs [0:CPU_UND_REGS-1];

    logic [CPU_INSTR_W-1:0] cpsr;
    logic [CPU_INSTR_W-1:0] fiq_spsr, svc_spsr;
    logic [CPU_INSTR_W-1:0] abt_spsr, und_spsr;
    logic [CPU_INSTR_W-1:0] irq_spsr;

    op_mode_t op_mode, op_mode_n;
    
    logic thumb_bit;

    assign rn_data_o   = rd_regs[rn_addr_i];
    assign rm_data_o   = rd_regs[rm_addr_i];
    assign rs_data_o   = rd_regs[rs_addr_i];
    assign pc_o      = gp_regs[CPU_PC_IDX];
    assign thumb_bit = cpsr[CPSR_T_IDX];
    assign set_pc_o  = (waddr_i == CPU_PC_IDX) && (wr_i == 1'b1 );

    always_ff @(posedge clk_i) begin
        if ( en_pc_i == 1'b1 ) begin
            gp_regs[CPU_PC_IDX] <= gp_regs[CPU_PC_IDX] + 'h4;
        end
        if ( wr_i == 1'b1 ) begin
            case (op_mode)
                user : begin
                    for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                        if ( be_i[i] == 1'b1 )
                            gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                end 
                fiq  : begin
                    if ( waddr_i < (CPU_GP_REGS-CPU_FIQ_REGS)-1 )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == CPU_GP_REGS-1 )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i >= (CPU_GP_REGS-CPU_FIQ_REGS-1) &&  waddr_i < (CPU_GP_REGS-1) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                fiq_regs[waddr_i[2:0]][8*i +: 8] <= wdata_i[8*i +: 8];
                end 
                irq  : begin 
                    if ( waddr_i < (CPU_GP_REGS-CPU_IRQ_REGS-1) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == CPU_GP_REGS-1 )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == (CPU_GP_REGS-CPU_IRQ_REGS-1) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                fiq_regs[0][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == (CPU_GP_REGS-CPU_IRQ_REGS) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                fiq_regs[1][8*i +: 8] <= wdata_i[8*i +: 8];
                end
                svc  : begin 
                    if ( waddr_i < (CPU_GP_REGS-CPU_SVC_REGS)-1 )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == CPU_GP_REGS-1 )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == (CPU_GP_REGS-CPU_IRQ_REGS-1) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                svc_regs[0][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == (CPU_GP_REGS-CPU_IRQ_REGS) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                svc_regs[1][8*i +: 8] <= wdata_i[8*i +: 8];
                end
                abt  : begin 
                    if ( waddr_i < (CPU_GP_REGS-CPU_ABT_REGS)-1 )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == CPU_GP_REGS-1 )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == (CPU_GP_REGS-CPU_IRQ_REGS-1) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                abt_regs[0][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == (CPU_GP_REGS-CPU_IRQ_REGS) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                abt_regs[1][8*i +: 8] <= wdata_i[8*i +: 8];
                end
                sys  : begin
                    for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                        if ( be_i[i] == 1'b1 )
                            gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                end 
                und  : begin
                    if ( waddr_i < (CPU_GP_REGS-CPU_UND_REGS)-1)
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == CPU_GP_REGS-1 )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                gp_regs[waddr_i][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == (CPU_GP_REGS-CPU_IRQ_REGS-1) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                und_regs[0][8*i +: 8] <= wdata_i[8*i +: 8];
                    if ( waddr_i == (CPU_GP_REGS-CPU_IRQ_REGS) )
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            if ( be_i[i] == 1'b1 )
                                und_regs[1][8*i +: 8] <= wdata_i[8*i +: 8];
                end
            endcase;
        end
        if ( rst_ni == 1'b0 ) begin
            gp_regs[CPU_PC_IDX] <= '0;
        end
    end
    
    always_comb begin
            rd_regs[CPU_PC_IDX] = pc_i;
            for ( int i = 0; i < CPU_GP_REGS; i=i+1 )
                rd_regs[i] = gp_regs[i];
            case (op_mode)
                user : begin
                    for ( int i = 0; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = gp_regs[i];
                end
                fiq  : begin
                    for ( int i = 0; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = gp_regs[i];
                    for ( int i = CPU_GP_REGS-CPU_FIQ_REGS-1; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = fiq_regs[i-(CPU_GP_REGS-CPU_FIQ_REGS-1)];
                end
                irq  : begin 
                    for ( int i = 0; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = gp_regs[i];
                    for ( int i = CPU_GP_REGS-CPU_IRQ_REGS-1; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = irq_regs[i-(CPU_GP_REGS-CPU_IRQ_REGS-1)];
                end
                svc  : begin 
                    for ( int i = 0; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = gp_regs[i];
                    for ( int i = CPU_GP_REGS-CPU_SVC_REGS-1; i < CPU_GP_REGS-1; i=i+1 )
                        rd_regs[i] = svc_regs[i-(CPU_GP_REGS-CPU_SVC_REGS-1)];
                end
                abt  : begin 
                    for ( int i = 0; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = gp_regs[i];
                    for ( int i = CPU_GP_REGS-CPU_ABT_REGS-1; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = abt_regs[i-(CPU_GP_REGS-CPU_ABT_REGS-1)];
                end
                sys  : begin
                    for ( int i = 0; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = gp_regs[i];
                end
                und  : begin
                    for ( int i = 0; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = gp_regs[i];
                    for ( int i = CPU_GP_REGS-CPU_UND_REGS-1; i < CPU_GP_REGS; i=i+1 )
                        rd_regs[i] = und_regs[i-(CPU_GP_REGS-CPU_UND_REGS-1)];
                end
            endcase;
    end

    /* CPSR & SPSR */
    assign cpsr_o = cpsr;
    assign op_mode = op_mode_t'(cpsr[4:0]);
    always_comb begin
        case (op_mode)
            fiq  : spsr_o = fiq_spsr;
            irq  : spsr_o = irq_spsr; 
            svc  : spsr_o = svc_spsr;
            abt  : spsr_o = abt_spsr;
            und  : spsr_o = und_spsr;
        endcase
    end

    always_ff @(posedge clk_i) begin
        if ( s_i == 1'b1 ) begin
            cpsr[CPSR_N_IDX] <= wdata_i[31];
            cpsr[CPSR_Z_IDX] <= ( wdata_i == '0 );
            cpsr[CPSR_V_IDX] <= v_i;
            cpsr[CPSR_C_IDX] <= c_i;
            if ( waddr_i == CPU_PC_IDX ) 
                case (op_mode)
                    fiq  : cpsr <= fiq_spsr;
                    irq  : cpsr <= irq_spsr; 
                    svc  : cpsr <= svc_spsr;
                    abt  : cpsr <= abt_spsr;
                    und  : cpsr <= und_spsr;
                endcase;
        end
        if ( thumb_i == 1'b1 ) begin
            cpsr[CPSR_T_IDX] <= wdata_i[0];
        end
        if ( wcpsr_i == 1'b1 ) begin
            for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                cpsr[8*i +: 8] <= wdata_i[8*i +: 8];
        end
        if ( wspsr_i == 1'b1 ) begin
                case (op_mode)
                    fiq  : begin 
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            fiq_spsr[8*i +: 8] <= wdata_i[8*i +: 8];
                    end
                    irq  : begin  
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            irq_spsr[8*i +: 8] <= wdata_i[8*i +: 8];
                    end
                    svc  : begin 
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            svc_spsr[8*i +: 8] <= wdata_i[8*i +: 8];
                    end
                    abt  : begin 
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            abt_spsr[8*i +: 8] <= wdata_i[8*i +: 8];
                    end
                    und  : begin 
                        for ( int i = 0; i < CPU_DATA_W/8; i=i+1 )
                            und_spsr[8*i +: 8] <= wdata_i[8*i +: 8];
                    end
                endcase;
        end
        if ( exc_i == 1'b1 ) begin  // TODO
            cpsr[CPSR_I_IDX] <= 1'b1;
            cpsr[CPSR_F_IDX] <= 1'b1;
            cpsr[CPSR_T_IDX] <= 1'b0;
            case (op_mode_n)
                fiq  : fiq_spsr <= cpsr;
                irq  : irq_spsr <= cpsr; 
                svc  : svc_spsr <= cpsr;
                abt  : abt_spsr <= cpsr;
                und  : und_spsr <= cpsr;
            endcase;
        end
        if ( rst_ni == 1'b0 ) begin
            cpsr[CPSR_I_IDX] <= 1'b1;
            cpsr[CPSR_F_IDX] <= 1'b1;
            cpsr[CPSR_T_IDX] <= 1'b0;
            cpsr[4:0] <= 5'b10011;  
        end
    end
    
endmodule
