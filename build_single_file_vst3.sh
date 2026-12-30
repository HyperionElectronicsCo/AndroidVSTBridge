#!/data/data/com.termux/files/usr/bin/bash
set -e

SRC_SO="/storage/emulated/0/Download/Polymorph-1.0.4-linux-aarch64/Polymorph-1.0.4-linux-aarch64/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so"
WORK="$HOME/single_vst3_work"
rm -rf "$WORK" && mkdir -p "$WORK"

cp "$SRC_SO" "$WORK/payload.so"
for lib in libc.so.6:libc.so libm.so.6:libm.so libdl.so.2:libdl.so libpthread.so.0:libc.so librt.so.1:libc.so; do
    patchelf --replace-needed "${lib%%:*}" "${lib##*:}" "$WORK/payload.so" 2>/dev/null || true
done
for lib in libfreetype.so.6 libfontconfig.so.1 libasound.so.2; do
    patchelf --remove-needed "$lib" "$WORK/payload.so" 2>/dev/null || true
done

python3 - "$WORK/payload.so" << 'PYEOF'
import sys, struct
p = sys.argv[1]
d = bytearray(open(p, "rb").read())
off0, sz, num = struct.unpack_from("<QHH", d, 0x20)[0], *struct.unpack_from("<HH", d, 0x36)
for i in range(num):
    o = off0 + i * sz
    if struct.unpack_from("<I", d, o)[0] == 2:
        po, _, _, pf = struct.unpack_from("<QQQQ", d, o + 8)
        for do in range(po, po + pf, 16):
            t, _ = struct.unpack_from("<QQ", d, do)
            if t == 0: break
            if t in (0x6ffffff0, 0x6ffffffe, 0x6fffffff): struct.pack_into("<QQ", d, do, 21, 0)
open(p, "wb").write(d)
PYEOF

python3 - "$WORK/payload.so" << 'PYEOF' > "$WORK/auto_stubs.c"
import subprocess, sys
provided = set()
for lib in ["/system/lib64/libc.so", "/system/lib64/libm.so", "/system/lib64/libdl.so"]:
    for line in subprocess.check_output(["nm", "-D", "--defined-only", lib], text=True).splitlines():
        p = line.split()
        if len(p) >= 3: provided.add(p[2].split("@")[0])

manual = {
    "bcmp","bcopy","bzero","index","rindex","stpcpy","mempcpy","explicit_bzero",
    "__memcpy_chk","__memmove_chk","__memset_chk","__strcpy_chk","__strncpy_chk","__strcat_chk",
    "__sprintf_chk","__snprintf_chk","__vsprintf_chk","__vsnprintf_chk","__fprintf_chk","__printf_chk",
    "__isoc99_sscanf","__isoc99_vsscanf","__isoc99_fscanf","__isoc99_vfscanf","__isoc99_scanf",
    "__strtoul_internal","__strtol_internal","__strtod_internal","__strtof_internal",
    "__register_atfork","__cxa_thread_atexit_impl","gnu_get_libc_version","backtrace",
    "backtrace_symbols","backtrace_symbols_fd","__errno_location","__xstat","__lxstat","__fxstat",
    "__xstat64","__lxstat64","__fxstat64","pthread_cancel","pthread_setcancelstate","pthread_setcanceltype",
    "pthread_setaffinity_np","pthread_mutexattr_setprotocol","pthread_attr_setinheritsched",
    "__getauxval","getifaddrs","freeifaddrs","aligned_alloc","get_nprocs","get_nprocs_conf",
    "secure_getenv","__secure_getenv","gettext","dgettext","bind_textdomain_codeset",
    "shmget","shmat","shmdt","shmctl","__assert_fail",
    "__exp_finite","__expf_finite","__log_finite","__logf_finite","__log10_finite","__log10f_finite",
    "__pow_finite","__powf_finite","__ctype_b_loc","__ctype_tolower_loc","__ctype_toupper_loc",
    "__ctype_get_mb_cur_max","__newlocale","newlocale","__duplocale","duplocale","__freelocale",
    "freelocale","__uselocale","uselocale","__nl_langinfo_l","__strcoll_l","__strxfrm_l",
    "__strtod_l","__strtof_l","__strftime_l","__wcscoll_l","__wcsxfrm_l","__wcsftime_l",
    "__iswctype_l","__wctype_l","__towlower_l","__towupper_l",
    "__gmon_start__","_ITM_deregisterTMCloneTable","_ITM_registerTMCloneTable","__cxa_finalize","__cxa_atexit"
}
print("#include <stdint.h>")
for line in subprocess.check_output(["nm", "-D", "-u", sys.argv[1]], text=True).splitlines():
    sym = line.split()[-1].split("@")[0]
    if sym not in provided and sym not in manual and sym.isidentifier():
        print(f"intptr_t {sym}(void) {{ return 0; }}")
PYEOF

python3 - "$WORK/payload.so" "$WORK/embedded_payload.c" << 'PYEOF'
import sys
data = open(sys.argv[1], "rb").read()
with open(sys.argv[2], "w") as f:
    f.write(f"#include <stddef.h>\nconst size_t payload_len = {len(data)};\nconst unsigned char payload_data[] = {{\n")
    for i in range(0, len(data), 16):
        f.write(",".join(str(b) for b in data[i:i+16]) + ",\n")
    f.write("};\n")
PYEOF

cat << 'CEOF' > "$WORK/wrapper.c"
#define _GNU_SOURCE
#include <dlfcn.h>
#include <unistd.h>
#include <stdio.h>
#include <sys/syscall.h>

extern const unsigned char payload_data[];
extern const size_t payload_len;
static void *real_handle = NULL;
typedef void *(*factory_fn)(void);
static factory_fn real_factory = NULL;

__attribute__((constructor))
static void init_embedded_plugin(void) {
    int fd = (int)syscall(__NR_memfd_create, "polymorph_vst3", 0);
    if (fd < 0) return;
    size_t written = 0;
    while (written < payload_len) {
        ssize_t n = write(fd, payload_data + written, payload_len - written);
        if (n <= 0) break;
        written += (size_t)n;
    }
    char path[64];
    snprintf(path, sizeof(path), "/proc/self/fd/%d", fd);
    real_handle = dlopen(path, RTLD_NOW | RTLD_GLOBAL);
    close(fd);
    if (real_handle) real_factory = (factory_fn)dlsym(real_handle, "GetPluginFactory");
}

__attribute__((visibility("default")))
void *GetPluginFactory(void) {
    if (!real_handle) init_embedded_plugin();
    return real_factory ? real_factory() : NULL;
}
CEOF

mkdir -p "/storage/emulated/0/VST/Polymorph.vst3/Contents/aarch64-android"
rm -rf "/storage/emulated/0/VST/Polymorph.vst3/Contents/aarch64-linux"

clang -shared -fPIC -O2 -Wl,--export-dynamic \
    "$HOME/linux-vst3-to-android/glibc_shim.c" \
    "$WORK/auto_stubs.c" \
    "$WORK/embedded_payload.c" \
    "$WORK/wrapper.c" \
    -o "/storage/emulated/0/VST/Polymorph.vst3/Contents/aarch64-android/Polymorph.so" \
    -ldl -lm

readelf -d "/storage/emulated/0/VST/Polymorph.vst3/Contents/aarch64-android/Polymorph.so" | grep NEEDED
