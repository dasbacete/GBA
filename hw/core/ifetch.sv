import cpu_pkg::*;

// Flush must only happens if instruction buffer is almost full
module ifetch ( input logic                   clk_i,
                input logic                   rst_ni,
                input ctrl_t                  ctrl_i,
                input logic                   set_pc_i,
                input logic  [CPU_ADDR_W-1:0] pc_i,
                output logic                  instr_vld_o,
                output logic [CPU_DATA_W-1:0] instr_o,
                output logic [CPU_ADDR_W-1:0] pc_o,
                gba_bus.master                sys_bus_m  );

    logic [CPU_ADDR_W-1:0] pf_PC, PC;   
    logic [CPU_DATA_W-1:0] instr;
    logic instr_vld, ifetch_en;
    logic bus_bsy;
    logic do_fetch, en_bus_iface;

    assign en_bus_iface = ifetch_en & ~ctrl_i.cpu_bsy;
    
    /* We need to flush the pipeline before
     * we start fetching again, and delay the
     * PC for the GP_registers */
    always_ff @( posedge clk_i ) begin 
        if ( do_fetch == 1'b1 && bus_bsy == 1'b0 ) begin
            if ( ctrl_i.isa_mode == 1'b1 ) begin
                pf_PC <= pf_PC + 'd2;
            end else begin
                pf_PC <= pf_PC + 'd4;
            end 
        end
        if ( set_pc_i == 1'b1 ) begin
            pf_PC <= pc_i;
        end
        if ( ctrl_i.cpu_start == 1'b1 ) begin
            ifetch_en <= 1'b1;
        end
        if ( ctrl_i.cpu_end == 1'b1 ) begin
            ifetch_en <= 1'b0;
        end
        if ( rst_ni == 1'b0 ) begin
            pf_PC <= '0;
            ifetch_en <= '0;
        end
    end

    gba_bus_interface bus_interface_i ( 
        .clk_i       (       clk_i ),
        .rst_ni      (      rst_ni ),
        .en_i        (en_bus_iface ),
        .en_o        (    do_fetch ),
        .flush_i     (    set_pc_i ),
        .bsy_o       (     bus_bsy ),
        .addr_i      (       pf_PC ),
        .instr_vld_o ( instr_vld_o ),
        .instr_o     (     instr_o ),
        .addr_o      (        pc_o ),
        .sys_bus_m   (   sys_bus_m ) );

endmodule // ifetch
