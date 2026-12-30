#!/data/data/com.termux/files/usr/bin/bash

SO_PATH="/data/data/com.termux/files/home/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so"
SHIM_DIR="/data/data/com.termux/files/home/glibc_shim"

echo "=== 1. Scanning All Undefined Symbols in Polymorph.so ==="
nm -D -u "$SO_PATH" | awk '{print $2}' | sort -u > "$SHIM_DIR/needed_syms.txt"
echo "Total external symbols required: $(wc -l < "$SHIM_DIR/needed_syms.txt")"

echo "=== 2. Adding __isoc99_* and Common GLIBC Extensions to Shim ==="
cat << 'CEOF' >> "$SHIM_DIR/glibc_shim.c"

// 4. ISO C99 scanf/sscanf wrappers used by GLIBC
int __isoc99_sscanf(const char *str, const char *format, ...) {
    va_list ap; va_start(ap, format);
    int r = vsscanf(str, format, ap);
    va_end(ap); return r;
}
int __isoc99_vsscanf(const char *str, const char *format, va_list ap) {
    return vsscanf(str, format, ap);
}
int __isoc99_fscanf(FILE *stream, const char *format, ...) {
    va_list ap; va_start(ap, format);
    int r = vfscanf(stream, format, ap);
    va_end(ap); return r;
}
int __isoc99_vfscanf(FILE *stream, const char *format, va_list ap) {
    return vfscanf(stream, format, ap);
}
int __isoc99_scanf(const char *format, ...) {
    va_list ap; va_start(ap, format);
    int r = vscanf(format, ap);
    va_end(ap); return r;
}

// 5. Common GLIBC / C++ / POSIX symbols missing in Bionic
#include <dirent.h>
#include <sys/mman.h>
#include <sys/sysinfo.h>
#include <sched.h>
#include <math.h>

void *aligned_alloc(size_t alignment, size_t size) {
    void *ptr = NULL;
    if (posix_memalign(&ptr, alignment, size) != 0) return NULL;
    return ptr;
}
int get_nprocs(void) { return (int)sysconf(_SC_NPROCESSORS_ONLN); }
int get_nprocs_conf(void) { return (int)sysconf(_SC_NPROCESSORS_CONF); }
char *secure_getenv(const char *name) { return getenv(name); }
char *__secure_getenv(const char *name) { return getenv(name); }
int shm_open(const char *name, int oflag, mode_t mode) {
    char buf[256];
    snprintf(buf, sizeof(buf), "/data/data/com.termux/files/usr/tmp/%s", name[0] == '/' ? name + 1 : name);
    return open(buf, oflag, mode);
}
int shm_unlink(const char *name) {
    char buf[256];
    snprintf(buf, sizeof(buf), "/data/data/com.termux/files/usr/tmp/%s", name[0] == '/' ? name + 1 : name);
    return unlink(buf);
}
double __exp_finite(double x) { return exp(x); }
float __expf_finite(float x) { return expf(x); }
double __log_finite(double x) { return log(x); }
float __logf_finite(float x) { return logf(x); }
double __log10_finite(double x) { return log10(x); }
float __log10f_finite(float x) { return log10f(x); }
double __pow_finite(double x, double y) { return pow(x, y); }
float __powf_finite(float x, float y) { return powf(x, y); }
double __acos_finite(double x) { return acos(x); }
float __acosf_finite(float x) { return acosf(x); }
double __asin_finite(double x) { return asin(x); }
float __asinf_finite(float x) { return asinf(x); }
double __atan2_finite(double y, double x) { return atan2(y, x); }
float __atan2f_finite(float y, float x) { return atan2f(y, x); }
CEOF

echo "=== 3. Recompiling libglibc_shim.so ==="
clang -shared -fPIC "$SHIM_DIR/glibc_shim.c" -o "$SHIM_DIR/libglibc_shim.so" -ldl -llog -lm

echo "=== 4. Testing dlopen() & VST3 Entrypoint via Python ctypes ==="
python3 -c '
import ctypes
try:
    lib = ctypes.CDLL("/data/data/com.termux/files/home/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so")
    print("SUCCESS: Android linker loaded Polymorph.so cleanly!")
    factory = lib.GetPluginFactory
    print("SUCCESS: Found VST3 GetPluginFactory entrypoint at:", factory)
except Exception as e:
    print("LINKER ERROR:", e)
'
