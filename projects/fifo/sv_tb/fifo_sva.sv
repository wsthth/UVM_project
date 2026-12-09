// Optional Day 7 extension. Not yet compiled/run in the learner's VCS VM.
// Bound to the original FIFO; does not change its RTL or baseline testbench.
module fifo_sva_checker (
    input logic clk, rst_n,
    input logic wr_en, rd_en, full, empty,
    input logic [1:0] wr_ptr, rd_ptr,
    input logic [2:0] count,
    input logic [7:0] dout
);
    a_count_range: assert property (
        @(posedge clk) disable iff (!rst_n)
        (!$isunknown(count) && count <= 3'd4)
    ) else $fatal(1, "SVA: count out of range");

    a_full_flag: assert property (
        @(posedge clk) disable iff (!rst_n)
        (full === (count == 3'd4))
    ) else $fatal(1, "SVA: full flag mismatch");

    a_empty_flag: assert property (
        @(posedge clk) disable iff (!rst_n)
        (empty === (count == 3'd0))
    ) else $fatal(1, "SVA: empty flag mismatch");

    a_full_blocks_write: assert property (
        @(posedge clk) disable iff (!rst_n)
        (count == 3'd4 && wr_en) |=> $stable(wr_ptr)
    ) else $fatal(1, "SVA: write pointer changed while full");

    a_empty_blocks_read: assert property (
        @(posedge clk) disable iff (!rst_n)
        (count == 3'd0 && rd_en) |=> $stable(rd_ptr)
    ) else $fatal(1, "SVA: read pointer changed while empty");

    a_simultaneous_count: assert property (
        @(posedge clk) disable iff (!rst_n)
        (count > 3'd0 && count < 3'd4 && wr_en && rd_en)
        |=> $stable(count)
    ) else $fatal(1, "SVA: simultaneous read/write changed count");

    a_dout_hold: assert property (
        @(posedge clk) disable iff (!rst_n)
        ((!rd_en) || count == 3'd0) |=> $stable(dout)
    ) else $fatal(1, "SVA: dout changed without accepted read");
endmodule

bind fifo_dut fifo_sva_checker u_fifo_sva_checker (
    .clk(bus.clk), .rst_n(bus.rst_n),
    .wr_en(bus.wr_en), .rd_en(bus.rd_en),
    .full(bus.full), .empty(bus.empty),
    .wr_ptr(wr_ptr), .rd_ptr(rd_ptr),
    .count(count), .dout(bus.dout)
);
