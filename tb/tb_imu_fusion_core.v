`timescale 1ns/1ps

module tb_imu_fusion_core;
    reg clk = 1'b0;
    always #10 clk = ~clk; // 50 MHz

    reg rst = 1'b1;
    reg sample_valid = 1'b0;
    wire sample_ready;
    reg signed [15:0] acc_roll_in = 0;
    reg signed [15:0] gyro_roll_in = 0;
    reg signed [15:0] acc_pitch_in = 0;
    reg signed [15:0] gyro_pitch_in = 0;
    wire busy;
    wire result_valid;
    wire signed [15:0] roll_est_out;
    wire signed [15:0] pitch_est_out;

    integer hr0 = 0, hr1 = 0, hr2 = 0;
    integer hp0 = 0, hp1 = 0, hp2 = 0;
    integer model_roll = 0, model_pitch = 0;
    integer avg_r, pred_r, diff_r, exp_r;
    integer avg_p, pred_p, diff_p, exp_p;
    integer signed index;
    integer errors = 0;

    imu_fusion_core dut (
        .clk(clk), .rst(rst),
        .sample_valid(sample_valid), .sample_ready(sample_ready),
        .acc_roll_in(acc_roll_in), .gyro_roll_in(gyro_roll_in),
        .acc_pitch_in(acc_pitch_in), .gyro_pitch_in(gyro_pitch_in),
        .busy(busy), .result_valid(result_valid),
        .roll_est_out(roll_est_out), .pitch_est_out(pitch_est_out)
    );

    function integer sat16;
        input integer signed value;
        begin
            if (value > 32767) sat16 = 32767;
            else if (value < -32768) sat16 = -32768;
            else sat16 = value;
        end
    endfunction

    task automatic send_and_check;
        input integer signed ar;
        input integer signed gr;
        input integer signed ap;
        input integer signed gp;
        begin
            // Modelo de referencia entero: mismo FIR(4) + predictor + 1/16 correction.
            avg_r = (ar + hr0 + hr1 + hr2) >>> 2;
            pred_r = sat16(model_roll + (gr >>> 8));
            diff_r = pred_r - avg_r;
            exp_r = sat16(pred_r - (diff_r >>> 4));

            avg_p = (ap + hp0 + hp1 + hp2) >>> 2;
            pred_p = sat16(model_pitch + (gp >>> 8));
            diff_p = pred_p - avg_p;
            exp_p = sat16(pred_p - (diff_p >>> 4));

            @(negedge clk);
            while (!sample_ready) @(negedge clk);
            acc_roll_in = ar;
            gyro_roll_in = gr;
            acc_pitch_in = ap;
            gyro_pitch_in = gp;
            sample_valid = 1'b1;
            @(negedge clk);
            sample_valid = 1'b0;

            wait (result_valid === 1'b1);
            #1;
            if (roll_est_out !== exp_r[15:0]) begin
                $display("ERROR Roll: esperado=%0d recibido=%0d", exp_r, $signed(roll_est_out));
                errors = errors + 1;
            end
            if (pitch_est_out !== exp_p[15:0]) begin
                $display("ERROR Pitch: esperado=%0d recibido=%0d", exp_p, $signed(pitch_est_out));
                errors = errors + 1;
            end

            model_roll = exp_r;
            model_pitch = exp_p;
            hr2 = hr1; hr1 = hr0; hr0 = ar;
            hp2 = hp1; hp1 = hp0; hp0 = ap;
            @(negedge clk);
        end
    endtask

    initial begin
        $display("====================================================");
        $display("TB IMU FUSION CORE - comprobacion de modelo entero");
        $display("====================================================");
        repeat (5) @(negedge clk);
        rst = 1'b0;

        send_and_check(  80,  2560,  -40, -1280);
        send_and_check( 120,  3072,  -20, -1024);
        send_and_check( 160,  2048,   10,  -512);
        send_and_check( 200,  1024,   40,     0);
        send_and_check( 240,     0,   70,   512);
        send_and_check( 180, -1024,  100,  1024);
        send_and_check( 100, -2048,  130,  1536);
        send_and_check(  20, -1536,  160,  2048);
        send_and_check( -60,  -512,  190,  1024);
        send_and_check(-100,   512,  220,     0);
        send_and_check(-140,  1536,  180, -1024);
        send_and_check(-180,  2560,  120, -2048);

        if (errors == 0)
            $display("PASS: todas las muestras coinciden con el modelo entero.");
        else
            $display("FAIL: %0d discrepancias encontradas.", errors);
        $display("Ultimos resultados: Roll=%0d Pitch=%0d", $signed(roll_est_out), $signed(pitch_est_out));
        $finish;
    end

    initial begin
        #200000;
        $display("TIMEOUT: la simulacion no completo.");
        $finish;
    end
endmodule
