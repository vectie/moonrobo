#include "display.h"

#include "hardware/gpio.h"
#include "hardware/spi.h"
#include "pico/stdlib.h"

#include <string.h>

enum { WIDTH = 480, HEIGHT = 320, CS = 10, DC = 11, RESET = 12, STATUS_WIDTH = 432 };
enum { HX8357D_SET_GAMMA = 0xe0 };
static const uint16_t background = 0x10a4, normal_ink = 0xbf7e, fault_ink = 0xfca3;
static uint8_t line[WIDTH * 2];

// HX8357D panel initialization values follow Adafruit's BSD-licensed sequence.
// See HX8357-NOTICE.txt. The SPI transport and renderer are local to MoonRobo.
typedef struct { uint8_t command, count; uint16_t delay_ms; uint8_t data[34]; } Init;
static const Init init[] = {
    {0x01, 0, 100, {0}},
    {0xb9, 3, 500, {0xff, 0x83, 0x57}},
    {0xb3, 4, 0, {0x80, 0x00, 0x06, 0x06}},
    {0xb6, 1, 0, {0x25}},
    {0xb0, 1, 0, {0x68}},
    {0xcc, 1, 0, {0x05}},
    {0xb1, 6, 0, {0x00, 0x15, 0x1c, 0x1c, 0x83, 0xaa}},
    {0xc0, 6, 0, {0x50, 0x50, 0x01, 0x3c, 0x1e, 0x08}},
    {0xb4, 7, 0, {0x02, 0x40, 0x00, 0x2a, 0x2a, 0x0d, 0x78}},
    {HX8357D_SET_GAMMA, 34, 0, {0x02, 0x0a, 0x11, 0x1d, 0x23, 0x35, 0x41, 0x4b,
                  0x4b, 0x42, 0x3a, 0x27, 0x1b, 0x08, 0x09, 0x03,
                  0x02, 0x0a, 0x11, 0x1d, 0x23, 0x35, 0x41, 0x4b,
                  0x4b, 0x42, 0x3a, 0x27, 0x1b, 0x08, 0x09, 0x03, 0x00, 0x01}},
    {0x3a, 1, 0, {0x55}}, {0x36, 1, 0, {0xa0}},
    {0x35, 1, 0, {0}}, {0x44, 2, 0, {0, 2}},
    {0x11, 0, 150, {0}}, {0x29, 0, 50, {0}},
};

// Row masks for the uppercase console labels, with bit 4 at the left.
static const uint8_t alphabet[26][7] = {
    {14,17,17,31,17,17,17}, {30,17,17,30,17,17,30}, {14,17,16,16,16,17,14},
    {30,17,17,17,17,17,30}, {31,16,16,30,16,16,31}, {31,16,16,30,16,16,16},
    {14,17,16,23,17,17,14}, {17,17,17,31,17,17,17}, {14,4,4,4,4,4,14},
    {7,2,2,2,2,18,12}, {17,18,20,24,20,18,17}, {16,16,16,16,16,16,31},
    {17,27,21,21,17,17,17}, {17,25,21,19,17,17,17}, {14,17,17,17,17,17,14},
    {30,17,17,30,16,16,16}, {14,17,17,17,21,18,13}, {30,17,17,30,20,18,17},
    {15,16,16,14,1,1,30}, {31,4,4,4,4,4,4}, {17,17,17,17,17,17,14},
    {17,17,17,17,17,10,4}, {17,17,17,21,21,21,10}, {17,17,10,4,10,17,17},
    {17,17,10,4,4,4,4}, {31,1,2,4,8,16,31}
};
static const uint8_t digit_one[] = {4, 12, 4, 4, 4, 4, 14};

static void command(uint8_t cmd, const uint8_t *data, size_t count) {
    gpio_put(CS, false);
    gpio_put(DC, false);
    spi_write_blocking(spi0, &cmd, 1);
    if (count) {
        gpio_put(DC, true);
        spi_write_blocking(spi0, data, count);
    }
    gpio_put(CS, true);
}

