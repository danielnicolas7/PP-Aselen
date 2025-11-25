#include "co2.h"

Co2Class::Co2Class() : _initialized(false), _co2(400), _temperature(25.0), _humidity(50.0) {}

bool Co2Class::begin() {
  Wire.begin();
  Serial.println(F("[CO2] Initializing SCD4x sensor..."));
  
  if (!scd.begin()) {
    Serial.println(F("[CO2] ERROR: SCD4x not detected! Check wiring (SDA=21, SCL=22, 3.3V)."));
    _initialized = false;
    return false;
  }

  scd.startPeriodicMeasurement();
  _initialized = true;
  Serial.println(F("[CO2] SCD4x initialization successful."));
  delay(2000);
  return true;
}

bool Co2Class::read() {
  if (!_initialized) {
    Serial.println(F("[CO2] ERROR: Sensor not initialized."));
    return false;
  }

  if (scd.readMeasurement()) {
    int raw_co2 = scd.getCO2();
    _temperature = scd.getTemperature();
    _humidity = scd.getHumidity();

    // --- Debug Output ---
    Serial.println(F("---- SCD4x Reading ----"));
    Serial.print(F("Raw CO2: ")); Serial.println(raw_co2);
    Serial.print(F("Temp: ")); Serial.print(_temperature); Serial.println(F(" °C"));
    Serial.print(F("Humidity: ")); Serial.print(_humidity); Serial.println(F(" %RH"));

    // --- Handling invalid readings ---
    if (raw_co2 <= 0 || raw_co2 > 10000) {
      Serial.println(F("[CO2] WARNING: Invalid CO2 reading detected! Applying fallback..."));
      raw_co2 = 400; // fallback ke default aman
    }

    // --- Kalibrasi offset otomatis ---
    if (_baselineOffset == 0 && raw_co2 < 400) {
      _baselineOffset = 400 - raw_co2;
      Serial.print(F("[CO2] Auto-calibration offset set to "));
      Serial.println(_baselineOffset);
    }

    // --- Terapkan offset dan batasi range ---
    _co2 = raw_co2 + _baselineOffset;
    if (_co2 < 400) _co2 = 400;
    if (_co2 > 5000) _co2 = 5000;

    return true;
  } else {
    Serial.println(F("[CO2] WARNING: No new measurement available yet."));
    return false;
  }
}

int Co2Class::co2() {
  static int last_valid = 400;
  if (_co2 <= 0) {
    Serial.println(F("[CO2] WARNING: Invalid CO2 detected, using last valid value."));
    return last_valid;
  }
  last_valid = _co2;
  return _co2;
}

float Co2Class::temperature() {
  return _temperature;
}

float Co2Class::humidity() {
  return _humidity;
}

Co2Class co2;
