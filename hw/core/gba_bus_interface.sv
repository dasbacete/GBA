import cpu_pkg::*;

module gba_bus_interface ( input logic                     clk_i,
                           input logic                     rst_ni,
                           input logic                     en_i,
                           output logic                    en_o,
                           input logic                     flush_i, // TBI
                           output logic                    bsy_o,
                           input logic    [CPU_ADDR_W-1:0] addr_i,
                           output logic                    instr_vld_o,
                           output logic  [CPU_INSTR_W-1:0] instr_o,
                           output logic   [CPU_ADDR_W-1:0] addr_o,
                           gba_bus.master                  sys_bus_m );
    
    typedef enum {
        off,
        boot,
        flush,
        erase,
        on
    } state_t;

    gba_bus #( .DW( CPU_DATA_W ), .AW( CPU_ADDR_W ) ) sys_bus_i ( .sys_clk ( clk_i ), .sys_rst_n ( rst_ni ) );

    logic bus_bsy, buffer_almost_empty, buffer_empty, PC_buffer_almost_empty, PC_buffer_empty;
    logic [CPU_ADDR_W-1:0] PC_stored ;
    logic do_fetch, do_read, try_read;
    state_t st, st_n;

    assign do_read = try_read & ~buffer_empty & en_i; // en_i transforms do_read from moore to mealy
    assign instr_vld_o = do_read;
    assign en_o = do_fetch;

    always_ff @( posedge clk_i ) begin
        if ( st != st_n )  begin // it should be independent of bsy_bus
            st <= st_n;
        end
        if ( rst_ni == 1'b0 ) begin
            st <= off;
        end
    end

    always_comb begin
        st_n = st;
        do_fetch = 1'b0;
        try_read = 1'b0;
        case ( st )
            boot : begin
                do_fetch = 1'b1;
            end
            flush : begin
                try_read = 1'b1;
            end
            on : begin
                try_read = 1'b1;
                do_fetch = 1'b1;
            end
        endcase
        case ( st )
            off : begin
                if ( en_i == 1'b1 ) begin
                    if ( buffer_empty == 1'b1 ) begin
                        st_n = boot;
                    end else begin
                        st_n = flush;
                    end
                end
            end
            flush : begin // flush and boot could overlap for better performance
                if ( en_i == 1'b0 ) begin
                    st_n = off;
                end else begin
                    if ( buffer_almost_empty == 1'b1 ) begin
                        st_n = boot;
                    end
                end
            end
            boot : begin
                if ( en_i == 1'b0 ) begin
                    st_n = off;
                end else begin
                    if ( sys_bus_m.vld == 1'b1 ) begin
                        st_n = on;
                    end
                end
            end
            erase : begin // erase and boot could overlap for better performance
                if ( ( PC_buffer_almost_empty == 1'b1 && sys_bus_m.vld == 1'b1) || PC_buffer_empty == 1'b1 ) begin
                    st_n = boot;
                end
            end
            on : begin 
                if ( flush_i == 1'b1 ) begin
                    st_n = erase;
                end
                if ( en_i == 1'b0 ) begin
                    st_n = off;
                end
            end
        endcase
    end

    // Request Generation
    assign sys_bus_m.req = do_fetch & ~flush_i; // TODO: flush hangs
    assign sys_bus_m.rw = 1'b0; // always_read
    assign sys_bus_m.addr = addr_i;
    assign sys_bus_m.wdata = 32'h0;
    assign sys_bus_m.be = 4'hF;
    
    assign bus_bsy = sys_bus_m.bsy;
    assign bsy_o = bus_bsy;

    ff_fifo #( .DEPTH (          1 ),
               .AME   (          1 ),
               .DW    ( CPU_ADDR_W ) )
    PC_buffer_i ( .clk_i      (                    clk_i ), 
                  .rst_ni     (                   rst_ni ),
                  .pop_i      (            sys_bus_m.vld ), 
                  .push_i     ( sys_bus_m.req & ~bus_bsy ),
                  .am_empty_o (   PC_buffer_almost_empty ),
                  .empty_o    (   PC_buffer_empty ),
                  .d_i        (           sys_bus_m.addr ),
                  .d_o        (                PC_stored ) );

    // Counter CPU stalls
    // This fifo needs to pop every clk that CPU is on and ready to fetch an
    // instr. If CPU stalls fifo receives new data. Once CPU starts fetching
    // again, first it needs to empty the fifo -> State control inside this
    // interface. To cut the combinational through the bsy path we might need
    // to add some other control logic.
    ff_fifo #( .DEPTH (           2 ),
               .DW    ( CPU_INSTR_W + CPU_ADDR_W ),
               .AME   (           1 ) )
    instr_buffer_i ( .clk_i      (                          clk_i ), 
                     .rst_ni     (                         rst_ni ),
                     .pop_i      (                        do_read ), 
                     .push_i     (                  sys_bus_m.vld ),
                     .flush_i    (                        flush_i ),
                     .empty_o    (                   buffer_empty ),
                     .am_empty_o (            buffer_almost_empty ), 
                     .d_i        ( { sys_bus_m.rdata, PC_stored } ),
                     .d_o        (            { instr_o, addr_o } ) );


endmodule // gba_bus_interaface
