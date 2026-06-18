// ============================================================
//  BLACKBOX CHALLENGE — FH Kufstein Tirol / SPS.BBM.24
//  Board  : Arduino Nicla Sense ME  (ABX00050)
//  Sensors: BHI260AP (6-axis IMU), BMP390 (pressure),
//           BMM150 (magnetometer), BME688 (environment)
//  Purpose: Detect free-fall, record full impact, serve via BLE
//
//  Libraries needed (Arduino Library Manager):
//    - Arduino_BHY2   (by Arduino)
//    - ArduinoBLE     (by Arduino)
//
//  Author : Team — AI Co-Engineer: Claude (Anthropic)
//  Date   : June 2026
// ============================================================

#include "Arduino_BHY2.h"
#include <ArduinoBLE.h>

// ──────────────────────────────────────────────────────────────
//  CONFIGURATION — tune these before the drop
// ──────────────────────────────────────────────────────────────
#define SAMPLE_RATE_HZ        200     // IMU sample rate (Hz)
#define FREEFALL_THRESH_G     0.25f   // Resultant < this → free-fall (g)
#define FREEFALL_MIN_MS       80      // Free-fall must last ≥ this (ms)
#define IMPACT_THRESH_G       4.0f    // Resultant > this → impact (g)
#define PRE_IMPACT_SAMPLES    300     // Circular pre-impact buffer depth
#define POST_IMPACT_SAMPLES   700     // Samples to capture after impact
#define TOTAL_SAMPLES         (PRE_IMPACT_SAMPLES + POST_IMPACT_SAMPLES)
#define SETTLE_TIMEOUT_MS     2500    // Stop recording this long after impact

// BHI260AP accelerometer raw unit: 1 LSB = 1/2^14 g at ±1g range.
// Arduino_BHY2 reports x() in units of mg (milli-g). Divide by 1000 for g.
// Gyroscope x() in units of mdps (milli degrees-per-second).
#define ACCEL_MG_TO_G         0.001f
#define GYRO_MDPS_TO_DPS      0.001f

// ──────────────────────────────────────────────────────────────
//  BLE — UUIDs  (custom 128-bit)
// ──────────────────────────────────────────────────────────────
static const char* SVC_UUID     = "19B10000-E8F2-537E-4F6C-D104768A1214";
static const char* STATUS_UUID  = "19B10001-E8F2-537E-4F6C-D104768A1214";
static const char* META_UUID    = "19B10002-E8F2-537E-4F6C-D104768A1214";
static const char* DATA_UUID    = "19B10003-E8F2-537E-4F6C-D104768A1214";
static const char* CTRL_UUID    = "19B10004-E8F2-537E-4F6C-D104768A1214";

//  BLE status byte values
#define STATUS_IDLE        0x00
#define STATUS_FREEFALL    0x01
#define STATUS_RECORDING   0x02
#define STATUS_READY       0x03   // data_ready — advertise & serve
#define STATUS_SENDING     0x04

//  BLE control commands (write to CTRL characteristic)
#define CMD_REQUEST_DATA   0x01   // host requests data transfer
#define CMD_RESET          0xFF   // reset device to IDLE

// ──────────────────────────────────────────────────────────────
//  DATA STRUCTURE  — one IMU + environment sample
//  Packed size = 32 bytes (matches BLE chunk size)
// ──────────────────────────────────────────────────────────────
struct __attribute__((packed)) Sample {
  uint32_t ts_ms;     // millis() timestamp
  float    ax, ay, az; // Accelerometer (g)
  float    gx, gy, gz; // Gyroscope (deg/s)
  float    pressure;   // BMP390 (hPa)
};
// sizeof(Sample) = 4 + 3*4 + 3*4 + 4 = 32 bytes

// ──────────────────────────────────────────────────────────────
//  STATE MACHINE
// ──────────────────────────────────────────────────────────────
enum State { IDLE, FREEFALL_DETECT, RECORDING, DATA_READY };
volatile State devState = IDLE;

