`timescale 1ns/1ps

module fifo_generator (
    input wire       clk,

    output reg       rst,
    output reg       wr_en,
    output reg       rd_en,
    output reg [7:0] din,
    output reg       valid,
    output reg       done
);

    integer i;

    initial begin

        rst   = 1'b1;
        wr_en = 1'b0;
        rd_en = 1'b0;
        din   = 8'h00;
        valid = 1'b0;
        done  = 1'b0;

        // Hold reset for three clock cycles.
        repeat (3)
            @(posedge clk);

        rst = 1'b0;

        // Generate 100 transactions.
        for (i = 0; i < 100; i = i + 1) begin

            @(negedge clk);

            wr_en = $random % 2;
            rd_en = $random % 2;
            din   = $random;

            valid = 1'b1;

            @(negedge clk);

            valid = 1'b0;

        end

        wr_en = 1'b0;
        rd_en = 1'b0;
        din   = 8'h00;
        valid = 1'b0;

        done = 1'b1;

    end

endmodule