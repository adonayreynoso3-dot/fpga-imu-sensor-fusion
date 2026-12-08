---

### 3. `README.md` Principal Actualizado (Con Todas las Evidencias Visuales)

Copia y pega este bloque en el **`README.md`** principal de tu repositorio. Incluye todas las imágenes de `assets/` organizadas por etapa (arquitectura/pines, simulación QuestaSim y validación FPGA vs. MATLAB/UART)[cite: 13]:

```markdown
# Coprocesador RTL de Fusión Sensorial IMU en FPGA (DE2i-150)

![FPGA](https://img.shields.io/badge/FPGA-Intel%20Cyclone%20IV%20GX-0071C5?style=for-the-badge&logo=intel)
![HDL](https://img.shields.io/badge/HDL-Verilog--2001-E67E22?style=for-the-badge)
![Quartus](https://img.shields.io/badge/Síntesis-Quartus%20Prime-005A9C?style=for-the-badge)
![QuestaSim](https://img.shields.io/badge/Simulación-QuestaSim-2E8B57?style=for-the-badge)
![Python](https://img.shields.io/badge/HIL-Python%203-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MATLAB](https://img.shields.io/badge/Validación-MATLAB-ED6A1A?style=for-the-badge)

> **Coprocesador digital en Verilog-2001 para estimación de orientación (Roll y Pitch) en tiempo real mediante arquitectura FSMD en punto fijo sin multiplicadores DSP, sintetizado en Intel Quartus Prime para la tarjeta Terasic DE2i-150 y validado en QuestaSim, Python (UART) y MATLAB.**

---

## Especificaciones del Sistema

| Parámetro | Detalle |
| :--- | :--- |
| **Tarjeta de Desarrollo** | Terasic DE2i-150 (`Intel Cyclone IV GX EP4CGX150DF31C7`) |
| **Reloj Principal** | $50\text{ MHz}$ (restringido en `quartus/imu_fusion_de2i150.sdc`) |
| **Arquitectura Digital** | **FSMD** (*Finite State Machine with Datapath*) en Verilog-2001 |
| **Aritmética** | Punto fijo con signo sin bloques DSP (sumas, restas y desplazamientos) |
| **Algoritmo de Fusión** | Filtro FIR + filtro complementario (acelerómetro + giroscopio) |
| **Enlace Serial** | UART RS-232 (recepción de tramas IMU y envío de *Roll/Pitch*) |
| **Herramientas de Prueba** | QuestaSim / ModelSim, Python (`PySerial`) y MATLAB |

---

## Arquitectura del Coprocesador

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
