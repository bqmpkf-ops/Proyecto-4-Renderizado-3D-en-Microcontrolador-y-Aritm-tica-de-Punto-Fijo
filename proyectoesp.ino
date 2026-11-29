#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>

extern "C" {
  #include "math_ops.h"
  #include "model.h"
  #include "renderer.h"
}

#define SCREEN_WIDTH 128
#define SCREEN_HEIGHT 64
#define OLED_RESET -1
#define OLED_ADDR 0x3C

Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, OLED_RESET);

Model *model = NULL;
Framebuffer *fb = NULL;
RenderConfig cfg;

Color bg_color   = { 0, 0, 0 };       // Fondo negro (píxel apagado)
Color edge_color = { 255, 255, 255 }; // Aristas blancas (píxel encendido)

void setup() {
  Serial.begin(115200);
  delay(1000);

  // Inicializar I2C en GPIO 8 (SDA) y GPIO 9 (SCL)
  Wire.begin(8, 9);

  if (!display.begin(SSD1306_SWITCHCAPVCC, OLED_ADDR)) {
    Serial.println("Error: No se detectó la pantalla SSD1306 en 0x3C");
    while (true);
  }

  display.clearDisplay();
  display.display();

  // Cargar el cubo hardcodeado y crear framebuffer 128x64
  model = model_load_hardcoded();
  fb = fb_create(SCREEN_WIDTH, SCREEN_HEIGHT);

  cfg.angle_x_deg      = 25.0;
  cfg.angle_y_deg      = 35.0;
  cfg.angle_z_deg      = 0.0;
  cfg.camera_dist      = num_from_double(3.5);
  cfg.focal_scale      = num_from_double(60.0); // Ajustado para caber en 128x64
  cfg.bg_color         = bg_color;
  cfg.edge_color       = edge_color;
  cfg.vertex_color     = edge_color;
  cfg.draw_vertex_dots = 0; // Desactivado para que los puntos grandes no tapen las líneas en 128x64
}

void loop() {
  if (!model || !fb) return;

  // 1. Limpiar framebuffer en RAM y renderizar el cuadro actual
  fb_clear(fb, bg_color);
  render_wireframe(fb, model, &cfg);

  // 2. Volcar el framebuffer de renderer.c hacia la pantalla OLED
  display.clearDisplay();
  for (int y = 0; y < SCREEN_HEIGHT; y++) {
    for (int x = 0; x < SCREEN_WIDTH; x++) {
      Color c = fb->pixels[y * SCREEN_WIDTH + x];
      if (c.r > 0 || c.g > 0 || c.b > 0) {
        display.drawPixel(x, y, SSD1306_WHITE);
      }
    }
  }
  display.display();

  // 3. Incrementar ángulos para animar la rotación
  cfg.angle_x_deg += 3.0;
  cfg.angle_y_deg += 4.0;
  if (cfg.angle_x_deg >= 360.0) cfg.angle_x_deg -= 360.0;
  if (cfg.angle_y_deg >= 360.0) cfg.angle_y_deg -= 360.0;

  delay(30);
}