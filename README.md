# Proyecto 4: Renderizado 3D en Microcontrolador con Aritmética de Punto Fijo y Ensamblador

**Curso:** EL 3310 Diseño de Sistemas Digitales  
**Institución:** Escuela de Ingeniería Electrónica — Tecnológico de Costa Rica (TEC)  
**Profesor:** Kaleb Alfaro Badilla, M.Sc.  

---

## Descripción General

Este proyecto porta un motor de renderizado de malla de alambre (*wireframe*) tridimensional desde C estándar hacia un microcontrolador **ESP32-S3 Super Mini** (arquitectura **Xtensa LX7**). Para prescindir de operaciones en punto flotante por hardware, todo el *pipeline* gráfico —aproximaciones trigonométricas mediante series de Taylor, matrices de rotación 3D y proyección en perspectiva— se ejecuta utilizando aritmética de **punto fijo Q16.16** cuyas operaciones fundamentales (`add`, `sub`, `mult` y `divide`) están implementadas directamente en lenguaje ensamblador Xtensa, desplegando la animación resultante en tiempo real sobre una pantalla **OLED SSD1306 de 128×64 píxeles**.

---

## Estructura del Repositorio

```text
├── proyectoesp.ino      # Punto de entrada en Arduino IDE (setup, loop y driver OLED)
├── main.c               # Código base de escritorio original (función main_pc desactivada)
├── math_ops.h           # Configuración de tipos numéricos (NUM_TYPE = 2 para enteros/Q16.16)
├── math_ops.c           # Series de Taylor y enlace hacia las rutinas en ensamblador
├── fixed_math.S         # Implementación en ensamblador Xtensa LX7 (asm_add, asm_sub, asm_mult, asm_divide)
├── model.h / model.c    # Definición estática en memoria (hardcoded) de los vértices y aristas del cubo
├── renderer.h / renderer.c # Rotaciones 3D, proyección en perspectiva y rasterización de líneas (Bresenham)
└── media/               # Evidencia fotográfica y de video del funcionamiento en hardware
```

---

## Hardware y Esquema de Conexión

### Componentes Utilizados
* **Microcontrolador:** ESP32-S3 Super Mini (Xtensa Dual-Core LX7).
* **Pantalla:** Display OLED monocromático/bicolor de 0.96" (128×64 píxeles), controlador **SSD1306**, interfaz I2C.

### Tabla de Conexiones (I2C)

| Pin Pantalla OLED | Pin ESP32-S3 Super Mini | Descripción |
| :--- | :--- | :--- |
| **GND** | **GND** | Tierra común |
| **VCC** | **3V3** | Alimentación de 3.3 V |
| **SDA** | **GPIO 8** | Línea de datos I2C |
| **SCL** | **GPIO 9** | Línea de reloj I2C |

---

## Instrucciones de Compilación y Ejecución

1. **Requisitos Previos:**
   * Instalar [Arduino IDE 2.x](https://www.arduino.cc/en/software) con el soporte de placas **esp32** de Espressif.
   * Desde el *Library Manager* de Arduino IDE, instalar las librerías **Adafruit SSD1306** y **Adafruit GFX Library**.

2. **Configuración de la Placa en Arduino IDE:**
   * Crear una carpeta con el nombre `proyectoesp` y agregar todos los archivos del repositorio dentro.
   * Abrir el archivo `proyectoesp.ino`.
   * Seleccionar **Tools > Board > esp32 > ESP32S3 Dev Module** (o *Waveshare ESP32-S3-Zero*).
   * Habilitar **Tools > USB CDC On Boot > Enabled** para visualizar las estadísticas matemáticas por el Monitor Serie a `115200 baud`.

4. **Carga al Microcontrolador:**
   * Conectar la tarjeta vía USB-C, seleccionar el puerto COM correspondiente y presionar **Upload** (`→`).
   * El cubo 3D comenzará a rotar automáticamente sobre los ejes X e Y en la pantalla OLED.

---

## Detalles de Implementación en Punto Fijo y Ensamblador

* **Formato Q16.16:** Cada número real se representa mediante un entero con signo de 32 bits (`int32_t`), destinando 16 bits a la parte entera y 16 bits a la parte fraccionaria (factor de escala $2^{16} = 65536$). En las expansiones de Taylor de $\sin(x)$ y $\cos(x)$, los factoriales mayores ($8!$ a $11!$) se descompusieron en divisiones sucesivas usando $7! = 5040$ para evitar desbordamientos en los 16 bits enteros.
* **Convención de Llamadas Xtensa LX7 (ABI):** Las rutinas en `fixed_math.S` reciben sus operandos en los registros `a2` y `a3`, retornan el resultado en `a2`, gestionan las ventanas de registros mediante `entry a1, 32` / `retw.n` y mantienen alineación de 4 bytes mediante `.align 4`.
* **Multiplicación y División de 64 bits:** `asm_mult` combina los registros `mull` (32 bits bajos) y `mulsh` (32 bits altos con signo) para desplazar 16 bits sin pérdida de precisión; `asm_divide` ejecuta una división binaria por desplazamiento y resta de 48 ciclos para calcular `(a << 16) / b` con protección contra división entre cero.

---

## Evidencia de Funcionamiento

*(Agregar aquí enlace o vista previa de las fotos/video del cubo rotando en la pantalla OLED).*
