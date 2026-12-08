# Coprocesador RTL de Fusión Sensorial IMU en FPGA (DE2i-150)

![FPGA](https://img.shields.io/badge/FPGA-Intel%20Cyclone%20IV%20GX-0071C5?style=flat-square&logo=intel)
![HDL](https://img.shields.io/badge/HDL-Verilog--2001-orange?style=flat-square)
![Quartus](https://img.shields.io/badge/Síntesis-Intel%20Quartus%20Prime-005A9C?style=flat-square)
![QuestaSim](https://img.shields.io/badge/Simulación-QuestaSim-2E8B57?style=flat-square)
![Python](https://img.shields.io/badge/HIL-Python%203%20%7C%20PySerial-3776AB?style=flat-square&logo=python&logoColor=white)
![MATLAB](https://img.shields.io/badge/Validación-MATLAB-ED6A1A?style=flat-square)

Diseño, simulación, síntesis y validación *Hardware-in-the-Loop* (HIL) de un **coprocesador RTL de fusión sensorial IMU** (filtro FIR + filtro complementario) implementado en **Verilog-2001** para la tarjeta **Terasic DE2i-150 (Intel Cyclone IV GX `EP4CGX150DF31C7`)**.

El sistema estima en tiempo real los ángulos de orientación **Roll** y **Pitch** en aritmética de punto fijo, eliminando la dependencia de bloques DSP y validando su precisión frente a un modelo de referencia (*Golden Model*) en doble precisión en MATLAB.

---

## Características Principales

* **Arquitectura FSMD (*Finite State Machine with Datapath*):** Separación estricta entre la unidad de control secuencial (`imu_controller`) y la ruta de datos aritmética (`imu_datapath`), reutilizando recursos para procesar ambos ejes (*Roll* y *Pitch*) con bajo consumo lógico.
* **Aritmética de Punto Fijo sin DSP:** Implementación mediante sumas, restas y desplazamientos binarios, optimizada para síntesis en FPGA.
* **Filtrado y Fusión Sensorial:** Pre-filtrado FIR para atenuación de ruido de alta frecuencia combinado con un filtro complementario para fusión de acelerómetro y giroscopio.
* **Interfaz Serial UART (RS-232):** Recepción de tramas de 16 bits con signo desde una PC y retorno de telemetría angular en tiempo real.
* **Verificación Integral:** Validado en tres niveles: simulación RTL en **QuestaSim**, síntesis e implementación física en **Intel Quartus Prime** y pruebas HIL con **Python + MATLAB**.

---

## Estructura del Repositorio

```text
fpga-imu-sensor-fusion/
├── rtl/                  # Código fuente sintetizable en Verilog-2001 (FSMD + UART)
├── tb/                   # Testbenches de verificación y script de simulación QuestaSim
├── quartus/              # Proyecto Intel Quartus Prime (.qpf, .qsf, .sdc) para DE2i-150
├── scripts/
│   ├── python/           # Telemetría serial HIL (envío de tramas CSV y captura)
│   └── matlab/           # Modelo de referencia, cálculo de RMSE y gráficas de error
└── docs/                 # Reporte técnico, presentación y especificación del protocolo
