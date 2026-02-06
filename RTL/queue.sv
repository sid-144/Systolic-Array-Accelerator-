`timescale 1ns / 1ps

module sync_fifo #(
    parameter DEPTH  = 4,
    parameter DWIDTH = 32
)(
    input                   rst,
    input                   clk,
    input                   wr_en,
    input                   rd_en,
    input  [DWIDTH-1:0]     din,
    output reg [DWIDTH-1:0] dout,
    output                  empty,
    output                  full
);

    localparam AW = $clog2(DEPTH);

    reg [AW:0] wptr, rptr;
    reg [DWIDTH-1:0] fifo [0:DEPTH-1];

    // Status flags
    assign empty = (wptr == rptr);
    assign full  = (wptr[AW] != rptr[AW]) &&
                   (wptr[AW-1:0] == rptr[AW-1:0]);

    // ------------------------
    // WRITE LOGIC
    // ------------------------
    always_ff @(posedge clk) begin
        if (rst) begin
            wptr <= '0;
        end
        else if (wr_en && !full) begin
            fifo[wptr[AW-1:0]] <= din;
            wptr <= wptr + 1'b1;
        end
    end

    // ------------------------
    // READ LOGIC (FIXED)
    // ------------------------
    always_ff @(posedge clk) begin
        if (rst) begin
            rptr <= '0;
            dout <= '0;
        end
        else if (rd_en && !empty) begin
            dout <= fifo[rptr[AW-1:0]];  // valid after this clock
            rptr <= rptr + 1'b1;
        end
        // else: HOLD dout (DO NOT CLEAR)
    end

endmodule
