import cpu_pkg::*;

/* TODO: CPSR and SPSR missing write interface */
module GB_regs ( input  logic                    clk_i, rst_ni,
                 
                 input logic                     wr_i,
                 input logic  [CPU_DATA_W/8-1:0] be_i,
                 input logic    [CPU_DATA_W-1:0] wdata_i,
                 input logic   [CPU_REGS_L2-1:0] raddr_i,
                 input logic   [CPU_REGS_L2-1:0] waddr_i,
                 output logic   [CPU_DATA_W-1:0] rdata_o,
                 
                 output logic                    wr_pc_o,
                 input logic    [CPU_ADDR_W-1:0] pc_i,
                 output logic   [CPU_ADDR_W-1:0] pc_o,

                 input  logic                    u_flags_i,
                 input logic                     c_i, v_i,
                 input logic                     excp_i,
                 input logic                     rst_excp_i,
                 output logic  [CPU_INSTR_W-1:0] cpsr_o,
                 output logic  [CPU_INSTR_W-1:0] spsr_o );

    logic [CPU_DATA_W-1:0]  gp_regs [0:CPU_GP_REGS-2];
    logic [CPU_DATA_W-1:0] fiq_regs [0:CPU_FIQ_REGS-1];
    logic [CPU_DATA_W-1:0] svc_regs [0:CPU_SVC_REGS-1];
    logic [CPU_DATA_W-1:0] abt_regs [0:CPU_ABT_REGS-1];
    logic [CPU_DATA_W-1:0] und_regs [0:CPU_UND_REGS-1];

    logic [CPU_DATA_W-1:0] regs_wr [0:CPU_GP_REGS-1];
    logic [CPU_DATA_W-1:0] regs_rd [0:CPU_GP_REGS-1];
   
    logic [CPU_INSTR_W-1:0] cpsr;
    logic [CPU_INSTR_W-1:0] fiq_spsr, svc_spsr;
    logic [CPU_INSTR_W-1:0] abt_spsr, und_spsr;
    logic [CPU_INSTR_W-1:0] irq_spsr;

    output op_mode_t op_mode, op_mode_n;
    
    assign rdata_o = regs_rd[raddr_i];
    
    assign wr_pc_o = ( wr_i == 1'b1 ) && ( waddr_i == CPU_GP_REGS-1);
    assign pc_o = wdata_i;
 
    always_ff @(posedge clk_i ) begin
        if ( wr_i == 1'b1 ) begin
            case (op_mode)
                user : begin
                    for ( int i = 0; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end 
                fiq  : begin
                    for ( int i = 0; i < CPU_GP_REGS-CPU_FIQ_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_FIQ_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    fiq_regs[i-(CPU_GP_REGS-CPU_FIQ_REGS-1)][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end                        
                    end
                end 
                irq  : begin 
                    for ( int i = 0; i < CPU_GP_REGS-CPU_IRQ_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_IRQ_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    irq_regs[i-(CPU_GP_REGS-CPU_IRQ_REGS-1)][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end
                svc  : begin 
                    for ( int i = 0; i < CPU_GP_REGS-CPU_SVC_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_SVC_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    svc_regs[i-(CPU_GP_REGS-CPU_SVC_REGS-1)][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end
                abt  : begin end
                    for ( int i = 0; i < CPU_GP_REGS-CPU_ABT_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_ABT_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    abt_regs[i-(CPU_GP_REGS-CPU_ABT_REGS-1)][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end
                sys  : begin
                    for ( int i = 0; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end 
                und  : begin
                    for ( int i = 0; i < CPU_GP_REGS-CPU_ABT_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_UND_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( waddr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    und_regs[i-(CPU_GP_REGS-CPU_UND_REGS-1)][8*(i+1)-1:8*i] <= wdata_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end
            endcase;
        end
    end
    
    always_comb begin
        for ( int i = 0; i < CPU_GP_REGS-1; i=i+1 ) begin
            regs_rd[i] = gp_regs[i];
        end
        case (op_mode_i)
            user : begin
                for ( int i = 0; i < CPU_GP_REGS-1; i=i+1 ) begin
                    regs_rd[i] = gp_regs[i];
                end
            end
            fiq  : begin
                for ( int i = 0; i < CPU_GP_REGS-CPU_FIQ_REGS-1; i=i+1 ) begin
                    regs_rd[i] = gp_regs[i];
                end
                for ( int i = CPU_GP_REGS-CPU_FIQ_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                    regs_rd[i] = fiq_regs[i];
                end
            end
            irq  : begin 
                for ( int i = 0; i < CPU_GP_REGS-CPU_IRQ_REGS-1; i=i+1 ) begin
                    regs_rd[i] = gp_regs[i];
                end
                for ( int i = CPU_GP_REGS-CPU_IRQ_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                    regs_rd[i] = irq_regs[i];
                end
            end
            svc  : begin 
                for ( int i = 0; i < CPU_GP_REGS-CPU_SVC_REGS-1; i=i+1 ) begin
                    regs_rd[i] = gp_regs[i];
                end
                for ( int i = CPU_GP_REGS-CPU_SVC_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                    regs_rd[i] = svc_regs[i];
                end
            end
            abt  : begin end
                for ( int i = 0; i < CPU_GP_REGS-CPU_ABT_REGS-1; i=i+1 ) begin
                    regs_rd[i] = gp_regs[i];
                end
                for ( int i = CPU_GP_REGS-CPU_ABT_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                    regs_rd[i] = abt_regs[i];
                end
            sys  : begin
                for ( int i = 0; i < CPU_GP_REGS-1; i=i+1 ) begin
                    regs_rd[i] = gp_regs[i];
                end
            end
            und  : begin
                for ( int i = 0; i < CPU_GP_REGS-CPU_ABT_REGS-1; i=i+1 ) begin
                    regs_rd[i] = gp_regs[i];
                end
                for ( int i = CPU_GP_REGS-CPU_UND_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                    regs_rd[i] = und_regs[i];
                end
            end
        endcase;
        regs_rd[CPU_GP_REGS-1] = pc_i;
    end

    
    /* CPSR & SPSR */
    always_ff @(posedge clk_i) begin
        if ( u_flags_i == 1'b1 ) begin
            cpsr[CPSR_N_IDX] <= wdata_i[31];
            cpsr[CPSR_Z_IDX] <= ( wdata_i == '0 );
            cpsr[CPSR_V_IDX] <= v_i;
            cpsr[CPSR_C_IDX] <= c_i;
        end
        if ( excp_i == 1'b1 ) begin
            case (op_mode_n)
                fiq  : begin
                    fiq_spsr <= cpsr;
                end
                irq  : begin
                    irq_spsr <= cpsr;
                end
                svc  : begin
                    svc_spsr <= cpsr;
                end
                abt  : begin
                    abt_spsr <= cpsr;
                end
                und  : begin
                    und_spsr <= cpsr;
                end
            endcase;
        end 
        if ( rst_excp_i == 1'b1 ) begin
            case (op_mode)
                fiq  : begin
                    cpsr <= fiq_spsr;
                end
                irq  : begin
                    cpsr <= irq_spsr;
                end
                svc  : begin
                    cpsr <= svc_spsr;
                end
                abt  : begin
                    cpsr <= abt_spsr;
                end
                und  : begin
                    cpsr <= und_spsr;
                end
            endcase;
        end
    end
    
    assign op_mode = op_mode_t'(cpsr[4:0]);

    always_comb begin
        spsr_o = '0;
        case (op_mode_i) 
            fiq  : begin
                spsr_o = fiq_spsr;
            end
            irq  : begin
                spsr_o = irq_spsr;
            end
            svc  : begin
                spsr_o = svc_spsr;
            end
            abt  : begin
                spsr_o = abt_spsr;
            end
            und  : begin
                spsr_o = und_spsr;
            end
        endcase;
    end
endmodule
