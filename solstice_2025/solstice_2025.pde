import processing.svg.*;
import controlP5.*;
ControlP5 cp5;

ArrayList<Unfolding> unfoldings = new ArrayList<Unfolding>();

int numUnfoldings = 2;
int numWavies = 30;
int numAnchors = 500;

float octave = 1;
float speed = 100;
float rotation = 0;
int strokeWeight = 1;

float thickness = 1000;
float radius = 100;
float arcDistanceScalar = 1.0;
float minArcDistance = 0.25;

boolean record = false;

void setup() {
  //size(660, 900);
  fullScreen();
  
  initUnfoldings();

  cp5 = new ControlP5(this);
  cp5.addSlider("setNumUnfoldings")
    .setPosition(10, 10)
    .setRange(2, 15)
    .setColorLabel(0)
    .setValue(3);
  ;

  cp5.addSlider("setNumWavies")
    .setPosition(10, 20)
    .setRange(2, 40)
    .setColorLabel(0)
    .setValue(1);
  ;

  cp5.addSlider("setRadius")
    .setPosition(10, 30)
    .setRange(1, 500)
    .setColorLabel(0)
    .setValue(59);
  ;

  cp5.addSlider("setOctave")
    .setPosition(10, 40)
    .setRange(0.25, 10.0)
    .setColorLabel(0)
    .setValue(1);
  ;

  cp5.addSlider("setThickness")
    .setPosition(10, 50)
    .setRange(1, 800)
    .setColorLabel(0)
    .setValue(250);
  ;

  cp5.addSlider("setArcDistanceScalar")
    .setPosition(10, 60)
    .setRange(0.0, 40.0)
    .setColorLabel(0)
    .setValue(1.0);
  ;

  cp5.addSlider("setMinArcDistance")
    .setPosition(10, 70)
    .setRange(0.0, 1.0)
    .setColorLabel(0)
    .setValue(0.25);
  ;

  cp5.addSlider("rotation")
    .setPosition(10, 80)
    .setRange(0.0, TWO_PI)
    .setColorLabel(0)
    .setValue(0);
  ;
  
    cp5.addSlider("setStrokeWeight")
    .setPosition(10, 90)
    .setRange(1, 8)
    .setColorLabel(0)
    .setValue(0);
  ;


  setNumWavies(numWavies);

  noFill();
  strokeWeight(9);
}

void draw() {
  background(0, 0, 0);

  if (record) beginRecord(SVG, "solstice-2025-####.svg");
  stroke(255, 255, 255);
  pushMatrix();
  translate(width / 2.0, height / 2.0);
  rotate(rotation);
  for (Unfolding unfolding : unfoldings) {
    unfolding.display();
  }
  popMatrix();

  if (record) {
    endRecord();
    record = false;
  }
}

void initUnfoldings() {
  unfoldings.clear();
  for (int i = 0; i < numUnfoldings; i++) {
    float theta = map(i, 0, numUnfoldings, 0, TWO_PI);
    float arcDistance = TWO_PI / (numUnfoldings - 1);
    arcDistance *= arcDistanceScalar;

    Unfolding unfolding = new Unfolding(numWavies, radius, theta, arcDistance);
    unfolding.setThickness(thickness);
    unfolding.setNumAnchors(numAnchors);
    unfolding.setMinArcDistance(minArcDistance);
    // unfolding.setDirection(1);
    unfoldings.add(unfolding);
  }
}

void setNumUnfoldings(int n) {
  numUnfoldings = n;
  initUnfoldings();
}

void setNumWavies(int n) {
  numWavies = n;
  initUnfoldings();
}

void setArcDistanceScalar(float s) {
  arcDistanceScalar = s;
  initUnfoldings();
}

void setRadius(float r) {
  radius = r;
  for (Unfolding unfolding : unfoldings) {
    unfolding.setRadius(r);
  }
}

void setOctave(float o) {
  octave = o;
  for (Unfolding unfolding : unfoldings) {
    unfolding.setOctave(o);
  }
}

void setThickness(float t) {
  thickness = t;
  for (Unfolding unfolding : unfoldings) {
    unfolding.setThickness(t);
  }
}

void setMinArcDistance(float d) {
  minArcDistance = d;
  for (Unfolding unfolding : unfoldings) {
    unfolding.setMinArcDistance(d);
  }
}

void setStrokeWeight(int w) {
  strokeWeight(w);
}

void keyPressed() {
  if (key == 's') {
    record = true;
  }

  if (key == 'r') {
    for (Unfolding unfolding : unfoldings) {
      unfolding.refresh();
    }
  }
}
