
import cpu_pkg::*;

module ifetch ( input logic                   clk_i,
                input logic                   rst_ni,
                input ctrl_t                  ctrl_i,
                output logic                  instr_vld_o,
                output logic [CPU_DATA_W-1:0] instr_o,
                gba_bus.master                sys_bus_m  );

    logic [CPU_ADDR_W-1:0] pf_PC, PC;   
    logic [CPU_DATA_W-1:0] instr;
    logic instr_vld;
    logic do_fetch;

    assign do_fetch = ctrl_i.cpu_en & ~ctrl_i.cpu_bsy;

    always_ff @( posedge clk_i ) begin
       if ( do_fetch == 1'b1 ) begin
           if ( ctrl_i.isa_mode == 1'b1 ) begin
               pf_PC <= pf_PC + 'd2;
           end else begin
               pf_PC <= pf_PC + 'd4;
           end 
       end
       if ( rst_ni == 1'b0 ) begin
           pf_PC <= '0;
       end
    end

    gba_bus_interface bus_interface_i ( 
        .clk_i       (     clk_i ),
        .rst_ni      (    rst_ni ),
        .en_i        (  do_fetch ),
        .addr_i      (     pf_PC ),
        .instr_vld_o ( instr_vld ),
        .instr_o     (     instr ),
        .sys_bus_m   ( sys_bus_m ) );

    always_ff @( posedge clk_i ) begin
        if ( ( instr_vld_o == 1'b1 || instr_vld == 1'b1 ) && ctrl_i.cpu_bsy == 1'b0 ) begin
            instr_vld_o <= instr_vld;
        end
        if ( instr_vld == 1'b1 && ctrl_i.cpu_bsy == 1'b0 ) begin
            instr_o <= instr;
        end
        if ( rst_ni == 1'b0 ) begin
            instr_vld_o <= 1'b0;
        end
    end

endmodule // ifetch
