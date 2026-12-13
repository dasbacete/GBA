import cpu_pkg::*;

module GB_regs ( input logic                    clk_i, rst_ni,
                 input logic                    rw_i,
                 input op_mode_t                op_mode_i, 
                 input logic   [CPU_ADDR_W-1:0] pc_i,
                 input logic  [CPU_REGS_L2-1:0] addr_i,
                 input logic [CPU_DATA_W/8-1:0] be_i,
                 input logic   [CPU_DATA_W-1:0] data_i,
                 output logic                   wr_pc_o,
                 output logic  [CPU_ADDR_W-1:0] pc_o,
                 output logic  [CPU_DATA_W-1:0] data_o );

    logic [CPU_DATA_W-1:0]  gp_regs [0:CPU_GP_REGS-2];
    logic [CPU_DATA_W-1:0] fiq_regs [0:CPU_FIQ_REGS-1];
    logic [CPU_DATA_W-1:0] svc_regs [0:CPU_SVC_REGS-1];
    logic [CPU_DATA_W-1:0] abt_regs [0:CPU_ABT_REGS-1];
    logic [CPU_DATA_W-1:0] und_regs [0:CPU_UND_REGS-1];

    logic [CPU_DATA_W-1:0] regs_wr [0:CPU_GP_REGS-1];
    logic [CPU_DATA_W-1:0] regs_rd [0:CPU_GP_REGS-1];
   
    assign data_o = regs_rd[addr_i];
    
    assign wr_pc_o = ( rw_i == 1'b1 ) && ( addr_i == CPU_GP_REGS-1);
    assign pc_o = data_i;
 
    always_ff @(posedge clk_i ) begin
        if ( rw_i == 1'b1 ) begin
            case (op_mode_i)
                user : begin
                    for ( int i = 0; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end 
                fiq  : begin
                    for ( int i = 0; i < CPU_GP_REGS-CPU_FIQ_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_FIQ_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    fiq_regs[i-(CPU_GP_REGS-CPU_FIQ_REGS-1)][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end                        
                    end
                end 
                irq  : begin 
                    for ( int i = 0; i < CPU_GP_REGS-CPU_IRQ_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_IRQ_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    irq_regs[i-(CPU_GP_REGS-CPU_IRQ_REGS-1)][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end
                svc  : begin 
                    for ( int i = 0; i < CPU_GP_REGS-CPU_SVC_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_SVC_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    svc_regs[i-(CPU_GP_REGS-CPU_SVC_REGS-1)][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end
                abt  : begin end
                    for ( int i = 0; i < CPU_GP_REGS-CPU_ABT_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_ABT_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    abt_regs[i-(CPU_GP_REGS-CPU_ABT_REGS-1)][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end
                sys  : begin
                    for ( int i = 0; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                end 
                und  : begin
                    for ( int i = 0; i < CPU_GP_REGS-CPU_ABT_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    gp_regs[i][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
                                end
                            end
                        end
                    end
                    for ( int i = CPU_GP_REGS-CPU_UND_REGS-1; i < CPU_GP_REGS-1; i=i+1 ) begin
                        if ( addr_i == i ) begin
                            for ( int i = 0; i < GPU_DATA_W/8; i=i+1 ) begin
                                if (be_i[i] == 1'b1 ) begin
                                    und_regs[i-(CPU_GP_REGS-CPU_UND_REGS-1)][8*(i+1)-1:8*i] <= data_i[8*(i+1)-1:8*i];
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
endmodule
