module ff_fifo #( parameter int DEPTH = 1,
                  parameter int DW = 32,
                  parameter int AMF = 0,
                  parameter int AME = 0,
                  parameter int RST = 0,
                  localparam int FIFO_SIZE = (2**DEPTH) )
                ( input logic  clk_i, rst_ni,
                  input logic  pop_i, push_i,
                  input logic  flush_i,
                  output logic full_o, empty_o,
                  output logic am_full_o, am_empty_o,
                  output logic [DW-1:0] regs_o [0:FIFO_SIZE-1],
                  input logic [DW-1:0] d_i,
                  output logic [DW-1:0] d_o );


    logic f_o_e;
    logic [DEPTH:0] am_cnt;
    logic [DEPTH:0] rptr, wptr;

    assign am_cnt = wptr - rptr;
    assign am_empty_o = (am_cnt <= AME);             // AME or fewer entries stored
    assign am_full_o  = (am_cnt >= FIFO_SIZE - AMF); // AMF or fewer free slots left

    assign f_o_e = (rptr[DEPTH-1:0] == wptr[DEPTH-1:0]);
    assign full_o  = f_o_e && (rptr[DEPTH] != wptr[DEPTH]);
    assign empty_o = f_o_e && (rptr[DEPTH] == wptr[DEPTH]);

    always_ff @( posedge clk_i ) begin
        if ( push_i == 1'b1 ) begin
            wptr <= wptr + 1;
            regs_o[wptr[DEPTH-1:0]] <= d_i;
        end
        if ( pop_i == 1'b1 ) begin
            rptr <= rptr + 1;
        end 
        if ( flush_i == 1'b1 ) begin
            rptr <= '0;
            wptr <= '0;
        end
        if ( rst_ni == 1'b0 ) begin
            rptr <= '0;
            wptr <= '0;
            if ( RST == 1 ) begin
                for ( int i = 0; i < FIFO_SIZE; i=i+1 )
                    regs_o[i] <= '0;
            end
        end
    end

    assign d_o = regs_o[rptr[DEPTH-1:0]];

    // MONITOR
    // Fail if writing while FIFO is full
    asserr_no_write__when_full: assert property (
        @(posedge clk_i) disable iff (!rst_ni)
        !( (push_i == 1'b1) && (full_o == 1'b1) && (pop_i == 1'b0) )
    ) else $error (
        "FIFO FULL violation: push=%b full=%b rst_n=%b",
            $sampled(push_i),
            $sampled(full_o),
            $sampled(rst_ni)
    );
    
    // Fail if reading while FIFO is empty
    assert_no_read_when_empty: assert property (
        @(posedge clk_i) disable iff (!rst_ni)
        !( (pop_i === 1'b1) && (empty_o === 1'b1) )
    ) else $error (
        "FIFO EMPTY violation: pop=%b empty=%b rst_n=%b",
            $sampled(pop_i),
            $sampled(empty_o),
            $sampled(rst_ni)
    );

endmodule // ff_fifo
