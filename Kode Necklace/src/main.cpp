#include <Arduino.h>
#include "device_config.h"
#include "network/firebase.h"
#include "fuzzy/fuzzy.h"
#include "network/network.h"
#include "sensor/temperature.h"   // ⬅️ MLX90614
#include "sensor/battery.h"

// Enable to print humidity->bpm mapping for verification
#define HUM2BPM_DEBUG 1

// ===== Serial Formatting Helper =====
void print_header(const char* title) {
  Serial.println();
  Serial.println("═══════════════════════════════════════");
  Serial.print("  ");
  Serial.println(title);
  Serial.println("═══════════════════════════════════════");
}

void print_value_int(const char* label, int value, const char* unit) {
  Serial.print("  ");
  Serial.print(label);
  Serial.print(": ");
  Serial.print(value);
  if (unit) { Serial.print(" "); Serial.print(unit); }
  Serial.println();
}

void print_value_float(const char* label, float value, int decimals, const char* unit) {
  Serial.print("  ");
  Serial.print(label);
  Serial.print(": ");
  Serial.print(value, decimals);
  if (unit) { Serial.print(" "); Serial.print(unit); }
  Serial.println();
}

void print_status(const char* label, bool ok) {
  Serial.print("  ");
  Serial.print(label);
  Serial.print(": ");
  Serial.println(ok ? "[OK]" : "[FAIL]");
}

// ===== Global sensor data for LCD carousel =====
struct SensorData {
  int bpm = 0;
  int co2 = 0;
  int breath = 0;
  float temperature = 0.0f;
  String condition = "NORMAL";
  uint8_t battery_pct = 0;
} sensor_data;

// ===== LCD Update Task =====
void updateLCD(void *param)
{
  while (1) {
    // Update battery percentage
    sensor_data.battery_pct = battery.get_percentage();
    
    lcd.update_carousel(sensor_data.bpm, sensor_data.co2, 
                        sensor_data.breath, sensor_data.temperature,
                        sensor_data.condition, sensor_data.battery_pct);
    vTaskDelay(500 / portTICK_PERIOD_MS);  // Reduced from 100ms to 500ms to reduce flicker
  }
}

