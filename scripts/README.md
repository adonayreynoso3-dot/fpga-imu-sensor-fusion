# Scripts de Telemetría y Validación Cruzada (`scripts/`)

Herramientas en **Python** y **MATLAB** utilizadas para la comunicación Hardware-in-the-Loop (HIL) con la FPGA vía UART y la validación numérica (*Golden Model*) contra punto flotante.

## 1. Telemetría en Tiempo Real (`python/`)
* `send_imu_frames.py`: Envía tramas de datos IMU (reales o sintéticas) por puerto serial COM hacia la FPGA y captura la respuesta de *Roll* y *Pitch*.
* `hex4_to_csv.py`: Convierte capturas crudas en formato hexadecimal a archivos `.csv` legibles para análisis.
* `demo_synthetic.csv`: Conjunto de datos sintéticos de prueba para demostración sin sensor físico conectado.
* `requirements.txt`: Dependencias de Python necesarias (`pyserial`, etc.).

**Instalación y uso rápido:**
```bash
pip install -r python/requirements.txt
python python/send_imu_frames.py
