// A two-entry, one-clock FIFO with one deliberate functional error.
module fifo (
    input wire in_valid, out_ready,  clk, reset, 
    input wire [7:0] in_data,
    output wire in_ready, out_valid,
    output wire [7:0] out_data
);
    reg [7:0] data[1:0];
    reg [1:0] count;
    reg [1:0] wr_addr,rd_addr;

    assign out_data = data[rd_addr];
    assign in_ready = !reset && count < 2;
    assign out_valid = !reset && count != 0;
    
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;


    always @(posedge clk) begin
        if (reset) begin
            count <= 0;
            wr_addr <= 0;
            rd_addr <= 0;
        end
        else begin
            if (in_valid)
                data[wr_addr] <= in_data;
            if (push)
                wr_addr <= !wr_addr;
            if (pop) begin
                rd_addr <= !rd_addr;
            end
            case ({push, pop})
                2'b10: count <= count + 1'b1; 
                2'b01: count <= count - 1'b1; 
                default: ;
            endcase 
        end
    end

`ifdef FORMAL
    `include "formal.svh"
`endif
endmodule
