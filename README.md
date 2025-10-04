float x, y;

int NUM_ENEMIES = 6;
float[] enemyX = new float[NUM_ENEMIES];
float[] enemyY = new float[NUM_ENEMIES];

boolean collision = false;

float ENEMY_POS = 50;

void setup() {
  size(800, 800);
  noStroke();
  frameRate(15);

  x = width / 2;
  y = height / 2;

  randomSeed(millis());
  for (int i = 0; i < NUM_ENEMIES; i++) {
    initEnemy(i);
  }
}

void initEnemy(int idx) {
  // Place enemy randomly anywhere in the canvas
  enemyX[idx] = random(ENEMY_POS, width - ENEMY_POS);
  enemyY[idx] = random(ENEMY_POS, height - ENEMY_POS);
}

void drawScenicGarden() {
  // Sky
  background(120, 190, 255);

  // Clouds
  for (int i = 0; i < 5; i++) {
    float cx = 110 + i * 140;
    float cy = 100 + 20 * sin(frameCount * 0.02 + i); // gentle cloud movement
    fill(255, 255, 255, 220);
    ellipse(cx, cy, 90, 44);
    ellipse(cx + 30, cy + 10, 60, 34);
    ellipse(cx - 30, cy - 8, 60, 34);
  }

  // Distant Trees
  for (int i = 0; i < 6; i++) {
    float tx = 50 + i * 140;
    float ty = 300 + random(-15, 15);
    fill(60, 160, 100);
    ellipse(tx, ty, 60, 120);
    fill(90, 55, 30);
    rect(tx - 10, ty + 40, 20, 30);
  }

  // Grass
  fill(60, 200, 80);
  rect(0, height * 0.7, width, height * 0.3);

  // Flowers
  for (int i = 0; i < 24; i++) {
    float fx = random(width);
    float fy = random(height*0.7, height-30);
    fill(255, 255, 150);
    ellipse(fx, fy, 18, 18);
    for (int p = 0; p < 8; p++) {
      float angle = TWO_PI * p / 8;
      fill(random(240,255), random(100,180), random(100,255));
      ellipse(fx + cos(angle)*10, fy + sin(angle)*10, 9, 9);
    }
    fill(235, 200, 30);
    ellipse(fx, fy, 7, 7);
  }
}

void drawCreature(float scl) {
  // Butterfly body
  pushMatrix();
  scale(scl);
  // Wings
  fill(180, 100, 255, 180);
  ellipse(-18, 0, 40, 60);
  ellipse(18, 0, 40, 60);
  fill(255, 200, 120, 200);
  ellipse(-22, -12, 26, 36);
  ellipse(22, -12, 26, 36);

  // Body
  fill(100, 60, 20);
  rectMode(CENTER);
  rect(0, 0, 14, 48, 12);

  // Head
  fill(255, 180, 200);
  ellipse(0, -30, 26, 22);

  // Eyes
  fill(30, 30, 40);
  ellipse(-6, -32, 6, 6);
  ellipse(6, -32, 6, 6);

  // Smile
  noFill();
  stroke(220, 60, 120);
  strokeWeight(2);
  arc(0, -28, 14, 8, 0, PI);

  // Antennae
  stroke(100, 60, 20);
  line(-5, -40, -13, -55);
  line(5, -40, 13, -55);

  noStroke();
  popMatrix();
}

void drawEnemy(float ex, float ey) {
  // Ladybug enemy
  pushMatrix();
  translate(ex, ey);

  // Body
  fill(255, 40, 40);
  ellipse(0, 0, 30, 22);

  // Head
  fill(40, 40, 40);
  ellipse(0, -11, 13, 13);

  // Eyes
  fill(255);
  ellipse(-4, -13, 4, 4);
  ellipse(4, -13, 4, 4);
  fill(0);
  ellipse(-4, -13, 2, 2);
  ellipse(4, -13, 2, 2);

  // Ladybug spots
  fill(0, 0, 0, 180);
  for (int i = 0; i < 6; i++) {
    float a = TWO_PI * i / 6;
    ellipse(12 * cos(a), 6 * sin(a), 4, 4);
  }
  // Antennae
  stroke(40);
  strokeWeight(2);
  line(-4, -16, -10, -24);
  line(4, -16, 10, -24);
  noStroke();

  popMatrix();
}

void updateEnemy(int idx) {
  enemyX[idx] += random(-ENEMY_POS, ENEMY_POS);
  enemyY[idx] += random(-ENEMY_POS, ENEMY_POS);

  // Stay inside the canvas (move everywhere)
  if (enemyX[idx] < ENEMY_POS) enemyX[idx] = ENEMY_POS;
  if (enemyX[idx] > width - ENEMY_POS) enemyX[idx] = width - ENEMY_POS;
  if (enemyY[idx] < ENEMY_POS) enemyY[idx] = ENEMY_POS;
  if (enemyY[idx] > height - ENEMY_POS) enemyY[idx] = height - ENEMY_POS;
}

boolean checkCollision(float x1, float y1, float x2, float y2, float diameter) {
  float diffX = x2 - x1;
  float diffY = y2 - y1;
  float radius = diameter / 2;
  return (diffX * diffX + diffY * diffY < radius * radius);
}

boolean checkCollisions() {
  for (int i = 0; i < NUM_ENEMIES; i++) {
    if (checkCollision(x, y, enemyX[i], enemyY[i], 48)) {
      return true;
    }
  }
  return false;
}

void updateCollision() {
  if (!collision) {
    collision = checkCollisions();
  }

  if (collision) {
    fill(0, 180);
    textAlign(CENTER, CENTER);
    textSize(48);
    text("Game Over!", width / 2, height / 2);
  }
}

void draw() {
  // Draw the garden background just once (scenic view remains unchanged)
  if (frameCount == 1) {
    drawScenicGarden();
    // Save the background as an image
    saveFrame("garden-bg.png");
  }
  // Load and display the saved background image every frame for static background
  PImage bg = loadImage("garden-bg.png");
  image(bg, 0, 0, width, height);

  updateCollision();

  // Creature follows the mouse if game is not over
  if (!collision) {
    x = mouseX;
    y = mouseY;
  }

  pushMatrix();
  translate(x, y);
  drawCreature(1);
  popMatrix();

  if (!collision) {
    updateCollision();
    for (int i = 0; i < NUM_ENEMIES; i++) {
      updateEnemy(i);
    }
  }
  for (int i = 0; i < NUM_ENEMIES; i++) {
    drawEnemy(enemyX[i], enemyY[i]);
  }
}
