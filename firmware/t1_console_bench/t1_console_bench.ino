#include <Arduino.h>
#include <pico/unique_id.h>
#include "status_display.h"

namespace {
constexpr int enablePin = 7; // Feather D5
constexpr int gripPin = 8;   // Feather D6
constexpr int pausePin = 9;  // Feather D9
constexpr uint32_t debounceMs = 8;
constexpr uint32_t replyFreshMs = 100;
constexpr uint32_t hostIdleMs = 350;

struct AxisCalibration {
  int low;
  int center;
  int high;
};

// Starting values for the 1k / two nominal 10k pots / 1k carrier divider.
// Replace from the assembled unit's captured raw values. Never learn center at boot.
constexpr AxisCalibration xCalibration{600, 2048, 3480};
constexpr AxisCalibration yCalibration{600, 2048, 3480};

struct Contact {
  bool raw = false;
  bool stable = false;
  uint32_t changed = 0;

  void update(bool next, uint32_t now, bool immediateValue, bool useImmediate) {
    if (raw != next) {
      raw = next;
      changed = now;
    }
    if ((useImmediate && next == immediateValue) || now - changed >= debounceMs) {
      stable = next;
    }
  }
};

char boardId[2 * PICO_UNIQUE_BOARD_ID_SIZE_BYTES + 1];
char request[20];
size_t requestLength = 0;
bool discardRequest = false;
bool responded = false;
bool everResponded = false;
bool previousEnable = false;
bool enableInterrupted = false;
bool enableInhibited = true;
bool pauseObserved = false;
bool pauseShown = false;
uint32_t lastReply = 0;
uint32_t lastHello = 0;
uint32_t started = 0;
uint32_t sequence = 0;
char hostStatus = 'U';
bool inputsValid = true;
Contact enable;
Contact grip;
Contact pause;

bool hexDigit(char c) {
  return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f');
}

bool axisValid(int raw) {
  return raw >= 128 && raw <= 3967;
}

int normalize(int raw, AxisCalibration calibration) {
  int span = raw < calibration.center ? calibration.center - calibration.low
                                     : calibration.high - calibration.center;
  return constrain((raw - calibration.center) * 1000 / span, -1000, 1000);
}

int readAxis(pin_size_t pin) {
  int sum = 0;
  for (int i = 0; i < 4; ++i) {
    sum += analogRead(pin);
  }
  return (sum + 2) / 4;
}

bool sendLine(const char *line, int length) {
  if (length <= 0 || length > 95 || Serial.availableForWrite() < length) {
    return false;
  }
  return Serial.write(reinterpret_cast<const uint8_t *>(line), length) ==
         static_cast<size_t>(length);
}

void readContacts(uint32_t now) {
  enable.update(digitalRead(enablePin) == LOW, now, false, true);
  grip.update(digitalRead(gripPin) == LOW, now, false, false);
  pause.update(digitalRead(pausePin) == HIGH, now, true, true);
  enableInterrupted |= previousEnable && !enable.raw;
  enableInhibited |= enableInterrupted || pause.raw ||
      (responded && now - lastReply >= replyFreshMs);
  pauseObserved |= pause.raw;
}

void reply(uint32_t now) {
  if (sequence > INT32_MAX) {
    return;
  }
  const int rawX = readAxis(A0);
  const int rawY = readAxis(A1);
  readContacts(millis());
  const bool valid = axisValid(rawX) && axisValid(rawY);
  const int flags = (enable.stable ? 1 : 0) | (grip.stable ? 2 : 0) |
                    ((pause.stable || pauseObserved) ? 4 : 0) | (valid ? 8 : 0) |
                    ((enableInterrupted && enable.raw) ? 16 : 0);
  char line[96];
  const int length = snprintf(line, sizeof(line),
      "T1B1 R %.*s %lu %d %d %d %d %d\n", 16, request + 2,
      static_cast<unsigned long>(sequence),
      valid ? normalize(rawX, xCalibration) : 0,
      valid ? normalize(rawY, yCalibration) : 0, rawX, rawY, flags);
  if (sendLine(line, length)) {
    if (!responded || now - lastReply >= hostIdleMs) pauseShown = false;
    pauseShown |= (flags & 4) != 0;
    ++sequence;
    lastReply = now;
    responded = true;
    everResponded = true;
    hostStatus = request[19];
    inputsValid = valid;
    enableInhibited |= !valid;
    if (hostStatus == 'R' && !enable.raw && valid && !pauseShown) {
      enableInhibited = false;
    }
    previousEnable = enable.stable;
    enableInterrupted = false;
    pauseObserved = false;
  }
}

void consume(char byte, uint32_t now) {
  if (byte != '\n') {
    if (requestLength < sizeof(request)) {
      request[requestLength++] = byte;
    } else {
      discardRequest = true;
    }
    return;
  }
  bool valid = !discardRequest && requestLength == sizeof(request) &&
               request[0] == 'P' && request[1] == ' ';
  valid = valid && request[18] == ' ' &&
          (request[19] == 'U' || request[19] == 'R' || request[19] == 'E');
  for (size_t i = 2; valid && i < 18; ++i) {
    valid = hexDigit(request[i]);
  }
  if (valid) {
    reply(now);
  }
  requestLength = 0;
  discardRequest = false;
}
} // namespace

void setup() {
  // Carrier pull-ups are external. Firmware leaves these inputs high impedance.
  pinMode(enablePin, INPUT);
  pinMode(gripPin, INPUT);
  pinMode(pausePin, INPUT);
  analogReadResolution(12);
  pico_get_unique_board_id_string(boardId, sizeof(boardId));
  for (char &c : boardId) {
    if (c >= 'A' && c <= 'F') {
      c += 'a' - 'A';
    }
  }
  Serial.begin(115200);
  initStatusDisplay();
  started = millis();
}

void loop() {
  const uint32_t now = millis();
  readContacts(now);
  if (!Serial || now - started < 20) {
    responded = false;
    requestLength = 0;
    discardRequest = false;
    previousEnable = false;
    enableInterrupted = false;
    enableInhibited = true;
    pauseShown = false;
    pauseObserved = pause.raw;
    updateStatusDisplay(pause.raw ? "PAUSE" : everResponded ? "LINK LOST" : "WAIT HOST");
    return;
  }
  if ((!responded || now - lastReply >= hostIdleMs) && now - lastHello >= 100) {
    char line[32];
    int length = snprintf(line, sizeof(line), "T1B1 HELLO %s\n", boardId);
    if (sendLine(line, length)) {
      lastHello = now;
    }
  }
  for (int count = 0; count < 64 && Serial.available(); ++count) {
    const int byte = Serial.read();
    if (byte >= 0) {
      consume(static_cast<char>(byte), now);
    }
  }
  const char *status = pause.raw || pauseObserved || pauseShown ? "PAUSE" :
      !responded ? (everResponded ? "LINK LOST" : "WAIT HOST") :
      !inputsValid ? "CHECK STICK" :
      now - lastReply >= replyFreshMs ? "LINK LOST" :
      !enableInhibited && hostStatus == 'E' && enable.stable ? "ENABLED" :
      !enableInhibited && hostStatus == 'R' && !enable.raw ? "READY" : "RELEASE";
  updateStatusDisplay(status);
}
