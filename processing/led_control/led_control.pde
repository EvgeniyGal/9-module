// PROCESSING
// Керування вбудованим світлодіодом Nanit через серійний порт
import processing.serial.*;

Serial serial;
boolean ledState = false;
boolean gradientMode = false;
float hueShift = 0;
int lastColorSent = -1;

// Кнопки
float btnW = 120;
float btnH = 52;
float onX, onY, offX, offY, gradX, gradY;
boolean onPressed = false;
boolean offPressed = false;
boolean gradPressed = false;

void setup() {
  size(520, 360);
  smooth(8);
  colorMode(RGB, 255);
  frameRate(30);

  onX = 40;
  onY = 180;
  gradX = 200;
  gradY = 180;
  offX = 360;
  offY = 180;

  String port = Serial.list()[0];
  serial = new Serial(this, port, 9600);
  delay(1500);  // чекаємо ресет Nanit після відкриття порту
}

void draw() {
  if (gradientMode) {
    hueShift = (hueShift + 3) % 360;
    sendColor(currentLedColor());
  }

  drawBackground();
  drawHeader();
  drawLed();
  drawButton(onX, onY, btnW, btnH, color(46, 204, 113), color(39, 174, 96), "ON", onPressed || hit(onX, onY), onPressed);
  drawGradientButton(gradX, gradY, btnW, btnH, gradPressed || hit(gradX, gradY), gradPressed);
  drawButton(offX, offY, btnW, btnH, color(231, 76, 60), color(192, 57, 43), "OFF", offPressed || hit(offX, offY), offPressed);
  drawStatusBar();
}

void sendColor(color c) {
  int packed = ((int)red(c) << 16) | ((int)green(c) << 8) | (int)blue(c);
  if (packed == lastColorSent) return;
  lastColorSent = packed;

  serial.write('C');
  serial.write((int)red(c));
  serial.write((int)green(c));
  serial.write((int)blue(c));
}

void drawBackground() {
  for (int y = 0; y < height; y++) {
    float t = map(y, 0, height, 0, 1);
    stroke(lerpColor(color(24, 28, 42), color(12, 14, 22), t));
    line(0, y, width, y);
  }

  noStroke();
  fill(255, 8);
  rect(24, 24, width - 48, height - 48, 22);
}

void drawHeader() {
  fill(236, 240, 245);
  textAlign(CENTER, CENTER);
  textSize(22);
  text("Nanit LED Control", width / 2, 48);

  fill(150, 160, 180);
  textSize(12);
  text("Serial 9600 · Built-in RGB", width / 2, 72);
}

color currentLedColor() {
  if (gradientMode) {
    colorMode(HSB, 360, 255, 255);
    color c = color(hueShift, 255, 255);
    colorMode(RGB, 255);
    return c;
  }
  if (ledState) {
    return color(255, 245, 180);
  }
  return color(70, 55, 40);
}

void drawLed() {
  float cx = width / 2.0;
  float cy = 115;
  float r = 28;
  color led = currentLedColor();
  boolean active = ledState || gradientMode;

  if (active) {
    for (int i = 5; i >= 1; i--) {
      noStroke();
      fill(red(led), green(led), blue(led), 16 * i);
      ellipse(cx, cy, r * 2 + i * 14, r * 2 + i * 14);
    }
  }

  fill(55, 60, 72);
  ellipse(cx, cy + 2, r * 2 + 16, r * 2 + 16);
  fill(90, 96, 110);
  ellipse(cx, cy, r * 2 + 16, r * 2 + 16);
  fill(35, 38, 48);
  ellipse(cx, cy, r * 2 + 8, r * 2 + 8);

  fill(led);
  ellipse(cx, cy, r * 2, r * 2);
  fill(255, active ? 180 : 90);
  ellipse(cx - 6, cy - 7, r * 0.7, r * 0.45);

  if (!active) {
    fill(30, 25, 20, 80);
    ellipse(cx + 4, cy + 6, r * 0.9, r * 0.6);
  }
}

