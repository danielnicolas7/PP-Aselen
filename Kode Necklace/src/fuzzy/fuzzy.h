#ifndef FUZZY_H_
#define FUZZY_H_

#include <Arduino.h>

class FuzzyClass {
  public:
    FuzzyClass();

    // Kompatibel: proxy dipakai untuk BPM & RR jika RR belum ada
    int classify(float co2_ppm, float temp_c, float proxy);

    // Versi lengkap (temp, bpm, rr, co2)
    int classify4(float temp_c, float bpm, float rr, float co2_ppm);

    String label(int cls);
};

extern FuzzyClass fuzzy;

#endif // FUZZY_H_
