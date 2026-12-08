`timescale 1ns/1ps

// Controlador FSM para reutilizar una sola ALU en Roll y Pitch.
module imu_controller(
    input  wire clk,
    input  wire rst,
    input  wire sample_valid,
    output wire sample_ready,
    output reg  busy,
    output reg  done,
    output reg  shift_en,
    output reg  axis_sel,
    output reg  [1:0] alu_op,
    output reg  wr_fir,
    output reg  wr_gyro,
    output reg  wr_est_roll,
    output reg  wr_est_pitch
);

    localparam [3:0] ST_IDLE      = 4'd0;
    localparam [3:0] ST_R_FIR     = 4'd1;
    localparam [3:0] ST_R_GYRO    = 4'd2;
    localparam [3:0] ST_R_FUSION  = 4'd3;
    localparam [3:0] ST_P_FIR     = 4'd4;
    localparam [3:0] ST_P_GYRO    = 4'd5;
    localparam [3:0] ST_P_FUSION  = 4'd6;
    localparam [3:0] ST_DONE      = 4'd7;

    reg [3:0] state;

    assign sample_ready = (state == ST_IDLE);

    // Decodificacion Moore de las senales de control.
    always @(*) begin
        busy          = 1'b1;
        done          = 1'b0;
        shift_en      = 1'b0;
        axis_sel      = 1'b0;
        alu_op        = 2'b00;
        wr_fir        = 1'b0;
        wr_gyro       = 1'b0;
        wr_est_roll   = 1'b0;
        wr_est_pitch  = 1'b0;

        case (state)
            ST_IDLE: begin
                busy = 1'b0;
                if (sample_valid)
                    shift_en = 1'b1;
            end
            ST_R_FIR: begin
                axis_sel = 1'b0;
                alu_op   = 2'b01;
                wr_fir   = 1'b1;
            end
            ST_R_GYRO: begin
                axis_sel = 1'b0;
                alu_op   = 2'b10;
                wr_gyro  = 1'b1;
            end
            ST_R_FUSION: begin
                axis_sel    = 1'b0;
                alu_op      = 2'b11;
                wr_est_roll = 1'b1;
            end
            ST_P_FIR: begin
                axis_sel = 1'b1;
                alu_op   = 2'b01;
                wr_fir   = 1'b1;
            end
            ST_P_GYRO: begin
                axis_sel = 1'b1;
                alu_op   = 2'b10;
                wr_gyro  = 1'b1;
            end
            ST_P_FUSION: begin
                axis_sel     = 1'b1;
                alu_op       = 2'b11;
                wr_est_pitch = 1'b1;
            end
            ST_DONE: begin
                busy = 1'b0;
                done = 1'b1;
            end
            default: begin
                busy = 1'b0;
            end
        endcase
    end

    // La captura de las muestras ocurre en el mismo flanco que acepta
    // sample_valid. El siguiente estado ya opera sobre el historial actualizado.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= ST_IDLE;
        end else begin
            case (state)
                ST_IDLE:     if (sample_valid) state <= ST_R_FIR;
                ST_R_FIR:    state <= ST_R_GYRO;
                ST_R_GYRO:   state <= ST_R_FUSION;
                ST_R_FUSION: state <= ST_P_FIR;
                ST_P_FIR:    state <= ST_P_GYRO;
                ST_P_GYRO:   state <= ST_P_FUSION;
                ST_P_FUSION: state <= ST_DONE;
                ST_DONE:     state <= ST_IDLE;
                default:     state <= ST_IDLE;
            endcase
        end
    end
endmodule
