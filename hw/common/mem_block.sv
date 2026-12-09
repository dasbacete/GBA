module mem_block #( parameter int WORDS = 1024,
                    parameter int    DW = 32,
                    parameter int   DEL = 1,
                    localparam int   BW = DW/8,
                    localparam int   AW = $clog2(WORDS) )
                  ( input logic           clk_i,
                    input logic           en_i, we_i,
                    input logic  [BW-1:0] be_i,
                    input logic  [AW-1:0] addr_i,
                    input logic  [DW-1:0] data_i,
                    output logic [DW-1:0] data_o );
 
    logic [7:0] mem [0:WORDS-1][BW-1:0];
    logic [DW-1:0] del [0:DEL];
    logic [7:0] word_i[BW-1:0];
    logic [7:0] word_o[BW-1:0];

    assign word_i[0] = data_i[7:0];
    assign word_i[1] = data_i[15:8];
    assign word_i[2] = data_i[23:16];
    assign word_i[3] = data_i[31:24];

    always @(*) begin
        if ( en_i == 1'b1 && we_i == 1'b1 ) begin
            for (int i = 0; i < BW; i = i + 1) begin
                if ( be_i[i] == 1'b1 ) begin
                    mem[addr_i][i] = word_i[i];
                end
            end
        end
    end

    assign word_o[0] = en_i ? mem[addr_i][0] : 8'hx;
    assign word_o[1] = en_i ? mem[addr_i][1] : 8'hx;
    assign word_o[2] = en_i ? mem[addr_i][2] : 8'hx;
    assign word_o[3] = en_i ? mem[addr_i][3] : 8'hx;

    assign del[0] = {word_o[3], word_o[2], word_o[1], word_o[0]};

    always_ff @( posedge clk_i )
        for (int i = 0; i < DEL; i = i + 1) 
            del[i+1] <= del[i];

    assign data_o = del[DEL];

endmodule // mem_block
