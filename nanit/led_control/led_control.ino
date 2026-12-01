// NANIT
// Керування вбудованим RGB-світлодіодом через серійний порт
#include <NanitLib.h>

// '0' = off, '1' = white, 'C' + R + G + B = custom color
void setup() {
  Nanit_Base_Start();
  Serial.begin(9600);
  GET_NANIT.BuildinRGB(0, 0, 0, 255);
}

void loop() {
  while (Serial.available() > 0) {
    char command = Serial.read();

    if (command == '1') {
      GET_NANIT.BuildinRGB(255, 255, 255, 255);
    } else if (command == '0') {
      GET_NANIT.BuildinRGB(0, 0, 0, 255);
    } else if (command == 'C') {
      // Чекаємо 3 байти кольору: R, G, B
      unsigned long start = millis();
      while (Serial.available() < 3) {
        if (millis() - start > 50) {
          return;  // таймаут — виходимо, не блокуємо loop
        }
      }
      uint8_t r = Serial.read();
      uint8_t g = Serial.read();
      uint8_t b = Serial.read();
      GET_NANIT.BuildinRGB(r, g, b, 255);
    }
  }
}
