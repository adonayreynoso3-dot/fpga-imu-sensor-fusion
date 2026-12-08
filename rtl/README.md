# Módulos RTL Sintetizables (`rtl/`)

Esta carpeta contiene el código fuente en **Verilog-2001** sintetizable para la tarjeta **Terasic DE2i-150 (Intel Cyclone IV)**. El diseño sigue una arquitectura **FSMD** (*Finite State Machine with Datapath*) en aritmética de punto fijo, completamente libre de multiplicadores DSP.

## Descripción de Archivos

| Archivo | Rol en la Arquitectura |
| :--- | :--- |
| `imu_fusion_de2i150.v` | **Top-level físico (Wrapper):** Conecta el reloj de 50 MHz, botones, LEDs de diagnóstico y pines UART de la FPGA DE2i-150 con el núcleo de procesamiento. |
| `imu_fusion_core.v` | **Núcleo de fusión:** Interconecta la unidad de control (`imu_controller`) y la ruta de datos (`imu_datapath`), exponiendo las señales de control y salidas angulares. |
| `imu_controller.v` | **Unidad de Control (FSM):** Máquina de estados finitos que secuencia el muestreo, filtrado, cálculo angular y actualización de registros por cada trama recibida. |
| `imu_datapath.v` | **Ruta de Datos:** Ejecuta las operaciones aritméticas en punto fijo (filtrado FIR, estimación de actitud, compuerta de confianza y filtro complementario). |
| `imu_uart_packet_rx.v` | **Desempaquetador UART:** Recibe bytes seriales y ensambla las palabras firmadas de 16 bits (`ax`, `ay`, `az`, `gx`, `gy`). |
| `imu_uart_packet_tx.v` | **Empaquetador UART:** Serializa los ángulos estimados (*Roll* y *Pitch*) y banderas de estado para enviarlos por telemetría a la PC. |
| `uart_rx.v` | **Receptor Serial:** Transceptor UART asíncrono con sobremuestreo para recepción confiable a 50 MHz. |
| `uart_tx.v` | **Transmisor Serial:** Transceptor UART asíncrono para el envío de bytes hacia el puerto serial. |
