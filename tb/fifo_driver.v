`timescale 1ns/1ps

module fifo_driver (
    input wire       clk,

    input wire       gen_rst,
    input wire       gen_wr_en,
    input wire       gen_rd_en,
    input wire [7:0] gen_din,
    input wire       gen_valid,

    output reg       dut_rst,
    output reg       dut_wr_en,
    output reg       dut_rd_en,
    output reg [7:0] dut_din,

    output reg       drive_valid
);

    initial begin
        dut_rst     = 1'b1;
        dut_wr_en   = 1'b0;
        dut_rd_en   = 1'b0;
        dut_din     = 8'h00;
        drive_valid = 1'b0;
    end

    // Apply the generated transaction on the falling edge.
    // The FIFO will sample it on the following rising edge.
    always @(negedge clk) begin

        if (gen_valid) begin

            dut_rst   = gen_rst;
            dut_wr_en = gen_wr_en;
            dut_rd_en = gen_rd_en;
            dut_din   = gen_din;

            drive_valid = 1'b1;

        end
        else begin

            dut_wr_en = 1'b0;
            dut_rd_en = 1'b0;

            drive_valid = 1'b0;

        end

    end

endmodule