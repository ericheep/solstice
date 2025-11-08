class Anchor {
  PVector originPoint, currentPoint, heading;
  int direction, numAnchors;
  float theta, radius, velocity, deviation, offset, velocityScalar, thickness;
  float currentRadius, arcDistance;
  float nM, nT, nH, nO, time;
  PVector cp1, cp2, ap;

  Anchor(float _theta, float _radius, float _velocity) {
    theta = _theta;
    radius = _radius;
    velocity = _velocity;
    direction = 1;
    offset = 40;

    originPoint = PVector.fromAngle(theta).setMag(radius);
    heading = PVector.fromAngle(theta + HALF_PI).setMag(velocity);
  }

  void setDirection(int _direction) {
    direction = _direction;
  }

  PVector getPoint() {
    originPoint = PVector.fromAngle(theta).setMag(radius);

    float t = theta;
    if (direction == 1) {
      t += TWO_PI;
    } else {
      t += TWO_PI * 2;
    }

    float octaveScalar = map(octave, 0, 1000, 1, 100);
    float speedScalar = map(speed, 0, 1000, 0.001, 0.03);

    float noiseTheta = noise(t * octaveScalar, time * speedScalar);
    nT = map(noiseTheta, 0.0, 1.0, -0.0, 0.0);

    float noiseOffset = noise(t * octaveScalar, time * speedScalar);
    nO = map(pow(noiseOffset, 0.5), 0.0, 1.0, 0, thickness);

    float offset = nO / 2.0;

    currentRadius = radius + deviation * offset * direction;
    velocity = (radius + deviation * offset) / numAnchors * arcDistance / PI;

    currentPoint = PVector.fromAngle(theta + nT).setMag(currentRadius);
    return currentPoint;
  }

  PVector getHeading() {
    float noiseHeading = noise(theta * 2, time * 0.01);
    nH = map(noiseHeading, 0.0, 1.0, -PI, PI);

    return PVector.fromAngle(theta + nT + nH + HALF_PI).setMag(velocity).mult(direction);
  }

  void setNoise(float _time) {
    time = _time;
  }

  void setRadius(float _radius) {
    radius = _radius;
  }

  void setTheta(float _theta) {
    theta = _theta;
  }

  void setThickness(float _thickness) {
    thickness = _thickness;
  }

  void update() {
  }
}

class Tear {
  PVector initialPoint, endPoint;
  PVector initialHeading, endHeading;

  int numAnchors;
  float radius, theta, arcDistance, velocity, thickness, time;
  Anchor[] anchors;

  Tear(int _numAnchors, float _radius, float _theta, float _arcDistance, float _thickness) {
    numAnchors = _numAnchors;
    radius = _radius;
    theta = _theta;
    arcDistance = _arcDistance;

    //checkTheta();

    thickness = _thickness;

    anchors = new Anchor[numAnchors];

    initializeAnchors();
  }

  void checkTheta() {
    if (theta < 0) {
      theta += TWO_PI;
    } else if (theta > TWO_PI) {
      theta -= TWO_PI;
    }
  }

  void initializeAnchors() {
    float initialTheta = theta - arcDistance / 2.0;
    float splineDistance = arcDistance / numAnchors;

    for (int i = 0; i < numAnchors; i++) {
      float anchorTheta = initialTheta + splineDistance * (i + 1);

      anchors[i] = new Anchor(anchorTheta, radius, velocity);
      float d = sin(map(i, -1, numAnchors - 1, -HALF_PI, TWO_PI - HALF_PI));
      anchors[i].deviation = map(d, -1.0, 1.0, 0.0, 1.0);
      anchors[i].numAnchors = numAnchors;
      anchors[i].arcDistance = arcDistance;
    }
  }

