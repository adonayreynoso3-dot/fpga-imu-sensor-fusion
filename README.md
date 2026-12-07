# Real-Time IMU Sensor Fusion Core on FPGA (FSMD + CORDIC)

[![Hardware](https://img.shields.io/badge/FPGA-Intel%20Cyclone%20IV%20(DE2i--150)-blue.svg)]()
[![HDL](https://img.shields.io/badge/Language-Verilog--2001-green.svg)]()
[![Verification](https://img.shields.io/badge/Simulation-ModelSim%20%2F%20Questa-orange.svg)]()
[![Golden Model](https://img.shields.io/badge/Validation-MATLAB%20%26%20Python-lightgrey.svg)]()

Arquitectura digital sintetizable en **Verilog** para la estimación de actitud en tiempo real (**Roll** y **Pitch**) a partir de sensores inerciales de 6 grados de libertad (acelerómetro y giroscopio). El diseño implementa una arquitectura **FSMD** (*Finite State Machine with Datapath*) completamente libre de multiplicadores (*multiplierless*), operando en aritmética de punto fijo (`Q9.15` / `Q9.6`) sobre una tarjeta **Terasic DE2i-150**.

---

## Características Principales de Ingeniería

* **Arquitectura FSMD de Alta Frecuencia ($F_{\max}$):** Separación estricta entre control (`imu_fsm.v`, 21 estados) y ruta de datos (`imu_datapath.v`), limitando la profundidad lógica a un máximo de ~3 sumadores encadenados por ciclo de reloj.
* **Cálculo Trigonométrico sin DSPs (`imu_cordic.v`):** Coprocesador CORDIC iterativo (16 iteraciones) en modo *vectoring* con pre-rotación de cuadrante para el cálculo exacto de $\text{atan2}(y, x)$ y norma euclidiana $\Vert{}\mathbf{a}\Vert{}$.
* **Acondicionamiento y Rechazo de Perturbaciones:**
  * **Filtro FIR de Suma Corrediza:** Promedio móvil de 4 muestras ($2^{\text{FIR\_LOG2N}}$) mediante desplazamientos aritméticos con extensión de signo y bits de guarda (`GUARD = 6`).
  * **Accelerometer Gating (Compuerta de Confianza):** Detección dinámica de aceleraciones externas no gravitacionales ($\vert{}\Vert{}\mathbf{a}\Vert{} - 1g\vert{} > \text{tol}$) para aislar la estimación angular ante vibraciones o impactos.
  * **Filtro Complementario con Estimador PI de Bias:** Calibración automática inicial (512 muestras) y seguimiento continuo de la deriva del giroscopio con amortiguamiento crítico ($K_p = 2^{-7}, K_i = 2^{-16}$).
* **Verificación Hardware-in-the-Loop (HIL) y Golden Model:** Flujo completo de validación mediante testbenches en Questa/ModelSim, inyección de tramas por UART desde Python y comparación de error cuadrático medio (RMSE) contra referencia en punto flotante en MATLAB.

---

## Arquitectura del Sistema

```text
                  +-------------------------------------------------------+
                  |                   imu_fusion_top                      |
                  |                                                       |
 [ax,ay,az,gx,gy] |  +-------------+    +------------------------------+  |  [roll_q96]
----------------->|->|  imu_fsm    |===>|         imu_datapath         |--|->[pitch_q96]
  start_sample    |  | (21 States) |    | FIR -> CORDIC -> Gate -> PI  |  |  [status]
  recal           |  +-------------+    +--------------+---------------+  |  done_sample
                  |                                    ^                  |
                  |                                    v                  |
                  |                            +---------------+          |
                  |                            |  imu_cordic   |          |
                  |                            | (16-iter Q9.15)|         |
                  |                            +---------------+          |
                  +-------------------------------------------------------+
