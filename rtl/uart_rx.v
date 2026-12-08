`timescale 1ns/1ps

// Receptor UART 8N1, muestreo al centro del bit.
module uart_rx #(
    parameter integer CLOCK_HZ = 50000000,
    parameter integer BAUD = 115200
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output reg [7:0]  data_out,
    output reg        data_valid,
    output reg        framing_error
);
    localparam integer CLKS_PER_BIT = CLOCK_HZ / BAUD;
    localparam [1:0] RX_IDLE  = 2'd0,
                     RX_START = 2'd1,
                     RX_DATA  = 2'd2,
                     RX_STOP  = 2'd3;

    reg [1:0] state;
    reg [31:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] shift_reg;
    reg rx_meta, rx_sync;

    // Sincronizador de dos etapas para la entrada asincrona.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state         <= RX_IDLE;
            clk_count     <= 0;
            bit_index     <= 0;
            shift_reg     <= 0;
            data_out      <= 0;
            data_valid    <= 1'b0;
            framing_error <= 1'b0;
        end else begin
            data_valid    <= 1'b0;
            framing_error <= 1'b0;
            case (state)
                RX_IDLE: begin
                    clk_count <= 0;
                    if (rx_sync == 1'b0) begin
                        clk_count <= (CLKS_PER_BIT / 2);
                        state <= RX_START;
                    end
                end
                RX_START: begin
                    if (clk_count == 0) begin
                        if (rx_sync == 1'b0) begin
                            clk_count <= CLKS_PER_BIT - 1;
                            bit_index <= 0;
                            state <= RX_DATA;
                        end else begin
                            state <= RX_IDLE;
                        end
                    end else clk_count <= clk_count - 1'b1;
                end
                RX_DATA: begin
                    if (clk_count == 0) begin
                        shift_reg[bit_index] <= rx_sync;
                        clk_count <= CLKS_PER_BIT - 1;
                        if (bit_index == 3'd7)
                            state <= RX_STOP;
                        else
                            bit_index <= bit_index + 1'b1;
                    end else clk_count <= clk_count - 1'b1;
                end
                RX_STOP: begin
                    if (clk_count == 0) begin
                        if (rx_sync == 1'b1) begin
                            data_out <= shift_reg;
                            data_valid <= 1'b1;
                        end else begin
                            framing_error <= 1'b1;
                        end
                        state <= RX_IDLE;
                    end else clk_count <= clk_count - 1'b1;
                end
                default: state <= RX_IDLE;
            endcase
        end
    end
endmodule
