`timescale 1ns/1ps

// Transmisor UART 8N1.
module uart_tx #(
    parameter integer CLOCK_HZ = 50000000,
    parameter integer BAUD = 115200
)(
    input  wire      clk,
    input  wire      rst,
    input  wire      start,
    input  wire [7:0] data_in,
    output reg       tx,
    output reg       busy
);
    localparam integer CLKS_PER_BIT = CLOCK_HZ / BAUD;
    localparam [1:0] TX_IDLE  = 2'd0,
                     TX_START = 2'd1,
                     TX_DATA  = 2'd2,
                     TX_STOP  = 2'd3;

    reg [1:0] state;
    reg [31:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= TX_IDLE;
            clk_count <= 0;
            bit_index <= 0;
            shift_reg <= 0;
            tx <= 1'b1;
            busy <= 1'b0;
        end else begin
            case (state)
                TX_IDLE: begin
                    tx <= 1'b1;
                    busy <= 1'b0;
                    clk_count <= 0;
                    if (start) begin
                        shift_reg <= data_in;
                        tx <= 1'b0;
                        busy <= 1'b1;
                        clk_count <= CLKS_PER_BIT - 1;
                        state <= TX_START;
                    end
                end
                TX_START: begin
                    if (clk_count == 0) begin
                        tx <= shift_reg[0];
                        bit_index <= 0;
                        clk_count <= CLKS_PER_BIT - 1;
                        state <= TX_DATA;
                    end else clk_count <= clk_count - 1'b1;
                end
                TX_DATA: begin
                    if (clk_count == 0) begin
                        if (bit_index == 3'd7) begin
                            tx <= 1'b1;
                            clk_count <= CLKS_PER_BIT - 1;
                            state <= TX_STOP;
                        end else begin
                            bit_index <= bit_index + 1'b1;
                            shift_reg <= {1'b0, shift_reg[7:1]};
                            tx <= shift_reg[1];
                            clk_count <= CLKS_PER_BIT - 1;
                        end
                    end else clk_count <= clk_count - 1'b1;
                end
                TX_STOP: begin
                    if (clk_count == 0) begin
                        tx <= 1'b1;
                        busy <= 1'b0;
                        state <= TX_IDLE;
                    end else clk_count <= clk_count - 1'b1;
                end
                default: state <= TX_IDLE;
            endcase
        end
    end
endmodule
