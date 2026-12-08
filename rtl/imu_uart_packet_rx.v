`timescale 1ns/1ps

// Protocolo de entrada:
// A5 5A | seq | acc_roll[15:0] | gyro_roll[15:0] |
// acc_pitch[15:0] | gyro_pitch[15:0] | CRC8
// Los enteros son signed de 16 bits, byte alto primero.
// CRC-8/ATM: polinomio 0x07, init 0, sin reflexion, xorout 0.
module imu_uart_packet_rx(
    input  wire clk,
    input  wire rst,
    input  wire [7:0] rx_data,
    input  wire rx_valid,
    input  wire packet_ready,
    output reg  packet_valid,
    output reg  [7:0] sequence_out,
    output reg  signed [15:0] acc_roll_out,
    output reg  signed [15:0] gyro_roll_out,
    output reg  signed [15:0] acc_pitch_out,
    output reg  signed [15:0] gyro_pitch_out,
    output reg  frame_error
);
    localparam [2:0] ST_SYNC_A5 = 3'd0,
                     ST_SYNC_5A = 3'd1,
                     ST_SEQ     = 3'd2,
                     ST_PAYLOAD = 3'd3,
                     ST_CRC     = 3'd4;
    reg [2:0] state;
    reg [3:0] payload_index;
    reg [63:0] payload_shift;
    reg [7:0] crc_reg;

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

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= ST_SYNC_A5;
            payload_index <= 0;
            payload_shift <= 0;
            crc_reg <= 0;
            packet_valid <= 1'b0;
            sequence_out <= 0;
            acc_roll_out <= 0;
            gyro_roll_out <= 0;
            acc_pitch_out <= 0;
            gyro_pitch_out <= 0;
            frame_error <= 1'b0;
        end else begin
            if (packet_valid && packet_ready)
                packet_valid <= 1'b0;

            // Si el resultado anterior aun no se entrega al nucleo, no
            // se sobreescribe el registro de paquete pendiente.
            if (rx_valid && (!packet_valid || packet_ready)) begin
                case (state)
                    ST_SYNC_A5: begin
                        if (rx_data == 8'hA5) state <= ST_SYNC_5A;
                    end
                    ST_SYNC_5A: begin
                        if (rx_data == 8'h5A) begin
                            state <= ST_SEQ;
                            crc_reg <= 0;
                        end else if (rx_data == 8'hA5) begin
                            state <= ST_SYNC_5A;
                        end else state <= ST_SYNC_A5;
                    end
                    ST_SEQ: begin
                        sequence_out <= rx_data;
                        crc_reg <= crc8_byte(crc_reg, rx_data);
                        payload_index <= 0;
                        payload_shift <= 0;
                        state <= ST_PAYLOAD;
                    end
                    ST_PAYLOAD: begin
                        payload_shift <= {payload_shift[55:0], rx_data};
                        crc_reg <= crc8_byte(crc_reg, rx_data);
                        if (payload_index == 4'd7)
                            state <= ST_CRC;
                        else
                            payload_index <= payload_index + 1'b1;
                    end
                    ST_CRC: begin
                        state <= ST_SYNC_A5;
                        if (rx_data == crc_reg) begin
                            acc_roll_out  <= payload_shift[63:48];
                            gyro_roll_out <= payload_shift[47:32];
                            acc_pitch_out <= payload_shift[31:16];
                            gyro_pitch_out<= payload_shift[15:0];
                            packet_valid <= 1'b1;
                        end else begin
                            frame_error <= 1'b1;
                        end
                    end
                    default: state <= ST_SYNC_A5;
                endcase
            end
        end
    end
endmodule
