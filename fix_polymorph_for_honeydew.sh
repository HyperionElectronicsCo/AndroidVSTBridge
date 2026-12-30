#!/data/data/com.termux/files/usr/bin/bash
set -e

rm -rf ~/sterile_test.vst3 && cp -r /storage/emulated/0/VST/Polymorph.vst3 ~/sterile_test.vst3
BIN_DIR="$HOME/sterile_test.vst3/Contents/aarch64-android"

# 1. Normalize versioned .so.1 / .so.1.0 filenames -> .so so Honeydew's extension filter sets 0755 on all of them
[ -f "$BIN_DIR/libexpat.so.1" ] && mv "$BIN_DIR/libexpat.so.1" "$BIN_DIR/libexpat.so"
[ -f "$BIN_DIR/libbz2.so.1.0" ] && mv "$BIN_DIR/libbz2.so.1.0" "$BIN_DIR/libbz2.so"

for so in "$BIN_DIR"/*.so; do
    base=$(basename "$so")
    patchelf --replace-needed libexpat.so.1 libexpat.so "$so" 2>/dev/null || true
    patchelf --replace-needed libbz2.so.1.0 libbz2.so "$so" 2>/dev/null || true
    patchelf --set-soname "$base" "$so" 2>/dev/null || true
done

# 2. Build explicit-order RTLD_GLOBAL preloader as Polymorph.so
cat << 'CEOF' > "$HOME/vst3_loader.c"
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <stdbool.h>
#include <sys/stat.h>

static void *real_handle = NULL;
static void *(*real_factory)(void) = NULL;
static bool (*real_entry)(void *) = NULL;
static bool (*real_exit)(void) = NULL;

static const char *deps[] = {
    "libiconv.so",
    "libglibc_shim.so",
    "libexpat.so",
    "libbz2.so",
    "libbrotlicommon.so",
    "libbrotlidec.so",
    "libpng16.so",
    "libfreetype.so",
    "libfontconfig.so",
    "libandroid-shmem.so",
    "libandroid-sysv-semaphore.so",
    "libasound.so",
    "Polymorph.bin.so",
    NULL
};

__attribute__((constructor))
static void load_all_deps(void) {
    if (real_handle) return;
    Dl_info info;
    if (!dladdr((void *)load_all_deps, &info) || !info.dli_fname) return;
    char dir[512], path[600];
    strncpy(dir, info.dli_fname, sizeof(dir) - 1);
    dir[sizeof(dir) - 1] = '\0';
    char *slash = strrchr(dir, '/');
    if (slash) *slash = '\0';

    for (int i = 0; deps[i]; i++) {
        snprintf(path, sizeof(path), "%s/%s", dir, deps[i]);
        chmod(path, 0755);
        void *h = dlopen(path, RTLD_NOW | RTLD_GLOBAL);
        if (strcmp(deps[i], "Polymorph.bin.so") == 0) real_handle = h;
    }
    if (real_handle) {
        real_factory = dlsym(real_handle, "GetPluginFactory");
        real_entry = dlsym(real_handle, "ModuleEntry");
        real_exit = dlsym(real_handle, "ModuleExit");
    }
}

__attribute__((visibility("default")))
bool ModuleEntry(void *h) { if (!real_handle) load_all_deps(); return real_entry ? real_entry(h) : true; }

__attribute__((visibility("default")))
bool ModuleExit(void) { return real_exit ? real_exit() : true; }

__attribute__((visibility("default")))
void *GetPluginFactory(void) { if (!real_handle) load_all_deps(); return real_factory ? real_factory() : NULL; }
CEOF

clang -shared -fPIC -O2 -Wl,-soname,Polymorph.so "$HOME/vst3_loader.c" -o "$BIN_DIR/Polymorph.so" -ldl

# 3. Verify under sterile env -i (no LD_LIBRARY_PATH)
env -i PATH=/system/bin:/data/data/com.termux/files/usr/bin python3 -c '
import ctypes
lib = ctypes.CDLL("/data/data/com.termux/files/home/sterile_test.vst3/Contents/aarch64-android/Polymorph.so")
lib.GetPluginFactory.restype = ctypes.c_void_p
f = lib.GetPluginFactory()
print("STERILE APK TEST GetPluginFactory():", hex(f) if f else "NULL")
assert f, "Factory returned NULL!"
'

# 4. Deploy back to /storage/emulated/0/VST/Polymorph.vst3
rm -rf /storage/emulated/0/VST/Polymorph.vst3
cp -r ~/sterile_test.vst3 /storage/emulated/0/VST/Polymorph.vst3
rm -rf ~/sterile_test.vst3 "$HOME/vst3_loader.c"
echo "Done! Now tap Rescan in Honeydew."