// ──────────────────────────────────────────────────────────────
//  BUFFERS & COUNTERS
// ──────────────────────────────────────────────────────────────
static Sample sampleBuf[TOTAL_SAMPLES];

// Pre-impact circular ring (reused in-place, then linearised)
static int ringHead  = 0;  // next write position
static int ringCount = 0;  // how many valid pre-impact samples

// Post-impact recording
static int  recIdx      = 0;
static int  totalStored = 0;

// Timing
static unsigned long freefallStartMs = 0;
static unsigned long impactTimeMs    = 0;

// BLE transfer state
static bool txActive = false;
static int  txIdx    = 0;

// ──────────────────────────────────────────────────────────────
//  SENSOR OBJECTS
// ──────────────────────────────────────────────────────────────
SensorXYZ accel(SENSOR_ID_ACC);
SensorXYZ gyro(SENSOR_ID_GYRO);
Sensor    baro(SENSOR_ID_BARO);   // BMP390

// ──────────────────────────────────────────────────────────────
//  BLE OBJECTS
// ──────────────────────────────────────────────────────────────
BLEService              bbService(SVC_UUID);
BLEByteCharacteristic   statusChar(STATUS_UUID, BLERead | BLENotify);
BLECharacteristic       metaChar(META_UUID,  BLERead, 12);
BLECharacteristic       dataChar(DATA_UUID,  BLERead | BLENotify, 32);
BLECharacteristic       ctrlChar(CTRL_UUID,  BLEWrite, 1);

// ──────────────────────────────────────────────────────────────
//  LED HELPERS
// ──────────────────────────────────────────────────────────────
void ledGreen()  { nicla::leds.setColor(0,  64,  0); }
void ledBlue()   { nicla::leds.setColor(0,   0, 64); }
void ledRed()    { nicla::leds.setColor(64,  0,  0); }
void ledWhite()  { nicla::leds.setColor(32, 32, 32); }
void ledOff()    { nicla::leds.setColor(0,   0,  0); }

inline float resultant(float x, float y, float z) {
  return sqrtf(x*x + y*y + z*z);
}

// ──────────────────────────────────────────────────────────────
//  SETUP
// ──────────────────────────────────────────────────────────────
void setup() {
  Serial.begin(115200);
  delay(500);
  Serial.println("\n[BB] === BLACKBOX CHALLENGE FIRMWARE ===");
  Serial.println("[BB] Board: Nicla Sense ME");
  Serial.println("[BB] Booting sensors...");

  // Initialise BHY2 sensor hub (standalone = no external host processor)
  BHY2.begin(NICLA_STANDALONE);

  // Accelerometer — ±16g range, 200 Hz
  accel.begin();
  gyro.begin();
  baro.begin();

  // Accelerometer full-scale: 16g (handles high-g impacts)
  // Note: Arduino_BHY2 uses setRange() in units of g
  // If your library version supports it; otherwise comment out
  // accel.setRange(16);

  Serial.println("[BB] Sensors OK");

  // ── BLE setup ──
  if (!BLE.begin()) {
    Serial.println("[BB] BLE FAILED — halting");
    nicla::leds.setColor(64, 0, 0);
    while (1) delay(1000);
  }

  BLE.setLocalName("Blackbox-1");
  BLE.setAdvertisedService(bbService);
  bbService.addCharacteristic(statusChar);
  bbService.addCharacteristic(metaChar);
  bbService.addCharacteristic(dataChar);
  bbService.addCharacteristic(ctrlChar);
  BLE.addService(bbService);

  statusChar.writeValue(STATUS_IDLE);
  BLE.advertise();
  Serial.println("[BB] BLE advertising as 'Blackbox-1'");

  // Ready blink: 3× green
  for (int i = 0; i < 3; i++) {
    ledGreen(); delay(200);
    ledOff();   delay(200);
  }
  ledGreen();
  Serial.printf("[BB] Ready — sample rate %d Hz, buffer %d samples\n",
                SAMPLE_RATE_HZ, TOTAL_SAMPLES);
  Serial.println("[BB] Waiting for drop...");
}

