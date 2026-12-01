#include "moonbit.h"
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/ioctl.h>
#include <sys/stat.h>
#include <termios.h>
#include <time.h>
#include <unistd.h>
#if defined(__linux__)
#include <sys/random.h>
#endif

static moonbit_bytes_t bytes(const char *text, int32_t length) {
  moonbit_bytes_t result = moonbit_make_bytes(length, 0);
  memcpy(result, text, (size_t)length);
  return result;
}

MOONBIT_FFI_EXPORT int64_t t1_usb_clock(void) {
  struct timespec now;
  if (clock_gettime(CLOCK_MONOTONIC, &now) != 0) return -1;
  return (int64_t)now.tv_sec * 1000 + now.tv_nsec / 1000000;
}

// Return readable/writable, deadline, or detached/error. EINTR terminates
// promptly so a bench operator can stop the process.
static int wait_port(int fd, short events, int64_t deadline) {
  int64_t now = t1_usb_clock();
  if (now < 0) return -1;
  if (deadline <= now) return 0;
  int64_t remaining = deadline - now;
  if (remaining > 3000) return -1;
  struct pollfd port = {fd, events, 0};
  int ready = poll(&port, 1, (int)remaining);
  if (ready <= 0) return ready;
  if (port.revents & (POLLERR | POLLHUP | POLLNVAL)) return -1;
  return (port.revents & events) != 0 ? 1 : -1;
}

static int cdc_path(const char *path) {
#if defined(__APPLE__)
  const char prefix[] = "/dev/cu.usbmodem";
#elif defined(__linux__)
  const char *prefixes[] = {
    "/dev/serial/by-id/usb-Vectie_T1_R2_",
    "/dev/serial/by-id/usb-Vectie_Robot_Console_R01_",
    "/dev/serial/by-id/usb-Adafruit",
  };
  for (size_t i = 0; i < sizeof(prefixes) / sizeof(prefixes[0]); ++i) {
    const size_t length = strlen(prefixes[i]);
    if (strncmp(path, prefixes[i], length) == 0)
      return path[length] != '\0' && strchr(path + length, '/') == NULL;
  }
  return 0;
#else
  return 0;
#endif
#if defined(__APPLE__)
  const size_t length = sizeof(prefix) - 1;
  return strncmp(path, prefix, length) == 0 && path[length] != '\0' &&
         strchr(path + length, '/') == NULL;
#endif
}

MOONBIT_FFI_EXPORT int32_t t1_usb_open(moonbit_bytes_t device) {
  char path[512];
  int32_t length = Moonbit_array_length(device);
  if (length < 1 || (size_t)length >= sizeof(path) ||
      memchr(device, '\0', (size_t)length)) return -1;
  memcpy(path, device, (size_t)length);
  path[length] = '\0';
  if (!cdc_path(path)) return -1;
  int fd = open(path, O_RDWR | O_NOCTTY | O_NONBLOCK | O_CLOEXEC);
  if (fd < 0) return -1;
  struct stat device_stat;
  struct termios port;
  if (fstat(fd, &device_stat) != 0 || !S_ISCHR(device_stat.st_mode) ||
      flock(fd, LOCK_EX | LOCK_NB) != 0 || ioctl(fd, TIOCEXCL) != 0 ||
      tcgetattr(fd, &port) != 0) goto failed;
  cfmakeraw(&port);
  port.c_cflag |= CREAD | CLOCAL;
  port.c_cflag &= ~(HUPCL | CSTOPB | PARENB | CSIZE | CRTSCTS);
  port.c_cflag |= CS8;
  port.c_cc[VMIN] = 1;
  port.c_cc[VTIME] = 0;
  if (cfsetispeed(&port, B115200) != 0 || cfsetospeed(&port, B115200) != 0 ||
      tcsetattr(fd, TCSANOW, &port) != 0 || tcflush(fd, TCIOFLUSH) != 0) goto failed;
  return fd;
failed:
  close(fd);
  return -1;
}

MOONBIT_FFI_EXPORT void t1_usb_close(int32_t fd) {
  close(fd);
}

MOONBIT_FFI_EXPORT void t1_usb_wait(int32_t millis) {
  if (millis > 0 && millis <= 20) (void)poll(NULL, 0, millis);
}

MOONBIT_FFI_EXPORT moonbit_bytes_t t1_usb_nonce(void) {
  unsigned char random[8];
  static const char hex[] = "0123456789abcdef";
  char nonce[16];
#if defined(__APPLE__)
  arc4random_buf(random, sizeof(random));
#else
  if (getentropy(random, sizeof(random)) != 0) return bytes("", 0);
#endif
  for (size_t i = 0; i < sizeof(random); ++i) {
    nonce[2 * i] = hex[random[i] >> 4];
    nonce[2 * i + 1] = hex[random[i] & 15];
  }
  return bytes(nonce, sizeof(nonce));
}

// The C layer can transmit only a bench poll. Its transmit input is a nonce.
MOONBIT_FFI_EXPORT int32_t t1_usb_poll(
    int32_t fd, moonbit_bytes_t nonce, int32_t status, int64_t deadline) {
  char frame[21] = {'P', ' '};
  if (Moonbit_array_length(nonce) != 16 ||
      (status != 'U' && status != 'R' && status != 'E')) return -1;
  for (int i = 0; i < 16; ++i) {
    char c = nonce[i];
    if (!((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f'))) return -1;
    frame[i + 2] = c;
  }
  frame[18] = ' ';
  frame[19] = (char)status;
  frame[20] = '\n';
  size_t sent = 0;
  while (sent < sizeof(frame)) {
    int ready = wait_port(fd, POLLOUT, deadline);
    if (ready <= 0) return ready;
    ssize_t n = write(fd, frame + sent, sizeof(frame) - sent);
    if (n > 0) sent += (size_t)n;
    else if (n == 0 || errno != EAGAIN) return -1;
  }
  return 1;
}

MOONBIT_FFI_EXPORT moonbit_bytes_t t1_usb_line(int32_t fd, int64_t deadline) {
  char line[97] = {'O'};
  size_t used = 1;
  while (used < sizeof(line)) {
    int ready = wait_port(fd, POLLIN, deadline);
    if (ready <= 0) return bytes(ready == 0 ? "T" : "D", 1);
    char c;
    ssize_t n = read(fd, &c, 1);
    if (n < 0 && errno == EAGAIN) continue;
    if (n <= 0) return bytes("D", 1);
    if (c == '\n') return bytes(line, (int32_t)used);
    if (c < 0x20 || c > 0x7e) return bytes("F", 1);
    line[used++] = c;
  }
  return bytes("F", 1);
}
