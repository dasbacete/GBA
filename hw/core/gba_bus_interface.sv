import cpu_pkg::*;

// TODO: flush buffer if stall and almost full;
module gba_bus_interface ( input logic                     clk_i,
                           input logic                     rst_ni,
                           input logic                     en_i,
                           output logic                    en_o,
                           input logic                     stall_i,
                           input logic                     rst_pl_i, // TBI
                           input logic    [CPU_ADDR_W-1:0] addr_i,
                           output logic                    instr_vld_o,
                           output logic  [CPU_INSTR_W-1:0] instr_o,
                           output logic   [CPU_ADDR_W-1:0] addr_o,
                           gba_bus.master                  sys_bus_m );
    
    typedef enum {
        off,
        reset,
        flush,
        on
    } state_t;

    gba_bus #( .DW( CPU_DATA_W ), .AW( CPU_ADDR_W ) ) sys_bus_i ( .sys_clk ( clk_i ), .sys_rst_n ( rst_ni ) );

    logic [CPU_ADDR_W-1:0] addr_stored;
    logic instr_buffer_almost_full, instr_buffer_full;
    logic instr_buffer_almost_empty, instr_buffer_empty;
    logic do_fetch;
    logic instr_vld, instr_vld_op;
    logic addr_buffer_almost_empty, addr_buffer_empty;
    logic reset_pipe; 
    state_t st, st_n;

    always_ff @( posedge clk_i ) begin
        if ( st != st_n )  begin // it should be independent of bsy_bus
            st <= st_n;
        end
        if ( rst_ni == 1'b0 ) begin
            st <= off;
        end
    end

    always_comb begin
        do_fetch = 1'b0;
        st_n = st;
        case ( st )
           on : do_fetch = 1'b1; 
        endcase
        case ( st )
            off : begin
                if ( en_i == 1'b1 )
                    st_n = on;         
            end
            on : begin
                if ( stall_i == 1'b1 && instr_buffer_almost_full == 1'b1 ) 
                    st_n = flush;
                if ( rst_pl_i == 1'b1 || en_i == 1'b0)
                    st_n = reset; 
            end
            reset : begin
                if ( (addr_buffer_almost_empty == 1'b1 && sys_bus_m.vld == 1'b1) || addr_buffer_empty == 1'b1) 
                    st_n = on; 
                else if ( en_i == 1'b0 )
                    st_n = off;
            end
            flush : begin
                if ( (addr_buffer_almost_empty == 1'b1 && sys_bus_m.vld == 1'b1) || addr_buffer_empty == 1'b1) 
                    st_n = on; 
            end
        endcase
    end

    // CPU side
    assign en_o = do_fetch & ~sys_bus_m.bsy;
    // Request Generation
    assign sys_bus_m.req = do_fetch & ~rst_pl_i; // TODO: flush hangs
    assign sys_bus_m.rw = 1'b0; // always_read
    assign sys_bus_m.addr = addr_i;
    assign sys_bus_m.wdata = 32'h0;
    assign sys_bus_m.be = 4'hF;
    
    ff_fifo #( .DEPTH (          1 ),
               .AME   (          1 ),
               .DW    ( CPU_ADDR_W ) )
    addr_buffer_i ( .clk_i    (                          clk_i ), 
                  .rst_ni     (                         rst_ni ),
                  .pop_i      (                  sys_bus_m.vld ), 
                  .push_i     ( sys_bus_m.req & ~sys_bus_m.bsy ),
                  .am_empty_o (       addr_buffer_almost_empty ),
                  .empty_o    (              addr_buffer_empty ),
                  .d_i        (                 sys_bus_m.addr ),
                  .d_o        (                    addr_stored ) );

    // Counter CPU stalls
    // This fifo needs to pop every clk that CPU is on and ready to fetch an
    // instr. If CPU stalls fifo receives new data. Once CPU starts fetching
    // again, first it needs to empty the fifo -> State control inside this
    // interface. To cut the combinational through the bsy path we might need
    // to add some other control logic.
    ff_fifo #( .DEPTH (                        2 ),
               .DW    ( CPU_INSTR_W + CPU_ADDR_W ),
               .AMF   (                        1 ),
               .AME   (                        1 ),
               .RST   (                        1 ) )
    instr_buffer_i ( .clk_i          (                            clk_i ), 
                     .rst_ni         (                           rst_ni ),
                     .pop_i          (           instr_vld_o & ~stall_i ), 
                     .push_i         (     sys_bus_m.vld && ~reset_pipe ),
                     .flush_i        (                         rst_pl_i ),
                     .full_o         (                instr_buffer_full ),
                     .am_full_o  (       instr_buffer_almost_i_full ),
                     .empty_o        (               instr_buffer_empty ),
                     .am_empty_o (      instr_buffer_almost_i_empty ),
                     .d_i            ( { sys_bus_m.rdata, addr_stored } ),
                     .d_o            (              { instr_o, addr_o } ) );

    assign reset_pipe  = rst_pl_i || ( st == reset);
    assign instr_vld   = sys_bus_m.vld & ~reset_pipe;
    assign instr_vld_o =  instr_vld_op & ~reset_pipe & ~stall_i;
    always_ff @(posedge clk_i) begin
        if ( ( instr_vld_op == 1'b1 || instr_vld == 1'b1 )  && stall_i == 1'b0 ) begin
            instr_vld_op <= instr_vld;
        end
        if ( rst_ni == 1'b0 ) begin
            instr_vld_op <= 1'b0;
        end
    end

endmodule // gba_bus_interaface
