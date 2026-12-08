# Proyecto de Síntesis — Intel Quartus Prime (`quartus/`)

Archivos de configuración, asignación de pines físicos y restricciones de tiempo para sintetizar e implementar el diseño en la tarjeta **Terasic DE2i-150 (Cyclone IV GX)**.

## Descripción de Archivos

| Archivo | Propósito |
| :--- | :--- |
| `imu_fusion_de2i150.qpf` | Archivo principal del proyecto de Intel Quartus Prime. |
| `imu_fusion_de2i150.qsf` | *Quartus Settings File*: define la familia de FPGA (`EP4CGX150DF31C7`), la lista de archivos fuente RTL y la asignación física de pines (reloj de 50 MHz, UART, botones y LEDs). |
| `imu_fusion_de2i150.sdc` | *Synopsys Design Constraints*: define las restricciones temporales del reloj base de 50 MHz para el análisis de tiempo estático (Timing Analyzer). |

## Instrucciones de Compilación

1. Abrir `imu_fusion_de2i150.qpf` en **Intel Quartus Prime**.
2. Ejecutar **Start Compilation** (`Ctrl + L`) para generar el archivo de programación (`.sof`).
3. Programar la tarjeta **Terasic DE2i-150** mediante la herramienta **Programmer** vía USB-Blaster.
