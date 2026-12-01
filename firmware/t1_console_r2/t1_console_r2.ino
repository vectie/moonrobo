#include <Arduino.h>
#include <Adafruit_HX8357.h>
#include <hardware/i2c.h>
#include <pico/unique_id.h>
#include <SPI.h>

namespace {
constexpr int enablePin = 7; // Feather D5, rear L1, normally open.
constexpr int pausePin = 9;  // Feather D9, front Fn, normally closed.
constexpr int pauseBit = 8;
constexpr int enableBit = 11;
constexpr uint16_t inputMask = 0x7fff & ~(1u << pauseBit) & ~(1u << enableBit);
constexpr uint8_t expander = 0x20;
constexpr uint8_t expanderInputPins = 0x7f;
constexpr uint32_t debounceMs = 8;
constexpr uint32_t replyFreshMs = 100;
constexpr uint16_t violet = 0xa35d;
constexpr uint16_t screenBackground = 0x10a4;
constexpr uint16_t cool = 0xbf7e;
constexpr uint16_t warning = 0xfca3;

// Feather SPI0 on SCK and MOSI. Chip select, data/command, and reset are on
// D10, D11 and D12. The breakout is configured for SPI.
Adafruit_HX8357 display(10, 11, 12);

struct Calibration { int low; int center; int high; };
// Starting values with the 1 kOhm rails and nominal 10 kOhm pots.
// Replace these with measured values before a fixture trial.
constexpr Calibration calibration[4] = {
  {600, 2048, 3500}, {600, 2048, 3500},
  {600, 2048, 3500}, {600, 2048, 3500},
};

struct Contact {
  bool raw = false;
  bool down = false;
  uint32_t changed = 0;

  void sample(bool next, uint32_t now, bool immediate) {
    if (raw != next) {
      raw = next;
      changed = now;
    }
    if (immediate || now - changed >= debounceMs) down = next;
  }
};

Contact keys[15];
uint16_t rawExpander = 0;
bool keypadFound = false;
bool keypadHealthy = false;
uint32_t lastKeypad = 0;
bool releasedBetweenReports = false;
bool enableInhibited = true;
bool pausedBetweenReports = false;
bool pauseShown = false;
bool previousEnable = false;
bool haveReply = false;
bool hostEver = false;
bool axesHealthy = true;
uint32_t lastReply = 0;
uint32_t lastHello = 0;
uint32_t sequence = 0;
uint32_t started = 0;
char hostState = 'U';
char boardId[2 * PICO_UNIQUE_BOARD_ID_SIZE_BYTES + 1];
char input[20];
size_t inputLength = 0;
bool inputTooLong = false;

bool keypadSetup() {
  i2c_init(i2c1, 400000);
  gpio_set_function(2, GPIO_FUNC_I2C);
  gpio_set_function(3, GPIO_FUNC_I2C);
  gpio_pull_up(2);
  gpio_pull_up(3);
  // Explicitly programme input directions and pull-ups on both ports.
  const uint8_t direction[] = {0x00, expanderInputPins, expanderInputPins};
  const uint8_t pullups[] = {0x0c, expanderInputPins, expanderInputPins};
  return i2c_write_timeout_us(i2c1, expander, direction, 3, false, 850) == 3 &&
         i2c_write_timeout_us(i2c1, expander, pullups, 3, false, 850) == 3;
}

bool readKeypad(uint16_t &pressed) {
  if (!keypadFound) return false;
  const uint8_t address = 0x12;
  uint8_t ports[2];
  if (i2c_write_timeout_us(i2c1, expander, &address, 1, true, 850) != 1 ||
      i2c_read_timeout_us(i2c1, expander, ports, 2, false, 850) != 2)
    return false;
  // The carrier wires Y to GPB0. Keep Y at bit 7 on USB and leave GPA7 and
  // GPB7 configured as outputs; current MCP23017s cannot read those pins.
  const uint16_t layout = (ports[0] & 0x7f) | (uint16_t(ports[1] & 1) << 7) |
      (uint16_t(ports[1] & 0x7e) << 8);
  pressed = ~layout & inputMask;
  return true;
}

void sampleControls(uint32_t now) {
  if (now - lastKeypad >= 4) {
    lastKeypad = now;
    keypadHealthy = readKeypad(rawExpander);
  }
  const bool enable = digitalRead(enablePin) == LOW;
  const bool pause = digitalRead(pausePin) == HIGH;
  for (int bit = 0; bit < 15; ++bit) {
    if (bit == enableBit) keys[bit].sample(enable, now, !enable);
    else if (bit == pauseBit) keys[bit].sample(pause, now, pause);
    else keys[bit].sample(keypadHealthy && (rawExpander & (1u << bit)), now, false);
  }
  releasedBetweenReports |= previousEnable && !enable;
  enableInhibited |= releasedBetweenReports || pause || !keypadHealthy ||
      (haveReply && now - lastReply >= replyFreshMs);
  pausedBetweenReports |= pause;
}

int readAxis(pin_size_t pin) {
  (void)analogRead(pin); // Settle the ADC input multiplexer after changing channel.
  int sum = 0;
  for (int i = 0; i < 4; ++i) sum += analogRead(pin);
  return (sum + 2) / 4;
}

int normalize(int value, Calibration c) {
  const int span = value < c.center ? c.center - c.low : c.high - c.center;
  return constrain((value - c.center) * 1000 / span, -1000, 1000);
}

bool sendLine(const char *line, int length) {
  if (length <= 0 || length >= 96 || Serial.availableForWrite() < length) return false;
  return Serial.write(reinterpret_cast<const uint8_t *>(line), length) ==
         static_cast<size_t>(length);
}

void respond(uint32_t now) {
  if (sequence > INT32_MAX) return;
  const pin_size_t pins[4] = {A0, A1, A2, A3};
  int raw[4];
  int normalized[4];
  bool valid = true;
  for (int i = 0; i < 4; ++i) {
    raw[i] = readAxis(pins[i]);
    valid &= raw[i] >= 128 && raw[i] <= 3967;
    normalized[i] = normalize(raw[i], calibration[i]);
  }
  sampleControls(millis());
  uint16_t mask = 0;
  for (int bit = 0; bit < 15; ++bit) if (keys[bit].down) mask |= 1u << bit;
  if (pausedBetweenReports) mask |= 1u << pauseBit;
  const unsigned flags = (valid ? 1u : 0u) | (keypadHealthy ? 2u : 0u) |
      (releasedBetweenReports && keys[enableBit].raw ? 4u : 0u);
  char frame[96];
  const int length = snprintf(frame, sizeof(frame),
      "T1B2 R %.*s %lu %d %d %d %d %d %d %d %d %u %u\n",
      16, input + 2, static_cast<unsigned long>(sequence),
      normalized[0], normalized[1], normalized[2], normalized[3],
      raw[0], raw[1], raw[2], raw[3], static_cast<unsigned>(mask), flags);
  if (!sendLine(frame, length)) return;
  if (!haveReply || now - lastReply >= 350) pauseShown = false;
  pauseShown |= (mask & (1u << pauseBit)) != 0;
  ++sequence;
  lastReply = now;
  axesHealthy = valid;
  hostState = input[19];
  enableInhibited |= !valid;
  if (hostState == 'R' && !keys[enableBit].raw && valid && keypadHealthy && !pauseShown) {
    enableInhibited = false;
  }
  haveReply = hostEver = true;
  previousEnable = keys[enableBit].down;
  releasedBetweenReports = pausedBetweenReports = false;
}

void consume(char c, uint32_t now) {
  if (c != '\n') {
    if (inputLength < sizeof(input)) input[inputLength++] = c;
    else inputTooLong = true;
    return;
  }
  bool valid = !inputTooLong && inputLength == sizeof(input) &&
      input[0] == 'P' && input[1] == ' ' && input[18] == ' ' &&
      (input[19] == 'U' || input[19] == 'R' || input[19] == 'E');
  for (size_t i = 2; valid && i < 18; ++i) {
    const char h = input[i];
    valid = (h >= '0' && h <= '9') || (h >= 'a' && h <= 'f');
  }
  if (valid) respond(now);
  inputLength = 0;
  inputTooLong = false;
}

void displaySetup() {
  display.begin(8000000);
  display.setRotation(1);
  display.fillScreen(screenBackground);
  display.fillRect(0, 0, 480, 65, 0x18c9);
  display.setTextWrap(false);
  display.setTextColor(cool);
  display.setTextSize(3);
  display.setCursor(24, 23);
  display.print("VECTIE T1");
  display.setTextSize(2);
  display.setCursor(312, 28);
  display.print("BENCH INPUT");
  display.drawFastHLine(24, 215, 432, violet);
  display.setCursor(24, 240);
  display.print("L1  ENABLE    FN  PAUSE");
  display.setCursor(24, 273);
  display.print("LEFT  JOG     RIGHT  WRIST");
}

void displayStatus(const char *status, bool fault) {
  static const char *previous = nullptr;
  if (previous && strcmp(previous, status) == 0) return;
  previous = status;
  // Update only the status strip after USB setup. Full frame writes would
  // stall the contact sampling loop.
  display.fillRect(22, 129, 436, 32, screenBackground);
  display.setTextColor(fault ? warning : cool);
  display.setTextSize(4);
  display.setCursor(24, 130);
  display.print(status);
}
} // namespace

