module tb_ifetch #(  parameter int CLK_T = 10 );

    localparam int MWORDS = 1024;
    localparam int DW = 32;
    localparam int AW = $clog2(MWORDS);

    logic clk, rst;
    logic instr_vld, set_pc;
    logic [DW-1:0] instr;
    logic [AW-1:0] PC, re_pc;
    ctrl_t ctrl;

    gba_bus #( .DW( DW ), .AW( AW ) ) mbus ( .sys_clk ( clk ), .sys_rst_n ( rst ) );

    logic m_req, m_rw, m_bsy;
    logic [DW/8-1:0] m_be;
    logic [AW-1:0] m_addr;
    logic [DW-1:0] m_rdata, m_wdata;

    // Clock Generation
    localparam time CLK_HI = (CLK_T/2);
    localparam time CLK_LO = (CLK_T/2);

    initial begin
    clk <= '0;
        forever begin
            #CLK_LO;
            clk <= '1;
            #CLK_HI;
            clk <= '0;
        end
    end
   
    // Reset Generation
    localparam time RST_LO = (5*CLK_HI);

    initial begin
        rst <= '0;
        #RST_LO;
        rst <= '1;
    end

    // Load binary code
    initial begin
        automatic string firmware;
        if ($value$plusargs("firmware=%s", firmware)) begin
          $display("[TESTBENCH]: loading firmware %0s", firmware);
        end else begin
          $display("[TESTBENCH]: no firmware specified");
        end
        $readmemh(firmware, sim_mem.mem);
    end
    /* Bus response */ 
    mem_block #( .WORDS ( MWORDS ),
                 .DW    (     DW ) )
              sim_mem ( .clk_i  (             clk ),
                        .en_i   (  m_req & ~m_bsy ),
                        .we_i   (            m_rw ),
                        .be_i   (            m_be ),
                        .addr_i (  m_addr[AW-1:2] ),
                        .data_i (         m_wdata ),
                        .data_o (         m_rdata ) );

    assign m_req = mbus.req;
    assign m_rw = mbus.rw;
    assign m_be = mbus.be;
    assign m_addr = mbus.addr;
    assign m_wdata = mbus.wdata;
    assign mbus.rdata = m_rdata;
    assign mbus.bsy = m_bsy;

    assign re_pc = 'h10;
    always_ff @( posedge clk ) mbus.vld <= mbus.req & ~mbus.rw & ~m_bsy;

    /* DUT */
    ifetch DuT ( .clk_i         (       clk ),
                 .rst_ni        (       rst ),
                 .ctrl_i        (      ctrl ),
                 .set_pc_i      (    set_pc ),
                 .pc_i          (     re_pc ),
                 .instr_vld_o   ( instr_vld ),
                 .instr_o       (     instr ),
                 .pc_o          (        PC ),   
                 .sys_bus_m     (      mbus ) );

    /* Control */
    initial begin : ctrl_block
    $display( "[TESTBENCH]: CLK_T = %d ns\n", CLK_T);
    $display( "[TESTBENCH]: RST_LO = %d ns\n", RST_LO);
    $display( "[TESTBENCH]: DW = %d ns\n", DW);
    $display( "[TESTBENCH]: AW = %d ns\n", AW);

    // time-0 initialisation: blocking is fine here
    m_bsy          = 1'b0;
    ctrl.cpu_start = 1'b0;
    ctrl.cpu_bsy   = 1'b0;
    set_pc         = 1'b0;

    @(posedge rst);

    // cpu_start pulse on the falling edge (already race-free)
    @(negedge clk);
    ctrl.cpu_start = 1'b1;
    @(negedge clk);
    ctrl.cpu_start = 1'b0;

    // ~100 ns, counted in cycles, then cpu_bsy for 3 cycles
    repeat (100 / CLK_T) @(posedge clk);
    ctrl.cpu_bsy <= 1'b1;
    repeat (3) @(posedge clk);
    ctrl.cpu_bsy <= 1'b0;

    // ~200 ns later, m_bsy for 3 cycles: no #201ns / #1ns tricks
    repeat (200 / CLK_T) @(posedge clk);
    m_bsy <= 1'b1;
    repeat (3) @(posedge clk);
    m_bsy <= 1'b0;

    repeat (40 / CLK_T) @(posedge clk);
    set_pc <= 1'b1;
    @(posedge clk);
    set_pc <= 1'b0;
    #1000ns;
    $finish();
end

`ifdef VCD
    initial begin
        $dumpfile("./waveform.vcd");
        $dumpvars(0, tb);
    end
`endif

endmodule // tb_if
