class Anchor {
  PVector originPoint, currentPoint, heading;
  int direction, numAnchors;
  float theta, radius, velocity, deviation, offset, velocityScalar, thickness, splay;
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

    float noiseOffset = noise(t * octaveScalar, time * speedScalar);
    nO = map(pow(noiseOffset, 0.5), 0.0, 1.0, 0, thickness);

    float offset = nO;

    currentRadius = radius + splay * offset;
    velocity = (radius + splay * offset) / numAnchors * arcDistance / PI;

    currentPoint = PVector.fromAngle(theta).setMag(currentRadius);
    return currentPoint;
  }

  PVector getHeading() {
    float noiseHeading = noise(theta * 2, time * 0.01);
    nH = map(noiseHeading, 0.0, 1.0, -PI, PI);
    nH = 0;

    return PVector.fromAngle(theta + nT + nH + HALF_PI).setMag(velocity).mult(direction);
  }

  void setNoise(float _time) {
    time = _time;
  }

  void setSplay(float _splay) {
    splay = _splay;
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
