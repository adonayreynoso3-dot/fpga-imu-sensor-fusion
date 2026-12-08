`timescale 1ns/1ps

module tb_imu_uart_packet_rx;
    reg clk = 1'b0;
    always #10 clk = ~clk;
    reg rst = 1'b1;
    reg [7:0] rx_data = 0;
    reg rx_valid = 0;
    reg packet_ready = 0;
    wire packet_valid;
    wire [7:0] sequence_out;
    wire signed [15:0] acc_roll_out, gyro_roll_out, acc_pitch_out, gyro_pitch_out;
    wire frame_error;
    integer errors = 0;
    integer i;
    reg [7:0] crc;
    reg [7:0] bytes [0:7];

    imu_uart_packet_rx dut (
        .clk(clk), .rst(rst), .rx_data(rx_data), .rx_valid(rx_valid),
        .packet_ready(packet_ready), .packet_valid(packet_valid),
        .sequence_out(sequence_out), .acc_roll_out(acc_roll_out),
        .gyro_roll_out(gyro_roll_out), .acc_pitch_out(acc_pitch_out),
        .gyro_pitch_out(gyro_pitch_out), .frame_error(frame_error)
    );

    function [7:0] crc8_byte;
        input [7:0] crc_in;
        input [7:0] data_in;
        reg [7:0] c;
        integer k;
        begin
            c = crc_in ^ data_in;
            for (k = 0; k < 8; k = k + 1) begin
                if (c[7]) c = (c << 1) ^ 8'h07;
                else      c = c << 1;
            end
            crc8_byte = c;
        end
    endfunction

    task send_byte;
        input [7:0] value;
        begin
            @(negedge clk);
            rx_data = value;
            rx_valid = 1'b1;
            @(negedge clk);
            rx_valid = 1'b0;
        end
    endtask

    task send_frame;
        input bad_crc;
        reg [7:0] local_crc;
        integer k;
        begin
            local_crc = crc8_byte(8'h00, 8'h2A);
            for (k = 0; k < 8; k = k + 1)
                local_crc = crc8_byte(local_crc, bytes[k]);
            send_byte(8'hA5);
            send_byte(8'h5A);
            send_byte(8'h2A);
            for (k = 0; k < 8; k = k + 1)
                send_byte(bytes[k]);
            if (bad_crc) local_crc = local_crc ^ 8'h01;
            send_byte(local_crc);
        end
    endtask

    initial begin
        bytes[0]=8'h00; bytes[1]=8'h38; // acc_roll = 56
        bytes[2]=8'h00; bytes[3]=8'h78; // gyro_roll = 120
        bytes[4]=8'h01; bytes[5]=8'hD9; // acc_pitch = 473
        bytes[6]=8'hFF; bytes[7]=8'h5C; // gyro_pitch = -164

        repeat (5) @(negedge clk);
        rst = 1'b0;
        send_frame(1'b0);
        wait (packet_valid === 1'b1);
        #1;
        if (sequence_out !== 8'h2A) begin
            $display("ERROR sequence: %h", sequence_out); errors=errors+1;
        end
        if ($signed(acc_roll_out) !== 16'sd56) begin
            $display("ERROR acc_roll: %0d", $signed(acc_roll_out)); errors=errors+1;
        end
        if ($signed(gyro_roll_out) !== 16'sd120) begin
            $display("ERROR gyro_roll: %0d", $signed(gyro_roll_out)); errors=errors+1;
        end
        if ($signed(acc_pitch_out) !== 16'sd473) begin
            $display("ERROR acc_pitch: %0d", $signed(acc_pitch_out)); errors=errors+1;
        end
        if ($signed(gyro_pitch_out) !== -16'sd164) begin
            $display("ERROR gyro_pitch: %0d", $signed(gyro_pitch_out)); errors=errors+1;
        end
        if (errors == 0) $display("PASS: parser decodifica correctamente una trama valida.");

        @(negedge clk); packet_ready = 1'b1;
        @(negedge clk); packet_ready = 1'b0;
        send_frame(1'b1);
        repeat (3) @(negedge clk);
        if (packet_valid !== 1'b0 || frame_error !== 1'b1) begin
            $display("ERROR: CRC incorrecto no fue descartado correctamente.");
            errors = errors + 1;
        end
        if (errors == 0) $display("PASS: trama con CRC incorrecto descartada.");
        else $display("FAIL: %0d errores en parser.", errors);
        $finish;
    end

    initial begin
        #1000000;
        $display("TIMEOUT en tb_imu_uart_packet_rx");
        $finish;
    end
endmodule
