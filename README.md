
<div align="center">

# Coprocesador RTL de Fusión Sensorial IMU en FPGA

### Estimación de orientación Roll/Pitch · Terasic DE2i-150

![FPGA](https://img.shields.io/badge/FPGA-Intel%20Cyclone%20IV%20GX-0071C5?style=for-the-badge&logo=intel)
![HDL](https://img.shields.io/badge/HDL-Verilog--2001-E67E22?style=for-the-badge)
![Quartus](https://img.shields.io/badge/Síntesis-Quartus%20Prime-005A9C?style=for-the-badge)
![QuestaSim](https://img.shields.io/badge/Simulación-QuestaSim-2E8B57?style=for-the-badge)
![Python](https://img.shields.io/badge/Comunicación-Python%203-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MATLAB](https://img.shields.io/badge/Validación-MATLAB-ED6A1A?style=for-the-badge)

**Diseño de un coprocesador digital para procesar mediciones inerciales y estimar los ángulos de orientación Roll y Pitch mediante lógica RTL, aritmética de punto fijo y una arquitectura FSMD.**

[Descripción](#descripción-del-proyecto) ·
[Objetivos](#objetivos) ·
[Arquitectura](#arquitectura-del-sistema) ·
[Resultados](#evidencia-visual-y-resultados) ·
[Verificación](#verificación-y-validación) ·
[Reproducción](#guía-de-reproducción) ·
[Documentación](#documentación-adicional)

</div>

---

# 1. Descripción del proyecto

Este repositorio contiene el desarrollo de un **coprocesador de fusión sensorial IMU implementado en Verilog-2001**, orientado a la estimación de los ángulos **Roll** y **Pitch** a partir de mediciones provenientes de un acelerómetro y un giroscopio.

El diseño está organizado alrededor de una arquitectura **FSMD (Finite State Machine with Datapath)**. La unidad de control coordina las operaciones del camino de datos, mientras que los módulos de comunicación reciben las tramas del equipo anfitrión y transmiten los resultados calculados.

El proyecto está dirigido a una FPGA **Terasic DE2i-150**, basada en el dispositivo **Intel Cyclone IV GX EP4CGX150DF31C7**, y utiliza un reloj principal de **50 MHz**.

La implementación se desarrolla con Intel Quartus Prime y se acompaña de pruebas de simulación en QuestaSim/ModelSim, scripts de comunicación en Python y herramientas de comparación numérica en MATLAB.

Uno de los objetivos de diseño es evitar depender de bloques DSP dedicados para las operaciones aritméticas principales. Por ello, el procesamiento se plantea mediante operaciones compatibles con lógica digital, como sumas, restas y desplazamientos, utilizando representación numérica de punto fijo con signo.

## ¿Qué busca demostrar este proyecto?

- Diseño modular de hardware digital mediante Verilog-2001.
- Separación entre unidad de control y camino de datos.
- Implementación de una arquitectura secuencial FSMD.
- Integración de recepción y transmisión de datos mediante UART.
- Procesamiento de información de acelerómetro y giroscopio.
- Uso de aritmética de punto fijo para hardware.
- Verificación funcional mediante testbenches y simulación.
- Intercambio de datos con herramientas externas utilizando Python.
- Comparación de resultados de la FPGA contra un modelo de referencia en MATLAB.

> **Alcance de los resultados:** las capturas y archivos del repositorio documentan el diseño RTL, la simulación, la comunicación serial y la comparación numérica. La reproducción de cada resultado depende de utilizar los archivos, versiones de herramientas, configuración de pines y hardware indicados en el proyecto.

---

# 2. Objetivos

## 2.1 Objetivo general

Diseñar e integrar un coprocesador digital basado en FPGA que procese información de una unidad de medición inercial (IMU) y estime los ángulos Roll y Pitch, utilizando una arquitectura FSMD en Verilog-2001, aritmética de punto fijo y comunicación serial UART.

## 2.2 Objetivos específicos

1. Definir una arquitectura modular para la recepción, procesamiento y transmisión de datos inerciales.
2. Implementar el sistema de control mediante una máquina de estados finitos.
3. Desarrollar el camino de datos encargado de las operaciones de procesamiento.
4. Integrar los módulos de recepción y transmisión UART.
5. Establecer un formato de intercambio de datos entre el equipo anfitrión y la FPGA.
6. Verificar el comportamiento de los módulos mediante bancos de prueba.
7. Sintetizar el diseño para la tarjeta Terasic DE2i-150 usando Quartus Prime.
8. Utilizar Python para generar o enviar tramas de prueba y recuperar resultados.
9. Comparar las estimaciones obtenidas con una referencia de MATLAB y analizar el error numérico.

---

# 3. Especificaciones del sistema

| Parámetro | Descripción |
|---|---|
| Plataforma FPGA | Terasic DE2i-150 |
| Dispositivo FPGA | Intel Cyclone IV GX EP4CGX150DF31C7 |
| Frecuencia principal | 50 MHz |
| Lenguaje HDL | Verilog-2001 |
| Arquitectura | FSMD (Finite State Machine with Datapath) |
| Procesamiento | Fusión de mediciones de acelerómetro y giroscopio |
| Estimaciones de salida | Roll y Pitch |
| Representación numérica | Punto fijo con signo |
| Filosofía aritmética | Sumas, restas y desplazamientos |
| Comunicación | UART |
| Simulación | QuestaSim / ModelSim |
| Síntesis e implementación | Intel Quartus Prime |
| Automatización y pruebas seriales | Python 3 y PySerial |
| Comparación de referencia | MATLAB |

La restricción del reloj principal se encuentra documentada en:

`quartus/imu_fusion_de2i150.sdc`

---

# 4. Fundamentos de procesamiento

## 4.1 Unidad de medición inercial (IMU)

Una IMU combina sensores que permiten observar el movimiento y la orientación de un sistema.

En este proyecto se consideran dos fuentes de información:

| Sensor | Medición | Característica |
|---|---|---|
| Acelerómetro | Aceleración en sus ejes | Proporciona una referencia relacionada con la gravedad, pero sus mediciones pueden verse afectadas por ruido y aceleraciones dinámicas. |
| Giroscopio | Velocidad angular | Permite seguir cambios de orientación, aunque la integración puede acumular deriva con el tiempo. |

La fusión de ambas mediciones busca aprovechar sus características complementarias para obtener una estimación de orientación más útil que la obtenida al depender de una sola fuente.

## 4.2 Estimación de Roll y Pitch

Los ángulos de orientación considerados son:

- **Roll:** ángulo de rotación alrededor del eje longitudinal.
- **Pitch:** ángulo de inclinación alrededor del eje lateral.

El coprocesador procesa las mediciones recibidas y entrega las estimaciones de estos dos ángulos al equipo anfitrión mediante la interfaz serial.

## 4.3 Filtro FIR

El filtro FIR (Finite Impulse Response) permite procesar una secuencia de muestras para reducir variaciones y ruido presentes en las mediciones.

En una implementación de promedio móvil de cuatro muestras, la operación general se expresa como:

$$
y[k] = \frac{x[k]+x[k-1]+x[k-2]+x[k-3]}{4}
$$

Esta expresión representa el principio matemático del promedio de cuatro muestras. La implementación digital debe considerar el escalamiento, los registros y el tratamiento de los bits fraccionarios.

El uso de desplazamientos permite implementar divisiones entre potencias de dos mediante operaciones lógicas.

## 4.4 Filtro complementario

El filtro complementario combina información procedente del acelerómetro y del giroscopio.

De manera conceptual, la estimación se expresa como:

$$
\theta[k] =
\alpha \left(\theta[k-1]+\omega[k]\Delta t\right)
+
(1-\alpha)\theta_{acc}[k]
$$

Donde:

- ($\theta[k]\$): orientación estimada.
- $\(\theta[k-1]\)$: estimación anterior.
- $omega[k]$: velocidad angular del giroscopio.
- $\(\Delta t\)$: intervalo de muestreo.
- $\(\theta_{acc}[k]\)$: estimación obtenida del acelerómetro.
- $\(\alpha\)$: factor de ponderación.

Esta ecuación describe el principio general del filtro complementario. Los coeficientes, el escalamiento y las operaciones efectivamente implementadas deben consultarse en el RTL.

## 4.5 Aritmética de punto fijo

En hardware digital, la representación de punto fijo permite trabajar con números fraccionarios mediante enteros escalados.

Esta alternativa facilita implementar operaciones aritméticas con recursos lógicos y controlar la precisión y el ancho de palabra.

En términos generales, una representación con `F` bits fraccionarios interpreta el entero almacenado como:

$$
x_{\mathrm{real}} =
\frac{x_{\mathrm{entero}}}{2^F}
$$

Las operaciones deben considerar:

- Escalamiento de las entradas.
- Representación de números con signo.
- Ancho de los registros.
- Desplazamientos aritméticos.
- Truncamiento.
- Saturación.
- Posible desbordamiento.

Los detalles concretos del formato numérico y del protocolo deben consultarse en:

`docs/FORMATOS_Y_PROTOCOLO.md`

No se asigna una nomenclatura específica de formato Q hasta confirmar el ancho total y la cantidad de bits fraccionarios de cada señal.

## 4.6 Arquitectura FSMD

FSMD combina dos elementos principales:

**FSM (Finite State Machine):**

Controla la secuencia de operaciones, los estados de ejecución y las señales de habilitación.

**Datapath:**

Contiene los registros y bloques combinacionales o secuenciales encargados de realizar el procesamiento.

Esta separación facilita revisar la lógica de control de manera independiente de las operaciones aritméticas.

---

# 5. Arquitectura del sistema

El flujo general de información se puede resumir de la siguiente manera:

```mermaid
flowchart LR
    HOST["PC anfitrión<br/>Python / MATLAB"]
    DATA["Tramas IMU<br/>CSV / datos seriales"]
    RX["UART RX<br/>uart_rx"]
    PACKRX["Receptor de paquetes<br/>imu_uart_packet_rx"]
    CORE["Núcleo de fusión<br/>imu_fusion_core"]
    FSM["Control<br/>imu_controller"]
    DP["Camino de datos<br/>imu_datapath"]
    PACKTX["Transmisor de paquetes<br/>imu_uart_packet_tx"]
    TX["UART TX<br/>uart_tx"]
    OUT["Roll / Pitch<br/>Análisis y comparación"]

    HOST --> DATA
    DATA --> RX
    RX --> PACKRX
    PACKRX --> CORE
    CORE --- FSM
    CORE --- DP
    CORE --> PACKTX
    PACKTX --> TX
    TX --> OUT
    OUT --> HOST
```

## 5.1 Flujo de operación

1. El equipo anfitrión prepara las mediciones o tramas de entrada.
2. La interfaz UART de recepción obtiene el flujo serial.
3. El módulo receptor de paquetes interpreta la trama y entrega los datos al núcleo.
4. El núcleo FSMD coordina el procesamiento mediante su unidad de control y camino de datos.
5. El resultado de estimación se entrega al bloque de transmisión de paquetes.
6. UART transmite la información hacia el equipo anfitrión.
7. Python puede registrar los datos recibidos y MATLAB permite realizar la comparación numérica con el modelo de referencia.

## 5.2 Bloques principales

| Bloque | Responsabilidad |
|---|---|
| `imu_fusion_de2i150` | Módulo de nivel superior para integrar el sistema. |
| `uart_rx` | Recepción serial. |
| `imu_uart_packet_rx` | Recepción e interpretación de paquetes IMU. |
| `imu_fusion_core` | Integración del núcleo de procesamiento. |
| `imu_controller` | Secuenciación y control del procesamiento. |
| `imu_datapath` | Operaciones sobre los datos de entrada. |
| `imu_uart_packet_tx` | Construcción y transmisión de paquetes de resultados. |
| `uart_tx` | Transmisión serial. |

Para conocer las señales, anchos de bus, estados y temporización exactos, consultar los archivos fuente dentro de `rtl/`.

---

# 6. Comunicación UART

La UART proporciona el enlace de datos entre la FPGA y el equipo anfitrión.

El repositorio contiene módulos independientes para recepción y transmisión, además de bloques dedicados al manejo de paquetes.

La comunicación se utiliza en dos sentidos:

- **UART RX:** recibe las tramas con información IMU.
- **UART TX:** envía las estimaciones Roll/Pitch calculadas por el coprocesador.

Los formatos de trama, campos, orden de bytes, escalamiento y demás detalles del protocolo se deben consultar en:

- `docs/FORMATOS_Y_PROTOCOLO.md`
- `rtl/` — módulos de recepción y transmisión.
- `scripts/python/` — herramientas de envío y procesamiento de datos.

UART describe el protocolo de comunicación serial. Los niveles eléctricos de la conexión dependen de la interfaz física utilizada y no deben confundirse con el protocolo lógico.

---

# 7. Evidencia visual y resultados

Las siguientes figuras están enlazadas directamente desde la carpeta `assets/`.

Se incluyen individualmente para que GitHub pueda mostrarlas dentro del README y facilitar la revisión de cada parte del desarrollo.

## 7.1 Diseño RTL e integración en Quartus

Esta sección reúne las vistas del diseño digital, la integración de los módulos y la configuración física de la FPGA.

### 7.1.1 Diseño de nivel superior

![Top-level RTL del proyecto en Quartus](assets/rtl_top_level_quartus.png)

*Vista del módulo de nivel superior y la integración del diseño para la plataforma DE2i-150.*

### 7.1.2 Núcleo de procesamiento FSMD

![Núcleo FSMD](assets/rtl_fsmd_core.png)

*Organización del núcleo de fusión sensorial y la relación entre control y camino de datos.*

### 7.1.3 Máquina de estados del transmisor UART

![FSM del transmisor UART](assets/fsm_uart_tx.png)

*Diagrama de estados asociado al control de la transmisión de paquetes UART.*

### 7.1.4 Asignación de pines de la DE2i-150

![Asignación de pines DE2i-150](assets/asignacion_pines_de2i150.jpeg)

*Evidencia de la asignación de señales del diseño a los pines de la tarjeta de desarrollo.*

---

## 7.2 Simulación y verificación funcional

La simulación permite observar la evolución de las señales internas, comprobar la secuencia de control y revisar el comportamiento de las interfaces digitales antes de realizar pruebas en hardware.

### 7.2.1 Forma de onda del núcleo de fusión

![Simulación del núcleo de fusión](assets/sim_wave_fusion_core.png)

*Captura de simulación del núcleo de procesamiento. Para interpretar las señales y los ciclos exactos, consultar el testbench correspondiente en `tb/`.*

### 7.2.2 Forma de onda del receptor UART

![Simulación del receptor UART](assets/sim_wave_uart_rx.png)

*Captura de la simulación de la interfaz de recepción serial.*

### 7.2.3 Ejecución de pruebas en QuestaSim

![Consola QuestaSim PASS](assets/consola_questa_pass.png)

*Evidencia de la ejecución de la prueba en QuestaSim. El resultado mostrado corresponde a la corrida capturada; para reproducirla se debe ejecutar el script de simulación del repositorio.*

---

## 7.3 Comunicación y telemetría

La interfaz serial permite intercambiar información entre el equipo anfitrión y la FPGA.

Las herramientas de Python facilitan el envío de datos de prueba y la captura de resultados.

### 7.3.1 Telemetría recibida en PowerShell

![Telemetría UART en PowerShell](assets/telemetria_uart_powershell.png)

*Captura de la salida serial recibida en el equipo anfitrión.*

---

## 7.4 Comparación numérica y análisis de error

La validación numérica compara las salidas del procesamiento implementado en FPGA con una referencia de MATLAB.

Las gráficas permiten inspeccionar el seguimiento de Roll y Pitch, mientras que el análisis de cuantización ayuda a estudiar las diferencias asociadas a la representación numérica.

### 7.4.1 Comparación del ángulo Roll

![Comparación de Roll entre FPGA y MATLAB](assets/comparacion_roll.png)

*Comparación de la estimación Roll frente al modelo de referencia.*

### 7.4.2 Comparación del ángulo Pitch

![Comparación de Pitch entre FPGA y MATLAB](assets/comparacion_pitch.png)

*Comparación de la estimación Pitch frente al modelo de referencia.*

### 7.4.3 Error de cuantización

![Análisis del error de cuantización](assets/error_cuantizacion.png)

*Evidencia gráfica del análisis del error asociado a la representación numérica.*

---

# 8. Verificación y validación

El repositorio contempla distintos niveles de comprobación:

| Nivel | Herramienta / evidencia | Propósito |
|---|---|---|
| Simulación RTL | QuestaSim / ModelSim | Observar el comportamiento de los módulos digitales. |
| Prueba del núcleo | `tb_imu_fusion_core.v` | Verificar el núcleo de procesamiento. |
| Prueba de recepción | `tb_imu_uart_packet_rx.v` | Comprobar la recepción de paquetes. |
| Prueba de enlace | `tb_uart_loopback.v` | Evaluar el enlace UART en el entorno de prueba. |
| Prueba serial con host | Python / PySerial | Enviar tramas y registrar los resultados. |
| Comparación numérica | MATLAB | Contrastar la salida FPGA con el modelo de referencia. |
| Revisión de implementación | Quartus Prime | Compilar el diseño y revisar temporización. |

## 8.1 Criterios de verificación

Durante las pruebas deben revisarse los siguientes aspectos:

- Que los módulos UART respeten el formato de comunicación definido.
- Que los datos recibidos conserven signo y ancho de palabra.
- Que la FSM avance de acuerdo con las condiciones de control.
- Que el camino de datos procese las muestras esperadas.
- Que las salidas transmitidas correspondan con los resultados calculados.
- Que la comparación con MATLAB utilice las mismas muestras y convenciones de unidades.
- Que el diseño compile y cumpla las restricciones de temporización de la plataforma objetivo.

## 8.2 Error y métricas

Para una comparación cuantitativa entre una referencia \(r[k]\) y la salida FPGA \(y[k]\), puede utilizarse el error:

$$
e[k] = y[k] - r[k]
$$

El error cuadrático medio (RMSE) se calcula mediante:

$$
RMSE =
\sqrt{
\frac{1}{N}
\sum_{k=1}^{N}
(y[k]-r[k])^2
}
$$

Donde:

- \(N\): número de muestras comparadas.
- \(y[k]\): salida obtenida de la FPGA.
- \(r[k]\): salida de referencia.

La interpretación de estas métricas requiere que ambas señales estén expresadas en las mismas unidades, tengan alineación temporal y utilicen el mismo conjunto de muestras.

Los valores numéricos concretos deben tomarse de los resultados generados por los scripts y documentos del repositorio.

---

# 9. Herramientas y dependencias

## 9.1 Herramientas de desarrollo

| Herramienta | Aplicación |
|---|---|
| Intel Quartus Prime | Edición, compilación y síntesis del diseño para la FPGA. |
| QuestaSim / ModelSim | Simulación funcional de los módulos RTL. |
| Python 3 | Ejecución de scripts para comunicación serial y manejo de datos. |
| PySerial | Acceso al puerto serial desde Python. |
| MATLAB | Ejecución del modelo de referencia y comparación numérica. |

## 9.2 Hardware objetivo

- Tarjeta Terasic DE2i-150.
- FPGA Intel Cyclone IV GX `EP4CGX150DF31C7`.
- Conexión serial compatible con la interfaz UART utilizada por el proyecto.
- Equipo anfitrión para ejecutar Python y MATLAB.

La conexión física, niveles eléctricos, pines y configuración del puerto deben verificarse con la documentación de la tarjeta y los archivos de configuración del proyecto antes de conectar señales.

---

# 10. Guía de reproducción

Esta sección describe el flujo general para revisar, simular y trabajar con el proyecto.

## 10.1 Obtener el repositorio

Clonar el repositorio desde GitHub:

```bash
git clone https://github.com/adonayreynoso3-dot/fpga-imu-sensor-fusion.git
```

Ingresar a la carpeta:

```bash
cd fpga-imu-sensor-fusion
```

## 10.2 Abrir el proyecto en Quartus Prime

1. Instalar Intel Quartus Prime con soporte para Cyclone IV GX.
2. Abrir Quartus Prime.
3. Localizar la carpeta `quartus/`.
4. Abrir el archivo de proyecto `.qpf` correspondiente.
5. Revisar la asignación de pines.
6. Comprobar las restricciones de reloj.
7. Ejecutar la compilación del diseño.
8. Revisar los mensajes de síntesis y temporización.

La frecuencia de reloj objetivo está documentada en:

`quartus/imu_fusion_de2i150.sdc`

## 10.3 Ejecutar simulaciones en QuestaSim

1. Abrir QuestaSim.
2. Localizar los testbenches dentro de `tb/`.
3. Identificar el script de simulación correspondiente.
4. Compilar los módulos RTL y los bancos de prueba.
5. Ejecutar la simulación.
6. Revisar las formas de onda.
7. Comprobar los mensajes de resultado de las pruebas.

Las simulaciones permiten analizar el funcionamiento de los módulos sin necesidad de cargar inicialmente el diseño en la FPGA.

## 10.4 Ejecutar herramientas Python

Dentro de `scripts/python/` se encuentran las herramientas relacionadas con el envío y manejo de información serial.

Para utilizar estas herramientas:

1. Instalar Python 3.
2. Instalar las dependencias indicadas por los scripts.
3. Instalar PySerial cuando sea necesario.
4. Identificar el puerto COM correspondiente.
5. Configurar los parámetros seriales conforme al protocolo.
6. Ejecutar el script correspondiente.
7. Registrar y revisar los datos recibidos.

Instalación de PySerial:

```bash
pip install pyserial
```

La configuración de baud rate, trama, campos y escalamiento debe coincidir con la definición de:

`docs/FORMATOS_Y_PROTOCOLO.md`

## 10.5 Ejecutar la comparación en MATLAB

Dentro de `scripts/matlab/` se encuentran las herramientas de comparación numérica.

El procedimiento general es:

1. Abrir MATLAB.
2. Localizar la carpeta de scripts.
3. Identificar el archivo de comparación.
4. Revisar los archivos de datos requeridos.
5. Ejecutar el modelo de referencia.
6. Comparar las estimaciones Roll y Pitch.
7. Revisar las métricas de error.
8. Generar las gráficas correspondientes.

Es importante utilizar muestras equivalentes y alineadas temporalmente para que la comparación sea válida.

> **Nota:** los nombres de scripts, argumentos y archivos de entrada deben consultarse directamente en las carpetas del repositorio. Esta guía no presupone comandos que no estén definidos en el proyecto.

---

# 11. Estructura del repositorio

El proyecto está organizado en directorios que separan la documentación, el diseño digital, la simulación y las herramientas externas.

```text
fpga-imu-sensor-fusion/
│
├── assets/
│   ├── asignacion_pines_de2i150.jpeg
│   ├── comparacion_pitch.png
│   ├── comparacion_roll.png
│   ├── consola_questa_pass.png
│   ├── error_cuantizacion.png
│   ├── fsm_uart_tx.png
│   ├── rtl_fsmd_core.png
│   ├── rtl_top_level_quartus.png
│   ├── sim_wave_fusion_core.png
│   ├── sim_wave_uart_rx.png
│   └── telemetria_uart_powershell.png
│
├── docs/
│   ├── FORMATOS_Y_PROTOCOLO.md
│   ├── Resultados.txt
│   └── ...
│
├── quartus/
│   ├── imu_fusion_de2i150.sdc
│   └── ...
│
├── rtl/
│   ├── imu_fusion_de2i150.v
│   ├── imu_fusion_core.v
│   ├── imu_controller.v
│   ├── imu_datapath.v
│   ├── uart_rx.v
│   ├── uart_tx.v
│   └── ...
│
├── tb/
│   ├── tb_imu_fusion_core.v
│   ├── tb_imu_uart_packet_rx.v
│   ├── tb_uart_loopback.v
│   └── ...
│
├── scripts/
│   ├── python/
│   │   └── ...
│   │
│   └── matlab/
│       └── ...
│
└── README.md
```

La estructura anterior es una representación orientativa de la organización del proyecto. Consultar los directorios reales para conocer todos los archivos incluidos.

---

# 12. Documentación adicional

Para profundizar en la implementación, consultar los siguientes recursos del repositorio:

| Recurso | Contenido |
|---|---|
| `docs/FORMATOS_Y_PROTOCOLO.md` | Definición de formatos y protocolo de comunicación. |
| `docs/Resultados.txt` | Registro de resultados del proyecto. |
| `docs/` | Reporte técnico y documentación adicional. |
| `rtl/` | Código fuente de los módulos Verilog. |
| `tb/` | Testbenches y scripts de simulación. |
| `quartus/` | Proyecto, pines y restricciones de la FPGA. |
| `scripts/python/` | Envío de tramas y procesamiento de archivos. |
| `scripts/matlab/` | Modelo de referencia y comparación. |
| `assets/` | Evidencia visual, diagramas y resultados gráficos. |

---

# 13. Competencias técnicas desarrolladas

El desarrollo de este proyecto permite trabajar con diferentes áreas de la ingeniería electrónica, computación y robótica.

### Diseño digital y FPGA

- Diseño RTL.
- Verilog-2001.
- Máquinas de estados finitos.
- Arquitectura FSMD.
- Diseño de datapaths.
- Integración de módulos digitales.
- Síntesis y asignación de pines.

### Procesamiento digital de señales

- Filtros FIR.
- Filtros complementarios.
- Procesamiento de mediciones inerciales.
- Estimación de orientación.
- Representación numérica de punto fijo.
- Análisis de cuantización.

### Sistemas embebidos y comunicación

- Comunicación UART.
- Recepción y transmisión serial.
- Diseño de paquetes de datos.
- Integración hardware-software.
- Automatización de pruebas.

### Verificación y análisis

- Simulación RTL.
- Testbenches.
- QuestaSim / ModelSim.
- Análisis de formas de onda.
- Comparación numérica.
- MATLAB.
- Python.

---

# 14. Autores y contexto académico

**Institución:** Universidad de Guadalajara — Centro Universitario de Ciencias Exactas e Ingenierías (CUCEI).

**Programa académico:** Ingeniería en Robótica.

**Asignatura:** Programación de Sistemas Reconfigurables.

**Profesor:** Héctor Hernández Hernández.

**Lugar y año:** Guadalajara, Jalisco, México — 2026.

## Autores

- **Adonay Reynoso Jaimes**
- **José Ernesto Villaseñor Topete**

---

<div align="center">

**FPGA IMU Sensor Fusion**

Diseño digital · Procesamiento de señales · Arquitectura FSMD

[Ver repositorio en GitHub](https://github.com/adonayreynoso3-dot/fpga-imu-sensor-fusion)

</div>
