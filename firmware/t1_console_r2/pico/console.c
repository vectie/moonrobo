#include "console.h"

#include <limits.h>
#include <stdio.h>

enum { PAUSE = 8, ENABLE = 11, DEBOUNCE_MS = 8, REPLY_FRESH_MS = 100 };
static const uint16_t keypad_mask = 0x7fff & ~((1u << PAUSE) | (1u << ENABLE));

uint16_t t1_keypad_bits(uint8_t a, uint8_t b) {
    // Y is wired to GPB0 and remains bit 7. GPA7 and GPB7 are output-only.
    const uint16_t wire = (a & 0x7f) | ((b & 1u) << 7) | ((b & 0x7eu) << 8);
    return ~wire & keypad_mask;
}

void t1_update_inputs(T1Console *s, uint32_t now, uint16_t keypad, bool keypad_ok, bool enable, bool pause) {
    s->keypad_ok = keypad_ok;
    for (unsigned i = 0; i < T1_KEY_COUNT; ++i) {
        T1Contact *contact = &s->keys[i];
        const bool down = i == ENABLE ? enable : i == PAUSE ? pause : keypad_ok && (keypad & (1u << i));
        if (contact->raw != down) {
            contact->raw = down;
            contact->changed_at = now;
        }
        if ((i == ENABLE && !down) || (i == PAUSE && down) || now - contact->changed_at >= DEBOUNCE_MS) {
            contact->down = down;
        }
    }
    s->enable_released |= s->enable_was_reported && !enable;
    s->enable_inhibited |= s->enable_released || pause || !keypad_ok ||
        (s->have_reply && now - s->last_reply >= REPLY_FRESH_MS);
    s->pause_sampled |= pause;
}

bool t1_receive(T1Console *s, char byte) {
    if (byte != '\n') {
        if (s->poll_length == sizeof(s->poll)) s->overlong_poll = true;
        else s->poll[s->poll_length++] = byte;
        return false;
    }
    const char status = s->poll[19];
    bool valid = !s->overlong_poll && s->poll_length == sizeof(s->poll) &&
        s->poll[0] == 'P' && s->poll[1] == ' ' && s->poll[18] == ' ' &&
        (status == 'U' || status == 'R' || status == 'E');
    for (unsigned i = 2; valid && i < 18; ++i) {
        const char h = s->poll[i];
        valid = (h >= '0' && h <= '9') || (h >= 'a' && h <= 'f');
    }
    s->poll_length = 0;
    s->overlong_poll = false;
    return valid;
}

static bool axes_ok(const uint16_t axes[T1_AXIS_COUNT]) {
    for (unsigned i = 0; i < T1_AXIS_COUNT; ++i) {
        if (axes[i] < 128 || axes[i] > 3967) return false;
    }
    return true;
}

static int normalize(unsigned index, int value) {
    // Replace the four starting triples with measured endpoints at bring-up.
    static const int calibration[T1_AXIS_COUNT][3] = {
        {600, 2048, 3500}, {600, 2048, 3500}, {600, 2048, 3500}, {600, 2048, 3500}
    };
    const int *c = calibration[index];
    const int span = value < c[1] ? c[1] - c[0] : c[2] - c[1];
    int n = (value - c[1]) * 1000 / span;
    return n < -1000 ? -1000 : n > 1000 ? 1000 : n;
}

int t1_frame(const T1Console *s, const uint16_t axes[T1_AXIS_COUNT], char out[T1_FRAME_SIZE]) {
    if (s->sequence > INT32_MAX) return 0;
    unsigned mask = s->pause_sampled ? 1u << PAUSE : 0;
    for (unsigned i = 0; i < T1_KEY_COUNT; ++i) {
        if (s->keys[i].down) mask |= 1u << i;
    }
    const unsigned flags = (axes_ok(axes) ? 1u : 0u) | (s->keypad_ok ? 2u : 0u) |
        (s->enable_released && s->keys[ENABLE].raw ? 4u : 0u);
    return snprintf(out, T1_FRAME_SIZE, "T1B2 R %.16s %lu %d %d %d %d %u %u %u %u %u %u\n",
        s->poll + 2, (unsigned long)s->sequence,
        normalize(0, axes[0]), normalize(1, axes[1]), normalize(2, axes[2]), normalize(3, axes[3]),
        (unsigned)axes[0], (unsigned)axes[1], (unsigned)axes[2], (unsigned)axes[3], mask, flags);
}

void t1_report_sent(T1Console *s, uint32_t now, const uint16_t axes[T1_AXIS_COUNT]) {
    if (!s->have_reply || now - s->last_reply >= 350) s->pause_shown = false;
    s->pause_shown |= s->pause_sampled || s->keys[PAUSE].down;
    s->sequence++;
    s->last_reply = now;
    s->axes_ok = axes_ok(axes);
    s->host_state = s->poll[19];
    s->enable_inhibited |= !s->axes_ok;
    if (s->host_state == 'R' && !s->keys[ENABLE].raw && s->axes_ok &&
        s->keypad_ok && !s->pause_shown) s->enable_inhibited = false;
    s->have_reply = s->had_host = true;
    s->enable_was_reported = s->keys[ENABLE].down;
    s->enable_released = s->pause_sampled = false;
}

void t1_detach(T1Console *s) {
    s->have_reply = s->overlong_poll = s->enable_was_reported = s->enable_released = s->pause_shown = false;
    s->enable_inhibited = true;
    s->poll_length = 0;
    s->pause_sampled = s->keys[PAUSE].raw;
}

T1Status t1_status(const T1Console *s, uint32_t now) {
    if (s->keys[PAUSE].raw || s->pause_shown || s->pause_sampled) return T1_PAUSED;
    if (!s->keypad_ok) return T1_CHECK_KEYPAD;
    if (!s->axes_ok) return T1_CHECK_STICKS;
    if (!s->have_reply || now - s->last_reply >= REPLY_FRESH_MS)
        return s->had_host ? T1_LINK_LOST : T1_WAIT_HOST;
    if (s->host_state == 'E' && s->keys[ENABLE].down && !s->enable_inhibited) return T1_ENABLED;
    if (s->host_state == 'R' && !s->keys[ENABLE].raw && !s->enable_inhibited) return T1_READY;
    return T1_CENTRE;
}
