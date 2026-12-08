`timescale 1ns/1ps

// Protocolo de salida:
// 5A A5 | seq | roll[15:0] | pitch[15:0] | CRC8
module imu_uart_packet_tx(
    input  wire clk,
    input  wire rst,
    input  wire result_valid,
    input  wire [7:0] sequence_in,
    input  wire signed [15:0] roll_in,
    input  wire signed [15:0] pitch_in,
    input  wire uart_busy,
    output reg  uart_start,
    output reg  [7:0] uart_data,
    output wire packet_busy
);
    localparam [1:0] ST_IDLE = 2'd0,
                     ST_SEND = 2'd1,
                     ST_WAIT_BUSY = 2'd2,
                     ST_WAIT_DONE = 2'd3;
    reg [1:0] state;
    reg [2:0] index;
    reg [7:0] frame [0:7];

    function [7:0] crc8_byte;
        input [7:0] crc_in;
        input [7:0] data_in;
        reg [7:0] c;
        integer i;
        begin
            c = crc_in ^ data_in;
            for (i = 0; i < 8; i = i + 1) begin
                if (c[7]) c = (c << 1) ^ 8'h07;
                else      c = c << 1;
            end
            crc8_byte = c;
        end
    endfunction

    wire [7:0] c1 = crc8_byte(8'h00, sequence_in);
    wire [7:0] c2 = crc8_byte(c1, roll_in[15:8]);
    wire [7:0] c3 = crc8_byte(c2, roll_in[7:0]);
    wire [7:0] c4 = crc8_byte(c3, pitch_in[15:8]);
    wire [7:0] c5 = crc8_byte(c4, pitch_in[7:0]);

    assign packet_busy = (state != ST_IDLE);

    integer k;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= ST_IDLE;
            index <= 0;
            uart_start <= 1'b0;
            uart_data <= 8'hFF;
            for (k = 0; k < 8; k = k + 1) frame[k] <= 0;
        end else begin
            uart_start <= 1'b0;
            case (state)
                ST_IDLE: begin
                    if (result_valid) begin
                        frame[0] <= 8'h5A;
                        frame[1] <= 8'hA5;
                        frame[2] <= sequence_in;
                        frame[3] <= roll_in[15:8];
                        frame[4] <= roll_in[7:0];
                        frame[5] <= pitch_in[15:8];
                        frame[6] <= pitch_in[7:0];
                        frame[7] <= c5;
                        index <= 0;
                        state <= ST_SEND;
                    end
                end
                ST_SEND: begin
                    if (!uart_busy) begin
                        uart_data <= frame[index];
                        uart_start <= 1'b1;
                        state <= ST_WAIT_BUSY;
                    end
                end
                ST_WAIT_BUSY: begin
                    if (uart_busy)
                        state <= ST_WAIT_DONE;
                end
                ST_WAIT_DONE: begin
                    if (!uart_busy) begin
                        if (index == 3'd7)
                            state <= ST_IDLE;
                        else begin
                            index <= index + 1'b1;
                            state <= ST_SEND;
                        end
                    end
                end
                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule
