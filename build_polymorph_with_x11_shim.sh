#!/data/data/com.termux/files/usr/bin/bash
set -e

# 1. Create comprehensive X11 / Xext / Xcursor / Xi / Xinerama / Xrandr headless shim for JUCE
cat << 'XEOF' > "$HOME/x11_shim.c"
#include <stdint.h>
#include <stddef.h>

int XInitThreads(void) { return 1; }
void *XOpenDisplay(const char *name) { (void)name; return NULL; }
int XCloseDisplay(void *d) { (void)d; return 0; }
void *XSetErrorHandler(void *h) { (void)h; return NULL; }
void *XSetIOErrorHandler(void *h) { (void)h; return NULL; }
unsigned long XInternAtom(void *d, const char *n, int o) { (void)d; (void)n; (void)o; return 1; }
char *XGetAtomName(void *d, unsigned long a) { (void)d; (void)a; return NULL; }
int XFree(void *p) { (void)p; return 1; }
int XSync(void *d, int discard) { (void)d; (void)discard; return 1; }
int XFlush(void *d) { (void)d; return 1; }
void XLockDisplay(void *d) { (void)d; }
void XUnlockDisplay(void *d) { (void)d; }
int XPending(void *d) { (void)d; return 0; }
int XEventsQueued(void *d, int mode) { (void)d; (void)mode; return 0; }
int XNextEvent(void *d, void *ev) { (void)d; (void)ev; return 0; }
int XPeekEvent(void *d, void *ev) { (void)d; (void)ev; return 0; }
int XCheckTypedWindowEvent(void *d, unsigned long w, int t, void *ev) { (void)d;(void)w;(void)t;(void)ev; return 0; }
int XCheckWindowEvent(void *d, unsigned long w, long m, void *ev) { (void)d;(void)w;(void)m;(void)ev; return 0; }
unsigned long XNextRequest(void *d) { (void)d; return 1; }
int XConnectionNumber(void *d) { (void)d; return -1; }
int XDefaultScreen(void *d) { (void)d; return 0; }
int XScreenCount(void *d) { (void)d; return 1; }
unsigned long XRootWindow(void *d, int s) { (void)d; (void)s; return 1; }
unsigned long XDefaultRootWindow(void *d) { (void)d; return 1; }
void *XDefaultScreenOfDisplay(void *d) { (void)d; return NULL; }
int XScreenNumberOfScreen(void *s) { (void)s; return 0; }
void *XDefaultVisual(void *d, int s) { (void)d; (void)s; return NULL; }
int XDisplayWidth(void *d, int s) { (void)d; (void)s; return 1920; }
int XDisplayHeight(void *d, int s) { (void)d; (void)s; return 1080; }
int XDisplayWidthMM(void *d, int s) { (void)d; (void)s; return 300; }
int XDisplayHeightMM(void *d, int s) { (void)d; (void)s; return 170; }
int XBitmapUnit(void *d) { (void)d; return 32; }
int XBitmapBitOrder(void *d) { (void)d; return 0; }
int XImageByteOrder(void *d) { (void)d; return 0; }
void *XAllocClassHint(void) { return NULL; }
void *XAllocSizeHints(void) { return NULL; }
void *XAllocWMHints(void) { return NULL; }
int XChangeActivePointerGrab(void) { return 0; }
int XChangeProperty(void) { return 0; }
int XClearArea(void) { return 0; }
int XConvertSelection(void) { return 0; }
unsigned long XCreateColormap(void) { return 1; }
unsigned long XCreateFontCursor(void) { return 1; }
void *XCreateGC(void) { return NULL; }
void *XCreateImage(void) { return NULL; }
unsigned long XCreatePixmap(void) { return 1; }
unsigned long XCreatePixmapCursor(void) { return 1; }
unsigned long XCreatePixmapFromBitmapData(void) { return 1; }
unsigned long XCreateWindow(void) { return 1; }
int XDefineCursor(void) { return 0; }
int XDeleteContext(void) { return 0; }
int XDeleteProperty(void) { return 0; }
int XDestroyImage(void) { return 0; }
int XDestroyWindow(void) { return 0; }
int XFindContext(void) { return 1; }
int XFreeColormap(void) { return 0; }
int XFreeCursor(void) { return 0; }
void XFreeEventData(void) {}
int XFreeGC(void) { return 0; }
int XFreeModifiermap(void) { return 0; }
int XFreePixmap(void) { return 0; }
int XGetErrorDatabaseText(void) { return 0; }
int XGetErrorText(void) { return 0; }
int XGetEventData(void) { return 0; }
int XGetGeometry(void) { return 0; }
void *XGetImage(void) { return NULL; }
int XGetInputFocus(void) { return 0; }
void *XGetModifierMapping(void) { return NULL; }
int XGetPointerMapping(void) { return 0; }
unsigned long XGetSelectionOwner(void) { return 0; }
void *XGetVisualInfo(void) { return NULL; }
void *XGetWMHints(void) { return NULL; }
int XGetWindowAttributes(void) { return 0; }
int XGetWindowProperty(void) { return 0; }
int XGrabPointer(void) { return 0; }
int XGrabServer(void) { return 0; }
int XInitImage(void) { return 1; }
int XInstallColormap(void) { return 0; }
unsigned int XKeysymToKeycode(void) { return 0; }
unsigned long *XListProperties(void) { return NULL; }
int XLookupString(void) { return 0; }
int XMapRaised(void) { return 0; }
int XMapWindow(void) { return 0; }
int XMoveResizeWindow(void) { return 0; }
int XPutImage(void) { return 0; }
int XPutPixel(void) { return 0; }
int XQueryBestCursor(void) { return 0; }
int XQueryExtension(void) { return 0; }
int XQueryPointer(void) { return 0; }
int XQueryTree(void) { return 0; }
int XRefreshKeyboardMapping(void) { return 0; }
int XReparentWindow(void) { return 0; }
int XResizeWindow(void) { return 0; }
int XRestackWindows(void) { return 0; }
int XSaveContext(void) { return 0; }
int XSelectInput(void) { return 0; }
int XSendEvent(void) { return 0; }
void XSetClassHint(void) {}
int XSetInputFocus(void) { return 0; }
int XSetSelectionOwner(void) { return 0; }
void XSetWMHints(void) {}
void XSetWMIconName(void) {}
void XSetWMName(void) {}
void XSetWMNormalHints(void) {}
int XStringListToTextProperty(void) { return 0; }
void *XSynchronize(void) { return NULL; }
int XTranslateCoordinates(void) { return 0; }
int XUngrabPointer(void) { return 0; }
int XUngrabServer(void) { return 0; }
int XUnmapWindow(void) { return 0; }
int XWarpPointer(void) { return 0; }
unsigned long XkbKeycodeToKeysym(void) { return 0; }
int XrmUniqueQuark(void) { return 1; }
int Xutf8TextListToTextProperty(void) { return 0; }
int XShmQueryVersion(void) { return 0; }
int XShmGetEventBase(void) { return 0; }
int XShmAttach(void) { return 0; }
int XShmDetach(void) { return 0; }
void *XShmCreateImage(void) { return NULL; }
int XShmPutImage(void) { return 0; }
void *XcursorImageCreate(void) { return NULL; }
void XcursorImageDestroy(void) {}
unsigned long XcursorImageLoadCursor(void) { return 0; }
int XineramaIsActive(void) { return 0; }
void *XineramaQueryScreens(void) { return NULL; }
void *XRRGetScreenResources(void) { return NULL; }
void *XRRGetScreenResourcesCurrent(void) { return NULL; }
void XRRFreeScreenResources(void) {}
void *XRRGetOutputInfo(void) { return NULL; }
void XRRFreeOutputInfo(void) {}
void *XRRGetCrtcInfo(void) { return NULL; }
void XRRFreeCrtcInfo(void) {}
unsigned long XRRGetOutputPrimary(void) { return 0; }
int XIQueryVersion(void) { return 0; }
void *XIQueryDevice(void) { return NULL; }
void XIFreeDeviceInfo(void) {}
int XIGetClientPointer(void) { return 0; }
int XIGrabDevice(void) { return 0; }
int XIUngrabDevice(void) { return 0; }
XEOF

# 2. Rebuild Polymorph.vst3 with libX11_shim.so included & intercepted on dlopen("libX11*")
rm -rf ~/se_work && linux-vst3-to-android /storage/emulated/0/Download/Polymorph-1.0.4-linux-aarch64/Polymorph-1.0.4-linux-aarch64/Polymorph.vst3 ~/se_out
mkdir -p ~/se_work/Contents/aarch64-android
cp -r ~/se_out/Polymorph.vst3/Contents/Resources ~/se_work/Contents/
cp -r ~/se_out/Polymorph.vst3/Contents/aarch64-linux/* ~/se_work/Contents/aarch64-android/
rm -rf ~/se_out

BIN_DIR="$HOME/se_work/Contents/aarch64-android"
clang -shared -fPIC -O2 -Wl,-soname,libX11_shim.so "$HOME/x11_shim.c" -o "$BIN_DIR/libX11_shim.so"

[ -f "$BIN_DIR/libexpat.so.1" ] && mv "$BIN_DIR/libexpat.so.1" "$BIN_DIR/libexpat.so"
[ -f "$BIN_DIR/libbz2.so.1.0" ] && mv "$BIN_DIR/libbz2.so.1.0" "$BIN_DIR/libbz2.so"

python3 - "$BIN_DIR" << 'PYEOF'
import sys, os, glob, struct, subprocess
for path in glob.glob(os.path.join(sys.argv[1], "*.so*")):
    base = os.path.basename(path)
    d = bytearray(open(path, "rb").read())
    off0, sz, num = struct.unpack_from("<QHH", d, 0x20)[0], *struct.unpack_from("<HH", d, 0x36)
    for i in range(num):
        o = off0 + i * sz
        if struct.unpack_from("<I", d, o)[0] == 2:
            po, _, _, pf = struct.unpack_from("<QQQQ", d, o + 8)
            for do in range(po, po + pf, 16):
                t, _ = struct.unpack_from("<QQ", d, do)
                if t == 0: break
                if t in (0x6ffffff0, 0x6ffffffe, 0x6fffffff): struct.pack_into("<QQ", d, do, 21, 0)
    open(path, "wb").write(d)
    for old, new in [("libz.so.1","libz.so"),("libexpat.so.1","libexpat.so"),("libbz2.so.1.0","libbz2.so")]:
        subprocess.run(["patchelf", "--replace-needed", old, new, path], stderr=subprocess.DEVNULL)
    subprocess.run(["patchelf", "--remove-rpath", path], stderr=subprocess.DEVNULL)
    subprocess.run(["patchelf", "--set-soname", base, path], stderr=subprocess.DEVNULL)
PYEOF

rm -f "$BIN_DIR/libz.so.1"
mv "$BIN_DIR/Polymorph.so" "$BIN_DIR/Polymorph.bin.so"
patchelf --set-soname "Polymorph.bin.so" "$BIN_DIR/Polymorph.bin.so"

python3 - "$BIN_DIR" "$HOME/se_bundle.c" << 'PYEOF'
import sys, os
bin_dir, out_c = sys.argv[1], sys.argv[2]
deps = [
    "libiconv.so", "libglibc_shim.so", "libX11_shim.so", "libexpat.so", "libbz2.so",
    "libbrotlicommon.so", "libbrotlidec.so", "libpng16.so", "libfreetype.so",
    "libfontconfig.so", "libandroid-shmem.so", "libandroid-sysv-semaphore.so",
    "libasound.so", "Polymorph.bin.so",
]
with open(out_c, "w") as f:
    f.write("""#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <stdbool.h>
#include <stdlib.h>
#include <unistd.h>
#include <signal.h>
#include <ucontext.h>
#include <sys/stat.h>

static char x11_shim_path[600] = {0};

// Intercept dlopen("libX11*", "libXext*", "libXcursor*", "libXi*", "libXinerama*", "libXrandr*")
void *dlopen(const char *filename, int flags) {
    static void *(*real_dlopen)(const char *, int) = NULL;
    if (!real_dlopen) real_dlopen = dlsym(RTLD_NEXT, "dlopen");
    if (filename && x11_shim_path[0]) {
        const char *base = strrchr(filename, '/');
        base = base ? base + 1 : filename;
        if (strncmp(base, "libX11", 6) == 0 ||
            strncmp(base, "libXext", 7) == 0 ||
            strncmp(base, "libXcursor", 10) == 0 ||
            strncmp(base, "libXi", 5) == 0 ||
            strncmp(base, "libXinerama", 11) == 0 ||
            strncmp(base, "libXrandr", 9) == 0) {
            return real_dlopen(x11_shim_path, flags);
        }
    }
    return real_dlopen(filename, flags);
}

static void segv_handler(int sig, siginfo_t *info, void *ucontext) {
    FILE *log = fopen("/storage/emulated/0/Download/polymorph_crash.log", "w");
    if (log) {
        fprintf(log, "CRASH SIGNAL: %d at addr=%p\\n", sig, info ? info->si_addr : NULL);
        ucontext_t *uc = (ucontext_t *)ucontext;
        void *pc = (void *)uc->uc_mcontext.pc;
        void *lr = (void *)uc->uc_mcontext.regs[30];
        Dl_info d_pc = {0}, d_lr = {0};
        dladdr(pc, &d_pc);
        dladdr(lr, &d_lr);
        fprintf(log, "PC=%p (%s + 0x%zx in %s)\\n", pc, d_pc.dli_sname ? d_pc.dli_sname : "?",
                d_pc.dli_saddr ? (size_t)pc - (size_t)d_pc.dli_saddr : 0,
                d_pc.dli_fname ? d_pc.dli_fname : "?");
        fprintf(log, "LR=%p (%s + 0x%zx in %s)\\n", lr, d_lr.dli_sname ? d_lr.dli_sname : "?",
                d_lr.dli_saddr ? (size_t)lr - (size_t)d_lr.dli_saddr : 0,
                d_lr.dli_fname ? d_lr.dli_fname : "?");
        fflush(log);
        fclose(log);
    }
    _exit(128 + sig);
}

typedef struct { const char *name; const unsigned char *data; size_t len; } EmbeddedLib;
""")
    for idx, name in enumerate(deps):
        data = open(os.path.join(bin_dir, name), "rb").read()
        f.write(f"static const unsigned char lib_data_{idx}[] = {{\n")
        for i in range(0, len(data), 24):
            f.write(",".join(str(b) for b in data[i:i+24]) + ",\n")
        f.write("};\n")
    f.write("static const EmbeddedLib embedded_libs[] = {\n")
    for idx, name in enumerate(deps):
        f.write(f'    {{"{name}", lib_data_{idx}, {os.path.getsize(os.path.join(bin_dir, name))}}},\n')
    f.write("    {NULL, NULL, 0}\n};\n\n")
    f.write("""
static void *real_handle = NULL;
static void *(*real_factory)(void) = NULL;
static bool (*real_entry)(void *) = NULL;
static bool (*real_exit)(void) = NULL;

__attribute__((constructor))
static void load_all_deps(void) {
    if (real_handle) return;
    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_sigaction = segv_handler;
    sa.sa_flags = SA_SIGINFO | SA_RESETHAND;
    sigaction(SIGSEGV, &sa, NULL);
    sigaction(SIGABRT, &sa, NULL);
    sigaction(SIGBUS, &sa, NULL);

    Dl_info info;
    if (!dladdr((void *)load_all_deps, &info) || !info.dli_fname) return;
    char dir[512], path[600];
    strncpy(dir, info.dli_fname, sizeof(dir) - 1);
    dir[sizeof(dir) - 1] = '\\0';
    char *slash = strrchr(dir, '/');
    if (slash) *slash = '\\0';
    snprintf(x11_shim_path, sizeof(x11_shim_path), "%s/libX11_shim.so", dir);

    for (int i = 0; embedded_libs[i].name; i++) {
        snprintf(path, sizeof(path), "%s/%s", dir, embedded_libs[i].name);
        struct stat st;
        if (stat(path, &st) != 0 || (size_t)st.st_size != embedded_libs[i].len) {
            FILE *out = fopen(path, "wb");
            if (out) { fwrite(embedded_libs[i].data, 1, embedded_libs[i].len, out); fclose(out); }
        }
        chmod(path, 0755);
        void *h = dlopen(path, RTLD_NOW | RTLD_GLOBAL);
        if (strcmp(embedded_libs[i].name, "Polymorph.bin.so") == 0) real_handle = h;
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

rm -f "$BIN_DIR"/*.so
clang -shared -fPIC -O1 -Wl,-soname,Polymorph.so "$HOME/se_bundle.c" -o "$BIN_DIR/Polymorph.so" -ldl
rm -rf /storage/emulated/0/VST/Polymorph.vst3 && cp -r ~/se_work /storage/emulated/0/VST/Polymorph.vst3 && rm -rf ~/se_work "$HOME/se_bundle.c" "$HOME/x11_shim.c"
echo "Done! Tap Rescan + ПОЛИМОРФ in Honeydew!"
