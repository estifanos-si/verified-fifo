// Top-level input ports can take arbitrary values at each sampled clock edge.
// Require reset on the first edge. Later resets are allowed.
reg past_valid = 0;
always @(posedge clk) begin
    past_valid <= 1;
    if (!past_valid)
        assume(reset);

    if (past_valid && $past(reset) && !reset) begin
        empty_after_reset: assert(!out_valid);
        space_after_reset: assert(in_ready);
    end



    if (past_valid && !reset) begin
        blocked_offer: cover(in_valid && !in_ready && out_valid && !out_ready);
        simultaneous_transfers: cover(push && pop);
    end
end

//instantiate abstract queue for verification
fifo_spec u_spec (
    .clk(clk),             .reset(reset),
    .in_valid(in_valid),   .in_ready(in_ready),   .in_data(in_data),
    .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data)
);