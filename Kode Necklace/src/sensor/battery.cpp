#include "battery.h"

BatteryClass *batt_instances;

BatteryClass::BatteryClass(){
  batt_instances = this;
}

void BatteryClass::begin(){
  pinMode(_pin, INPUT);
  Serial.println("Battery sensor initialized on GPIO 35 (ADC1 - Wi-Fi safe)");
}

uint8_t BatteryClass::get_percentage(){
  // Prevent ADC2 timeout errors - ADC1 is safe with Wi-Fi
  int voltage_mv = analogReadMilliVolts(_pin);
  if (voltage_mv <= 0) {
    return 0;  // Return 0 if read fails
  }
  return map(voltage_mv, 2800, 3200, 0, 100);
}

float BatteryClass::get_voltage(){
  int voltage_mv = analogReadMilliVolts(_pin);
  if (voltage_mv <= 0) {
    return 0.0;  // Return 0 if read fails
  }
  return voltage_mv / 1000.0;
}

BatteryClass battery;