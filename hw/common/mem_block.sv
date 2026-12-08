module mem_block #( parameter int WORDS = 1024,
                    parameter int    DW = 32,
                    parameter int   DEL = 1,
                    localparam int   BW = DW/8,
                    localparam int   AW = $clog2(WORDS) )
                  ( input logic           clk_i,
                    input logic           en_i, we_i,
                    input logic  [BW-1:0] be_i,
                    input logic  [AW-1:0] addr_i,
                    input logic  [DW-1:0] data_i
                    output logic [DW-1:0] data_o );
 
    logic [7:0] mem [0:WORDS-1][BW-1:0];
    logic [BW-1:0][7:0] word;
    logic [7:0] del [0:DEL][BW-1:0];

    assign word = data_i;

    always @(*) begin
        if ( en_i == 1'b1 && we_i == 1'b1 ) begin
            for (int i = 0; i < BW; i = i + 1) begin
                if ( be_i[i] == 1'b1 ) begin
                    mem[addr_i][i] = word[i];
                end
            end
        end
    end

    assign del[0] = en_i ? mem[addr_i] : 'hx;

    always_ff @( posedge clk_i )
        for (int i = 0; i < DEL; i = i + 1) 
            del[i+1] <= del[i];

    assign data_o = {del[DEL][3], del[DEL][2], del[DEL][1], del[DEL][0]};

endmodule // mem_block