static void send_scanline(unsigned x, unsigned y, unsigned width) {
    const unsigned last = x + width - 1;
    const uint8_t columns[] = {x >> 8, x & 255, last >> 8, last & 255};
    const uint8_t rows[] = {y >> 8, y & 255, y >> 8, y & 255};
    command(0x2a, columns, sizeof(columns));
    command(0x2b, rows, sizeof(rows));
    command(0x2c, line, width * 2);
}

static void pixel(unsigned x, uint16_t color) {
    line[2 * x] = color >> 8;
    line[2 * x + 1] = color & 255;
}

static void fill(unsigned width, uint16_t color) {
    for (unsigned x = 0; x < width; ++x) pixel(x, color);
}

static void glyph_row(const char *text, unsigned scale, unsigned row, unsigned width, uint16_t ink) {
    for (unsigned i = 0; text[i] && (i * 6 + 5) * scale <= width; ++i) {
        const char c = text[i];
        unsigned bits = 0;
        if (c >= 'A' && c <= 'Z') bits = alphabet[c - 'A'][row];
        if (c == '1') bits = digit_one[row];
        for (unsigned col = 0; col < 5; ++col) {
            if (bits & (16u >> col)) {
                for (unsigned px = 0; px < scale; ++px) pixel((i * 6 + col) * scale + px, ink);
            }
        }
    }
}

static void text_block(unsigned y, const char *text, unsigned scale, uint16_t paper) {
    for (unsigned row = 0; row < 7 * scale; ++row) {
        fill(STATUS_WIDTH, paper);
        glyph_row(text, scale, row / scale, STATUS_WIDTH, normal_ink);
        send_scanline(24, y + row, STATUS_WIDTH);
    }
}

void t1_display_init(void) {
    spi_init(spi0, 8000000);
    gpio_set_function(18, GPIO_FUNC_SPI);
    gpio_set_function(19, GPIO_FUNC_SPI);
    for (unsigned pin = CS; pin <= RESET; ++pin) {
        gpio_init(pin);
        gpio_put(pin, true);
        gpio_set_dir(pin, GPIO_OUT);
    }
    gpio_put(RESET, false);
    sleep_ms(20);
    gpio_put(RESET, true);
    sleep_ms(120);
    for (unsigned i = 0; i < sizeof(init) / sizeof(init[0]); ++i) {
        command(init[i].command, init[i].data, init[i].count);
        if (init[i].delay_ms) sleep_ms(init[i].delay_ms);
    }
    for (unsigned y = 0; y < HEIGHT; ++y) {
        fill(WIDTH, y < 65 ? 0x18c9 : background);
        send_scanline(0, y, WIDTH);
    }
    text_block(22, "VECTIE T1   BENCH INPUT", 3, 0x18c9);
    fill(STATUS_WIDTH, 0xa35d);
    send_scanline(24, 215, STATUS_WIDTH);
    text_block(240, "L1 ENABLE   FN PAUSE", 2, background);
    text_block(268, "LEFT JOG   RIGHT WRIST", 2, background);
}

void t1_display_step(T1Status status) {
    static const char *const text[] = {
        "WAIT HOST", "LINK LOST", "READY", "ENABLED", "PAUSED",
        "CHECK KEYPAD", "CHECK STICKS", "RELEASE AND CENTRE"
    };
    static int previous = -1;
    static unsigned row;
    if ((int)status != previous) {
        previous = status;
        row = 0;
    }
    if (row >= 28) return;
    const bool fault = status == T1_LINK_LOST || status == T1_PAUSED ||
        status == T1_CHECK_KEYPAD || status == T1_CHECK_STICKS;
    fill(STATUS_WIDTH, background);
    glyph_row(text[status], 4, row / 4, STATUS_WIDTH, fault ? fault_ink : normal_ink);
    send_scanline(24, 130 + row, STATUS_WIDTH);
    ++row;
}
