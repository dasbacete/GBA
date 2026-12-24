import cpu_pkg::*;

// Flush must only happens if instruction buffer is almost full
module ifetch ( input logic                   clk_i,
                input logic                   rst_ni,
                input logic                   ifetch_en_i,
                input logic                   stall_i,
                input logic                   set_pc_i, 
                output logic                  do_fetch_o,
                input logic  [CPU_ADDR_W-1:0] pc_i,
                output logic [CPU_ADDR_W-1:0] pc_o,
                output logic                  instr_vld_o,
                output logic [CPU_DATA_W-1:0] instr_o,
                gba_bus.master                sys_bus_m  );


    gba_bus_interface bus_interface_i ( 
        .clk_i       (       clk_i ),
        .rst_ni      (      rst_ni ),
        .en_i        ( ifetch_en_i ),
        .en_o        (  do_fetch_o ),
        .stall_i     (     stall_i ),
        .rst_pl_i    (    set_pc_i ),
        .addr_i      (        pc_i ),
        .instr_vld_o ( instr_vld_o ),
        .instr_o     (     instr_o ),
        .addr_o      (        pc_o ),
        .sys_bus_m   (   sys_bus_m ) );

endmodule // ifetch
