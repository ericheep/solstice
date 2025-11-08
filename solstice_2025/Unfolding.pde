class Unfolding {
  int numWavies = 10;
  float octave = 80;
  float speed = 10;
  float randomTime = 0;
  float radius = 0;
  float theta = 0;
  float arcDistance = 0;
  float thickness = 0;
  float minArcDistance = 0.25;
  int numAnchors = 20;
  int direction = 1;

  ArrayList<Wavy> wavies = new ArrayList<Wavy>();

  Unfolding(int _numWavies, float _radius, float _theta, float _arcDistance) {
    numWavies = _numWavies;
    radius = _radius;
    theta = _theta;
    arcDistance = _arcDistance;

    init();
  }

  void setRadius(float _radius) {
    radius = _radius;
    for (Wavy wavy : wavies) {
      wavy.setRadius(_radius);
    }
  }

  void setTheta(float _theta) {
    theta = _theta;
    for (Wavy wavy : wavies) {
      wavy.setTheta(theta);
    }
  }

  void setDirection(int direction) {
    for (Wavy wavy : wavies) {
      wavy.setDirection(direction);
    }
  }

  void setOctave(float _octave) {
    octave = _octave;
    wavies.clear();
    init();
  }

  void setThickness(float _thickness) {
    thickness = _thickness;
    wavies.clear();
    init();
  }

  void setNumAnchors(int _numAnchors) {
    numAnchors = _numAnchors;
    wavies.clear();
    init();
  }

  void setMinArcDistance(float _minArcDistance) {
    minArcDistance = _minArcDistance;
    wavies.clear();
    init();
  }

  void refresh() {
    wavies.clear();
    noiseSeed(int(random(50000)));
    init();
  }

  void init() {
    for (int i = 0; i < numWavies; i++) {
      float scalar = map(i, 0, numWavies - 1, minArcDistance, 1.0);
      float wavyThickness = map(i, 0, numWavies - 1, 10, thickness);
      Wavy wavy = new Wavy(numAnchors, radius, theta, arcDistance * scalar);

      wavy.setThickness(wavyThickness);
      wavy.setOctave(octave);
      // wavy.setSpeed(speed + i * 10);
      // wavy.setRandomTime(randomTime + i * 50);

      wavies.add(wavy);
    }
  }

  void display() {
    for (Wavy wavy : wavies) {
      wavy.display();
    }
  }
}
