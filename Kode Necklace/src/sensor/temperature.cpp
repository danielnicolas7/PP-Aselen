#include "temperature.h"

TemperatureClass temperature;

TemperatureClass::TemperatureClass() {}

bool TemperatureClass::begin(uint8_t addr) {
  Wire.begin(); // ESP32: SDA=21, SCL=22
  if (_mlx.begin(addr)) {
    _initialized = true;
    read(); // isi awal
    Serial.println(F("[MLX] MLX90614 initialized"));
    return true;
  }
  _initialized = false;
  Serial.println(F("[MLX] ERROR: MLX90614 not detected (cek SDA/SCL/3V3)."));
  return false;
}

bool TemperatureClass::read() {
  if (!_initialized) return false;

  float obj = _mlx.readObjectTempC();
  float amb = _mlx.readAmbientTempC();

  bool vobj = isfinite(obj) && obj > -20.0f && obj < 120.0f;
  bool vamb = isfinite(amb) && amb > -40.0f && amb < 120.0f;

  if (!vobj && !vamb) return false;

  if (vobj) _objC = _alpha * obj + (1.0f - _alpha) * _objC;
  if (vamb) _ambC = _alpha * amb + (1.0f - _alpha) * _ambC;

  return true;
}
