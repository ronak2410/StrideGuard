// StrideGuard: quiet haptic obstacle alerts, local SOS only
// GPIO23 drives a motor DRIVER in hardware; the custom coin motor graphic represents it in Wokwi.
// No display or obstacle buzzer is required.
#define WOKWI_SIMULATION 1
const int trig[3] = {16,17,18};
const int echoPin[3] = {34,35,32};
const int modePin=26, sosPin=27, hapticPin=23, buzzerPin=25, statusPin=4;
const unsigned long pingInterval=65, holdTime=2000, debounce=45;
float distanceCm[3]={-1,-1,-1};
int nextSensor=0;
unsigned long lastPing=0, lastReport=0, modeChanged=0, buttonChanged=0, pressStarted=0;
bool caneMode=true, modeRaw=LOW, buttonRaw=HIGH, buttonStable=HIGH;
bool holdConsumed=false, alarmActive=false, buzzerOn=false;
void setBuzzer(bool on) {
  if(on==buzzerOn) return;
  buzzerOn=on;
#if WOKWI_SIMULATION
  if(on) tone(buzzerPin,1800); else noTone(buzzerPin);
#else
  digitalWrite(buzzerPin,on?HIGH:LOW);
#endif
}
void readMode(unsigned long now) {
  bool raw=digitalRead(modePin);
  if(raw!=modeRaw){modeRaw=raw; modeChanged=now;}
  if(now-modeChanged<debounce) return;
  bool selected=(modeRaw==LOW);
  if(selected==caneMode) return;
  caneMode=selected;
  for(int i=0;i<3;i++) distanceCm[i]=-1;
  nextSensor=0; lastPing=now-pingInterval;
  digitalWrite(hapticPin,LOW);
  Serial.println(caneMode?"Mode: CANE":"Mode: SUPPORT");
}
void readSos(unsigned long now) {
  bool raw=digitalRead(sosPin);
  if(raw!=buttonRaw){buttonRaw=raw; buttonChanged=now;}
  if(now-buttonChanged>=debounce && buttonStable!=buttonRaw){
    buttonStable=buttonRaw;
    if(buttonStable==LOW){
      pressStarted=now; holdConsumed=false;
      if(alarmActive){alarmActive=false; holdConsumed=true; setBuzzer(false); Serial.println("SOS silenced");}
    }
  }
  if(buttonStable==LOW && !holdConsumed && now-pressStarted>=holdTime){
    alarmActive=true; holdConsumed=true;
    Serial.println("Local SOS active. Press again to silence.");
  }
}
void pingOne(unsigned long now) {
  if(!caneMode || now-lastPing<pingInterval) return;
  lastPing=now;
  int i=nextSensor;
  digitalWrite(trig[i],LOW); delayMicroseconds(3);
  digitalWrite(trig[i],HIGH); delayMicroseconds(10); digitalWrite(trig[i],LOW);
  unsigned long duration=pulseIn(echoPin[i],HIGH,25000);
  float cm=duration?duration/58.0f:-1.0f;
  distanceCm[i]=(cm>=2 && cm<=400)?cm:-1;
  nextSensor=(i+1)%3;
}
float nearestDistance(){
  float nearest=-1;
  for(int i=0;i<3;i++) if(distanceCm[i]>=2 && (nearest<0 || distanceCm[i]<nearest)) nearest=distanceCm[i];
  return nearest;
}
int alertBand(float cm){
  if(cm<0 || cm>150) return 0;
  if(cm>80) return 1;
  if(cm>40) return 2;
  return 3;
}
bool pulsePattern(int band,unsigned long now){
  if(!band) return false;
  unsigned long period=(band==1)?1600UL:((band==2)?1200UL:900UL);
  unsigned long phase=now%period;
  for(int i=0;i<band;i++){
    unsigned long start=i*170UL;
    if(phase>=start && phase<start+80) return true;
  }
  return false;
}
void setup(){
  Serial.begin(115200);
  for(int i=0;i<3;i++){pinMode(trig[i],OUTPUT); digitalWrite(trig[i],LOW); pinMode(echoPin[i],INPUT);}
  pinMode(modePin,INPUT); pinMode(sosPin,INPUT_PULLUP);
  pinMode(hapticPin,OUTPUT); pinMode(buzzerPin,OUTPUT); pinMode(statusPin,OUTPUT);
  digitalWrite(hapticPin,LOW); digitalWrite(statusPin,LOW);
  modeRaw=digitalRead(modePin); caneMode=(modeRaw==LOW);
  lastPing=millis()-pingInterval;
  Serial.println("StrideGuard virtual prototype");
  Serial.println(caneMode?"Mode: CANE":"Mode: SUPPORT");
}
void loop(){
  unsigned long now=millis();
  readMode(now); readSos(now); pingOne(now); now=millis();
  int band=caneMode?alertBand(nearestDistance()):0;
  digitalWrite(hapticPin,caneMode && pulsePattern(band,now)?HIGH:LOW);
  bool alarmPulse=alarmActive && now%900UL<220UL;
  setBuzzer(alarmPulse); digitalWrite(statusPin,alarmPulse?HIGH:LOW);
  if(now-lastReport>=1000){
    lastReport=now; Serial.print(caneMode?"CANE":"SUPPORT"); Serial.print(" | L/C/R cm: ");
    for(int i=0;i<3;i++){if(i) Serial.print(" / "); if(distanceCm[i]<0) Serial.print("no echo"); else Serial.print(distanceCm[i],0);}
    Serial.print(" | haptic pattern: "); Serial.print(band); Serial.print(" | SOS: "); Serial.println(alarmActive?"ON":"off");
  }
}
