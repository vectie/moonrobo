#include "status_display.h"
#include <Arduino.h>
#include <hardware/i2c.h>
#include <string.h>

namespace {
constexpr uint8_t address = 0x3c;
constexpr int resetPin = 10; // Feather D10, taken from the module header.
constexpr unsigned width = 128;
uint8_t image[1024];
const char *shown = nullptr;
unsigned page = 8;
bool available = false;
constexpr uint8_t glyphs[26][5] = {
  {0x7e,0x09,0x09,0x09,0x7e}, {0x7f,0x49,0x49,0x49,0x36},
  {0x3e,0x41,0x41,0x41,0x22}, {0x7f,0x41,0x41,0x22,0x1c},
  {0x7f,0x49,0x49,0x49,0x41}, {0x7f,0x09,0x09,0x09,0x01},
  {0x3e,0x41,0x49,0x49,0x7a}, {0x7f,0x08,0x08,0x08,0x7f},
  {0x00,0x41,0x7f,0x41,0x00}, {0x20,0x40,0x41,0x3f,0x01},
  {0x7f,0x08,0x14,0x22,0x41}, {0x7f,0x40,0x40,0x40,0x40},
  {0x7f,0x02,0x0c,0x02,0x7f}, {0x7f,0x04,0x08,0x10,0x7f},
  {0x3e,0x41,0x41,0x41,0x3e}, {0x7f,0x09,0x09,0x09,0x06},
  {0x3e,0x41,0x51,0x21,0x5e}, {0x7f,0x09,0x19,0x29,0x46},
  {0x46,0x49,0x49,0x49,0x31}, {0x01,0x01,0x7f,0x01,0x01},
  {0x3f,0x40,0x40,0x40,0x3f}, {0x1f,0x20,0x40,0x20,0x1f},
  {0x7f,0x20,0x18,0x20,0x7f}, {0x63,0x14,0x08,0x14,0x63},
  {0x03,0x04,0x78,0x04,0x03}, {0x61,0x51,0x49,0x45,0x43},
};

bool send(const uint8_t *data, size_t n) {
  return i2c_write_timeout_us(i2c1, address, data, n, false, 4200) ==
         static_cast<int>(n);
}

void text(const char *value, unsigned y, unsigned scale) {
  unsigned cells = static_cast<unsigned>(strlen(value)) * 6 * scale;
  if (cells > width) scale = 1;
  unsigned x = (width - static_cast<unsigned>(strlen(value)) * 6 * scale) / 2;
  for (; *value; ++value, x += 6 * scale) {
    if (*value < 'A' || *value > 'Z') continue;
    const auto &glyph = glyphs[*value - 'A'];
    for (unsigned j = 0; j < 5; ++j)
      for (unsigned i = 0; i < 7; ++i)
        if (glyph[j] & (1u << i))
          for (unsigned dx = 0; dx < scale; ++dx)
            for (unsigned dy = 0; dy < scale; ++dy) {
              unsigned row = y + scale * i + dy;
              image[row / 8 * width + x + j * scale + dx] |= 1u << (row % 8);
            }
  }
}
} // namespace

void initStatusDisplay() {
  digitalWrite(resetPin, HIGH);
  pinMode(resetPin, OUTPUT);
  delay(15);
  digitalWrite(resetPin, LOW);
  delay(12);
  digitalWrite(resetPin, HIGH);
  delay(15);
  i2c_init(i2c1, 400000);
  gpio_set_function(2, GPIO_FUNC_I2C);
  gpio_set_function(3, GPIO_FUNC_I2C);
  gpio_pull_up(2);
  gpio_pull_up(3);
  const uint8_t setup[] = {0,0xae,0xd5,0x80,0xa8,0x3f,0xd3,0,0x40,
    0x20,0,0xa1,0xc8,0xda,0x12,0x81,0x8f,0xd9,0x22,
    0xdb,0x40,0xa4,0xa6,0xaf};
  available = send(setup, sizeof(setup));
}

void updateStatusDisplay(const char *status) {
  if (!available) return;
  if (shown == nullptr || strcmp(shown, status) != 0) {
    shown = status;
    memset(image, 0, sizeof(image));
    text("VECTIE", 10, 1);
    text(status, 29, 2);
    if (strcmp(status, "READY") == 0) text("HOLD REAR ENABLE", 49, 1);
    page = 0;
  }
  if (page >= 8) return;
  const uint8_t window[] = {0, 0x21, 0, 127, 0x22,
    static_cast<uint8_t>(page), static_cast<uint8_t>(page)};
  uint8_t data[1 + width] = {0x40};
  memcpy(data + 1, image + page * width, width);
  available = send(window, sizeof(window)) && send(data, sizeof(data));
  ++page;
}
