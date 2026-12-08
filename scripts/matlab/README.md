# Validación Numérica en MATLAB (`scripts/matlab/`)

Scripts y conjuntos de datos utilizados para contrastar los resultados en punto fijo de la FPGA (**Terasic DE2i-150**) frente a un modelo de referencia en doble precisión (*Golden Model*) en MATLAB.

## Archivos en esta carpeta

* `compare_fpga_matlab.m`: Carga las salidas de la FPGA y la referencia de MATLAB, calcula el error muestra a muestra, el **RMSE** y genera las gráficas comparativas.
* `fpga_results.csv`: Resultados capturados desde el coprocesador en la FPGA vía UART.
* `matlab_reference.csv`: Serie de referencia calculada en MATLAB para *Roll* y *Pitch*.
* `matlab_reference_template.csv`: Estructura de columnas esperada para exportar nuevas referencias desde MATLAB.
* `comparacion_fpga_matlab.csv`: Tabla consolidada con valores FPGA, referencia y diferencia residual.
* `matlab.mat`: Variables guardadas de sesión en MATLAB.

## Ejecución

1. Abre MATLAB y navega a la carpeta `scripts/matlab/`.
2. Asegúrate de que `fpga_results.csv` y `matlab_reference.csv` estén en el directorio.
3. Ejecuta:
   ```matlab
   compare_fpga_matlab
