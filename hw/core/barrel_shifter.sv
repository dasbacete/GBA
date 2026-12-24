import cpu_pkg::*;

module barrel_shifter ( input logic                         c_i,
                        input logic                         rrx_i,
                        input shift_type_t                  shift_type,
                        input logic                   [7:0] key_i,
                        input logic        [CPU_DATA_W-1:0] data_i,
                        output logic       [CPU_DATA_W-1:0] data_o,
                        output logic                        c_o
                );
        

    logic [CPU_DATA_W:0] left, right_lo, right_hi, s_right;
    logic [7:0] key;

    assign key = shift_type == ror ? {3'b000, key_i[4:0]} : key_i;

    assign left     = {1'b0, data_i} << key_i;
    assign right_lo = {data_i, 1'b0} >> key;
    assign right_hi = {1'b0, data_i} << (CPU_DATA_W-key);
    assign s_right  = signed'({data_i, 1'b0}) >>> key_i;

    always_comb begin
        data_o = left[31:0];
        c_o = c_i;
        case ( shift_type )
            lsl: begin
                data_o = left[31:0];
                c_o = left[32];
            end
            lsr: begin
                data_o = right_lo[32:1];
                c_o = right_lo[0];
            end
            asr : begin
                data_o = s_right[32:1];
                c_o = s_right[0];
            end 
            ror : begin
                data_o = right_hi[31:0] | right_lo[32:1];
                c_o = data_o[31];
            end 
        endcase
        if ( key_i == 0 ) begin
            c_o = c_i;
        end
        if ( rrx_i == 1'b1 && key_i == '0 && shift_type == ror) begin
            data_o = {c_i, data_i[31:1]};
            c_o = data_i[0];
        end
    end

endmodule // barrel_shifter
