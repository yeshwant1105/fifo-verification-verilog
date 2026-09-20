`timescale 1ns/1ps

module fifo_verification_tb;

    // =========================================================
    // Clock
    // =========================================================

    reg clk;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end


    // =========================================================
    // Generator signals
    // =========================================================

    wire       gen_rst;
    wire       gen_wr_en;
    wire       gen_rd_en;
    wire [7:0] gen_din;
    wire       gen_valid;
    wire       gen_done;


    // =========================================================
    // Driver -> DUT signals
    // =========================================================

    wire       dut_rst;
    wire       dut_wr_en;
    wire       dut_rd_en;
    wire [7:0] dut_din;

    wire       drive_valid;


    // =========================================================
    // DUT outputs
    // =========================================================

    wire [7:0] dut_dout;
    wire       dut_full;
    wire       dut_empty;


    // =========================================================
    // Monitor signals
    // =========================================================

    wire       mon_rst;
    wire       mon_wr_en;
    wire       mon_rd_en;
    wire [7:0] mon_din;

    wire [7:0] mon_dout;
    wire       mon_full;
    wire       mon_empty;

    wire       mon_valid;


    // =========================================================
    // Scoreboard results
    // =========================================================

    wire [31:0] pass_count;
    wire [31:0] fail_count;


    // =========================================================
    // Generator
    // =========================================================

    fifo_generator generator (

        .clk(clk),

        .rst(gen_rst),
        .wr_en(gen_wr_en),
        .rd_en(gen_rd_en),
        .din(gen_din),
        .valid(gen_valid),
        .done(gen_done)

    );


    // =========================================================
    // Driver
    // =========================================================

    fifo_driver driver (

        .clk(clk),

        .gen_rst(gen_rst),
        .gen_wr_en(gen_wr_en),
        .gen_rd_en(gen_rd_en),
        .gen_din(gen_din),
        .gen_valid(gen_valid),

        .dut_rst(dut_rst),
        .dut_wr_en(dut_wr_en),
        .dut_rd_en(dut_rd_en),
        .dut_din(dut_din),

        .drive_valid(drive_valid)

    );


    // =========================================================
    // FIFO DUT
    // =========================================================

    synchronous_fifo #(
        .DATA_WIDTH(8),
        .DEPTH(16)
    ) dut (

        .clk(clk),
        .rst(dut_rst),

        .wr_en(dut_wr_en),
        .rd_en(dut_rd_en),
        .din(dut_din),

        .dout(dut_dout),
        .full(dut_full),
        .empty(dut_empty)

    );


    // =========================================================
    // Monitor
    // =========================================================

    fifo_monitor monitor (

        .clk(clk),

        .dut_rst(dut_rst),
        .dut_wr_en(dut_wr_en),
        .dut_rd_en(dut_rd_en),
        .dut_din(dut_din),

        .dut_dout(dut_dout),
        .dut_full(dut_full),
        .dut_empty(dut_empty),

        .mon_rst(mon_rst),
        .mon_wr_en(mon_wr_en),
        .mon_rd_en(mon_rd_en),
        .mon_din(mon_din),

        .mon_dout(mon_dout),
        .mon_full(mon_full),
        .mon_empty(mon_empty),

        .mon_valid(mon_valid)

    );


    // =========================================================
    // Scoreboard
    // =========================================================

    fifo_scoreboard #(
        .DATA_WIDTH(8),
        .DEPTH(16)
    ) scoreboard (

        .rst(mon_rst),
        .wr_en(mon_wr_en),
        .rd_en(mon_rd_en),
        .din(mon_din),

        .actual_dout(mon_dout),
        .actual_full(mon_full),
        .actual_empty(mon_empty),

        .valid(mon_valid),

        .pass_count(pass_count),
        .fail_count(fail_count)

    );


    // =========================================================
    // Waveform dump
    // =========================================================

    initial begin

        $dumpfile("sim/fifo_verification.vcd");

        $dumpvars(0, fifo_verification_tb);

    end


    // =========================================================
    // Wait for generator completion
    // =========================================================

    initial begin

        wait (gen_done == 1'b1);

        // Allow the final monitored transaction to complete.
        #20;

        $display("");
        $display("========================================");
        $display("       FIFO VERIFICATION RESULTS");
        $display("========================================");

        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);

        if (fail_count == 0)
            $display("STATUS = PASS");
        else
            $display("STATUS = FAIL");

        $display("========================================");

        $finish;

    end


    // =========================================================
    // Safety timeout
    // =========================================================

    initial begin

        #3000;

        $display("");
        $display("========================================");
        $display("       FIFO VERIFICATION TIMEOUT");
        $display("========================================");

        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);

        $finish;

    end

endmodule