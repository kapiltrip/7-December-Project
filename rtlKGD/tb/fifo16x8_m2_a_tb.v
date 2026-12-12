`timescale 1ns / 1ps

module fifo16x8_m2_a_tb;
    localparam aw = 4;
    localparam dw = 8;
    localparam depth = 1 << aw;
    localparam cycle = 20;

    reg clk, rst_n;
    reg wr_en, rd_en;
    reg [dw-1:0] data_in;
    wire [dw-1:0] data_out;
    wire full, empty;
    integer i;

    fifo16x8_m2 #(aw, dw) dut (clk, rst_n, wr_en, rd_en, data_in, data_out, full, empty);

    always #(cycle/2) clk = ~clk;

    // Reference FIFO. The oldest byte is at index 0.
    reg [dw-1:0] mem_reference [0:depth-1];
    reg [dw-1:0] data_reference;
    integer count_reference;
    wire can_write_ref, read_ok;

    assign can_write_ref = wr_en && (count_reference < depth);
    assign read_ok = rd_en && (count_reference > 0);

    always @(posedge clk or negedge rst_n) begin : reference_model
        integer j;
        if (!rst_n) begin
            count_reference <= 0;
            data_reference <= 0;
        end else begin
            // Append before shifting so a simultaneous read moves the new byte too.
            if (can_write_ref)
                mem_reference[count_reference] = data_in;

            if (read_ok) begin
                data_reference <= mem_reference[0];
                for (j = 1; j < depth; j = j + 1)
                    mem_reference[j-1] = mem_reference[j];
            end

            count_reference <= count_reference + can_write_ref - read_ok;
        end
    end

    task check_fifo;
        begin
            if (data_out !== data_reference || full !== (count_reference == depth) ||
                empty !== (count_reference == 0)) begin
                $display("FAIL at %0t: data_out=%h full=%b empty=%b",
                         $time, data_out, full, empty);
                $display("Expected: data_out=%h full=%b empty=%b",
                         data_reference, count_reference == depth, count_reference == 0);
                $finish;
            end
        end
    endtask

    task reset_dut;
        begin
            @(negedge clk);
            rst_n = 1'b0;
            #1;
            check_fifo;
            @(negedge clk);
            rst_n = 1'b1;
        end
    endtask

    task write_inFifo(input [dw-1:0] dataInput);
        begin
            @(negedge clk);
            wr_en = 1'b1;
            data_in = dataInput;
            @(negedge clk);
            check_fifo;
            wr_en = 1'b0;
        end
    endtask

    task read_FromFifo;
        begin
            @(negedge clk);
            rd_en = 1'b1;
            @(negedge clk);
            check_fifo;
            rd_en = 1'b0;
        end
    endtask

    initial begin
        clk = 1'b0;
        rst_n = 1'b1;
        wr_en = 1'b0;
        rd_en = 1'b0;
        data_in = 8'h00;

        $timeformat(-9, 0, " ns", 0);
        if ($test$plusargs("dump")) begin
            $dumpfile("fifo16x8_m2_a.vcd");
            $dumpvars(0, fifo16x8_m2_a_tb);
        end
        reset_dut;

        // Fill with 00, 11, 22, ... , FF, then try one extra write.
        for (i = 0; i < depth; i = i + 1)
            write_inFifo(i * 8'h11);
        write_inFifo(8'hde);

        // Drain the FIFO, then try one extra read.
        repeat (depth + 1) read_FromFifo;

        // Interleave writes and reads after the FIFO empties.
        write_inFifo(8'h80);
        write_inFifo(8'h01);
        read_FromFifo;
        write_inFifo(8'ha5);
        read_FromFifo;

        // Read A5 while writing 5A, then read 5A.
        @(negedge clk);
        wr_en = 1'b1;
        rd_en = 1'b1;
        data_in = 8'h5a;
        @(negedge clk);
        check_fifo;
        wr_en = 1'b0;
        rd_en = 1'b0;
        read_FromFifo;

        // Reset with 3C queued, then check a fresh write and read.
        write_inFifo(8'h3c);
        reset_dut;
        read_FromFifo;
        write_inFifo(8'h96);
        read_FromFifo;

        $display("PASS fifo16x8_m2_a_tb: FIFO matched the reference model");
        $finish;
    end
endmodule
