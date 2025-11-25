#include "lcd.h"

LCDClass::LCDClass(void){
}

// Display color configuration (ubah di sini jika ingin warna lain)
static const uint16_t BG_COLOR = TFT_NAVY;      // Latar belakang layar
static const uint16_t LABEL_COLOR = TFT_GREEN;  // Warna label kecil di atas
static const uint16_t VALUE_COLOR = TFT_WHITE;  // Warna angka besar
static const uint16_t UNIT_COLOR = TFT_CYAN;    // Warna satuan di samping

void LCDClass::init_tft(){
    Serial.println("LCD: init_tft() start");
    tft.init();

#ifdef TFT_BL
    pinMode(TFT_BL, OUTPUT);
#ifdef TFT_BACKLIGHT_ON
    digitalWrite(TFT_BL, TFT_BACKLIGHT_ON);
#else
    digitalWrite(TFT_BL, HIGH);
#endif
#endif

    tft.setRotation(3);
    tft.fillScreen(BG_COLOR);
    
    Serial.println("LCD: init_tft() done");
}

void LCDClass::display_hello_world(void){
    tft.fillScreen(BG_COLOR);
    tft.setTextColor(LABEL_COLOR, BG_COLOR);
    tft.setTextSize(2);
    // center horizontally using textWidth/fontHeight
    String txt = "Hello World";
    uint16_t w = tft.textWidth(txt);
    tft.setCursor((tft.width() - w) / 2, 110);
    tft.print(txt);
}

void LCDClass::draw_screen_label(String label){
    tft.fillScreen(BG_COLOR);
    tft.setTextColor(LABEL_COLOR, BG_COLOR);
    tft.setTextSize(1);
    // center label horizontally using textWidth
    uint16_t w = tft.textWidth(label);
    tft.setCursor((tft.width() - w) / 2, 10);
    tft.print(label);
}

void LCDClass::draw_large_value(String value, String unit){
    // Calculate widths for value and unit so we can center the combined text
    const uint16_t spacing = 6; // px between value and unit

    tft.setTextSize(4);
    uint16_t wv = tft.textWidth(value);
    int16_t hv = tft.fontHeight();

    tft.setTextSize(2);
    uint16_t wu = tft.textWidth(unit);
    int16_t hu = tft.fontHeight();

    int16_t total_w = wv + spacing + wu;
    int16_t startX = (tft.width() - total_w) / 2;

    // vertical positions (preserve roughly previous layout)
    int16_t valueY = 80;
    int16_t unitY = valueY + (hv - hu);

    // draw value
    tft.setTextColor(VALUE_COLOR, BG_COLOR);
    tft.setTextSize(4);
    tft.setCursor(startX, valueY);
    tft.print(value);

    // draw unit to the right of the value
    tft.setTextColor(UNIT_COLOR, BG_COLOR);
    tft.setTextSize(2);
    tft.setCursor(startX + wv + spacing, unitY);
    tft.print(unit);
}

void LCDClass::display_bpm(int bpm){
    draw_screen_label("BPM");
    draw_large_value(String(bpm), "bpm");
}

void LCDClass::display_co2(int co2){
    draw_screen_label("CO2");
    draw_large_value(String(co2), "ppm");
}

void LCDClass::display_breath(int breath){
    draw_screen_label("BREATH");
    draw_large_value(String(breath), "x/menit");
}

void LCDClass::display_temperature(float temp){
    draw_screen_label("TEMPERATURE");
    // use draw_large_value to show numeric value and unit side-by-side
    draw_large_value(String(temp, 1), "C");
}

void LCDClass::display_condition(String condition){
    draw_screen_label("CONDITION");
    tft.setTextColor(TFT_YELLOW, TFT_BLACK);
    tft.setTextSize(3);
    tft.setCursor(20, 100);
    tft.print(condition);
}

void LCDClass::display_battery(uint8_t percentage){
    draw_screen_label("BATTERY");
    draw_large_value(String(percentage), "%");
}

void LCDClass::update_carousel(int bpm, int co2, int breath, float temperature, String condition, uint8_t battery_pct){
    unsigned long current_time = millis();
    
    // Check if it's time to change screen
    if (current_time - last_screen_change >= SCREEN_DURATION) {
        last_screen_change = current_time;
        current_screen = (ScreenType)((current_screen + 1) % SCREEN_MAX);
    }
    
    // Only render if screen has changed
    if (current_screen != last_displayed_screen) {
        last_displayed_screen = current_screen;
        
        // Display current screen
        switch(current_screen) {
            case SCREEN_BPM:
                display_bpm(bpm);
                break;
            case SCREEN_CO2:
                display_co2(co2);
                break;
            case SCREEN_BREATH:
                display_breath(breath);
                break;
            case SCREEN_TEMPERATURE:
                display_temperature(temperature);
                break;
            case SCREEN_CONDITION:
                display_condition(condition);
                break;
            case SCREEN_BATTERY:
                display_battery(battery_pct);
                break;
            default:
                break;
        }
    }
}

LCDClass lcd;
