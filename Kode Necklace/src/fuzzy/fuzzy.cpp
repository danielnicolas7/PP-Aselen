#include "fuzzy.h"

FuzzyClass fuzzy;
FuzzyClass::FuzzyClass() {}

// ====== Skoring sesuai Python-mu ======
static inline int score_temp(float t){
  if (t >= 38.0f) return 2;
  if (t >= 37.0f) return 1;
  if (t >= 33.0f) return 0;
  return -1;
}

static inline int score_bpm(float bpm){
  if (bpm >= 120.0f) return 2;
  if (bpm > 100.0f)  return 1;
  if (bpm >= 60.0f)  return 0;
  return -1;
}

static inline int score_rr(float rr){
  if (rr >= 25.0f) return 2;
  if (rr >= 18.0f) return 1;
  if (rr >= 12.0f) return 0;
  return -1;
}

// CO2 (ppm) untuk MQ: <1000 normal, 1000-2000 waspada, >2000 bahaya, <300 error
static inline int score_co2(float co2){
  if (co2 >= 2000.0f) return 2;
  if (co2 >= 1000.0f) return 1;
  if (co2 >= 300.0f)  return 0;
  return -1;
}

int FuzzyClass::classify4(float temp_c, float bpm, float rr, float co2_ppm){
  int s_temp = score_temp(temp_c);
  int s_bpm  = score_bpm(bpm);
  int s_rr   = score_rr(rr);
  int s_co2  = score_co2(co2_ppm);

  float avg = (s_temp + s_bpm + s_rr + s_co2) / 4.0f;

  if (avg >= 2.0f) return 2; // Danger
  if (avg >= 1.0f) return 1; // Medium
  return 0;                  // Normal
}

int FuzzyClass::classify(float co2_ppm, float temp_c, float proxy){
  return classify4(temp_c, proxy, proxy, co2_ppm);
}

String FuzzyClass::label(int cls){
  switch(cls){
    case 0: return String("Normal");
    case 1: return String("Medium");
    case 2: return String("Danger");
    default: return String("Unknown");
  }
}
