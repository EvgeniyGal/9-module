// PROCESSING
// Керування вбудованим світлодіодом Nanit через серійний порт
import processing.serial.*;

Serial serial;           // Об'єкт для серійного порту
boolean ledState = false; // Поточний стан світлодіода

void setup() {
  size(400, 200);  // Розмір вікна
  String port = Serial.list()[0];  // Перший доступний порт
  serial = new Serial(this, port, 9600);  // Швидкість 9600 біт/с
}

void draw() {
  background(255);  // Білий фон

  // Кнопка "Ввімкнути"
  fill(0, 255, 0);  // Зелений
  rect(50, 50, 100, 50);
  fill(0);
  textAlign(CENTER, CENTER);
  text("ON", 100, 75);

  // Кнопка "Вимкнути"
  fill(255, 0, 0);  // Червоний
  rect(250, 50, 100, 50);
  fill(0);
  text("OFF", 300, 75);

  // Індикатор стану
  fill(0);
  textAlign(CENTER, CENTER);
  text(ledState ? "LED: ON" : "LED: OFF", width / 2, 150);
}

void mousePressed() {
  // Натиснули "Ввімкнути"
  if (mouseX > 50 && mouseX < 150 && mouseY > 50 && mouseY < 100) {
    serial.write('1');  // Надсилаємо '1' для ввімкнення світлодіода
    ledState = true;
  }

  // Натиснули "Вимкнути"
  if (mouseX > 250 && mouseX < 350 && mouseY > 50 && mouseY < 100) {
    serial.write('0');  // Надсилаємо '0' для вимкнення світлодіода
    ledState = false;
  }
}