void drawButton(float x, float y, float w, float h, color topCol, color bottomCol, String label, boolean hot, boolean pressed) {
  float depth = pressed ? 2 : 7;
  float drawY = pressed ? y + 5 : y;

  noStroke();
  fill(0, pressed ? 35 : 80);
  rect(x + 4, y + depth + 5, w, h, 16);

  fill(red(bottomCol) * 0.45, green(bottomCol) * 0.45, blue(bottomCol) * 0.45);
  rect(x, drawY + depth, w, h, 16);

  color face = hot && !pressed ? lerpColor(topCol, color(255), 0.15) : topCol;
  color faceDark = hot && !pressed ? lerpColor(bottomCol, color(255), 0.08) : bottomCol;
  fill(face);
  rect(x, drawY, w, h, 16);

  fill(red(faceDark), green(faceDark), blue(faceDark), 160);
  rect(x + 2, drawY + h * 0.45, w - 4, h * 0.52, 0, 0, 14, 14);

  fill(255, pressed ? 35 : 100);
  rect(x + 10, drawY + 6, w - 20, h * 0.28, 12);

  stroke(255, 45);
  strokeWeight(1.4);
  noFill();
  rect(x, drawY, w, h, 16);

  if (pressed) {
    stroke(0, 60);
    rect(x + 2, drawY + 2, w - 4, h - 4, 14);
  }

  textAlign(CENTER, CENTER);
  textSize(20);
  fill(0, 60);
  text(label, x + w / 2, drawY + h / 2 + 1);
  fill(255);
  text(label, x + w / 2, drawY + h / 2 - 1);
}

void drawGradientButton(float x, float y, float w, float h, boolean hot, boolean pressed) {
  float depth = pressed ? 2 : 7;
  float drawY = pressed ? y + 5 : y;

  noStroke();
  fill(0, pressed ? 35 : 80);
  rect(x + 4, y + depth + 5, w, h, 16);

  fill(40, 30, 70);
  rect(x, drawY + depth, w, h, 16);

  for (int i = 0; i < w; i++) {
    float hue = (map(i, 0, w, 0, 360) + (gradientMode ? hueShift : 0)) % 360;
    colorMode(HSB, 360, 255, 255);
    stroke(hue, 220, hot && !pressed ? 255 : 230);
    colorMode(RGB, 255);
    line(x + i, drawY, x + i, drawY + h);
  }

  noStroke();
  fill(255, pressed ? 30 : 80);
  rect(x + 10, drawY + 6, w - 20, h * 0.28, 12);

  stroke(255, 55);
  strokeWeight(1.4);
  noFill();
  rect(x, drawY, w, h, 16);

  if (pressed) {
    stroke(0, 60);
    rect(x + 2, drawY + 2, w - 4, h - 4, 14);
  }

  textAlign(CENTER, CENTER);
  textSize(16);
  fill(0, 90);
  text("GRADIENT", x + w / 2, drawY + h / 2 + 1);
  fill(255);
  text("GRADIENT", x + w / 2, drawY + h / 2 - 1);
}

void drawStatusBar() {
  float x = 40;
  float y = 280;
  float w = width - 80;
  float h = 36;

  noStroke();
  fill(0, 50);
  rect(x + 2, y + 3, w, h, 12);
  fill(32, 36, 50);
  rect(x, y, w, h, 12);

  if (gradientMode) {
    colorMode(HSB, 360, 255, 255);
    fill(hueShift, 255, 255);
    colorMode(RGB, 255);
  } else if (ledState) {
    fill(46, 204, 113);
  } else {
    fill(120, 125, 140);
  }
  ellipse(x + 22, y + h / 2, 12, 12);

  fill(210, 215, 230);
  textAlign(LEFT, CENTER);
  textSize(14);
  String msg;
  if (gradientMode) {
    msg = "LED gradient  ·  full color palette";
  } else if (ledState) {
    msg = "LED is ON  ·  white light";
  } else {
    msg = "LED is OFF  ·  waiting";
  }
  text(msg, x + 40, y + h / 2);
}

boolean hit(float x, float y) {
  return mouseX > x && mouseX < x + btnW && mouseY > y && mouseY < y + btnH;
}

void mousePressed() {
  if (hit(onX, onY)) {
    onPressed = true;
    gradientMode = false;
    ledState = true;
    lastColorSent = -1;
    serial.write('1');
  }
  if (hit(gradX, gradY)) {
    gradPressed = true;
    gradientMode = true;
    ledState = true;
    hueShift = 0;
    lastColorSent = -1;
  }
  if (hit(offX, offY)) {
    offPressed = true;
    gradientMode = false;
    ledState = false;
    lastColorSent = -1;
    serial.write('0');
  }
}

void mouseReleased() {
  onPressed = false;
  offPressed = false;
  gradPressed = false;
}
