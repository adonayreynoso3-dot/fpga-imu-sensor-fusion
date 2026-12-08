```markdown
# Coprocesador RTL de Fusión Sensorial IMU en FPGA (DE2i-150)

![FPGA](https://img.shields.io/badge/FPGA-Intel%20Cyclone%20IV%20GX-0071C5?style=for-the-badge&logo=intel)
![HDL](https://img.shields.io/badge/HDL-Verilog--2001-E67E22?style=for-the-badge)
![Quartus](https://img.shields.io/badge/Síntesis-Quartus%20Prime-005A9C?style=for-the-badge)
![QuestaSim](https://img.shields.io/badge/Simulación-QuestaSim-2E8B57?style=for-the-badge)
![Python](https://img.shields.io/badge/HIL-Python%203-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MATLAB](https://img.shields.io/badge/Validación-MATLAB-ED6A1A?style=for-the-badge)

> **Coprocesador digital en Verilog-2001 para estimación de orientación (Roll y Pitch) en tiempo real mediante arquitectura FSMD en punto fijo sin multiplicadores DSP, sintetizado en Intel Quartus Prime para la tarjeta Terasic DE2i-150 y validado en QuestaSim, Python (UART) y MATLAB.**[cite: 17, 18]

---

## Especificaciones del Sistema

| Parámetro | Detalle |
| :--- | :--- |
| **Tarjeta de Desarrollo** | Terasic DE2i-150 (`Intel Cyclone IV GX EP4CGX150DF31C7`) |
| **Reloj Principal** | $50\text{ MHz}$ (restringido en `quartus/imu_fusion_de2i150.sdc`) |
| **Arquitectura Digital** | **FSMD** (*Finite State Machine with Datapath*) en Verilog-2001 |
| **Aritmética** | Punto fijo con signo sin bloques DSP (sumas, restas y desplazamientos aritméticos `>>>`) |
| **Algoritmo de Fusión** | Filtro FIR de promedio móvil de 4 muestras + filtro complementario (acelerómetro + giroscopio) |
| **Enlace Serial** | UART RS-232 (recepción de tramas IMU de 16 bits con signo y retorno de *Roll/Pitch*) |
| **Herramientas de Prueba** | QuestaSim / ModelSim, Python (`PySerial`) y MATLAB |[cite: 17, 18]

---

## Arquitectura del Coprocesador

El diseño separa la lógica de control (`imu_controller`) de la ruta de datos (`imu_datapath`) dentro de `imu_fusion_core`, reutilizando una ALU compartida mediante multiplexores (`axis_sel`, `alu_op`) para procesar *Roll* y *Pitch* de forma secuencial y ahorrar recursos lógicos en la FPGA[cite: 17, 18].

```mermaid
flowchart LR
    subgraph PC["PC Host (Python / MATLAB)"]
        IN["Tramas IMU (CSV / Serial)"]
        OUT["Roll / Pitch & Análisis RMSE"]
    end

    subgraph FPGA["Terasic DE2i-150 — imu_fusion_de2i150"]
        RX["uart_rx + imu_uart_packet_rx"]
        subgraph CORE["imu_fusion_core (FSMD)"]
            FSM["imu_controller (FSM)"]
            DP["imu_datapath (FIR + Filtro Complementario)"]
            FSM <--> DP
        end
        TX["imu_uart_packet_tx + uart_tx"]
    end

    IN -->|"UART RX"| RX
    RX -->|"Datos 16-bit con signo"| CORE
    CORE -->|"Ángulos estimados"| TX
    TX -->|"UART TX"| OUT

