`timescale 1ns/1ps

// Nucleo del coprocesador: controlador + datapath.
module imu_fusion_core #(
    parameter integer DATA_W = 16,
    parameter integer GYRO_SHIFT = 8,
    parameter integer COMPLEMENT_SHIFT = 4
)(
    input  wire                     clk,
    input  wire                     rst,
    input  wire                     sample_valid,
    output wire                     sample_ready,
    input  wire signed [DATA_W-1:0] acc_roll_in,
    input  wire signed [DATA_W-1:0] gyro_roll_in,
    input  wire signed [DATA_W-1:0] acc_pitch_in,
    input  wire signed [DATA_W-1:0] gyro_pitch_in,
    output wire                     busy,
    output wire                     result_valid,
    output wire signed [DATA_W-1:0] roll_est_out,
    output wire signed [DATA_W-1:0] pitch_est_out
);
    wire shift_en;
    wire axis_sel;
    wire [1:0] alu_op;
    wire wr_fir, wr_gyro, wr_est_roll, wr_est_pitch;
    wire done;

    imu_controller u_controller (
        .clk(clk), .rst(rst), .sample_valid(sample_valid),
        .sample_ready(sample_ready), .busy(busy), .done(done),
        .shift_en(shift_en), .axis_sel(axis_sel), .alu_op(alu_op),
        .wr_fir(wr_fir), .wr_gyro(wr_gyro),
        .wr_est_roll(wr_est_roll), .wr_est_pitch(wr_est_pitch)
    );

    imu_datapath #(
        .DATA_W(DATA_W),
        .GYRO_SHIFT(GYRO_SHIFT),
        .COMPLEMENT_SHIFT(COMPLEMENT_SHIFT)
    ) u_datapath (
        .clk(clk), .rst(rst), .shift_en(shift_en), .axis_sel(axis_sel),
        .alu_op(alu_op), .wr_fir(wr_fir), .wr_gyro(wr_gyro),
        .wr_est_roll(wr_est_roll), .wr_est_pitch(wr_est_pitch),
        .acc_roll_in(acc_roll_in), .gyro_roll_in(gyro_roll_in),
        .acc_pitch_in(acc_pitch_in), .gyro_pitch_in(gyro_pitch_in),
        .roll_est_out(roll_est_out), .pitch_est_out(pitch_est_out)
    );

    assign result_valid = done;
endmodule