  void display() {
    beginShape();

    float initialTheta = theta - arcDistance / 2.0;

    initialPoint = PVector.fromAngle(initialTheta).setMag(radius);
    initialHeading = PVector.fromAngle(initialTheta + HALF_PI).setMag(velocity);

    vertex(initialPoint.x, initialPoint.y);
    PVector controlPoint1 = initialPoint.copy().add(initialHeading);

    for (int i = 0; i < numAnchors; i++) {
      anchors[i].setDirection(1);
      PVector nextPoint = anchors[i].getPoint();
      PVector nextHeading = anchors[i].getHeading();

      PVector controlPoint2 = nextPoint.copy().sub(nextHeading);

      bezierVertex(controlPoint1.x, controlPoint1.y, controlPoint2.x, controlPoint2.y, nextPoint.x, nextPoint.y);

      controlPoint1 = nextPoint.copy().add(nextHeading);
    }

    PVector endingPoint = anchors[numAnchors - 1].getPoint();
    PVector endingHeading = anchors[numAnchors - 1].getHeading();

    controlPoint1 = endingPoint.copy().sub(endingHeading);

    for (int i = numAnchors - 1; i >= 0; i--) {
      anchors[i].setDirection(-1);
      PVector nextPoint = anchors[i].getPoint();
      PVector nextHeading = anchors[i].getHeading();

      PVector controlPoint2 = nextPoint.copy().sub(nextHeading);

      bezierVertex(controlPoint1.x, controlPoint1.y, controlPoint2.x, controlPoint2.y, nextPoint.x, nextPoint.y);

      controlPoint1 = nextPoint.copy().add(nextHeading);
    }

    PVector controlPoint2 = initialPoint.copy().sub(initialHeading.mult(-1));
    bezierVertex(controlPoint1.x, controlPoint1.y, controlPoint2.x, controlPoint2.y, initialPoint.x, initialPoint.y);

    endShape();
  }

  void setNoiseTime(float _time) {
    time = _time;
  }

  void setRadius(float _radius) {
    radius = _radius;
    for (int i = 0; i < numAnchors; i++) {
      anchors[i].setRadius(radius);
    }
  }

  void setThickness(float _thickness) {
    thickness = _thickness;
    for (int i = 0; i < numAnchors; i++) {
      anchors[i].setThickness(thickness);
    }
  }

  void setArcDistance(float _arcDistance) {
    arcDistance = _arcDistance;

    float initialTheta = theta - arcDistance / 2.0;
    float splineDistance = arcDistance / numAnchors;

    for (int i = 0; i < numAnchors; i++) {
      float anchorTheta = initialTheta + splineDistance * (i + 1);
      anchors[i].setTheta(anchorTheta);
    }
  }

  void setTheta(float _theta) {
    theta = _theta;
  }

  void update() {
    for (int i = 0; i < numAnchors; i++) {
      anchors[i].setNoise(time);
    }
  }
}

import processing.svg.*;

import controlP5.*;
ControlP5 cp5;

Tear tear;

int octave = 64;
int speed = 80;
float randomTime = 0;

void setup() {
  cp5 = new ControlP5(this);
  cp5.addSlider("octave").setPosition(10, 50).setRange(0, 1000);
  cp5.addSlider("speed").setPosition(10, 70).setRange(0, 1000);

  size(720, 528);

  noFill();
  strokeWeight(1);

  tear = new Tear(1000, 0, -PI / 2.0, PI / 2.0, 20);
  randomTime = random(10000);
  noLoop();
}

void draw() {
  background(255);
  beginRecord(SVG, "test.svg");

  pushMatrix();
  translate(width / 2.0, height / 2.0);
  //stroke(0, 0, 0);

  int numRings = 9;
  int numTears = 0;

  for (int j = 0; j < numRings; j++) {
    float scalar = map(j, 0, numRings - 1, 0.0, 1.0);
    
    float r = map(pow(scalar, 2), 0.0, 1.0, 140, 250);
    float minArc = map(pow(scalar, .5), 0.0, 1.0,  HALF_PI * 0.125, HALF_PI * 0.25);
    float maxArc = map(pow(scalar, .5), 0.0, 1.0, HALF_PI * 0.25, PI);
    float minThickness = map(pow(scalar, 1.5), 0.0, 1.0, 1, 3);
    float maxThickness = map(pow(scalar, 1.5), 0.0, 1.0, 12, 90);
    float theta = map(pow(scalar, 1), 0.0, 1.0, 0, TWO_PI * 2.45);

    numTears = int(j * 2.4) + 1;

    for (int i = numTears - 1; i >= 0; i--) {
      float t = map(i, 0, numTears, minThickness, maxThickness);
      float a = map(i, 0, numTears, minArc, maxArc);

      tear.setThickness(t);
      tear.setTheta(theta);
      tear.setArcDistance(a);
      tear.setRadius(r);
      tear.setNoiseTime(randomTime);

      if (j > 1) {
        tear.update();
        tear.display();
      }
    }
  }

  popMatrix();
  endRecord();
}
