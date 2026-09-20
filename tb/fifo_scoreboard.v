`timescale 1ns/1ps

module fifo_scoreboard #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 16
)(
    input wire                  rst,
    input wire                  wr_en,
    input wire                  rd_en,
    input wire [DATA_WIDTH-1:0] din,

    input wire [DATA_WIDTH-1:0] actual_dout,
    input wire                  actual_full,
    input wire                  actual_empty,

    input wire                  valid,

    output reg [31:0] pass_count,
    output reg [31:0] fail_count
);

    // =========================================================
    // Reference FIFO
    // =========================================================

    reg [DATA_WIDTH-1:0] ref_mem [0:DEPTH-1];

    integer ref_wr_ptr;
    integer ref_rd_ptr;
    integer ref_count;

    reg [DATA_WIDTH-1:0] expected_data;

    reg write_accepted;
    reg read_accepted;

    reg expected_full;
    reg expected_empty;


    // =========================================================
    // Initialization
    // =========================================================

    initial begin

        pass_count = 0;
        fail_count = 0;

        ref_wr_ptr = 0;
        ref_rd_ptr = 0;
        ref_count  = 0;

        expected_data = 0;

        write_accepted = 1'b0;
        read_accepted  = 1'b0;

        expected_full  = 1'b0;
        expected_empty = 1'b1;

    end


    // =========================================================
    // Scoreboard
    // =========================================================

    always @(posedge valid) begin

        // -----------------------------------------------------
        // Reset
        // -----------------------------------------------------

        if (rst) begin

            ref_wr_ptr = 0;
            ref_rd_ptr = 0;
            ref_count  = 0;

            expected_data = 0;

            write_accepted = 1'b0;
            read_accepted  = 1'b0;

            expected_full  = 1'b0;
            expected_empty = 1'b1;

        end

        else begin

            // -------------------------------------------------
            // Determine which operations are accepted
            // using the CURRENT reference FIFO state.
            // -------------------------------------------------

            write_accepted = wr_en && (ref_count < DEPTH);
            read_accepted  = rd_en && (ref_count > 0);


            // -------------------------------------------------
            // READ CHECK
            //
            // Read data corresponds to the OLD FIFO state.
            // -------------------------------------------------

            if (read_accepted) begin

                expected_data = ref_mem[ref_rd_ptr];

                if (actual_dout === expected_data) begin

                    pass_count = pass_count + 1;

                end
                else begin

                    fail_count = fail_count + 1;

                    $display("");
                    $display("FIFO DATA FAIL");
                    $display("EXPECTED = %h", expected_data);
                    $display("ACTUAL   = %h", actual_dout);

                end


                // Advance reference read pointer

                if (ref_rd_ptr == DEPTH-1)
                    ref_rd_ptr = 0;
                else
                    ref_rd_ptr = ref_rd_ptr + 1;

            end


            // -------------------------------------------------
            // WRITE
            // -------------------------------------------------

            if (write_accepted) begin

                ref_mem[ref_wr_ptr] = din;


                // Advance reference write pointer

                if (ref_wr_ptr == DEPTH-1)
                    ref_wr_ptr = 0;
                else
                    ref_wr_ptr = ref_wr_ptr + 1;

            end


            // -------------------------------------------------
            // Update reference FIFO count
            // -------------------------------------------------

            case ({write_accepted, read_accepted})

                2'b10:
                    ref_count = ref_count + 1;

                2'b01:
                    ref_count = ref_count - 1;

                2'b11:
                    ref_count = ref_count;

                default:
                    ref_count = ref_count;

            endcase


            // -------------------------------------------------
            // Calculate NEW FIFO state
            // -------------------------------------------------

            expected_full  = (ref_count == DEPTH);
            expected_empty = (ref_count == 0);


            // -------------------------------------------------
            // Check FULL flag AFTER transaction
            // -------------------------------------------------

            if (actual_full === expected_full) begin

                pass_count = pass_count + 1;

            end
            else begin

                fail_count = fail_count + 1;

                $display("");
                $display("FULL FLAG FAIL");
                $display("EXPECTED = %b", expected_full);
                $display("ACTUAL   = %b", actual_full);

            end


            // -------------------------------------------------
            // Check EMPTY flag AFTER transaction
            // -------------------------------------------------

            if (actual_empty === expected_empty) begin

                pass_count = pass_count + 1;

            end
            else begin

                fail_count = fail_count + 1;

                $display("");
                $display("EMPTY FLAG FAIL");
                $display("EXPECTED = %b", expected_empty);
                $display("ACTUAL   = %b", actual_empty);

            end

        end

    end

endmodule