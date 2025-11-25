#include "breath.h"
#include <math.h>

BreathClass *breath_instances;

BreathClass::BreathClass(){
  breath_instances = this;
}

void BreathClass::begin(){
  const i2s_config_t i2s_config = {
    .mode = i2s_mode_t(I2S_MODE_MASTER | I2S_MODE_RX),
    .sample_rate = 44100,
    .bits_per_sample = i2s_bits_per_sample_t(16),
    .channel_format = I2S_CHANNEL_FMT_ONLY_LEFT,
    .communication_format = i2s_comm_format_t(I2S_COMM_FORMAT_STAND_I2S),
    .intr_alloc_flags = 0,
    .dma_buf_count = 8,
    .dma_buf_len = bufferLen,
    .use_apll = false
  };

  i2s_driver_install(I2S_PORT, &i2s_config, 0, NULL);

  const i2s_pin_config_t pin_config = {
    .bck_io_num   = I2S_SCK,
    .ws_io_num    = I2S_WS,
    .data_out_num = -1,
    .data_in_num  = I2S_SD
  };

  i2s_set_pin(I2S_PORT, &pin_config);
  i2s_start(I2S_PORT);
}

int BreathClass::raw(){
  size_t bytesIn = 0;
  esp_err_t res = i2s_read(I2S_PORT, _sBuffer, sizeof(_sBuffer), &bytesIn, portMAX_DELAY);
  if (res != ESP_OK || bytesIn == 0) return 0;

  int16_t samples = bytesIn / sizeof(_sBuffer[0]);
  long sum = 0;
  for (int i = 0; i < samples; ++i) sum += _sBuffer[i];
  float mean = (float)sum / (float)samples;

  return (int)mean; // bisa negatif
}

int BreathClass::amplitude(){
  size_t bytesIn = 0;
  if (i2s_read(I2S_PORT, _sBuffer, sizeof(_sBuffer), &bytesIn, portMAX_DELAY) != ESP_OK || bytesIn == 0)
    return 0;

  int16_t samples = bytesIn / sizeof(_sBuffer[0]);

  long sum = 0;
  for (int i = 0; i < samples; ++i) sum += _sBuffer[i];
  float mean = (float)sum / (float)samples;

  double acc = 0.0;
  for (int i = 0; i < samples; ++i) {
    float d = (float)_sBuffer[i] - mean;
    acc += (double)d * (double)d;
  }
  float rms = sqrtf((float)(acc / (float)samples));
  return (int)rms; // >= 0
}

int BreathClass::read(){ return 0; }

int BreathClass::getSensitivity(){ return _micSensitivity; }

BreathClass breath;
