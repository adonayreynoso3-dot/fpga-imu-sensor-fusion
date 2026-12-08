# Coprocesador RTL de Fusión Sensorial IMU en FPGA (DE2i-150)

![FPGA](https://img.shields.io/badge/FPGA-Intel%20Cyclone%20IV%20GX-0071C5?style=for-the-badge&logo=intel)
![HDL](https://img.shields.io/badge/HDL-Verilog--2001-E67E22?style=for-the-badge)
![Quartus](https://img.shields.io/badge/Síntesis-Quartus%20Prime-005A9C?style=for-the-badge)
![QuestaSim](https://img.shields.io/badge/Simulación-QuestaSim-2E8B57?style=for-the-badge)
![Python](https://img.shields.io/badge/HIL-Python%203-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MATLAB](https://img.shields.io/badge/Validación-MATLAB-ED6A1A?style=for-the-badge)

> **Estimación de orientación (Roll y Pitch) en tiempo real mediante arquitectura FSMD en punto fijo sin multiplicadores DSP, implementada en una tarjeta Terasic DE2i-150 y validada mediante simulación RTL, pruebas Hardware-in-the-Loop (HIL) y modelo de referencia en MATLAB.**

---

## Resumen Ejecutivo del Sistema

| Parámetro | Especificación |
| :--- | :--- |
| **Tarjeta Objetivo** | Terasic DE2i-150 (`Intel Cyclone IV GX EP4CGX150DF31C7`) |
| **Reloj Base del Sistema** | $50\text{ MHz}$ (con restricciones temporales en `.sdc`) |
| **Lenguaje de Descripción** | Verilog-2001 sintetizable (arquitectura **FSMD**) |
| **Aritmética** | Punto fijo con signo (`Q9.15` / `Q9.6` / enteros de 16 bits, libre de DSPs) |
| **Procesamiento de Señal** | Filtro FIR de suma corrediza + filtro complementario (acelerómetro + giroscopio) |
| **Comunicación Serial** | UART RS-232 (recepción de tramas IMU y envío de telemetría *Roll/Pitch*) |
| **Entorno de Verificación** | QuestaSim / ModelSim, Python (`PySerial`) y MATLAB (*Golden Model*) |

---

## Arquitectura del Coprocesador

El diseño separa la **unidad de control** (`imu_controller`) de la **ruta de datos** (`imu_datapath`) dentro de `imu_fusion_core`, reutilizando recursos de cómputo de forma secuencial para calcular *Roll* y *Pitch* a partir de las tramas recibidas por UART en `imu_fusion_de2i150`.

```mermaid
flowchart LR
    subgraph PC["PC Host (Python / MATLAB)"]
        CSV["Tramas IMU (CSV / Serial)"]
        LOG["Registro de Resultados & RMSE"]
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

    CSV -->|"UART RX"| RX
    RX -->|"Muestras 16-bit con signo"| CORE
    CORE -->|"Roll / Pitch estimados"| TX
    TX -->|"UART TX"| LOG
