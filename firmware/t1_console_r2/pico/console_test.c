#include "console.h"

#include <assert.h>
#include <stdio.h>
#include <string.h>

static void poll_for(T1Console *s, const char *nonce, char indicator) {
    char query[24];
    const int length = snprintf(query, sizeof(query), "P %s %c\n", nonce, indicator);
    for (int i = 0; i < length; ++i) {
        assert(t1_receive(s, query[i]) == (i == length - 1));
    }
}

static void protocol_and_faults(void) {
    T1Console s = {.enable_inhibited = true, .axes_ok = true, .host_state = 'U'};
    const uint16_t centre[] = {2048, 2048, 2048, 2048};
    const uint16_t bad[] = {0, 2048, 2048, 2048};
    char frame[T1_FRAME_SIZE];
    assert(t1_keypad_bits(0x7f, 0x7f) == 0);
    assert(t1_keypad_bits(0xff, 0xfe) == (1u << 7));
    assert(t1_keypad_bits(0xff, 0xef) == (1u << 12));

    for (unsigned i = 0; i < 30; ++i) assert(!t1_receive(&s, 'x'));
    assert(!t1_receive(&s, '\n'));
    for (const char *p = "P 0123456789ABCDEF R\n"; *p; ++p) assert(!t1_receive(&s, *p));
    assert(t1_status(&s, 0) == T1_CHECK_KEYPAD);
    t1_update_inputs(&s, 0, 0, true, false, false);
    assert(t1_status(&s, 0) == T1_WAIT_HOST);
    poll_for(&s, "0000000000000000", 'R');
    assert(t1_frame(&s, centre, frame) > 0);
    assert(strcmp(frame, "T1B2 R 0000000000000000 0 0 0 0 0 2048 2048 2048 2048 0 3\n") == 0);
    t1_report_sent(&s, 0, centre);
    assert(t1_status(&s, 0) == T1_READY);
    t1_update_inputs(&s, 5, 0, true, true, false);
    assert(!s.keys[11].down);
    t1_update_inputs(&s, 13, 0, true, true, false);
    poll_for(&s, "0000000000000001", 'E');
    t1_report_sent(&s, 13, centre);
    assert(t1_status(&s, 13) == T1_ENABLED);
    t1_update_inputs(&s, 14, 0, true, false, false);
    assert(!s.keys[11].down);
    t1_update_inputs(&s, 15, 0, true, true, false);
    t1_update_inputs(&s, 23, 0, true, true, false);
    assert(t1_status(&s, 23) == T1_CENTRE);
    assert(t1_frame(&s, centre, frame) > 0);
    assert(strstr(frame, " 2048 7\n"));
    t1_report_sent(&s, 23, centre);
    assert(t1_status(&s, 23) == T1_CENTRE);
    assert(t1_status(&s, 123) == T1_LINK_LOST);
    t1_update_inputs(&s, 124, 0, true, false, true);
    assert(t1_status(&s, 124) == T1_PAUSED);
    t1_update_inputs(&s, 133, 0, true, false, false);
    assert(t1_frame(&s, bad, frame) > 0);
    assert(strstr(frame, " 256 2\n"));
    t1_report_sent(&s, 133, bad);
    t1_detach(&s);
    assert(t1_status(&s, 134) == T1_CHECK_STICKS);
    t1_update_inputs(&s, 135, 0, false, false, false);
    assert(t1_status(&s, 135) == T1_CHECK_KEYPAD);
}

static void ready_is_required_after_link_loss(void) {
    T1Console s = {.enable_inhibited = true, .axes_ok = true, .host_state = 'U'};
    const uint16_t centre[] = {2048, 2048, 2048, 2048};
    const char *nonce = "0123456789abcdef";
    t1_update_inputs(&s, 0, 0, true, false, false);
    poll_for(&s, nonce, 'R');
    t1_report_sent(&s, 0, centre);
    t1_update_inputs(&s, 1, 0, true, true, false);
    t1_update_inputs(&s, 9, 0, true, true, false);
    poll_for(&s, nonce, 'E');
    t1_report_sent(&s, 9, centre);
    assert(t1_status(&s, 9) == T1_ENABLED);

    t1_update_inputs(&s, 109, 0, true, true, false);
    assert(t1_status(&s, 109) == T1_LINK_LOST);
    poll_for(&s, nonce, 'E');
    t1_report_sent(&s, 110, centre);
    assert(t1_status(&s, 110) == T1_CENTRE);
    poll_for(&s, nonce, 'R');
    t1_report_sent(&s, 111, centre);
    t1_update_inputs(&s, 112, 0, true, false, false);
    assert(t1_status(&s, 112) == T1_CENTRE);
    poll_for(&s, nonce, 'R');
    t1_report_sent(&s, 113, centre);
    assert(t1_status(&s, 113) == T1_READY);
    t1_update_inputs(&s, 114, 0, true, true, false);
    t1_update_inputs(&s, 122, 0, true, true, false);
    poll_for(&s, nonce, 'E');
    t1_report_sent(&s, 123, centre);
    assert(t1_status(&s, 123) == T1_ENABLED);

    t1_detach(&s);
    assert(t1_status(&s, 124) == T1_LINK_LOST);
    poll_for(&s, nonce, 'E');
    t1_report_sent(&s, 125, centre);
    assert(t1_status(&s, 125) == T1_CENTRE);
}

static void replay(FILE *output) {
    T1Console s = {.enable_inhibited = true, .axes_ok = true, .host_state = 'U'};
    const uint16_t centre[] = {2048, 2048, 2048, 2048};
    const uint16_t jog[] = {2920, 2048, 3210, 1237};
    const unsigned at[] = {0, 20, 40, 60, 80, 200};
    const uint16_t keypad[] = {0, 0, 1u << 5, (1u << 3) | (1u << 6), 0, 0};
    fputs("[\n", output);
    for (unsigned i = 0; i < 6; ++i) {
        char nonce[17], frame[T1_FRAME_SIZE];
        const uint16_t *axes = i == 2 || i == 4 ? jog : centre;
        const bool enabled = i > 0 && i < 4;
        if (i) t1_update_inputs(&s, at[i] - 9, keypad[i], true, enabled, false);
        t1_update_inputs(&s, at[i], keypad[i], true, enabled, false);
        snprintf(nonce, sizeof(nonce), "%016x", i);
        poll_for(&s, nonce, i == 0 ? 'U' : i == 1 ? 'R' : 'E');
        const int size = t1_frame(&s, axes, frame);
        assert(size > 0 && size < T1_FRAME_SIZE && frame[size - 1] == '\n');
        fprintf(output, "  {\"at_ms\":%u,\"nonce\":\"%s\",\"reply\":\"%.*s\"}%s\n",
                at[i], nonce, size - 1, frame, i < 5 ? "," : "");
        t1_report_sent(&s, at[i], axes);
    }
    fputs("]\n", output);
}

int main(int argc, char **argv) {
    protocol_and_faults();
    ready_is_required_after_link_loss();
    assert(argc == 2);
    FILE *output = fopen(argv[1], "w");
    assert(output);
    replay(output);
    assert(fclose(output) == 0);
}