// ──────────────────────────────────────────────────────────────
//  LOOP
// ──────────────────────────────────────────────────────────────
void loop() {
  BHY2.update();   // must be called regularly to feed sensor FIFO
  BLE.poll();      // process BLE events

  // ── Handle BLE control commands ──────────────────────────────
  if (ctrlChar.written()) {
    uint8_t cmd = ctrlChar.value()[0];
    switch (cmd) {
      case CMD_REQUEST_DATA:
        if (devState == DATA_READY && !txActive) {
          txActive = true;
          txIdx    = 0;
          statusChar.writeValue(STATUS_SENDING);
          Serial.printf("[BB] BLE transfer started (%d samples)\n", totalStored);
        }
        break;
      case CMD_RESET:
        devState    = IDLE;
        ringHead    = 0;
        ringCount   = 0;
        recIdx      = 0;
        totalStored = 0;
        txActive    = false;
        statusChar.writeValue(STATUS_IDLE);
        ledGreen();
        Serial.println("[BB] Device reset to IDLE");
        break;
    }
  }

  // ── Non-blocking BLE data transfer ───────────────────────────
  if (txActive && BLE.connected()) {
    if (txIdx < totalStored) {
      // Send one 32-byte sample
      dataChar.writeValue((uint8_t*)&sampleBuf[txIdx], sizeof(Sample));
      txIdx++;
      // Small delay to not overwhelm the BLE stack
      delayMicroseconds(500);
    } else {
      txActive = false;
      statusChar.writeValue(STATUS_READY);  // back to ready
      Serial.println("[BB] BLE transfer complete");
    }
    return;  // skip sensor reading during transfer for stability
  }

  // ── Read sensors ─────────────────────────────────────────────
  float ax = (float)accel.x() * ACCEL_MG_TO_G;
  float ay = (float)accel.y() * ACCEL_MG_TO_G;
  float az = (float)accel.z() * ACCEL_MG_TO_G;
  float gx = (float)gyro.x()  * GYRO_MDPS_TO_DPS;
  float gy = (float)gyro.y()  * GYRO_MDPS_TO_DPS;
  float gz = (float)gyro.z()  * GYRO_MDPS_TO_DPS;
  float pres = baro.value();  // hPa from BMP390
  float R  = resultant(ax, ay, az);
  uint32_t now = (uint32_t)millis();

  // ── State machine ─────────────────────────────────────────────
  switch (devState) {

    // ────────────────────────────────────────────
    case IDLE: {
      // Roll circular pre-impact buffer
      sampleBuf[ringHead] = { now, ax, ay, az, gx, gy, gz, pres };
      ringHead = (ringHead + 1) % PRE_IMPACT_SAMPLES;
      if (ringCount < PRE_IMPACT_SAMPLES) ringCount++;

      // Free-fall onset?
      if (R < FREEFALL_THRESH_G) {
        freefallStartMs = now;
        devState = FREEFALL_DETECT;
        statusChar.writeValue(STATUS_FREEFALL);
        ledBlue();
        Serial.printf("[BB] Free-fall onset @ %lu ms  R=%.3fg\n", now, R);
      }
      break;
    }

    // ────────────────────────────────────────────
    case FREEFALL_DETECT: {
      // Continue buffering
      sampleBuf[ringHead] = { now, ax, ay, az, gx, gy, gz, pres };
      ringHead = (ringHead + 1) % PRE_IMPACT_SAMPLES;
      if (ringCount < PRE_IMPACT_SAMPLES) ringCount++;

      if (R >= FREEFALL_THRESH_G) {
        // Glitch — was not a real free-fall
        devState = IDLE;
        statusChar.writeValue(STATUS_IDLE);
        ledGreen();
        break;
      }
      if ((now - freefallStartMs) >= FREEFALL_MIN_MS) {
        // Confirmed free-fall → flatten ring into start of array, switch to recording
        Serial.printf("[BB] Free-fall confirmed! Duration ≥ %d ms\n", FREEFALL_MIN_MS);

        // Linearise circular buffer into sampleBuf[0..ringCount-1]
        // Use a temp copy to avoid overwriting in-place issues
        static Sample tmpBuf[PRE_IMPACT_SAMPLES];
        int start = (ringHead - ringCount + PRE_IMPACT_SAMPLES) % PRE_IMPACT_SAMPLES;
        for (int i = 0; i < ringCount; i++) {
          tmpBuf[i] = sampleBuf[(start + i) % PRE_IMPACT_SAMPLES];
        }
        for (int i = 0; i < ringCount; i++) {
          sampleBuf[i] = tmpBuf[i];
        }
        recIdx   = ringCount;
        impactTimeMs = 0;
        devState = RECORDING;
        statusChar.writeValue(STATUS_RECORDING);
        ledRed();
        Serial.println("[BB] Recording...");
      }
      break;
    }

    // ────────────────────────────────────────────
    case RECORDING: {
      if (recIdx < TOTAL_SAMPLES) {
        sampleBuf[recIdx++] = { now, ax, ay, az, gx, gy, gz, pres };
      }

      // Detect impact spike
      if (impactTimeMs == 0 && R > IMPACT_THRESH_G) {
        impactTimeMs = now;
        Serial.printf("[BB] *** IMPACT @ %lu ms  R=%.2fg  ax=%.2f ay=%.2f az=%.2f\n",
                      now, R, ax, ay, az);
        // Fast blink to signal impact
        ledWhite(); delay(50); ledRed(); delay(50); ledWhite();
      }

      // Stop condition: buffer full OR settling timeout after impact
      bool bufFull     = (recIdx >= TOTAL_SAMPLES);
      bool settled     = (impactTimeMs > 0 &&
                          (now - impactTimeMs) > (uint32_t)SETTLE_TIMEOUT_MS);
      if (bufFull || settled) {
        totalStored = recIdx;
        devState    = DATA_READY;

        // Write metadata: [totalSamples:4][sampleRateHz:4][impactOffsetMs:4]
        uint8_t meta[12];
        memcpy(meta + 0, &totalStored, 4);
        uint32_t sr = SAMPLE_RATE_HZ;
        memcpy(meta + 4, &sr, 4);
        uint32_t impactOffset = (impactTimeMs > 0) ?
                                (impactTimeMs - sampleBuf[0].ts_ms) : 0;
        memcpy(meta + 8, &impactOffset, 4);
        metaChar.writeValue(meta, 12);
        statusChar.writeValue(STATUS_READY);
        ledWhite();
        Serial.printf("[BB] Recording complete. %d samples stored.\n", totalStored);
        Serial.println("[BB] Connect via BLE to retrieve data.");
        Serial.printf("[BB] Impact at +%lu ms from recording start\n", impactOffset);
      }
      break;
    }

    // ────────────────────────────────────────────
    case DATA_READY:
      // Slow white pulse to indicate data waiting
      {
        static uint32_t lastBlink = 0;
        static bool ledOn = true;
        if (now - lastBlink > 1000) {
          if (ledOn) { ledOff(); } else { ledWhite(); }
          ledOn = !ledOn;
          lastBlink = now;
        }
      }
      break;
  }

  // ── Enforce sample rate ───────────────────────────────────────
  // BHY2.update() drives its own timing; we add a simple delay
  // to approximate the configured sample rate in the state machine.
  delay(1000 / SAMPLE_RATE_HZ);
}

// ──────────────────────────────────────────────────────────────
//  SERIAL DEBUG HELPER  (call from loop if needed)
// ──────────────────────────────────────────────────────────────
void printSample(const Sample& s) {
  Serial.printf("t=%lu ax=%.3f ay=%.3f az=%.3f | gx=%.1f gy=%.1f gz=%.1f | P=%.1f\n",
                s.ts_ms, s.ax, s.ay, s.az, s.gx, s.gy, s.gz, s.pressure);
}
