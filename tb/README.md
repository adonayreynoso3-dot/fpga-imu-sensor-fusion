# Entorno de Verificación y Testbenches (`tb/`)

Contiene los bancos de pruebas (*testbenches*) en Verilog y el script de automatización para verificar la funcionalidad del sistema en **QuestaSim / ModelSim** antes de la síntesis en FPGA.

## Descripción de Archivos

| Archivo | Propósito |
| :--- | :--- |
| `tb_imu_fusion_core.v` | Testbench principal del núcleo de fusión sensorial. Inyecta estímulos de acelerómetro y giroscopio para validar convergencia, latencia y estabilidad de *Roll* y *Pitch*. |
| `tb_imu_uart_packet_rx.v` | Verifica el correcto ensamblado de tramas de 16 bits y la detección de encabezados/errores en el receptor de paquetes UART. |
| `tb_uart_loopback.v` | Prueba de integridad de la capa física serial conectando `uart_tx` directamente con `uart_rx`. |
| `run_questa.do` | Script TCL para compilar automáticamente todos los módulos RTL y testbenches, y lanzar la simulación en un solo comando. |

## Cómo ejecutar la simulación
En la consola de QuestaSim/ModelSim, ubicándose dentro de esta carpeta (`tb/`):
```tcl
do run_questa.do
