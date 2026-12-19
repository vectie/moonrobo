#include <moonbit.h>
#include <stdio.h>
#include <string.h>

// Flush the previous event before blocking on the next line of the relay.
MOONBIT_FFI_EXPORT int32_t moonrobo_e1_read_line(moonbit_bytes_t buffer) {
  if (fflush(stdout) != 0) return -1;
  if (!fgets((char *)buffer, Moonbit_array_length(buffer), stdin))
    return feof(stdin) ? 0 : -1;
  size_t size = strlen((char *)buffer);
  if (size == 0 || buffer[size - 1] != '\n') return -1;
  return (int32_t)size;
}
