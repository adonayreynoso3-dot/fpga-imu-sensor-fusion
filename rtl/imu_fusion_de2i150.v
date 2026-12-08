`timescale 1ns/1ps

// Top-level para la tarjeta Terasic DE2i-150.
// UART: 115200 baudios, 8 bits, sin paridad, 1 bit de paro (8N1).
module imu_fusion_de2i150(
    input  wire        CLOCK_50,
    input  wire        KEY0_N,
    input  wire        RS232_RXD,
    output wire        RS232_TXD,
    output wire [3:0]  LEDR
);
    reg [1:0] reset_sync;
    wire rst = ~reset_sync[1];

    // KEY[0] es activo en bajo. Reset asincrono al pulsar y liberacion
    // sincronizada al reloj CLOCK_50.
    always @(posedge CLOCK_50 or negedge KEY0_N) begin
        if (!KEY0_N) reset_sync <= 2'b00;
        else         reset_sync <= {reset_sync[0], 1'b1};
    end

    wire [7:0] rx_byte;
    wire rx_byte_valid;
    wire rx_framing_error;
    wire [7:0] tx_byte;
    wire tx_start;
    wire tx_busy;

    uart_rx #(.CLOCK_HZ(50000000), .BAUD(115200)) u_uart_rx (
        .clk(CLOCK_50), .rst(rst), .rx(RS232_RXD),
        .data_out(rx_byte), .data_valid(rx_byte_valid),
        .framing_error(rx_framing_error)
    );

    wire packet_valid;
    wire packet_ready;
    wire [7:0] packet_sequence;
    wire signed [15:0] acc_roll, gyro_roll, acc_pitch, gyro_pitch;
    wire frame_error;

    imu_uart_packet_rx u_packet_rx (
        .clk(CLOCK_50), .rst(rst), .rx_data(rx_byte),
        .rx_valid(rx_byte_valid), .packet_ready(packet_ready),
        .packet_valid(packet_valid), .sequence_out(packet_sequence),
        .acc_roll_out(acc_roll), .gyro_roll_out(gyro_roll),
        .acc_pitch_out(acc_pitch), .gyro_pitch_out(gyro_pitch),
        .frame_error(frame_error)
    );

    wire core_busy;
    wire result_valid;
    wire signed [15:0] roll_result, pitch_result;

    imu_fusion_core #(
        .DATA_W(16), .GYRO_SHIFT(8), .COMPLEMENT_SHIFT(4)
    ) u_fusion_core (
        .clk(CLOCK_50), .rst(rst),
        .sample_valid(packet_valid), .sample_ready(packet_ready),
        .acc_roll_in(acc_roll), .gyro_roll_in(gyro_roll),
        .acc_pitch_in(acc_pitch), .gyro_pitch_in(gyro_pitch),
        .busy(core_busy), .result_valid(result_valid),
        .roll_est_out(roll_result), .pitch_est_out(pitch_result)
    );

    wire tx_packet_busy;
    imu_uart_packet_tx u_packet_tx (
        .clk(CLOCK_50), .rst(rst), .result_valid(result_valid),
        .sequence_in(packet_sequence), .roll_in(roll_result),
        .pitch_in(pitch_result), .uart_busy(tx_busy),
        .uart_start(tx_start), .uart_data(tx_byte),
        .packet_busy(tx_packet_busy)
    );

    uart_tx #(.CLOCK_HZ(50000000), .BAUD(115200)) u_uart_tx (
        .clk(CLOCK_50), .rst(rst), .start(tx_start),
        .data_in(tx_byte), .tx(RS232_TXD), .busy(tx_busy)
    );

    reg uart_error_sticky;
    always @(posedge CLOCK_50 or posedge rst) begin
        if (rst) uart_error_sticky <= 1'b0;
        else if (rx_framing_error) uart_error_sticky <= 1'b1;
    end

    // Indicadores visibles: no sustituyen la telemetria UART.
    assign LEDR = {uart_error_sticky, frame_error, tx_packet_busy, core_busy};
endmodule
