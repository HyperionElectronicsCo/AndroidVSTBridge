#!/data/data/com.termux/files/usr/bin/bash

SO_PATH="/data/data/com.termux/files/home/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so"
SHIM_DIR="/data/data/com.termux/files/home/glibc_shim"
mkdir -p "$SHIM_DIR"

cat << 'CEOF' > "$SHIM_DIR/glibc_shim.c"
#define _GNU_SOURCE
#include <string.h>
#include <strings.h>
#include <stdlib.h>
#include <stdio.h>
#include <stdint.h>
#include <stdarg.h>
#include <unistd.h>
#include <fcntl.h>
#include <pthread.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <errno.h>

#undef bcmp
#undef bcopy
#undef bzero
#undef index
#undef rindex

// 1. Legacy BSD memory/string functions missing in Bionic
int bcmp(const void *s1, const void *s2, size_t n) { return memcmp(s1, s2, n); }
void bcopy(const void *src, void *dest, size_t n) { memmove(dest, src, n); }
void bzero(void *s, size_t n) { memset(s, 0, n); }
char *index(const char *s, int c) { return strchr(s, c); }
char *rindex(const char *s, int c) { return strrchr(s, c); }
char *stpcpy(char *dest, const char *src) {
    size_t len = strlen(src);
    return (char *)memcpy(dest, src, len + 1) + len;
}
void *mempcpy(void *dest, const void *src, size_t n) {
    return (char *)memcpy(dest, src, n) + n;
}
void explicit_bzero(void *s, size_t n) {
    volatile unsigned char *p = (volatile unsigned char *)s;
    while (n--) *p++ = 0;
}

// 2. GLIBC fortified (*_chk) wrappers
void *__memcpy_chk(void *dest, const void *src, size_t len, size_t destlen) { return memcpy(dest, src, len); }
void *__memmove_chk(void *dest, const void *src, size_t len, size_t destlen) { return memmove(dest, src, len); }
void *__memset_chk(void *dest, int c, size_t len, size_t destlen) { return memset(dest, c, len); }
char *__strcpy_chk(char *dest, const char *src, size_t destlen) { return strcpy(dest, src); }
char *__strncpy_chk(char *dest, const char *src, size_t len, size_t destlen) { return strncpy(dest, src, len); }
char *__strcat_chk(char *dest, const char *src, size_t destlen) { return strcat(dest, src); }
int __sprintf_chk(char *str, int flag, size_t strlen, const char *format, ...) {
    va_list ap; va_start(ap, format);
    int r = vsprintf(str, format, ap);
    va_end(ap); return r;
}
int __snprintf_chk(char *str, size_t maxlen, int flag, size_t strlen, const char *format, ...) {
    va_list ap; va_start(ap, format);
    int r = vsnprintf(str, maxlen, format, ap);
    va_end(ap); return r;
}
int __vsprintf_chk(char *str, int flag, size_t strlen, const char *format, va_list ap) { return vsprintf(str, format, ap); }
int __vsnprintf_chk(char *str, size_t maxlen, int flag, size_t strlen, const char *format, va_list ap) { return vsnprintf(str, maxlen, format, ap); }
int __fprintf_chk(FILE *stream, int flag, const char *format, ...) {
    va_list ap; va_start(ap, format);
    int r = vfprintf(stream, format, ap);
    va_end(ap); return r;
}
int __printf_chk(int flag, const char *format, ...) {
    va_list ap; va_start(ap, format);
    int r = vprintf(format, ap);
    va_end(ap); return r;
}

// 3. GLIBC runtime / pthread / backtrace / stat helpers
int __register_atfork(void (*prepare)(void), void (*parent)(void), void (*child)(void), void *dso_handle) {
    return pthread_atfork(prepare, parent, child);
}
int __cxa_thread_atexit_impl(void (*func)(void *), void *obj, void *dso_symbol) { return 0; }
const char *gnu_get_libc_version(void) { return "2.34"; }
int backtrace(void **buffer, int size) { return 0; }
char **backtrace_symbols(void *const *buffer, int size) { return NULL; }
void backtrace_symbols_fd(void *const *buffer, int size, int fd) {}
int *__errno_location(void) { return __errno(); }
int __xstat(int ver, const char *path, struct stat *stat_buf) { return stat(path, stat_buf); }
int __lxstat(int ver, const char *path, struct stat *stat_buf) { return lstat(path, stat_buf); }
int __fxstat(int ver, int fildes, struct stat *stat_buf) { return fstat(fildes, stat_buf); }
int __xstat64(int ver, const char *path, struct stat *stat_buf) { return stat(path, stat_buf); }
int __lxstat64(int ver, const char *path, struct stat *stat_buf) { return lstat(path, stat_buf); }
int __fxstat64(int ver, int fildes, struct stat *stat_buf) { return fstat(fildes, stat_buf); }
int pthread_cancel(pthread_t thread) { return 0; }
int pthread_setcancelstate(int state, int *oldstate) { if (oldstate) *oldstate = 0; return 0; }
int pthread_setcanceltype(int type, int *oldtype) { if (oldtype) *oldtype = 0; return 0; }
void __assert_fail(const char *assertion, const char *file, unsigned int line, const char *function) {
    fprintf(stderr, "Assertion failed: %s (%s:%u: %s)\n", assertion, file, line, function);
    abort();
}
CEOF

echo "=== Compiling libglibc_shim.so ==="
clang -shared -fPIC "$SHIM_DIR/glibc_shim.c" -o "$SHIM_DIR/libglibc_shim.so" -ldl -llog

echo "=== Testing dlopen() via Python ctypes ==="
python3 -c '
import ctypes
try:
    lib = ctypes.CDLL("/data/data/com.termux/files/home/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so")
    print("SUCCESS: Android linker loaded Polymorph.so cleanly!")
except Exception as e:
    print("LINKER ERROR:", e)
'
