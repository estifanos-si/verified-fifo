//An abstract queue and the properties that assert correctness of the FIFO.
module fifo_spec (
    input clk, reset, in_ready, in_valid, out_valid, out_ready,
    input [7:0] in_data, out_data
);
    reg [7:0] fst_byte, snd_byte;
    reg [1:0] spec_count;
    reg reseted = 1'b0;

    assign push = in_ready && in_valid;
    assign pop  = out_ready && out_valid;


    always @(posedge clk) begin
        if (reset) begin
            spec_count <= 0;
            reseted <= 1;
        end
        else begin
             case ({push, pop})
                2'b10: begin
                    if( spec_count == 0)
                        fst_byte <= in_data;
                    else if (spec_count == 1)
                        snd_byte <= in_data;
                    spec_count <= spec_count + 1'b1; 
                end 

                2'b01: begin
                    if (spec_count == 2) begin
                        fst_byte <= snd_byte;
                    end

                    spec_count <= spec_count - 1'b1; 
                end
                2'b11: begin
                    fst_byte <= in_data;
                end
                default: ;
            endcase
        end

        if (reseted) begin
            spec_size_is_legal: assert(spec_count <= 2);
            output_availability: assert( out_valid == (!reset && spec_count !=0));
            input_acceptance: assert( in_ready == (!reset && spec_count < 2));

            if (spec_count > 0) begin
                oldest_first: assert (  out_data == fst_byte);
            end
        end
    end
endmodule