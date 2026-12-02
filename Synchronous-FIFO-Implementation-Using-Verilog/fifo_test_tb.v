`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/09/2026 03:03:14 PM
// Design Name: 
// Module Name: fifo_test_tb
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

module fifo_test_tb;

reg clk_100MHz;
reg reset;
reg wr;
reg rd;
reg [2:0] sw;

wire full;
wire empty;
wire [2:0] data_out;

fifo_test DUT (

    .clk_100MHz(clk_100MHz),
    .reset(reset),

    .wr(wr),
    .rd(rd),

    .sw(sw),

    .full(full),
    .empty(empty),

    .data_out(data_out)
);

always #5 clk_100MHz = ~clk_100MHz;

initial
begin

    clk_100MHz = 0;
    reset = 1;
    wr = 0;
    rd = 0;
    sw = 3'b000;

    #20;
    reset = 0;

    // Write 1
    sw = 3'b001;
    wr = 1;
    #20;
    wr = 0;

    #40;

    // Write 2
    sw = 3'b010;
    wr = 1;
    #20;
    wr = 0;

    #40;

    // Write 3
    sw = 3'b011;
    wr = 1;
    #20;
    wr = 0;

    #100;

    // Read 1
    rd = 1;
    #20;
    rd = 0;

    #100;

    // Read 2
    rd = 1;
    #20;
    rd = 0;

    #100;

    // Read 3
    rd = 1;
    #20;
    rd = 0;

    #200;

    $finish;

end

initial
begin
    $monitor("Time=%0t Reset=%b WR=%b RD=%b SW=%b DATA_OUT=%b FULL=%b EMPTY=%b",
              $time, reset, wr, rd, sw, data_out, full, empty);
end

endmodule
