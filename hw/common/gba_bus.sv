interface gba_bus #( parameter int DW = 32,
                     parameter int AW = 32 ) 
                   ( input logic sys_clk,
                     input logic sys_rst_n );

    logic req, rw, bsy;
    logic vld;
    logic [AW-1:0] addr;
    logic [DW-1:0] rdata, wdata;
    logic [DW/8-1:0] be;
    logic mclk, mrst;

    modport master (
        output mclk, mrst;
        output req, wdata, rw, addr, be;
        input bsy, vld, rdata;
    );

    modport slave (
        output mclk, mrst;
        input req, wdata, rw, addr, be;
        output bsy, vld, rdata;
    );

endinterface; // gba_bus
