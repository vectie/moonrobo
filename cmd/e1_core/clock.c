#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <stdint.h>
#include <time.h>
#include <moonbit.h>

MOONBIT_FFI_EXPORT int64_t moonrobo_e1_monotonic_ms(void) {
  struct timespec now;
  if (clock_gettime(CLOCK_MONOTONIC, &now) != 0) return -1;
  return (int64_t)now.tv_sec * 1000 + now.tv_nsec / 1000000;
}

MOONBIT_FFI_EXPORT int32_t moonrobo_e1_sleep_ms(int32_t ms) {
  struct timespec delay = {ms / 1000, (ms % 1000) * 1000000L};
  while (nanosleep(&delay, &delay) != 0) {
    if (errno != EINTR) return -1;
  }
  return 0;
}
