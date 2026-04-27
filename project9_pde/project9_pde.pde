// ============================================
// SNAKE GAME — Processing (.pde)
// Controls: Arrow Keys | WASD
// Features: 3 Levels, Score, High Score,
// Apple, Boundary Wall, Game Over
// ============================================

// --- Grid & Sizing ---
int COLS = 20;
int ROWS = 20;
int CELL; // calculated from screen size
int BOARD_X, BOARD_Y, BOARD_W, BOARD_H;
int HUD_H = 60;

// --- Snake ---
int[] snakeX = new int[400];
int[] snakeY = new int[400];
int snakeLen;
int dirX, dirY;
int nextDirX, nextDirY;

// --- Apple ---
int appleX, appleY;

// --- Game State ---
int score;
int highScore;
int level = 1; // 1=Easy 2=Medium 3=Hard
int[] speeds = {200, 130, 75}; // ms per tick
String[] levelNames = {"EASY", "MEDIUM", "HARD"};
color[] levelColors = {#00ff88, #ffcc00, #ff4466};

int lastTick;
boolean running = false;

// Screens: 0=start, 1=playing, 2=gameover
int screen = 0;

// Level button rects [x,y,w,h]
int[][] lvlBtn = new int[3][4];
boolean newHigh = false;

// ============================================
void setup() {
  // Auto-size to display
  size(420, 480);
  // For full screen on phone, replace above with:
  // fullScreen();

  smooth();
  textFont(createFont("Courier New", 16, true));
  initBoard();
  drawStartScreen();
}

void initBoard() {
  CELL = width / COLS;
  BOARD_W = COLS * CELL;
  BOARD_H = ROWS * CELL;
  BOARD_X = (width - BOARD_W) / 2;
  BOARD_Y = HUD_H;
}

// ============================================
void draw() {
  background(10, 10, 15);

  if (screen == 0) { drawStartScreen(); return; }
  if (screen == 2) { drawGameOver(); return; }

  // Tick logic
  if (running && millis() - lastTick > speeds[level - 1]) {
    lastTick = millis();
    tick();
  }

  drawHUD();
  drawBoard();
  drawApple();
  drawSnake();
}

// ============================================
// GAME LOGIC
// ============================================
void startGame() {
  int mid = COLS / 2;
  snakeLen = 3;
  for (int i = 0; i < snakeLen; i++) {
    snakeX[i] = mid - i;
    snakeY[i] = ROWS / 2;
  }
  dirX = 1; dirY = 0;
  nextDirX = 1; nextDirY = 0;
  score = 0;
  newHigh = false;
  placeApple();
  running = true;
  screen = 1;
  lastTick = millis();
}

void tick() {
  dirX = nextDirX;
  dirY = nextDirY;

  int hx = snakeX[0] + dirX;
  int hy = snakeY[0] + dirY;

  // Boundary collision
  if (hx < 0 || hx >= COLS || hy < 0 || hy >= ROWS) {
    endGame(); return;
  }
  // Self collision
  for (int i = 0; i < snakeLen; i++) {
    if (snakeX[i] == hx && snakeY[i] == hy) {
      endGame(); return;
    }
  }

  // Shift body
  for (int i = snakeLen - 1; i > 0; i--) {
    snakeX[i] = snakeX[i - 1];
    snakeY[i] = snakeY[i - 1];
  }
  snakeX[0] = hx;
  snakeY[0] = hy;

  // Eat apple
  if (hx == appleX && hy == appleY) {
    score += level * 10;
    snakeLen++;
    placeApple();
  }
}

void endGame() {
  running = false;
  if (score > highScore) {
    highScore = score;
    newHigh = true;
  }
  screen = 2;
}

void placeApple() {
  boolean ok = false;
  while (!ok) {
    appleX = int(random(COLS));
    appleY = int(random(ROWS));
    ok = true;
    for (int i = 0; i < snakeLen; i++) {
      if (snakeX[i] == appleX && snakeY[i] == appleY) { ok = false; break; }
    }
  }
}

// ============================================
// DRAWING
// ============================================
void drawHUD() {
  // HUD background
  fill(17, 17, 25);
  noStroke();
  rect(0, 0, width, HUD_H);

  // Bottom border
  stroke(levelColors[level - 1]);
  strokeWeight(2);
  line(0, HUD_H - 1, width, HUD_H - 1);

  // Score
  drawHUDItem("SCORE", str(score), width / 6, HUD_H / 2);
  // Level
  drawHUDItem("LEVEL", levelNames[level - 1], width / 2, HUD_H / 2);
  // Best
  drawHUDItem("BEST", str(highScore), 5 * width / 6, HUD_H / 2);
}

void drawHUDItem(String label, String val, float cx, float cy) {
  textAlign(CENTER, CENTER);
  fill(80);
  textSize(10);
  text(label, cx, cy - 10);
  fill(levelColors[level - 1]);
  textSize(20);
  text(val, cx, cy + 8);
}

void drawBoard() {
  // Subtle grid
  stroke(20, 20, 30);
  strokeWeight(0.5);
  for (int c = 0; c <= COLS; c++) {
    int x = BOARD_X + c * CELL;
    line(x, BOARD_Y, x, BOARD_Y + BOARD_H);
  }
  for (int r = 0; r <= ROWS; r++) {
    int y = BOARD_Y + r * CELL;
    line(BOARD_X, y, BOARD_X + BOARD_W, y);
  }

  // Boundary box (glow effect)
  noFill();
  stroke(levelColors[level - 1], 80);
  strokeWeight(6);
  rect(BOARD_X, BOARD_Y, BOARD_W, BOARD_H);
  stroke(levelColors[level - 1]);
  strokeWeight(2);
  rect(BOARD_X + 1, BOARD_Y + 1, BOARD_W - 2, BOARD_H - 2);
}

void drawSnake() {
  for (int i = snakeLen - 1; i >= 0; i--) {
    float t = (float)i / snakeLen;
    int x = BOARD_X + snakeX[i] * CELL + 1;
    int y = BOARD_Y + snakeY[i] * CELL + 1;
    int s = CELL - 2;

    if (i == 0) {
      fill(#00ff88);
    } else {
      int g = (int)(255 - t * 120);
      fill(0, g, 80);
    }
    noStroke();
    rect(x, y, s, s, 4);

    // Eyes on head
    if (i == 0) {
      float ex = x + s * 0.65;
      float ey = y + s * 0.25;
      if (dirX == -1) { ex = x + s * 0.1; }
      if (dirY == 1) { ey = y + s * 0.65; ex = x + s * 0.35; }
      if (dirY == -1) { ey = y + s * 0.1; ex = x + s * 0.35; }

      fill(10, 10, 15);
      ellipse(ex + 2, ey + 2, 5, 5);
      fill(255);
      ellipse(ex + 2, ey + 1, 2, 2);
    }
  }
}

void drawApple() {
  float ax = BOARD_X + appleX * CELL + CELL / 2.0;
  float ay = BOARD_Y + appleY * CELL + CELL / 2.0;
  float r = CELL / 2.0 - 2;

  // Apple body
  noStroke();
  fill(#ff3355);
  ellipse(ax, ay, r * 2, r * 2);

  // Shine
  fill(255, 255, 255, 90);
  ellipse(ax - r * 0.3, ay - r * 0.3, r * 0.6, r * 0.6);

  // Stem
  stroke(#44cc44);
  strokeWeight(2);
  line(ax, ay - r, ax + 3, ay - r - 5);
}

// ============================================
// SCREENS
// ============================================
void drawStartScreen() {
  background(10, 10, 15);

  // Title
  fill(#00ff88);
  textSize(48);
  textAlign(CENTER, CENTER);
  text("SNAKE", width / 2, height / 4);

  // Subtitle
  fill(80);
  textSize(13);
  text("Choose level & press ENTER or SPACE", width / 2, height / 4 + 44);

  // Level buttons
  int btnW = 90, btnH = 70, gap = 14;
  int totalW = 3 * btnW + 2 * gap;
  int startX = (width - totalW) / 2;
  int btnY = height / 2 - btnH / 2;

  String[] icons = {"EASY", "MED", "HARD"};
  String[] subs = {"Slow", "Normal", "Fast"};

  for (int i = 0; i < 3; i++) {
    int bx = startX + i * (btnW + gap);
    lvlBtn[i][0] = bx; lvlBtn[i][1] = btnY;
    lvlBtn[i][2] = btnW; lvlBtn[i][3] = btnH;

    boolean sel = (level == i + 1);
    stroke(sel ? levelColors[i] : color(50));
    strokeWeight(sel ? 3 : 1.5);
    fill(sel ? color(0, 30, 15) : color(17, 17, 25));
    rect(bx, btnY, btnW, btnH, 8);

    fill(sel ? levelColors[i] : color(80));
    textSize(sel ? 16 : 14);
    textAlign(CENTER, CENTER);
    text(icons[i], bx + btnW / 2, btnY + btnH / 2 - 8);
    textSize(11);
    fill(sel ? color(200) : color(60));
    text(subs[i], bx + btnW / 2, btnY + btnH / 2 + 14);
  }

  // Start button
  int sbW = 180, sbH = 48;
  int sbX = (width - sbW) / 2, sbY = height - 100;
  stroke(#00ff88);
  strokeWeight(2);
  fill(0, 40, 20);
  rect(sbX, sbY, sbW, sbH, 8);
  fill(#00ff88);
  textSize(18);
  textAlign(CENTER, CENTER);
  text("▶ START", width / 2, sbY + sbH / 2);

  fill(40);
  textSize(11);
  text("Arrow Keys / WASD to move", width / 2, height - 30);
}

void drawGameOver() {
  // Dim overlay
  fill(0, 0, 0, 200);
  rect(0, 0, width, height);

  textAlign(CENTER, CENTER);

  fill(#ff4466);
  textSize(38);
  text("GAME OVER", width / 2, height / 2 - 90);

  fill(#ffcc00);
  textSize(64);
  text(score, width / 2, height / 2 - 20);

  if (newHigh) {
    fill(#ffcc00);
    textSize(16);
    text("★ NEW HIGH SCORE! ★", width / 2, height / 2 + 38);
  } else {
    fill(80);
    textSize(14);
    text("Best: " + highScore, width / 2, height / 2 + 38);
  }

  // Retry hint
  stroke(#00ff88);
  strokeWeight(2);
  fill(0, 40, 20);
  int bw = 160, bh = 44;
  rect((width - bw) / 2 - 85, height / 2 + 70, bw, bh, 8);
  rect((width - bw) / 2 + 85, height / 2 + 70, bw, bh, 8);

  fill(#00ff88);
  textSize(15);
  text("MENU [M]", width / 2 - 85, height / 2 + 92);
  text("RETRY [R]", width / 2 + 85, height / 2 + 92);
}

// ============================================
// INPUT
// ============================================
void keyPressed() {
  // Start screen
  if (screen == 0) {
    if (keyCode == ENTER || key == ' ') { startGame(); return; }
    if (key == '1') { level = 1; }
    if (key == '2') { level = 2; }
    if (key == '3') { level = 3; }
    return;
  }

  // Game over screen
  if (screen == 2) {
    if (key == 'r' || key == 'R') { startGame(); return; }
    if (key == 'm' || key == 'M') { screen = 0; return; }
    return;
  }

  // Playing — direction
  if ((keyCode == UP || key == 'w' || key == 'W') && dirY != 1) { nextDirX = 0; nextDirY = -1; }
  if ((keyCode == DOWN || key == 's' || key == 'S') && dirY != -1) { nextDirX = 0; nextDirY = 1; }
  if ((keyCode == LEFT || key == 'a' || key == 'A') && dirX != 1) { nextDirX = -1; nextDirY = 0; }
  if ((keyCode == RIGHT || key == 'd' || key == 'D') && dirX != -1) { nextDirX = 1; nextDirY = 0; }
}

void mousePressed() {
  // Start screen — level buttons & start
  if (screen == 0) {
    for (int i = 0; i < 3; i++) {
      if (mouseX >= lvlBtn[i][0] && mouseX <= lvlBtn[i][0] + lvlBtn[i][2] &&
          mouseY >= lvlBtn[i][1] && mouseY <= lvlBtn[i][1] + lvlBtn[i][3]) {
        level = i + 1;
      }
    }
    // Start button area
    int sbX = (width - 180) / 2, sbY = height - 100;
    if (mouseX >= sbX && mouseX <= sbX + 180 &&
        mouseY >= sbY && mouseY <= sbY + 48) {
      startGame();
    }
    return;
  }

  // Game Over — Retry / Menu
  if (screen == 2) {
    int bh = 44, by = height / 2 + 70, bw = 160;
    // Menu button
    if (mouseX >= (width - bw) / 2 - 85 - bw/2 && mouseX <= (width - bw) / 2 - 85 + bw/2 &&
        mouseY >= by && mouseY <= by + bh) { screen = 0; return; }
    // Retry button
    if (mouseX >= (width - bw) / 2 + 85 - bw/2 && mouseX <= (width - bw) / 2 + 85 + bw/2 &&
        mouseY >= by && mouseY <= by + bh) { startGame(); return; }
  }
}
