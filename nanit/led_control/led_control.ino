// NANIT
// Керування вбудованим RGB-світлодіодом через серійний порт
#include <NanitLib.h>

bool gradientMode = false;
uint16_t hue = 0;  // 0..359

void setup() {
  Nanit_Base_Start();
  Serial.begin(9600);
}

void loop() {
  if (Serial.available() > 0) {
    char command = Serial.read();

    if (command == '1') {
      gradientMode = false;
      GET_NANIT.BuildinRGB(255, 255, 255);
    } else if (command == '0') {
      gradientMode = false;
      GET_NANIT.BuildinRGB(0, 0, 0);
    } else if (command == '2') {
      gradientMode = true;
      hue = 0;
    }
  }

  if (gradientMode) {
    uint8_t r, g, b;
    hsvToRgb(hue, 255, 255, r, g, b);
    GET_NANIT.BuildinRGB(r, g, b);

    hue++;
    if (hue >= 360) {
      hue = 0;
    }
    delay(12);  // плавний прохід усієї палітри
  }
}

// HSV -> RGB (h: 0..359, s/v: 0..255)
void hsvToRgb(uint16_t h, uint8_t s, uint8_t v, uint8_t &r, uint8_t &g, uint8_t &b) {
  uint8_t region = h / 60;
  uint16_t remainder = (h % 60) * 255 / 60;

  uint8_t p = (v * (255 - s)) / 255;
  uint8_t q = (v * (255 - ((s * remainder) / 255))) / 255;
  uint8_t t = (v * (255 - ((s * (255 - remainder)) / 255))) / 255;

  switch (region) {
    case 0:  r = v; g = t; b = p; break;
    case 1:  r = q; g = v; b = p; break;
    case 2:  r = p; g = v; b = t; break;
    case 3:  r = p; g = q; b = v; break;
    case 4:  r = t; g = p; b = v; break;
    default: r = v; g = p; b = q; break;
  }
}
