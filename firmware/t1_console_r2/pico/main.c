#include "console.h"
#include "display.h"

#include "hardware/adc.h"
#include "hardware/gpio.h"
#include "hardware/i2c.h"
#include "pico/stdio_usb.h"
#include "pico/stdlib.h"
#include "pico/unique_id.h"
#include "tusb.h"

#include <stdio.h>

enum { ENABLE_GPIO = 7, PAUSE_GPIO = 9, MCP23017 = 0x20, KEYPAD_INTERVAL_MS = 4 };

static uint32_t millis_now(void) {
    return to_ms_since_boot(get_absolute_time());
}

static uint16_t keypad;
static bool keypad_ok;
static bool keypad_found;
static uint32_t last_keypad;

static bool configure_keypad(void) {
    static const uint8_t direction[] = {0x00, 0x7f, 0x7f};
    static const uint8_t pullup[] = {0x0c, 0x7f, 0x7f};
    return i2c_write_timeout_us(i2c1, MCP23017, direction, sizeof(direction), false, 850) == (int)sizeof(direction) &&
        i2c_write_timeout_us(i2c1, MCP23017, pullup, sizeof(pullup), false, 850) == (int)sizeof(pullup);
}

static bool read_keypad(void) {
    if (!keypad_found) return false;
    const uint8_t address = 0x12;
    uint8_t ports[2];
    if (i2c_write_timeout_us(i2c1, MCP23017, &address, 1, true, 850) != 1 ||
        i2c_read_timeout_us(i2c1, MCP23017, ports, sizeof(ports), false, 850) != (int)sizeof(ports)) return false;
    keypad = t1_keypad_bits(ports[0], ports[1]);
    return true;
}

static void sample(T1Console *console, uint32_t now) {
    if (now - last_keypad >= KEYPAD_INTERVAL_MS) {
        last_keypad = now;
        keypad_ok = read_keypad();
    }
    t1_update_inputs(console, millis_now(), keypad, keypad_ok, !gpio_get(ENABLE_GPIO), gpio_get(PAUSE_GPIO));
}

static uint16_t axis(unsigned channel) {
    adc_select_input(channel);
    (void)adc_read();
    unsigned sum = 0;
    for (unsigned i = 0; i < 4; ++i) sum += adc_read();
    return (sum + 2) / 4;
}

static bool send_frame(const char *data, int size) {
    if (size <= 0 || size >= T1_FRAME_SIZE || tud_cdc_write_available() < (unsigned)size) return false;
    if (tud_cdc_write(data, (uint32_t)size) != (unsigned)size) return false;
    tud_cdc_write_flush();
    return true;
}

int main(void) {
    gpio_init(ENABLE_GPIO);
    gpio_init(PAUSE_GPIO);
    // Carrier has external pullups on both contacts.
    adc_init();
    for (unsigned i = 0; i < T1_AXIS_COUNT; ++i) adc_gpio_init(26 + i);
    i2c_init(i2c1, 400000);
    gpio_set_function(2, GPIO_FUNC_I2C);
    gpio_set_function(3, GPIO_FUNC_I2C);
    keypad_found = configure_keypad();

    char id[2 * PICO_UNIQUE_BOARD_ID_SIZE_BYTES + 1];
    pico_get_unique_board_id_string(id, sizeof(id));
    for (size_t i = 0; id[i]; ++i) {
        if (id[i] >= 'A' && id[i] <= 'F') id[i] += 'a' - 'A';
    }
    char hello[32];
    const int hello_size = snprintf(hello, sizeof(hello), "T1B2 HELLO %s\n", id);
    T1Console console = {.enable_inhibited = true, .axes_ok = true, .host_state = 'U'};
    t1_display_init();
    if (!stdio_usb_init()) {
        for (;;) {
            sample(&console, millis_now());
            t1_display_step(t1_status(&console, millis_now()));
        }
    }
    uint32_t last_hello = millis_now() - 100;
    for (;;) {
        tud_task();
        const uint32_t now = millis_now();
        sample(&console, now);
        if (!tud_cdc_connected()) {
            t1_detach(&console);
        } else {
            if ((!console.have_reply || now - console.last_reply >= 350) &&
                now - last_hello >= 100 && send_frame(hello, hello_size)) last_hello = now;
            for (unsigned count = 0; count < 64 && tud_cdc_available(); ++count) {
                const int32_t byte = tud_cdc_read_char();
                if (byte < 0 || !t1_receive(&console, (char)byte)) continue;
                uint16_t axes[T1_AXIS_COUNT];
                for (unsigned i = 0; i < T1_AXIS_COUNT; ++i) axes[i] = axis(i);
                sample(&console, millis_now());
                char frame[T1_FRAME_SIZE];
                if (send_frame(frame, t1_frame(&console, axes, frame))) {
                    t1_report_sent(&console, millis_now(), axes);
                }
            }
        }
        t1_display_step(t1_status(&console, millis_now()));
    }
}
