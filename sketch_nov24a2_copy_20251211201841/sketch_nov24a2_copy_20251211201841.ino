#include <LiquidCrystal.h>

// ---------------- LCD ----------------
// RS, E, D4, D5, D6, D7
LiquidCrystal lcd(7, 6, 5, 4, 3, 2);

// ---------------- LM35 ----------------
const int LM35_PIN = A0;        // LM35 output connected to A0
const float ADC_REF = 5.0;      // 5V ADC reference
const int ADC_MAX = 1023;       // 10-bit ADC (0–1023)

void setup() {
  Serial.begin(9600);
  delay(500);

  // LCD setup
  lcd.begin(16, 2);
  lcd.print("Temp Monitor");
  delay(2000);
  lcd.clear();

  Serial.println();
  Serial.println(F("LM35 Temperature Monitor"));
  Serial.println(F("--------------------------"));
  Serial.println();
}

void loop() {
  // Read raw ADC value
  int raw = analogRead(LM35_PIN);

  // Convert to voltage
  float voltage = raw * (ADC_REF / ADC_MAX);

  // Convert voltage to Celsius (LM35 gives 10 mV per °C)
  float tempC = voltage * 100.0;

  // Print temperature on Serial Monitor
  Serial.print(F("Temperature: "));
  Serial.print(tempC, 1);
  Serial.println(F(" C"));

  // Classification using rounded integer value
  int value = (int)(tempC + 0.5);

  String status;

  if (value < 20) {
    status = "LOW";
    Serial.println(F("Status: LOW (<20 C)"));
  }
  else if (value <= 35) {
    status = "NORMAL";
    Serial.println(F("Status: NORMAL (20–35 C)"));
  }
  else {
    status = "HIGH";
    Serial.println(F("Status: HIGH (>35 C)"));
  }

  Serial.println();

  // -------- LCD OUTPUT --------
  lcd.setCursor(0, 0);
  lcd.print("Temp: ");
  lcd.print(tempC, 1);
  lcd.print(" C   ");

  lcd.setCursor(0, 1);
  lcd.print("Status: ");
  lcd.print(status);
  lcd.print("   ");

  delay(1000); // read every second
}
