#ifndef TEMPERATURE_H_
#define TEMPERATURE_H_

#include <Arduino.h>
#include <Wire.h>
#include <Adafruit_MLX90614.h>

class TemperatureClass {
  private:
    Adafruit_MLX90614 _mlx;
    bool  _initialized = false;
    float _objC = 36.0f;    // default aman
    float _ambC = 25.0f;    // default aman
    float _alpha = 0.2f;    // smoothing EMA

  public:
    TemperatureClass();
    bool begin(uint8_t addr = 0x5A); // alamat default MLX90614
    bool read();                     // update nilai; true jika sukses
    bool ok() const { return _initialized; }

    float object()  const { return _objC; }  // suhu objek (tubuh)
    float ambient() const { return _ambC; }  // suhu lingkungan
};

extern TemperatureClass temperature;

#endif // TEMPERATURE_H_
