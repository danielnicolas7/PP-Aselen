#ifndef LCD_H_
#define LCD_H_

#include <Arduino.h>
#include <TFT_eSPI.h>

typedef enum {
    SCREEN_BPM = 0,
    SCREEN_CO2,
    SCREEN_BREATH,
    SCREEN_TEMPERATURE,
    SCREEN_CONDITION,
    SCREEN_BATTERY,
    SCREEN_MAX
} ScreenType;

class LCDClass {
    private:
        TFT_eSPI tft = TFT_eSPI();
        ScreenType current_screen = SCREEN_BPM;
        ScreenType last_displayed_screen = SCREEN_MAX;  // Track last displayed screen
        unsigned long last_screen_change = 0;
        const unsigned long SCREEN_DURATION = 3000;  // 3 detik per screen

    public:
        LCDClass(void);
        void init_tft(void);
        void display_hello_world(void);
        
        // Data display methods
        void display_bpm(int bpm);
        void display_co2(int co2);
        void display_breath(int breath);
        void display_temperature(float temp);
        void display_condition(String condition);
        void display_battery(uint8_t percentage);
        
        // Carousel display
        void update_carousel(int bpm, int co2, int breath, float temperature, String condition, uint8_t battery_pct);
        
    private:
        void draw_screen_label(String label);
        void draw_large_value(String value, String unit);
};

extern LCDClass lcd;

#endif // LCD_H_