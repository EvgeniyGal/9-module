// NANIT
// Керування вбудованим RGB-світлодіодом через серійний порт
#include <NanitLib.h>  // Бібліотека Nanit

void setup() {
  Nanit_Base_Start();  // Ініціалізація бази Nanit
  Serial.begin(9600);  // Серійний зв'язок 9600 біт/с
}

void loop() {
  if (Serial.available() > 0) {
    char command = Serial.read();  // Читаємо команду

    if (command == '1') {
      // Вмикаємо світлодіод (білий)
      GET_NANIT.BuildinRGB(255, 255, 255);
    } else if (command == '0') {
      // Вимикаємо світлодіод
      GET_NANIT.BuildinRGB(0, 0, 0);
    }
  }
}
