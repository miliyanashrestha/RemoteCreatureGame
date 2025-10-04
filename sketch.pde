float x, y;

float[] creatureX = {};
float[] creatureY = {};
float[] creatureLen = {};
float[] creatureTheta = {};

float enemyX, enemyY;

boolean collision = false;

float ENEMY_POS = 50;

int SCL = 4;

float MINI_CREATURE_THETA = 0.3;
float MINI_CREATURE_LEN = 25;

void initEnemy() {
  if (width / 2 - x > 3 * ENEMY_POS) {
    enemyX = width / 2 - x;
  } else if (random(1) > 0.5) {
    enemyX = 0 + ENEMY_POS;
  } else {
    enemyX = width - ENEMY_POS;
  }
  if (height / 2 - y > 3 * ENEMY_POS) {
    enemyY = height / 2 - y;
  } else if (random(1) > 0.5) {
    enemyY = 0 + ENEMY_POS;
  } else {
    enemyY = height - ENEMY_POS;
  }
}

void setup() {
  size(800, 800);
  noStroke();
  frameRate(15);

  x = width / 2;
  y = height / 2;

  randomSeed(millis());
  initEnemy();
}

void drawCreature(float scl) {
  stroke(160, 125, 87);
  strokeWeight(5);

  // draw the feet
  float len = 3;
  line(15 / scl, 50 / scl, (len * (15 * cos(200 / PI))) / scl, (len * (50 * sin(200 / PI))) / scl);
  line(-15 / scl, 50 / scl, -(len * (15 * cos(160 / PI))) / scl, (len * (50 * sin(160 / PI))) / scl);

  // draw the hands
  len = 15;
  line(15 / scl, -25 / scl, (len + 15) / scl, 0);
  line(-15 / scl, -25 / scl, -(len + 15) / scl, 0);
  
  noStroke();

  // draw the body
  fill(260, 101, 36);
  ellipse(0, 0, 30 / scl, 100 / scl);

  // draw a square upon the body
  fill(119, 250, 126);
  rectMode(CENTER);
  rect(0, 0, 15 / scl, 50 / scl);
  
  // draw head
  fill(167, 161, 245);
  ellipse(0, -(50 +  10) / scl, 20 / scl, 20 / scl);

  // do the eyes
  fill(103, 237, 135);
  ellipse(-5 / scl, -(50 +  10) / scl - 2.5 / scl, 5 / scl, 5/ scl);
  ellipse(5 / scl, -(50 +  10) / scl - 2.5 / scl, 5 / scl, 5/ scl);
}

void drawEnemy() {
  fill(234, 234, 50);
  ellipse(0, 0, 12.5, 12.5);

  //stroke(12, 44, 260);
  fill(12, 44, 260);
  int n = 6;
  float delTheta = TWO_PI / n;
  float rectWidth = 2.5;
  rectMode(CORNERS);
  for (int i = 0; i < n; i++) {
    rect(12.5 * cos(delTheta * i) - rectWidth, 12.5 * sin(delTheta * i) - rectWidth, 16 * cos(delTheta * i) + rectWidth, 16 * sin(delTheta * i) + rectWidth);
  }
  //noStroke();
}

void addMilliCreature(float scl) {
  float len = random(25 / scl) + 100 / scl;
  float theta = random(PI);

  creatureX = append(creatureX, len * cos(theta));
  creatureY = append(creatureY, len * sin(theta));
  creatureLen = append(creatureLen, len);
  creatureTheta = append(creatureTheta, theta);
}

void updateMilliCreature(int i, float scl) {
  creatureTheta[i] += random(-MINI_CREATURE_THETA, MINI_CREATURE_THETA);
  creatureLen[i] += random(-MINI_CREATURE_LEN / scl, MINI_CREATURE_LEN / scl);
  if (creatureLen[i] < 75) {
    creatureLen[i] = 75;
  } else if (creatureLen[i] > 125) {
    creatureLen[i] = 125;
  }
  creatureX[i] = creatureLen[i] * cos(creatureTheta[i]);
  creatureY[i] = creatureLen[i] * sin(creatureTheta[i]);
}

void updateEnemy() {
  enemyX += random(-ENEMY_POS, ENEMY_POS);
  enemyY += random(-ENEMY_POS, ENEMY_POS);

  if (enemyX < 0 || enemyX > width || enemyY < 0 || enemyY > height) {
    initEnemy();

    addMilliCreature(SCL);
  }
}

boolean checkCollision(float x, float y, float diameter) {
  float diffX = enemyX - x;
  float diffY = enemyY - y;
  float radius = diameter / 2;
  if (diffX * diffX + diffY * diffY < radius * radius) {
    return true;
  } else {
    return false;
  }
}

boolean checkCollisions() {
  if (checkCollision(x, y, 100)) {
    return true;
  }
  for (int i = creatureLen.length - 1; i >= 0; i--) {
    if (checkCollision(x + creatureX[i], y + creatureY[i], 100 / SCL)) {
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
    fill(0);
    text("Game Over!", width / 2, height / 2);
  }
}

void draw() {
  background(28, 229, 217);

  updateCollision();
  if (!collision) {
    if (mouseX != 0 && mouseY != 0) {
      x = mouseX;
      y = mouseY;
    }
  }
  pushMatrix();
  translate(x, y);
  drawCreature(1);
  popMatrix();

  for (int i = 0; i < creatureX.length; i++) {
    pushMatrix();
    translate(x + creatureX[i], y + creatureY[i]);
    drawCreature(SCL);
    popMatrix();
    if (!collision) {
      updateMilliCreature(i, SCL);
    }
  }

  if (!collision) {
    updateCollision();
  }
  if (!collision) {
    updateEnemy();
  }
  pushMatrix();
  translate(enemyX, enemyY);
  drawEnemy();
  popMatrix();
}
