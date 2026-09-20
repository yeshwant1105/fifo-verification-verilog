`timescale 1ns/1ps

module fifo_monitor (
    input wire        clk,

    input wire        dut_rst,
    input wire        dut_wr_en,
    input wire        dut_rd_en,
    input wire [7:0]  dut_din,

    input wire [7:0]  dut_dout,
    input wire        dut_full,
    input wire        dut_empty,

    output reg        mon_rst,
    output reg        mon_wr_en,
    output reg        mon_rd_en,
    output reg [7:0]  mon_din,

    output reg [7:0]  mon_dout,
    output reg        mon_full,
    output reg        mon_empty,

    output reg        mon_valid
);

    initial begin
        mon_rst     = 1'b1;
        mon_wr_en   = 1'b0;
        mon_rd_en   = 1'b0;
        mon_din     = 8'h00;

        mon_dout    = 8'h00;
        mon_full    = 1'b0;
        mon_empty   = 1'b1;

        mon_valid   = 1'b0;
    end


    // =========================================================
    // Monitor every FIFO clock cycle
    // =========================================================

    always @(posedge clk) begin

        // Wait for DUT sequential logic to update.
        #1;

        // Capture DUT inputs
        mon_rst   = dut_rst;
        mon_wr_en = dut_wr_en;
        mon_rd_en = dut_rd_en;
        mon_din   = dut_din;

        // Capture DUT outputs
        mon_dout  = dut_dout;
        mon_full  = dut_full;
        mon_empty = dut_empty;

        // Notify scoreboard
        mon_valid = 1'b1;

        #1;

        mon_valid = 1'b0;

    end

endmodule