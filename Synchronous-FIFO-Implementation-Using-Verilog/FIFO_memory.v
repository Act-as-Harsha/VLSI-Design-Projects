`timescale 1ns / 1ps

module fifo #(
    parameter DATA_SIZE      = 3,
    parameter ADDR_SPACE_EXP = 4
)(
    input  wire                  clk,
    input  wire                  reset,
    input  wire                  write_to_fifo,
    input  wire                  read_from_fifo,
    input  wire [DATA_SIZE-1:0]  write_data_in,

    output wire [DATA_SIZE-1:0]  read_data_out,
    output wire                  empty,
    output wire                  full
);

    localparam FIFO_DEPTH = (1 << ADDR_SPACE_EXP);

    // Distributed RAM (LUTRAM) is optimal for shallow async-read FIFOs
    (* ram_style = "distributed" *)
    reg [DATA_SIZE-1:0] memory [0:FIFO_DEPTH-1];

    reg [ADDR_SPACE_EXP-1:0] write_ptr;
    reg [ADDR_SPACE_EXP-1:0] read_ptr;
    reg [ADDR_SPACE_EXP:0]   count;

    wire read_accept;
    wire write_accept;

    assign empty = (count == 0);
    assign full  = (count == FIFO_DEPTH);

    // Accept read only when FIFO is not empty
    assign read_accept  = read_from_fifo && !empty;

    // Accept write when not full, OR when full and a valid read frees a slot
    assign write_accept = write_to_fifo && (!full || read_accept);

    // First-Word Fall-Through (FWFT) asynchronous read
    assign read_data_out = memory[read_ptr];

    // Memory write (separate block without reset for clean RAM inference)
    always @(posedge clk) begin
        if (write_accept) begin
            memory[write_ptr] <= write_data_in;
        end
    end

    // Pointer and occupancy counter logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            write_ptr <= {ADDR_SPACE_EXP{1'b0}};
            read_ptr  <= {ADDR_SPACE_EXP{1'b0}};
            count     <= {(ADDR_SPACE_EXP+1){1'b0}};
        end else begin
            // Power-of-2 pointers wrap naturally from (FIFO_DEPTH - 1) to 0
            if (write_accept)
                write_ptr <= write_ptr + 1'b1;

            if (read_accept)
                read_ptr <= read_ptr + 1'b1;

            case ({write_accept, read_accept})
                2'b10:   count <= count + 1'b1;
                2'b01:   count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end

endmodule