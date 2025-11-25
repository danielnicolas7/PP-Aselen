#include "ntp_time.h"

WiFiUDP ntpUDP;
NTPClient timeClient(ntpUDP, "pool.ntp.org", 25200);

NTPClass *time_instances;

NTPClass::NTPClass(){
  time_instances = this;
}

void NTPClass::begin(){
  timeClient.begin();
}

String NTPClass::get_time(){
  timeClient.update();
  return timeClient.getFormattedTime().substring(0, 5);
}

String NTPClass::get_date() {
  timeClient.update();
  time_t epochTime = timeClient.getEpochTime();  // ambil waktu epoch
  struct tm *ptm = gmtime(&epochTime);           // ubah ke struktur waktu UTC

  int day = ptm->tm_mday;
  int month = ptm->tm_mon + 1;
  int year = ptm->tm_year + 1900;

  char buffer[20];
  sprintf(buffer, "%02d/%02d/%04d", day, month, year); // Format: DD/MM/YYYY
  return String(buffer);
}

// camelCase wrapper for compatibility with code that calls getDate()
String NTPClass::getDate() {
  return this->get_date();
}

NTPClass ntp;