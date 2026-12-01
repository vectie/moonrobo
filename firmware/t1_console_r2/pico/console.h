#ifndef T1_R2_CONSOLE_H
#define T1_R2_CONSOLE_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { T1_AXIS_COUNT = 4, T1_KEY_COUNT = 15, T1_FRAME_SIZE = 96 };

typedef struct {
    bool raw;
    bool down;
    uint32_t changed_at;
} T1Contact;

typedef struct {
    T1Contact keys[T1_KEY_COUNT];
    bool keypad_ok;
    bool enable_was_reported;
    bool enable_released;
    bool enable_inhibited;
    bool pause_sampled;
    bool pause_shown;
    bool have_reply;
    bool had_host;
    bool axes_ok;
    uint32_t sequence;
    uint32_t last_reply;
    char host_state;
    char poll[20];
    size_t poll_length;
    bool overlong_poll;
} T1Console;

typedef enum {
    T1_WAIT_HOST, T1_LINK_LOST, T1_READY, T1_ENABLED, T1_PAUSED,
    T1_CHECK_KEYPAD, T1_CHECK_STICKS, T1_CENTRE
} T1Status;

uint16_t t1_keypad_bits(uint8_t a, uint8_t b);
void t1_update_inputs(T1Console *s, uint32_t now, uint16_t keypad, bool keypad_ok, bool enable, bool pause);
bool t1_receive(T1Console *s, char byte);
int t1_frame(const T1Console *s, const uint16_t axes[T1_AXIS_COUNT], char out[T1_FRAME_SIZE]);
void t1_report_sent(T1Console *s, uint32_t now, const uint16_t axes[T1_AXIS_COUNT]);
void t1_detach(T1Console *s);
T1Status t1_status(const T1Console *s, uint32_t now);

#endif
