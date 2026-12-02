`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/21/2026 10:48:52 PM
// Design Name: 
// Module Name: fifo_core_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module fifo_core_tb;

    parameter DATA_SIZE = 3;
    parameter ADDR_SPACE_EXP = 2;
    localparam DEPTH = (1 << ADDR_SPACE_EXP);

    reg clk;
    reg reset;
    reg write_to_fifo;
    reg read_from_fifo;
    reg [DATA_SIZE-1:0] write_data_in;

    wire [DATA_SIZE-1:0] read_data_out;
    wire empty;
    wire full;

    integer passed = 0;
    integer failed = 0;
    integer i;

    // FIFO Design Under Test
    fifo #(
        .DATA_SIZE(DATA_SIZE),
        .ADDR_SPACE_EXP(ADDR_SPACE_EXP)
    ) dut (
        .clk(clk),
        .reset(reset),
        .write_to_fifo(write_to_fifo),
        .read_from_fifo(read_from_fifo),
        .write_data_in(write_data_in),
        .read_data_out(read_data_out),
        .empty(empty),
        .full(full)
    );

    // 100 MHz clock: 10 ns period
    always #5 clk = ~clk;

    task check;
        input condition;
        input [8*100-1:0] message;
        begin
            if (condition) begin
                passed = passed + 1;
                $display("PASS: %0s", message);
            end
            else begin
                failed = failed + 1;
                $display("FAIL: %0s at time %0t", message, $time);
            end
        end
    endtask

    task push;
        input [DATA_SIZE-1:0] value;
        begin
            @(negedge clk);
            write_data_in  = value;
            write_to_fifo  = 1;
            read_from_fifo = 0;

            @(posedge clk);
            #1;
            write_to_fifo = 0;
        end
    endtask

    task pop_check;
        input [DATA_SIZE-1:0] expected;
        begin
            @(negedge clk);
            write_to_fifo  = 0;
            read_from_fifo = 1;

            // Check asynchronous FWFT output
            #1;
            check(read_data_out === expected, "FIFO data ordering");

            @(posedge clk);
            #1;
            read_from_fifo = 0;
        end
    endtask

    task push_pop_check;
        input [DATA_SIZE-1:0] push_val;
        input [DATA_SIZE-1:0] expected_pop;
        begin
            @(negedge clk);
            write_data_in  = push_val;
            write_to_fifo  = 1;
            read_from_fifo = 1;

            #1;
            check(read_data_out === expected_pop, "Simultaneous R/W data ordering");

            @(posedge clk);
            #1;
            write_to_fifo  = 0;
            read_from_fifo = 0;
        end
    endtask

    initial begin
        clk            = 0;
        reset          = 1;
        write_to_fifo  = 0;
        read_from_fifo = 0;
        write_data_in  = 0;

        // 1. Reset
        repeat (2) @(negedge clk);
        reset = 0;
        @(negedge clk);
        check(empty && !full, "Reset gives empty FIFO");

        // 2. Fill FIFO (1, 2, 3, 4)
        for (i = 0; i < DEPTH; i = i + 1)
            push(i + 1);
        check(full && !empty, "FIFO becomes full");

        // 3. Attempt write while full
        push(7);
        check(full, "Write while full is rejected");

        // 4. Simultaneous Read + Write while FULL (pop 1, push 6)
        push_pop_check(3'd6, 3'd1);
        check(full && !empty, "FIFO stays full after simultaneous R/W at full");

        // 5. Drain remaining entries (2, 3, 4, 6)
        pop_check(3'd2);
        pop_check(3'd3);
        pop_check(3'd4);
        pop_check(3'd6);
        check(empty && !full, "FIFO becomes empty");

        // 6. Attempt read while empty
        @(negedge clk);
        read_from_fifo = 1;
        write_to_fifo  = 0;
        @(posedge clk);
        #1;
        read_from_fifo = 0;
        check(empty, "Read while empty is rejected");

        // 7. Repeated pointer wraparound
        for (i = 0; i < 3; i = i + 1) begin
            push(3);
            push(5);
            pop_check(3);
            pop_check(5);
        end
        check(empty, "FIFO empty after wraparound tests");

        $display("--------------------------------");
        $display("PASSED = %0d", passed);
        $display("FAILED = %0d", failed);
        $display("--------------------------------");

        if (failed != 0)
            $fatal(1, "FIFO verification FAILED");

        $display("FIFO CORE TESTS PASSED");
        $finish;
    end

endmodule