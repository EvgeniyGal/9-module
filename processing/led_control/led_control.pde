// PROCESSING
// Керування вбудованим світлодіодом Nanit через серійний порт
import processing.serial.*;

Serial serial;
boolean ledState = false;

// Кнопки
float btnW = 130;
float btnH = 56;
float onX, onY, offX, offY;
boolean onPressed = false;
boolean offPressed = false;

void setup() {
  size(480, 320);
  smooth(8);

  onX = 70;
  onY = 150;
  offX = 280;
  offY = 150;

  String port = Serial.list()[0];
  serial = new Serial(this, port, 9600);
}

void draw() {
  drawBackground();
  drawHeader();
  drawLed();
  drawButton(onX, onY, btnW, btnH, color(46, 204, 113), color(39, 174, 96), "ON", onPressed || hit(onX, onY));
  drawButton(offX, offY, btnW, btnH, color(231, 76, 60), color(192, 57, 43), "OFF", offPressed || hit(offX, offY));
  drawStatusBar();
}

void drawBackground() {
  for (int y = 0; y < height; y++) {
    float t = map(y, 0, height, 0, 1);
    stroke(lerpColor(color(24, 28, 42), color(12, 14, 22), t));
    line(0, y, width, y);
  }

  // soft vignette panel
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

void drawLed() {
  float cx = width / 2.0;
  float cy = 110;
  float r = 28;

  // outer glow when ON
  if (ledState) {
    for (int i = 5; i >= 1; i--) {
      noStroke();
      fill(255, 230, 120, 18 * i);
      ellipse(cx, cy, r * 2 + i * 14, r * 2 + i * 14);
    }
  }

  // metal bezel
  fill(55, 60, 72);
  ellipse(cx, cy + 2, r * 2 + 16, r * 2 + 16);
  fill(90, 96, 110);
  ellipse(cx, cy, r * 2 + 16, r * 2 + 16);
  fill(35, 38, 48);
  ellipse(cx, cy, r * 2 + 8, r * 2 + 8);

  // LED body
  if (ledState) {
    fill(255, 245, 180);
    ellipse(cx, cy, r * 2, r * 2);
    fill(255, 255, 255, 180);
    ellipse(cx - 6, cy - 7, r * 0.7, r * 0.45);
  } else {
    fill(70, 55, 40);
    ellipse(cx, cy, r * 2, r * 2);
    fill(90, 75, 55, 120);
    ellipse(cx - 6, cy - 7, r * 0.7, r * 0.45);
    fill(30, 25, 20, 80);
    ellipse(cx + 4, cy + 6, r * 0.9, r * 0.6);
  }
}

void drawButton(float x, float y, float w, float h, color topCol, color bottomCol, String label, boolean hot) {
  boolean pressed = (label.equals("ON") && onPressed) || (label.equals("OFF") && offPressed);
  float depth = pressed ? 2 : 7;
  float drawY = pressed ? y + 5 : y;

  // drop shadow
  noStroke();
  fill(0, pressed ? 35 : 80);
  rect(x + 4, y + depth + 5, w, h, 16);

  // 3D base / thickness
  fill(red(bottomCol) * 0.45, green(bottomCol) * 0.45, blue(bottomCol) * 0.45);
  rect(x, drawY + depth, w, h, 16);

  // main face
  color face = hot && !pressed ? lerpColor(topCol, color(255), 0.15) : topCol;
  color faceDark = hot && !pressed ? lerpColor(bottomCol, color(255), 0.08) : bottomCol;
  fill(face);
  rect(x, drawY, w, h, 16);

  // soft bottom shade for volume
  fill(red(faceDark), green(faceDark), blue(faceDark), 160);
  rect(x + 2, drawY + h * 0.45, w - 4, h * 0.52, 0, 0, 14, 14);

  // glossy top highlight
  fill(255, pressed ? 35 : 100);
  rect(x + 10, drawY + 6, w - 20, h * 0.28, 12);

  // edge rim
  stroke(255, 45);
  strokeWeight(1.4);
  noFill();
  rect(x, drawY, w, h, 16);

  // inner dark edge for pressed look
  if (pressed) {
    stroke(0, 60);
    rect(x + 2, drawY + 2, w - 4, h - 4, 14);
  }

  // label with slight emboss
  textAlign(CENTER, CENTER);
  textSize(22);
  fill(0, 60);
  text(label, x + w / 2, drawY + h / 2 + 1);
  fill(255);
  text(label, x + w / 2, drawY + h / 2 - 1);
}

void drawStatusBar() {
  float x = 60;
  float y = 250;
  float w = width - 120;
  float h = 36;

  noStroke();
  fill(0, 50);
  rect(x + 2, y + 3, w, h, 12);
  fill(32, 36, 50);
  rect(x, y, w, h, 12);

  // status dot
  if (ledState) {
    fill(46, 204, 113);
  } else {
    fill(120, 125, 140);
  }
  ellipse(x + 22, y + h / 2, 12, 12);

  fill(210, 215, 230);
  textAlign(LEFT, CENTER);
  textSize(14);
  text(ledState ? "LED is ON  ·  white light" : "LED is OFF  ·  waiting", x + 40, y + h / 2);
}

boolean hit(float x, float y) {
  return mouseX > x && mouseX < x + btnW && mouseY > y && mouseY < y + btnH;
}

void mousePressed() {
  if (hit(onX, onY)) {
    onPressed = true;
    serial.write('1');
    ledState = true;
  }
  if (hit(offX, offY)) {
    offPressed = true;
    serial.write('0');
    ledState = false;
  }
}

void mouseReleased() {
  onPressed = false;
  offPressed = false;
}