```

### Organización del Repositorio

| Ruta | Contenido | Enlace |
| --- | --- | --- |
| **`rtl/`** | Módulos RTL sintetizables: top-level `imu_fusion_de2i150.v`, `imu_fusion_core.v`, `imu_controller.v`, `imu_datapath.v`, paquetes UART y `uart_rx.v` / `uart_tx.v`. | [Abrir `rtl/](https://www.google.com/search?q=rtl/)` |
| **`tb/`** | Testbenches `tb_imu_fusion_core.v`, `tb_imu_uart_packet_rx.v`, `tb_uart_loopback.v` y script `run_questa.do`. | [Abrir `tb/](https://www.google.com/search?q=tb/)` |
| **`quartus/`** | Proyecto Quartus Prime (`.qpf`), asignación de pines (`.qsf`) y restricciones de reloj (`.sdc`). | [Abrir `quartus/](https://www.google.com/search?q=quartus/)` |
| **`scripts/python/`** | Scripts de comunicación serial (`send_imu_frames.py`, `hex4_to_csv.py`, `demo_synthetic.csv`, `requirements.txt`). | [Abrir `scripts/python/](https://www.google.com/search?q=scripts/python/)` |
| **`scripts/matlab/`** | Modelo de referencia (`compare_fpga_matlab.m`), archivos `.csv` y comparación numérica. | [Abrir `scripts/matlab/](https://www.google.com/search?q=scripts/matlab/)` |
| **`docs/`** | Reporte técnico en PDF, presentación en PDF, `FORMATOS_Y_PROTOCOLO.md` y `Resultados.txt`. | [Abrir `docs/](https://www.google.com/search?q=docs/)` |
| **`assets/`** | Diagramas RTL/FSM, capturas de simulación, asignación de pines y gráficas de resultados. | [Abrir `assets/](https://www.google.com/search?q=assets/)` |

---

## Guía Rápida de Reproducción

1. **Simulación en QuestaSim:** abre la carpeta `tb/` y ejecuta `vsim -do run_questa.do` (para depuración completa de señales internas y corrida hasta el final en consola, utiliza `vsim -voptargs=+acc work.tb_imu_fusion_core`, `add wave -r /*` y `run -all`).
2. **Síntesis en Quartus Prime:** abre `quartus/imu_fusion_de2i150.qpf`, compila (`Ctrl + L`), revisa *Timing Analyzer* y programa el `.sof` en la DE2i-150 mediante USB-Blaster.
3. **Prueba HIL con Python:** ejecuta `python scripts/python/send_imu_frames.py COM5 scripts/python/demo_synthetic.csv --output fpga_results.csv` (ajustando el puerto `COM`).
4. **Comparación en MATLAB:** corre `scripts/matlab/compare_fpga_matlab.m` para evaluar el error frente al modelo de referencia en punto flotante y obtener métricas como RMSE y MAE.



---

## Evidencia Visual del Diseño y Validación

### 1. Arquitectura RTL, FSM y Pines en DE2i-150

| Top-Level RTL (Quartus) | Núcleo FSMD (`imu_fusion_core`) |
| --- | --- |
|  |  |

| FSM Transmisor UART (`packet_tx`) | Asignación de Pines DE2i-150 |
| --- | --- |
|  |  |

### 2. Simulación en QuestaSim y Respuesta por UART

| Forma de Onda: Núcleo de Fusión | Forma de Onda: Receptor UART |
| --- | --- |
|  |  |

| Consola QuestaSim (`PASS`) | Telemetría FPGA vía UART (PowerShell) |
| --- | --- |
|  |  |

### 3. Validación Numérica: FPGA vs. Modelo de Referencia en MATLAB

| Seguimiento de Roll | Seguimiento de Pitch |
| --- | --- |
|  |  |

---

## Autores y Contexto Académico

* **Institución:** Universidad de Guadalajara — Centro Universitario de Ciencias Exactas e Ingenierías (**CUCEI**)
* **Carrera:** Ingeniería en Robótica
* **Asignatura:** Programación de Sistemas Reconfigurables
* **Profesor:** Héctor Hernández Hernández
* **Autores:**
* **Adonay Reynoso Jaimes** ([@Adonay0510](https://www.google.com/search?q=https://github.com/Adonay0510))
* **José Ernesto Villaseñor Topete**


* **Lugar y Año:** Guadalajara, Jalisco, México — 2026



```

```
