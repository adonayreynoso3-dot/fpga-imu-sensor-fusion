<div align="center">

# Coprocesador RTL de Fusión Sensorial IMU en FPGA
### Estimación de orientación Roll/Pitch en tiempo real · Terasic DE2i-150

![FPGA](https://img.shields.io/badge/FPGA-Intel%20Cyclone%20IV%20GX-0071C5?style=for-the-badge&logo=intel)
![HDL](https://img.shields.io/badge/HDL-Verilog--2001-E67E22?style=for-the-badge)
![Quartus](https://img.shields.io/badge/Síntesis-Quartus%20Prime-005A9C?style=for-the-badge)
![QuestaSim](https://img.shields.io/badge/Simulación-QuestaSim-2E8B57?style=for-the-badge)
![Python](https://img.shields.io/badge/Comunicación-Python%203-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MATLAB](https://img.shields.io/badge/Validación-MATLAB-ED6A1A?style=for-the-badge)

**Diseño de un coprocesador digital para procesar mediciones inerciales y estimar los ángulos de orientación Roll y Pitch mediante lógica RTL, aritmética de punto fijo y una arquitectura FSMD.**

[Descripción](#-descripción-del-proyecto) ·
[Arquitectura](#-arquitectura-del-sistema) ·
[Resultados](#-evidencia-visual-y-resultados) ·
[Reproducción](#-guía-de-reproducción) ·
[Documentación](#-documentación)

</div>

---

## 📌 Descripción del proyecto

Este repositorio contiene el desarrollo de un **coprocesador de fusión sensorial IMU implementado en Verilog-2001**, orientado a la estimación de los ángulos **Roll** y **Pitch** a partir de mediciones provenientes de un acelerómetro y un giroscopio.

El diseño está organizado alrededor de una arquitectura **FSMD (Finite State Machine with Datapath)**. La unidad de control coordina las operaciones del camino de datos, mientras que los módulos de comunicación reciben las tramas del equipo anfitrión y transmiten los resultados calculados.

El proyecto está dirigido a una FPGA **Terasic DE2i-150**, basada en el dispositivo **Intel Cyclone IV GX EP4CGX150DF31C7**, y utiliza un reloj principal de **50 MHz**. La implementación se desarrolla con herramientas de Intel Quartus Prime y se acompaña de pruebas de simulación en QuestaSim/ModelSim, scripts de comunicación en Python y herramientas de comparación numérica en MATLAB.

Uno de los objetivos de diseño es evitar depender de bloques DSP dedicados para las operaciones aritméticas principales. Por ello, el procesamiento se plantea mediante operaciones compatibles con lógica digital: sumas, restas y desplazamientos, utilizando representación numérica de punto fijo con signo.

### ¿Qué busca demostrar este proyecto?

- Diseño modular de hardware digital mediante Verilog-2001.
- Separación entre unidad de control y camino de datos.
- Implementación de una arquitectura secuencial FSMD.
- Integración de recepción y transmisión de datos mediante UART.
- Procesamiento de información de acelerómetro y giroscopio.
- Uso de aritmética de punto fijo para hardware.
- Verificación funcional mediante testbenches y simulación.
- Intercambio de datos con herramientas externas usando Python.
- Comparación de resultados de la FPGA contra un modelo de referencia en MATLAB.

> **Alcance de los resultados:** las capturas y archivos del repositorio documentan el diseño RTL, la simulación, la comunicación serial y la comparación numérica. La reproducción de cada resultado depende de utilizar los archivos, versiones de herramientas, configuración de pines y hardware indicados en el proyecto.

---

## 🎯 Objetivos

### Objetivo general

Diseñar e integrar un coprocesador digital basado en FPGA que procese información de una unidad de medición inercial (IMU) y estime los ángulos Roll y Pitch, utilizando una arquitectura FSMD en Verilog-2001, aritmética de punto fijo y comunicación serial UART.

### Objetivos específicos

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

## ⚙️ Especificaciones del sistema

| Parámetro | Descripción |
|---|---|
| Plataforma FPGA | Terasic DE2i-150 |
| Dispositivo FPGA | Intel Cyclone IV GX `EP4CGX150DF31C7` |
| Frecuencia principal | 50 MHz |
| Lenguaje HDL | Verilog-2001 |
| Arquitectura | FSMD (*Finite State Machine with Datapath*) |
| Procesamiento | Fusión de mediciones de acelerómetro y giroscopio |
| Estimaciones de salida | Roll y Pitch |
| Representación numérica | Punto fijo con signo |
| Filosofía aritmética | Operaciones de suma, resta y desplazamiento; sin depender de multiplicadores DSP para el procesamiento principal |
| Comunicación | UART |
| Simulación | QuestaSim / ModelSim |
| Síntesis e implementación | Intel Quartus Prime |
| Automatización y pruebas seriales | Python 3 y PySerial |
| Comparación de referencia | MATLAB |

La restricción del reloj principal se encuentra documentada en `quartus/imu_fusion_de2i150.sdc`.

---

## 🧠 Fundamentos de procesamiento

### 1. Unidad de medición inercial (IMU)

Una IMU combina sensores que permiten observar el movimiento y la orientación de un sistema.

En este proyecto se consideran dos fuentes de información:

| Sensor | Medición | Característica |
|---|---|---|
| Acelerómetro | Aceleración en sus ejes | Proporciona una referencia relacionada con la gravedad, pero sus mediciones pueden verse afectadas por ruido y aceleraciones dinámicas |
| Giroscopio | Velocidad angular | Permite seguir cambios de orientación, aunque la integración puede acumular deriva con el tiempo |

La fusión de ambas mediciones busca aprovechar sus características complementarias para obtener una estimación de orientación más útil que la obtenida al depender de una sola fuente.

### 2. Estimación de Roll y Pitch

- **Roll:** ángulo de rotación alrededor del eje longitudinal.
- **Pitch:** ángulo de inclinación alrededor del eje lateral.

El coprocesador procesa las mediciones recibidas y entrega las estimaciones de estos dos ángulos al equipo anfitrión mediante la interfaz serial.

### 3. Aritmética de punto fijo

En hardware digital, la representación de punto fijo permite trabajar con números fraccionarios mediante enteros escalados. Esta alternativa facilita implementar operaciones aritméticas con recursos lógicos y controlar la precisión y el ancho de palabra.

En términos generales, una representación con `F` bits fraccionarios interpreta el entero almacenado como:

\[
x_{\mathrm{real}} = \frac{x_{\mathrm{entero}}}{2^F}
\]

Las operaciones deben considerar el escalamiento, el signo, el ancho de los registros, el truncamiento y la posible saturación o desbordamiento. Los detalles concretos de formato y protocolo deben consultarse en los archivos de RTL y en `docs/FORMATOS_Y_PROTOCOLO.md`.

### 4. Arquitectura FSMD

FSMD combina dos elementos:

- **FSM (Finite State Machine):** controla la secuencia de operaciones y las señales de habilitación.
- **Datapath:** contiene los registros y bloques combinacionales o secuenciales que realizan el procesamiento.

Esta separación facilita revisar la lógica de control de manera independiente de las operaciones aritméticas.

---

## 🏗️ Arquitectura del sistema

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

    HOST --> DATA --> RX --> PACKRX --> CORE
    CORE --- FSM
    CORE --- DP
    CORE --> PACKTX --> TX --> OUT
    OUT --> HOST
```

### Flujo de operación

1. El equipo anfitrión prepara las mediciones o tramas de entrada.
2. La interfaz UART de recepción obtiene el flujo serial.
3. El módulo receptor de paquetes interpreta la trama y entrega los datos al núcleo.
4. El núcleo FSMD coordina el procesamiento mediante su unidad de control y camino de datos.
5. El resultado de estimación se entrega al bloque de transmisión de paquetes.
6. UART transmite la información hacia el equipo anfitrión.
7. Python puede registrar los datos recibidos y MATLAB permite realizar la comparación numérica con el modelo de referencia.

### Bloques principales

| Bloque | Responsabilidad |
|---|---|
| `imu_fusion_de2i150` | Módulo de nivel superior para integrar el sistema |
| `uart_rx` | Recepción serial |
| `imu_uart_packet_rx` | Recepción e interpretación de paquetes IMU |
| `imu_fusion_core` | Integración del núcleo de procesamiento |
| `imu_controller` | Secuenciación y control del procesamiento |
| `imu_datapath` | Operaciones sobre los datos de entrada |
| `imu_uart_packet_tx` | Construcción/transmisión de paquetes de resultados |
| `uart_tx` | Transmisión serial |

Los nombres anteriores corresponden a los módulos documentados en la estructura del proyecto. Para conocer las señales, anchos de bus, estados y temporización exactos, consultar los archivos fuente dentro de `rtl/`.

---

## 🔌 Comunicación UART

La UART proporciona el enlace de datos entre la FPGA y el equipo anfitrión. El repositorio contiene módulos independientes para recepción y transmisión, además de bloques dedicados al manejo de paquetes.

La comunicación se utiliza en dos sentidos:

- **UART RX:** recibe las tramas con información IMU.
- **UART TX:** envía las estimaciones Roll/Pitch calculadas por el coprocesador.

Los formatos de trama, campos, orden de bytes, escalamiento y demás detalles del protocolo se deben consultar en:

- `docs/FORMATOS_Y_PROTOCOLO.md`
- `rtl/` — módulos de recepción y transmisión.
- `scripts/python/` — herramientas de envío y procesamiento de datos.

No se deben asumir valores de baud rate, longitud de paquete o codificación sin revisar la definición vigente del protocolo en esos archivos.

---

## 📁 Organización del repositorio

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
│   └── [reportes y presentación del proyecto]
│
├── quartus/
│   ├── imu_fusion_de2i150.qpf
│   ├── [archivos de configuración del proyecto]
│   ├── [asignación de pines .qsf]
│   └── [restricciones de reloj .sdc]
│
├── rtl/
│   ├── imu_fusion_de2i150.v
│   ├── imu_fusion_core.v
│   ├── imu_controller.v
│   ├── imu_datapath.v
│   ├── uart_rx.v
│   ├── uart_tx.v
│   └── [módulos de paquetes UART]
│
├── scripts/
│   ├── python/
│   │   ├── send_imu_frames.py
│   │   ├── hex4_to_csv.py
│   │   ├── demo_synthetic.csv
│   │   └── requirements.txt
│   │
│   └── matlab/
│       ├── compare_fpga_matlab.m
│       └── [archivos de referencia y comparación]
│
├── tb/
│   ├── tb_imu_fusion_core.v
│   ├── tb_imu_uart_packet_rx.v
│   ├── tb_uart_loopback.v
│   └── run_questa.do
│
├── LICENSE
└── README.md
```

> La estructura anterior resume las rutas y archivos identificados en la documentación del repositorio. Los nombres entre corchetes representan grupos de archivos, no nombres literales. Para consultar el árbol actualizado, abre las carpetas directamente en GitHub.

---

## 🖼️ Evidencia visual y resultados

Las siguientes figuras están enlazadas directamente desde `assets/`. Se incluyen individualmente para que GitHub pueda mostrarlas dentro del README y para facilitar la revisión de cada parte del desarrollo.

### 1. Diseño RTL e integración en Quartus

Esta sección reúne las vistas del diseño digital, la integración de los módulos y la configuración física de la FPGA.

#### 1.1 Diseño de nivel superior

![Top-level RTL del proyecto en Quartus](assets/rtl_top_level_quartus.png)

*Vista del módulo de nivel superior y la integración del diseño para la plataforma DE2i-150.*

#### 1.2 Núcleo de procesamiento FSMD

![Núcleo FSMD](assets/rtl_fsmd_core.png)

*Organización del núcleo de fusión sensorial y la relación entre control y camino de datos.*

#### 1.3 Máquina de estados del transmisor UART

![FSM del transmisor UART](assets/fsm_uart_tx.png)

*Diagrama de estados asociado al control de la transmisión de paquetes UART.*

#### 1.4 Asignación de pines de la DE2i-150

![Asignación de pines DE2i-150](assets/asignacion_pines_de2i150.jpeg)

*Evidencia de la asignación de señales del diseño a los pines de la tarjeta de desarrollo.*

---

### 2. Simulación y verificación funcional

La simulación permite observar la evolución de las señales internas, comprobar la secuencia de control y revisar el comportamiento de las interfaces digitales antes de realizar pruebas en hardware.

#### 2.1 Forma de onda del núcleo de fusión

![Simulación del núcleo de fusión](assets/sim_wave_fusion_core.png)

*Captura de simulación del núcleo de procesamiento. Para interpretar las señales y los ciclos exactos, consultar el testbench correspondiente en `tb/`.*

#### 2.2 Forma de onda del receptor UART

![Simulación del receptor UART](assets/sim_wave_uart_rx.png)

*Captura de la simulación de la interfaz de recepción serial.*

#### 2.3 Ejecución de pruebas en QuestaSim

![Consola QuestaSim PASS](assets/consola_questa_pass.png)

*Evidencia de la ejecución de la prueba en QuestaSim. El resultado mostrado corresponde a la corrida capturada; para reproducirla se debe ejecutar el script de simulación del repositorio.*

---

### 3. Comunicación y telemetría

La interfaz serial permite intercambiar información entre el equipo anfitrión y la FPGA. Las herramientas de Python facilitan el envío de datos de prueba y la captura de resultados.

#### 3.1 Telemetría recibida en PowerShell

![Telemetría UART en PowerShell](assets/telemetria_uart_powershell.png)

*Captura de la salida serial recibida en el equipo anfitrión.*

---

### 4. Comparación numérica y análisis de error

La validación numérica compara las salidas del procesamiento implementado en FPGA con una referencia de MATLAB. Las gráficas permiten inspeccionar el seguimiento de Roll y Pitch, mientras que el análisis de cuantización ayuda a estudiar las diferencias asociadas a la representación numérica.

#### 4.1 Comparación del ángulo Roll

![Comparación de Roll entre FPGA y MATLAB](assets/comparacion_roll.png)

*Comparación de la estimación Roll frente al modelo de referencia.*

#### 4.2 Comparación del ángulo Pitch

![Comparación de Pitch entre FPGA y MATLAB](assets/comparacion_pitch.png)

*Comparación de la estimación Pitch frente al modelo de referencia.*

#### 4.3 Error de cuantización

![Análisis del error de cuantización](assets/error_cuantizacion.png)

*Evidencia gráfica del análisis del error asociado a la representación numérica.*

---

## 🧪 Verificación y validación

El repositorio contempla distintos niveles de comprobación:

| Nivel | Herramienta / evidencia | Propósito |
|---|---|---|
| Simulación RTL | QuestaSim / ModelSim | Observar el comportamiento de los módulos digitales |
| Prueba del núcleo | `tb_imu_fusion_core.v` | Verificar el núcleo de procesamiento |
| Prueba de recepción | `tb_imu_uart_packet_rx.v` | Comprobar la recepción de paquetes |
| Prueba de enlace | `tb_uart_loopback.v` | Evaluar el enlace UART en el entorno de prueba |
| Prueba serial con host | Python / PySerial | Enviar tramas y registrar los resultados |
| Comparación numérica | MATLAB | Contrastar la salida FPGA con el modelo de referencia |
| Revisión de implementación | Quartus Prime | Compilar el diseño y revisar temporización |

### Criterios que deben revisarse

- Que los módulos UART respeten el formato de comunicación definido.
- Que los datos recibidos conserven signo y ancho de palabra.
- Que la FSM avance de acuerdo con las condiciones de control.
- Que el camino de datos procese las muestras esperadas.
- Que las salidas transmitidas correspondan con los resultados calculados.
- Que la comparación con MATLAB utilice las mismas muestras y convenciones de unidades.
- Que el diseño compile y cumpla las restricciones de temporización de la plataforma objetivo.

### Error y métricas

Para una comparación cuantitativa entre una referencia \(r[k]\) y la salida FPGA \(y[k]\), puede utilizarse el error:

\[
e[k] = y[k] - r[k]
\]

y el error cuadrático medio:

\[
RMSE = \sqrt{\frac{1}{N}\sum_{k=1}^{N}(y[k]-r[k])^2}
\]

La interpretación de estas métricas requiere que ambas señales estén expresadas en las mismas unidades, tengan alineación temporal y utilicen el mismo conjunto de muestras. Los valores numéricos concretos deben tomarse de los resultados generados por los scripts y documentos del repositorio.

---

## 💻 Herramientas y dependencias

### Herramientas de desarrollo

- **Intel Quartus Prime:** edición, compilación y síntesis del diseño para la FPGA.
- **QuestaSim / ModelSim:** simulación funcional de los módulos RTL.
- **Python 3:** ejecución de scripts para comunicación serial y manejo de datos.
- **PySerial:** acceso al puerto serial desde Python.
- **MATLAB:** ejecución del modelo de referencia y comparación numérica.

### Hardware objetivo

- Tarjeta Terasic DE2i-150.
- FPGA Intel Cyclone IV GX `EP4CGX150DF31C7`.
- Conexión serial compatible con la interfaz UART utilizada por el proyecto.
- Equipo anfitrión para ejecutar Python y MATLAB.

La conexión física, niveles eléctricos, pines y configuración del puerto deben verificarse con la documentación de la tarjeta y los archivos de configuración del proyecto antes de conectar señales.

---

## 🚀 Guía de reproducción

### 1. Clonar el repositorio

```bash
git clone https://github.com/adonayreynoso3-dot/fpga-imu-sensor-fusion.git
cd fpga-imu-sensor-fusion
```

### 2. Revisar el proyecto de Quartus

1. Abrir Intel Quartus Prime.
2. Seleccionar **File → Open Project**.
3. Abrir `quartus/imu_fusion_de2i150.qpf`.
4. Confirmar que el dispositivo seleccionado corresponde a la FPGA de la DE2i-150.
5. Revisar las asignaciones de pines y el archivo de restricciones de reloj.
6. Ejecutar la compilación.
7. Revisar los mensajes de compilación y los reportes del Timing Analyzer.

No se deben modificar las asignaciones de pines sin contrastarlas con la tarjeta física y el archivo de configuración correspondiente.

### 3. Ejecutar la simulación en QuestaSim

Desde la carpeta `tb/`, ejecutar:

```tcl
vsim -do run_questa.do
```

El script contiene la secuencia de ejecución preparada para las pruebas del repositorio. Si se ejecuta desde otra carpeta, puede ser necesario ajustar el directorio de trabajo para que las rutas relativas del script se resuelvan correctamente.

### 4. Preparar el entorno de Python

Desde una terminal ubicada en la raíz del repositorio:

```bash
python -m venv .venv
```

Activar el entorno en Windows:

```powershell
.venv\Scripts\activate
```

Instalar las dependencias:

```bash
pip install -r scripts/python/requirements.txt
```

Si el archivo de dependencias cambia de ubicación en una versión posterior del repositorio, utilizar la ruta que corresponda al árbol vigente.

### 5. Ejecutar la prueba de comunicación serial

Con la FPGA configurada y conectada al equipo anfitrión, ejecutar el script de envío:

```bash
python scripts/python/send_imu_frames.py COM5 scripts/python/demo_synthetic.csv --output fpga_results.csv
```

Reemplazar `COM5` por el puerto serial real asignado por el sistema operativo. Cerrar previamente cualquier terminal o programa que tenga ocupado ese puerto.

El archivo `demo_synthetic.csv` se utiliza como conjunto de datos de demostración según la guía del proyecto. La prueba requiere que el diseño FPGA esté programado y que la configuración serial coincida con el protocolo implementado.

### 6. Comparar resultados en MATLAB

Abrir MATLAB, establecer como directorio de trabajo la carpeta correspondiente y ejecutar:

```matlab
compare_fpga_matlab
```

El script documentado en el repositorio es `scripts/matlab/compare_fpga_matlab.m`. La comparación requiere los archivos de datos de entrada y resultados esperados por el propio script.

---

## 📚 Documentación adicional

Para profundizar en la implementación, consultar los siguientes recursos del repositorio:

| Recurso | Contenido |
|---|---|
| `docs/FORMATOS_Y_PROTOCOLO.md` | Definición de formatos y protocolo de comunicación |
| `docs/Resultados.txt` | Registro de resultados del proyecto |
| `docs/` | Reporte técnico y presentación del desarrollo |
| `rtl/` | Código fuente de los módulos Verilog |
| `tb/` | Testbenches y script de simulación |
| `quartus/` | Proyecto, pines y restricciones de la FPGA |
| `scripts/python/` | Envío de tramas y procesamiento de archivos |
| `scripts/matlab/` | Modelo de referencia y comparación |

---

## ⚠️ Consideraciones y alcance

- El objetivo de plataforma documentado es la tarjeta Terasic DE2i-150 con FPGA Intel Cyclone IV GX.
- El reloj de referencia del proyecto es de 50 MHz.
- La descripción funcional general identifica el procesamiento de acelerómetro y giroscopio y la estimación de Roll/Pitch.
- La arquitectura separa control, procesamiento y comunicación serial.
- El uso de punto fijo requiere considerar cuidadosamente precisión, escalamiento y cuantización.
- Las imágenes constituyen evidencia visual complementaria; la verificación reproducible debe realizarse ejecutando los testbenches y scripts correspondientes.
- La comparación FPGA–MATLAB solo es válida si se mantienen consistentes las muestras, las unidades y la alineación temporal.
- No se presentan aquí cifras de frecuencia máxima, consumo, utilización de recursos o precisión final porque deben obtenerse de los reportes de implementación y resultados medidos del proyecto.

---

## 🔭 Trabajo futuro

Algunas líneas de continuación para fortalecer el proyecto son:

1. Documentar de manera exhaustiva el mapa de registros, anchos de palabra y escalamiento de cada señal.
2. Mantener trazabilidad entre requisitos, módulos RTL y casos de prueba.
3. Ampliar los testbenches con casos límite y condiciones de error de comunicación.
4. Automatizar la ejecución de regresiones y la generación de resultados.
5. Incorporar reportes reproducibles de utilización de recursos y temporización de Quartus.
6. Cuantificar el error de estimación para diferentes secuencias de movimiento.
7. Evaluar el efecto de la cuantización y del ancho de palabra sobre la precisión.
8. Documentar el procedimiento de programación y prueba física en la DE2i-150.
9. Añadir ejemplos de datos de entrada y salida que permitan reproducir la validación de extremo a extremo.

---

## 👥 Autores y contexto académico

**Institución:** Universidad de Guadalajara — Centro Universitario de Ciencias Exactas e Ingenierías (CUCEI)  
**Programa académico:** Ingeniería en Robótica  
**Asignatura:** Programación de Sistemas Reconfigurables  
**Profesor:** Héctor Hernández Hernández  
**Lugar y año:** Guadalajara, Jalisco, México — 2026

### Autores

- **Adonay Reynoso Jaimes** — [@Adonay0510](https://github.com/Adonay0510)
- **José Ernesto Villaseñor Topete**

---

## 📄 Licencia

Este proyecto incluye un archivo `LICENSE` en la raíz del repositorio. Consulta ese archivo para conocer los términos de uso, modificación y distribución aplicables al código.

---

## ⭐ Reconocimientos

Si este proyecto te resulta útil para estudiar diseño RTL, arquitectura FSMD, comunicación UART, procesamiento digital o validación de sistemas FPGA, puedes dejar una estrella al repositorio o compartir sugerencias mediante GitHub Issues.

<div align="center">

**Desarrollado como proyecto académico de diseño digital y sistemas reconfigurables.**

[Volver al inicio](#coprocesador-rtl-de-fusión-sensorial-imu-en-fpga)

</div>