void setup() {
  pinMode(enablePin, INPUT);
  pinMode(pausePin, INPUT);
  analogReadResolution(12);
  keypadFound = keypadSetup();
  displaySetup();
  pico_get_unique_board_id_string(boardId, sizeof(boardId));
  for (char &c : boardId) if (c >= 'A' && c <= 'F') c += 'a' - 'A';
  Serial.begin(115200);
  started = millis();
}

void loop() {
  const uint32_t now = millis();
  sampleControls(now);
  if (!Serial || now - started < 25) {
    haveReply = false;
    inputLength = 0;
    inputTooLong = previousEnable = releasedBetweenReports = pauseShown = false;
    enableInhibited = true;
    pausedBetweenReports = keys[pauseBit].raw;
  } else {
    if ((!haveReply || now - lastReply >= 350) && now - lastHello >= 100) {
      char hello[32];
      const int length = snprintf(hello, sizeof(hello), "T1B2 HELLO %s\n", boardId);
      if (sendLine(hello, length)) lastHello = now;
    }
    for (int count = 0; count < 64 && Serial.available(); ++count) {
      const int c = Serial.read();
      if (c >= 0) consume(static_cast<char>(c), now);
    }
  }
  if (keys[pauseBit].raw || pauseShown || pausedBetweenReports) displayStatus("PAUSED", true);
  else if (!keypadHealthy) displayStatus("CHECK KEYPAD", true);
  else if (!axesHealthy) displayStatus("CHECK STICKS", true);
  else if (!haveReply || now - lastReply >= replyFreshMs)
    displayStatus(hostEver ? "LINK LOST" : "WAIT HOST", hostEver);
  else if (!enableInhibited && hostState == 'E' && keys[enableBit].down)
    displayStatus("ENABLED", false);
  else if (!enableInhibited && hostState == 'R' && !keys[enableBit].raw)
    displayStatus("READY", false);
  else displayStatus("RELEASE AND CENTRE", false);
}
