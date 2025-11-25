#include "firebase.h"

FirebaseClass *firebase_instances;

FirebaseClass::FirebaseClass(){
  firebase_instances = this;
}

void FirebaseClass::begin(String url, String secret){
  config.signer.tokens.legacy_token = secret.c_str();
  config.database_url = url;

  Firebase.begin(&config, &auth);

  // Comment or pass false value when WiFi reconnection will control by your code or third party library
  Firebase.reconnectWiFi(true);
}

String FirebaseClass::set(int data, String path){
  if(Firebase.setInt(fbdo, path, data)){
    return "ok";
  } else{
    return fbdo.errorReason().c_str();
  }
}

String FirebaseClass::setJson(FirebaseJson &json, String path){
  // Firebase.setJSON expects a FirebaseJson& (not a pointer)
  if(Firebase.setJSON(fbdo, path, json)){
    return "ok";
  } else {
    return String(fbdo.errorReason().c_str());
  }
}

String FirebaseClass::setFloat(float data, String path){
  if(Firebase.setFloat(fbdo, path, data)){
    return "ok";
  } else {
    return String(fbdo.errorReason().c_str());
  }
}

String FirebaseClass::setString(String data, String path){
  if(Firebase.setString(fbdo, path, data)){
    return "ok";
  } else {
    return String(fbdo.errorReason().c_str());
  }
}

int FirebaseClass::get(String path){
  int data;
  Firebase.getInt(fbdo, path);
  data = fbdo.to<int>();
  if(!data){
    Serial.println(fbdo.errorReason().c_str());
    return 0;
  } else {
    return data;
  }
}

FirebaseClass fb;