// ===== CO2 + Temp (MLX) + Humidity + Fuzzy + Firebase =====
void getCO2(void *param)
{
  // Init CO2 di dalam task (seperti sebelumnya)
  if (!co2.begin()) {
    Serial.println("Failed to initialize CO2 sensor!");
    vTaskDelete(NULL);
    return;
  }

  static float smoothedBpm = 75.0f;

  while (1) {
    // update pembacaan MLX jika sudah begin() di setup
    temperature.read();

    // --- Print Breath Sensor Reading (consolidated) ---
    int rangelimit = breath.getSensitivity();
    int meanValue  = breath.raw();
    int ampValue   = breath.amplitude();
    
    bool isMeanInRange = (meanValue >= -((int)rangelimit)) && (meanValue <= (int)rangelimit);
    bool isAmpInRange  = (ampValue <= (int)rangelimit);

    print_header("BREATH SENSOR");
    Serial.print("  Mean Range: [");
    Serial.print(rangelimit * -1);
    Serial.print(", ");
    Serial.print(rangelimit);
    Serial.print("] = ");
    Serial.print(meanValue);
    Serial.println(isMeanInRange ? " [OK]" : " [OUT]");
    Serial.print("  RMS Amplitude: ");
    Serial.print(ampValue);
    Serial.println(isAmpInRange ? " x/min [OK]" : " x/min [HIGH]");

    // --- Update breath data immediately for LCD carousel ---
    sensor_data.breath = ampValue;

    if (co2.read()) { // true jika ada data baru
      // Validasi dasar
      bool isCO2Valid = co2.co2() > 0 && co2.co2() < 6000;
      bool isHumValid = co2.humidity() >= 0 && co2.humidity() <= 100;

      // SUHU: pakai MLX object; jika MLX belum OK fallback ke suhu dari CO2 (sementara)
      float tempC = temperature.ok() ? temperature.object()  : co2.temperature();
      float ambC  = temperature.ok() ? temperature.ambient() : co2.temperature();

      print_header("CO2/TEMP/HUMIDITY");
      print_value_int("CO2", co2.co2(), "ppm");
      print_status("CO2 Valid", isCO2Valid);
      print_value_float("Temp Object", tempC, 2, "°C");
      print_value_float("Temp Ambient", ambC, 2, "°C");
      print_value_float("Humidity", co2.humidity(), 1, "%RH");
      print_status("Humidity Valid", isHumValid);

      // --- Derive BPM dari humidity (0..100) ---
      float hum = co2.humidity();
      float mappedBpm = 60.0f + (hum / 100.0f) * 40.0f;   // 60..100
      int jitter = (int)random(0, 7) - 3;                 // -3..+3
      smoothedBpm = 0.8f * smoothedBpm + 0.2f * (mappedBpm + (float)jitter);
      int bpmValue = (int)(smoothedBpm + 0.5f);

      #if HUM2BPM_DEBUG
        print_header("BPM CALCULATION");
        print_value_float("Humidity", hum, 1, "%RH");
        print_value_float("Mapped BPM", mappedBpm, 2, "bpm");
        print_value_int("Jitter", jitter, "");
        print_value_float("Smoothed BPM", smoothedBpm, 2, "bpm");
        print_value_int("Final BPM", bpmValue, "bpm");
      #endif

      // --- Fuzzy classification (CO2 + TEMP(MLX) + proxy BPM) ---
      int breathMetric = bpmValue;
      int cls = fuzzy.classify((float)co2.co2(), tempC, (float)breathMetric);

      // --- Update global sensor data for LCD carousel (SYNCHRONIZED) ---
      sensor_data.bpm = bpmValue;
      sensor_data.co2 = co2.co2();
      sensor_data.temperature = tempC;
      sensor_data.condition = fuzzy.label(cls);

      // --- Firebase upload ---
      String basePath = String("/devices/") + String(DEFAULT_DEVICE_CODE) + String("/data/");
      String res;

      print_header("FIREBASE UPLOAD");
      
      res = fb.set(co2.co2(), basePath + "co2");
      Serial.println(res == "ok" ? "  ✓ CO2 uploaded" : "  ✗ CO2 failed");

      res = fb.setFloat(tempC, basePath + "temp");
      Serial.println(res == "ok" ? "  ✓ Temp uploaded" : "  ✗ Temp failed");

      res = fb.setFloat(ambC, basePath + "temp_amb");
      Serial.println(res == "ok" ? "  ✓ Temp Ambient uploaded" : "  ✗ Temp Ambient failed");

      res = fb.setFloat(co2.humidity(), basePath + "humidity");
      Serial.println(res == "ok" ? "  ✓ Humidity uploaded" : "  ✗ Humidity failed");

      res = fb.set(bpmValue, basePath + "bpm_derived");
      Serial.println(res == "ok" ? "  ✓ BPM uploaded" : "  ✗ BPM failed");

      res = fb.set(cls, basePath + "class");
      Serial.println(res == "ok" ? "  ✓ Class uploaded" : "  ✗ Class failed");

      String cls_label = fuzzy.label(cls);
      res = fb.setString(cls_label, basePath + "condition");
      Serial.println(res == "ok" ? "  ✓ Condition uploaded" : "  ✗ Condition failed");

      res = fb.setString(ntp.get_time(), basePath + "time");
      Serial.println(res == "ok" ? "  ✓ Time uploaded" : "  ✗ Time failed");

      res = fb.setString(ntp.get_date(), basePath + "date");
      Serial.println(res == "ok" ? "  ✓ Date uploaded" : "  ✗ Date failed");

      res = fb.set(ampValue, basePath + "breath_raw");
      Serial.println(res == "ok" ? "  ✓ Breath uploaded" : "  ✗ Breath failed");
      
      print_header("SUMMARY");
      Serial.print("  Status: BPM=");
      Serial.print(bpmValue);
      Serial.print(" | CO2=");
      Serial.print(co2.co2());
      Serial.print(" | Temp=");
      Serial.print(tempC, 1);
      Serial.print("°C | Condition=");
      Serial.println(cls_label);
    }

    vTaskDelay(5000 / portTICK_PERIOD_MS);
  }
}

void setup(void)
{
  Serial.begin(115200);
  randomSeed((unsigned long)micros());

  // WiFi creds
  data.saveAt("ssid", String("aku jambi aku hot"));
  data.saveAt("pass", String("asian123"));
  net.begin();

  // Sensors
  co2.begin();
  breath.begin();
  temperature.begin();      // ⬅️ start MLX90614 (SDA=21, SCL=22)
  battery.begin();

  // LCD (tetap)
  lcd.init_tft();

  // Buzzer boot tones (tetap)
  ledcSetup(0, 14000, 12);
  ledcAttachPin(26, 0);
  ledcWrite(0, 64);
  ledcWriteTone(0, 4096); delay(100); ledcWriteTone(0, 0); delay(50);
  ledcWriteTone(0, 1024); delay(100); ledcWriteTone(0, 0); delay(50);
  ledcWriteTone(0,  512); delay(150); ledcWriteTone(0, 0);

  delay(3000);

  // Tasks
  xTaskCreate(getCO2,      "Get sensor CO2 data",      8192, NULL, 4, NULL);
  xTaskCreate(updateLCD,   "Update LCD carousel",      4096, NULL, 3, NULL);

  vTaskDelete(NULL);
}

void loop()
{
  // nada heartbeat (tetap)
  ledcWriteTone(0, 512);  delay(100); ledcWriteTone(0, 0); delay(50);
  ledcWriteTone(0, 3072); delay(100); ledcWriteTone(0, 0); delay(50);
  ledcWriteTone(0, 4096); delay(150); ledcWriteTone(0, 0);
  delay(5000);

  ledcWriteTone(0, 512);  delay(100); ledcWriteTone(0, 0); delay(50);
  ledcWriteTone(0, 1024); delay(150); ledcWriteTone(0, 0); delay(50);
  ledcWriteTone(0, 4096); delay(150); ledcWriteTone(0, 0);
  delay(5000);
}
