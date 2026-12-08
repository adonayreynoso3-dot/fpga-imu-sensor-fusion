%% Comparacion de resultados FPGA vs referencia MATLAB (aritmetica signed)
% Entradas:
%   fpga_results.csv: salida de python/send_imu_frames.py
%   matlab_reference.csv: columnas roll_ref_lsb,pitch_ref_lsb en el MISMO
%       orden de muestras y cuantizadas al mismo formato signed de 16 bits.
%
% Importante:
%   - No emparejar solamente por SEQ: el contador UART vuelve a cero cada 256.
%   - Ambos archivos deben corresponder a las mismas muestras y condiciones
%     iniciales. Si hay muestras perdidas, primero alinear los datos.
%   - Para obtener RMSE en grados, establecer LSB_PER_DEG con la escala real
%     derivada del modelo MATLAB original. NaN deja las métricas en LSB.

clear; clc;

FPGA_FILE = 'fpga_results.csv';
MATLAB_FILE = 'matlab_reference.csv';
LSB_PER_DEG = 256;
fpga = readtable(FPGA_FILE);
ref  = readtable(MATLAB_FILE);

required_fpga = {'sample','roll_fpga_lsb','pitch_fpga_lsb'};
required_ref  = {'roll_ref_lsb','pitch_ref_lsb'};
assert(all(ismember(required_fpga, fpga.Properties.VariableNames)), ...
    'fpga_results.csv no contiene las columnas requeridas.');
assert(all(ismember(required_ref, ref.Properties.VariableNames)), ...
    'matlab_reference.csv debe tener roll_ref_lsb y pitch_ref_lsb.');

n = min(height(fpga), height(ref));
assert(n > 0, 'No hay muestras para comparar.');
if height(fpga) ~= height(ref)
    warning('Longitudes distintas: se compararan solo las primeras %d muestras.', n);
end

roll_fpga  = double(fpga.roll_fpga_lsb(1:n));
pitch_fpga = double(fpga.pitch_fpga_lsb(1:n));
roll_ref   = double(ref.roll_ref_lsb(1:n));
pitch_ref  = double(ref.pitch_ref_lsb(1:n));

err_roll  = roll_fpga - roll_ref;
err_pitch = pitch_fpga - pitch_ref;
rmse_roll_lsb  = sqrt(mean(err_roll.^2));
rmse_pitch_lsb = sqrt(mean(err_pitch.^2));
mae_roll_lsb   = mean(abs(err_roll));
mae_pitch_lsb  = mean(abs(err_pitch));
max_roll_lsb   = max(abs(err_roll));
max_pitch_lsb  = max(abs(err_pitch));

fprintf('\nMuestras comparadas: %d\n', n);
fprintf('ROLL  RMSE = %.6f LSB | MAE = %.6f LSB | max|e| = %.0f LSB\n', ...
    rmse_roll_lsb, mae_roll_lsb, max_roll_lsb);
fprintf('PITCH RMSE = %.6f LSB | MAE = %.6f LSB | max|e| = %.0f LSB\n', ...
    rmse_pitch_lsb, mae_pitch_lsb, max_pitch_lsb);

if isfinite(LSB_PER_DEG) && LSB_PER_DEG > 0
    fprintf('\nRMSE Roll  = %.6f grados\n', rmse_roll_lsb / LSB_PER_DEG);
    fprintf('RMSE Pitch = %.6f grados\n', rmse_pitch_lsb / LSB_PER_DEG);
else
    fprintf(['\nRMSE en grados omitido: define LSB_PER_DEG con el factor real de ' ...
             'tu modelo original.\n']);
end

sample = (0:n-1).';
comparison = table(sample, roll_ref, roll_fpga, err_roll, ...
    pitch_ref, pitch_fpga, err_pitch, ...
    'VariableNames', {'sample','roll_ref_lsb','roll_fpga_lsb','roll_error_lsb', ...
    'pitch_ref_lsb','pitch_fpga_lsb','pitch_error_lsb'});
writetable(comparison, 'comparacion_fpga_matlab.csv');

figure('Name','Comparacion Roll');
plot(sample, roll_ref, 'LineWidth', 1.1); hold on;
plot(sample, roll_fpga, '--', 'LineWidth', 1.0);
grid on; xlabel('Muestra'); ylabel('Roll (LSB)');
legend('Referencia MATLAB','FPGA','Location','best');
title('Comparacion de Roll');

figure('Name','Comparacion Pitch');
plot(sample, pitch_ref, 'LineWidth', 1.1); hold on;
plot(sample, pitch_fpga, '--', 'LineWidth', 1.0);
grid on; xlabel('Muestra'); ylabel('Pitch (LSB)');
legend('Referencia MATLAB','FPGA','Location','best');
title('Comparacion de Pitch');

figure('Name','Error de cuantizacion');
plot(sample, err_roll); hold on; plot(sample, err_pitch);
grid on; xlabel('Muestra'); ylabel('Error (LSB)');
legend('Error Roll','Error Pitch','Location','best');
title('Error FPGA - referencia MATLAB');
