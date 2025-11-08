class Wavy {
  PVector initialPoint, endPoint;
  PVector initialHeading, endHeading;

  int numAnchors;
  float radius, theta, arcDistance, velocity, thickness, time, randomTime, octave, speed;
  float minArcDistance;
  Anchor[] anchors;

  Wavy(int _numAnchors, float _radius, float _theta, float _arcDistance) {
    numAnchors = _numAnchors;
    radius = _radius;
    theta = _theta;
    arcDistance = _arcDistance;

    //checkTheta();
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

      float splay = map(i, 0, numAnchors - 1, 0.0, 1.0);
      splay = pow(splay, 2);

      float deviation = sin(map(i, -1, numAnchors - 1, -HALF_PI, TWO_PI - HALF_PI));
      deviation = map(deviation, -1.0, 1.0, 0.0, 1.0);

      anchors[i] = new Anchor(anchorTheta, radius, velocity);
      anchors[i].deviation = deviation;
      anchors[i].splay = splay;
      anchors[i].numAnchors = numAnchors;
      anchors[i].arcDistance = arcDistance;
    }
  }

  void display() {
    noFill();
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

  void setSpeed(float _speed) {
    speed = _speed;
  }

  void setRandomTime(float _randomTime) {
    randomTime = _randomTime;
  }

  void setOctave(float _octave) {
    octave = _octave;
  }

  void setMinArcDistance(float _minArcDistance) {
    minArcDistance = _minArcDistance;
  }

  void setDirection(int _direction) {
    for (Anchor anchor : anchors) {
      anchor.setDirection(_direction);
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
