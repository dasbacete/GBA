module ff_fifo #( parameter int DEPTH = 1,
                  parameter int DW = 32 )
                ( input logic clk_i, rst_ni,
                  input logic pop_i, push_i,
                  output logic full_o, empty_o,
                  input logic [DW-1:0] d_i,
                  output logic [DW-1:0] d_o );

    localparam int FIFO_SIZE = (2**DEPTH);

    logic f_o_e;
    logic [DEPTH:0] rptr, wptr;
    logic [DW-1:0] regs [0:FIFO_SIZE-1];

    assign f_o_e = (rptr[DEPTH-1:0] == wptr[DEPTH-1:0]);
    assign full_o = f_o_e && (rptr[DEPTH-1] != wptr[DEPTH-1]);
    assign empty_o = f_o_e && (rptr[DEPTH-1] == wptr[DEPTH-1]);

    always_ff @( posedge clk_i ) begin
        if ( push_i == 1'b1 &&( full_o == 1'b0 || pop_i == 1'b1 ) ) begin
            wptr <= wptr + 1;
            regs[wptr[DEPTH-1:0]] <= d_i;
        end
        if ( pop_i == 1'b1 && ( empty_o == 1'b0 || push_i == 1'b1 ) ) begin
            rptr <= rptr + 1;
        end 
        if ( rst_ni == 1'b0 ) begin
            rptr <= '0;
            wptr <= '0;
        end
    end

    assign d_o = regs[rptr[DEPTH-1:0]];

    // MONITOR
    // Fail if writing while FIFO is full
    property p_no_write_when_full;
      @(posedge clk_i) disable iff (!rst_ni)
        !(push_i && full_o);
    endproperty
    
    assert_no_write_when_full: assert property (p_no_write_when_full)
      else $error("FIFO write attempted while FULL");
    
    // Fail if reading while FIFO is empty
    property p_no_read_when_empty;
      @(posedge clk_i) disable iff (!rst_ni)
        !(pop_i && empty_o);
    endproperty
    
    assert_no_read_when_empty: assert property (p_no_read_when_empty)
      else $error("FIFO read attempted while EMPTY");

endmodule // ff_fifo
