`timescale 1ns/1ps

// Datapath de fusion sensorial IMU.
// Conserva la interfaz de control del modulo original, pero amplia las
// operaciones internas para evitar truncamientos antes de tiempo.
module imu_datapath #(
    parameter integer DATA_W = 16,
    parameter integer GYRO_SHIFT = 8,
    parameter integer COMPLEMENT_SHIFT = 4
)(
    input  wire                     clk,
    input  wire                     rst,       // Reset activo en alto
    input  wire                     shift_en,
    input  wire                     axis_sel,  // 0 = Roll, 1 = Pitch
    input  wire [1:0]               alu_op,
    input  wire                     wr_fir,
    input  wire                     wr_gyro,
    input  wire                     wr_est_roll,
    input  wire                     wr_est_pitch,
    input  wire signed [DATA_W-1:0] acc_roll_in,
    input  wire signed [DATA_W-1:0] gyro_roll_in,
    input  wire signed [DATA_W-1:0] acc_pitch_in,
    input  wire signed [DATA_W-1:0] gyro_pitch_in,
    output reg  signed [DATA_W-1:0] roll_est_out,
    output reg  signed [DATA_W-1:0] pitch_est_out
);

    // Historial de cuatro muestras para cada eje.
    reg signed [DATA_W-1:0] r_acc0, r_acc1, r_acc2, r_acc3;
    reg signed [DATA_W-1:0] p_acc0, p_acc1, p_acc2, p_acc3;

    // Registros de captura de giroscopio.
    reg signed [DATA_W-1:0] r_gyro_reg, p_gyro_reg;

    // Registros compartidos por el eje que se procesa actualmente.
    reg signed [DATA_W-1:0] acc_fir_reg;
    reg signed [DATA_W-1:0] gyro_int_reg;

    wire signed [DATA_W-1:0] mux_acc0, mux_acc1, mux_acc2, mux_acc3;
    wire signed [DATA_W-1:0] mux_gyro;
    wire signed [DATA_W-1:0] mux_est_prev;

    // La suma de cuatro numeros signed de DATA_W bits necesita DATA_W+2 bits.
    wire signed [DATA_W+1:0] acc0_ext, acc1_ext, acc2_ext, acc3_ext;
    wire signed [DATA_W+1:0] fir_sum;
    wire signed [DATA_W+1:0] gyro_ext, est_ext, gyro_step_ext;
    wire signed [DATA_W+1:0] gyro_int_ext, acc_fir_ext;
    wire signed [DATA_W+1:0] fusion_delta_ext, fusion_diff_ext;
    wire signed [DATA_W+1:0] fusion_result_ext;

    reg  signed [DATA_W+1:0] alu_calc;
    wire signed [DATA_W-1:0] alu_out;

    assign mux_acc0     = (axis_sel == 1'b0) ? r_acc0     : p_acc0;
    assign mux_acc1     = (axis_sel == 1'b0) ? r_acc1     : p_acc1;
    assign mux_acc2     = (axis_sel == 1'b0) ? r_acc2     : p_acc2;
    assign mux_acc3     = (axis_sel == 1'b0) ? r_acc3     : p_acc3;
    assign mux_gyro     = (axis_sel == 1'b0) ? r_gyro_reg : p_gyro_reg;
    assign mux_est_prev = (axis_sel == 1'b0) ? roll_est_out : pitch_est_out;

    assign acc0_ext = {{2{mux_acc0[DATA_W-1]}}, mux_acc0};
    assign acc1_ext = {{2{mux_acc1[DATA_W-1]}}, mux_acc1};
    assign acc2_ext = {{2{mux_acc2[DATA_W-1]}}, mux_acc2};
    assign acc3_ext = {{2{mux_acc3[DATA_W-1]}}, mux_acc3};
    assign fir_sum = acc0_ext + acc1_ext + acc2_ext + acc3_ext;

    assign gyro_ext = {{2{mux_gyro[DATA_W-1]}}, mux_gyro};
    assign est_ext  = {{2{mux_est_prev[DATA_W-1]}}, mux_est_prev};
    assign gyro_step_ext = gyro_ext >>> GYRO_SHIFT;

    assign gyro_int_ext = {{2{gyro_int_reg[DATA_W-1]}}, gyro_int_reg};
    assign acc_fir_ext  = {{2{acc_fir_reg[DATA_W-1]}}, acc_fir_reg};
    assign fusion_delta_ext = gyro_int_ext - acc_fir_ext;
    assign fusion_diff_ext = fusion_delta_ext >>> COMPLEMENT_SHIFT;
    assign fusion_result_ext = gyro_int_ext - fusion_diff_ext;

    // Saturacion signed explicita. Evita wrap-around en integracion y fusion.
    function signed [DATA_W-1:0] sat16;
        input signed [DATA_W+1:0] value;
        reg signed [DATA_W+1:0] max_value;
        reg signed [DATA_W+1:0] min_value;
        begin
            max_value = {{2{1'b0}}, 1'b0, {(DATA_W-1){1'b1}}};
            min_value = {{2{1'b1}}, 1'b1, {(DATA_W-1){1'b0}}};
            if (value > max_value)
                sat16 = {1'b0, {(DATA_W-1){1'b1}}};
            else if (value < min_value)
                sat16 = {1'b1, {(DATA_W-1){1'b0}}};
            else
                sat16 = value[DATA_W-1:0];
        end
    endfunction

    // ALU combinacional compartida: promedio FIR, prediccion y correccion.
    always @(*) begin
        case (alu_op)
            2'b01:   alu_calc = fir_sum >>> 2;
            2'b10:   alu_calc = est_ext + gyro_step_ext;
            2'b11:   alu_calc = fusion_result_ext;
            default: alu_calc = {(DATA_W+2){1'b0}};
        endcase
    end

    assign alu_out = sat16(alu_calc);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            r_acc0 <= 0; r_acc1 <= 0; r_acc2 <= 0; r_acc3 <= 0;
            p_acc0 <= 0; p_acc1 <= 0; p_acc2 <= 0; p_acc3 <= 0;
            r_gyro_reg <= 0;
            p_gyro_reg <= 0;
            acc_fir_reg <= 0;
            gyro_int_reg <= 0;
            roll_est_out <= 0;
            pitch_est_out <= 0;
        end else begin
            if (shift_en) begin
                r_acc0 <= acc_roll_in;
                r_acc1 <= r_acc0;
                r_acc2 <= r_acc1;
                r_acc3 <= r_acc2;
                r_gyro_reg <= gyro_roll_in;

                p_acc0 <= acc_pitch_in;
                p_acc1 <= p_acc0;
                p_acc2 <= p_acc1;
                p_acc3 <= p_acc2;
                p_gyro_reg <= gyro_pitch_in;
            end

            if (wr_fir)
                acc_fir_reg <= alu_out;

            if (wr_gyro)
                gyro_int_reg <= alu_out;

            if (wr_est_roll)
                roll_est_out <= alu_out;

            if (wr_est_pitch)
                pitch_est_out <= alu_out;
        end
    end

endmodule
