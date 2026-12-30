#!/data/data/com.termux/files/usr/bin/bash
set -e

rm -rf ~/se_work && cp -r /storage/emulated/0/VST/Polymorph.vst3 ~/se_work
BIN_DIR="$HOME/se_work/Contents/aarch64-android"
SRC_C="$HOME/se_bundle.c"

# 1. Pack all dependency .so files + Polymorph.bin.so into a single C source file
python3 - "$BIN_DIR" "$SRC_C" << 'PYEOF'
import sys, os

bin_dir, out_c = sys.argv[1], sys.argv[2]
deps = [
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
]

with open(out_c, "w") as f:
    f.write("""#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <stdbool.h>
#include <sys/stat.h>

typedef struct {
    const char *name;
    const unsigned char *data;
    size_t len;
} EmbeddedLib;

""")
    for idx, name in enumerate(deps):
        path = os.path.join(bin_dir, name)
        data = open(path, "rb").read()
        f.write(f"static const unsigned char lib_data_{idx}[] = {{\n")
        for i in range(0, len(data), 24):
            f.write(",".join(str(b) for b in data[i:i+24]) + ",\n")
        f.write("};\n")

    f.write("static const EmbeddedLib embedded_libs[] = {\n")
    for idx, name in enumerate(deps):
        path = os.path.join(bin_dir, name)
        size = os.path.getsize(path)
        f.write(f'    {{"{name}", lib_data_{idx}, {size}}},\n')
    f.write("    {NULL, NULL, 0}\n};\n\n")

    f.write("""
static void *real_handle = NULL;
static void *(*real_factory)(void) = NULL;
static bool (*real_entry)(void *) = NULL;
static bool (*real_exit)(void) = NULL;

__attribute__((constructor))
static void load_all_deps(void) {
    if (real_handle) return;
    Dl_info info;
    if (!dladdr((void *)load_all_deps, &info) || !info.dli_fname) return;

    char dir[512], path[600];
    strncpy(dir, info.dli_fname, sizeof(dir) - 1);
    dir[sizeof(dir) - 1] = '\\0';
    char *slash = strrchr(dir, '/');
    if (slash) *slash = '\\0';

    for (int i = 0; embedded_libs[i].name; i++) {
        snprintf(path, sizeof(path), "%s/%s", dir, embedded_libs[i].name);
        struct stat st;
        if (stat(path, &st) != 0 || (size_t)st.st_size != embedded_libs[i].len) {
            FILE *out = fopen(path, "wb");
            if (out) {
                fwrite(embedded_libs[i].data, 1, embedded_libs[i].len, out);
                fclose(out);
            }
        }
        chmod(path, 0755);
        void *h = dlopen(path, RTLD_NOW | RTLD_GLOBAL);
        if (strcmp(embedded_libs[i].name, "Polymorph.bin.so") == 0) {
            real_handle = h;
        }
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
""")
PYEOF

# 2. Remove external .so files so Polymorph.vst3 has ONLY the single Polymorph.so inside aarch64-android!
rm -f "$BIN_DIR"/*.so
clang -shared -fPIC -O1 -Wl,-soname,Polymorph.so "$SRC_C" -o "$BIN_DIR/Polymorph.so" -ldl

# 3. Verify under sterile env -i (no LD_LIBRARY_PATH)
env -i PATH=/system/bin:/data/data/com.termux/files/usr/bin python3 -c '
import ctypes
lib = ctypes.CDLL("/data/data/com.termux/files/home/se_work/Contents/aarch64-android/Polymorph.so")
lib.GetPluginFactory.restype = ctypes.c_void_p
f = lib.GetPluginFactory()
print("SELF-EXTRACTING SINGLE-FILE GetPluginFactory():", hex(f) if f else "NULL")
assert f, "Factory returned NULL!"
'

# 4. Deploy clean single-file Polymorph.vst3 to /storage/emulated/0/VST/Polymorph.vst3
rm -rf /storage/emulated/0/VST/Polymorph.vst3
cp -r ~/se_work /storage/emulated/0/VST/Polymorph.vst3
rm -rf ~/se_work "$SRC_C"
echo "Done! Single-file self-extracting Polymorph.vst3 ready — tap Rescan in Honeydew!"
