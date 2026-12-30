#!/data/data/com.termux/files/usr/bin/bash

SO_PATH="/data/data/com.termux/files/home/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so"
SHIM_DIR="/data/data/com.termux/files/home/glibc_shim"

cat << 'CEOF' >> "$SHIM_DIR/glibc_shim.c"

// 6. Remaining GLIBC internal conversion, ctype, locale, and SysV IPC symbols
#include <ctype.h>
#include <wctype.h>
#include <locale.h>
#include <langinfo.h>
#include <sys/ipc.h>
#include <sys/shm.h>
#include <iconv.h>

unsigned long int __strtoul_internal(const char *nptr, char **endptr, int base, int group) {
    return strtoul(nptr, endptr, base);
}
long int __strtol_internal(const char *nptr, char **endptr, int base, int group) {
    return strtol(nptr, endptr, base);
}
double __strtod_internal(const char *nptr, char **endptr, int group) {
    return strtod(nptr, endptr);
}
float __strtof_internal(const char *nptr, char **endptr, int group) {
    return strtof(nptr, endptr);
}

// Locale & ctype table shims for Bionic
static unsigned short ctype_b_table[384];
static int ctype_tolower_table[384];
static int ctype_toupper_table[384];
static int ctype_init_done = 0;

static void init_ctype_tables(void) {
    if (ctype_init_done) return;
    for (int i = -128; i < 256; i++) {
        int idx = i + 128;
        ctype_tolower_table[idx] = (i >= 'A' && i <= 'Z') ? (i + 32) : i;
        ctype_toupper_table[idx] = (i >= 'a' && i <= 'z') ? (i - 32) : i;
        unsigned short flags = 0;
        if (i >= 0) {
            if (isupper(i)) flags |= 0x0100;
            if (islower(i)) flags |= 0x0200;
            if (isalpha(i)) flags |= 0x0400;
            if (isdigit(i)) flags |= 0x0800;
            if (isxdigit(i)) flags |= 0x1000;
            if (isspace(i)) flags |= 0x2000;
            if (isprint(i)) flags |= 0x4000;
            if (isgraph(i)) flags |= 0x8000;
            if (isblank(i)) flags |= 0x0001;
            if (iscntrl(i)) flags |= 0x0002;
            if (ispunct(i)) flags |= 0x0004;
            if (isalnum(i)) flags |= 0x0008;
        }
        ctype_b_table[idx] = flags;
    }
    ctype_init_done = 1;
}

const unsigned short **__ctype_b_loc(void) {
    init_ctype_tables();
    static const unsigned short *ptr;
    ptr = &ctype_b_table[128];
    return &ptr;
}
const int **__ctype_tolower_loc(void) {
    init_ctype_tables();
    static const int *ptr;
    ptr = &ctype_tolower_table[128];
    return &ptr;
}
const int **__ctype_toupper_loc(void) {
    init_ctype_tables();
    static const int *ptr;
    ptr = &ctype_toupper_table[128];
    return &ptr;
}
size_t __ctype_get_mb_cur_max(void) { return 4; }

// GLIBC internal *_l locale wrappers
locale_t __newlocale(int mask, const char *locale, locale_t base) { return newlocale(mask, locale, base); }
locale_t __duplocale(locale_t locobj) { return duplocale(locobj); }
void __freelocale(locale_t locobj) { freelocale(locobj); }
locale_t __uselocale(locale_t newloc) { return uselocale(newloc); }
char *__nl_langinfo_l(nl_item item, locale_t locale) { return nl_langinfo_l(item, locale); }
int __strcoll_l(const char *s1, const char *s2, locale_t l) { return strcoll_l(s1, s2, l); }
size_t __strxfrm_l(char *dest, const char *src, size_t n, locale_t l) { return strxfrm_l(dest, src, n, l); }
double __strtod_l(const char *nptr, char **endptr, locale_t l) { return strtod_l(nptr, endptr, l); }
float __strtof_l(const char *nptr, char **endptr, locale_t l) { return strtof_l(nptr, endptr, l); }
size_t __strftime_l(char *s, size_t max, const char *fmt, const struct tm *tm, locale_t l) { return strftime_l(s, max, fmt, tm, l); }
int __wcscoll_l(const wchar_t *s1, const wchar_t *s2, locale_t l) { return wcscoll_l(s1, s2, l); }
size_t __wcsxfrm_l(wchar_t *dest, const wchar_t *src, size_t n, locale_t l) { return wcsxfrm_l(dest, src, n, l); }
size_t __wcsftime_l(wchar_t *wcs, size_t maxsize, const wchar_t *format, const struct tm *timeptr, locale_t l) { return wcsftime_l(wcs, maxsize, format, timeptr, l); }
int __iswctype_l(wint_t wc, wctype_t desc, locale_t l) { return iswctype_l(wc, desc, l); }
wctype_t __wctype_l(const char *property, locale_t l) { return wctype_l(property, l); }
wint_t __towlower_l(wint_t wc, locale_t l) { return towlower_l(wc, l); }
wint_t __towupper_l(wint_t wc, locale_t l) { return towupper_l(wc, l); }

// Gettext & SysV Shared Memory stubs (missing in Android Bionic)
char *gettext(const char *msgid) { return (char *)msgid; }
char *dgettext(const char *domainname, const char *msgid) { return (char *)msgid; }
char *bind_textdomain_codeset(const char *domainname, const char *codeset) { return (char *)codeset; }
int shmget(key_t key, size_t size, int shmflg) { errno = ENOSYS; return -1; }
void *shmat(int shmid, const void *shmaddr, int shmflg) { errno = ENOSYS; return (void *)-1; }
int shmdt(const void *shmaddr) { errno = ENOSYS; return -1; }
int shmctl(int shmid, int cmd, struct shmid_ds *buf) { errno = ENOSYS; return -1; }
CEOF

echo "=== Recompiling libglibc_shim.so ==="
clang -shared -fPIC "$SHIM_DIR/glibc_shim.c" -o "$SHIM_DIR/libglibc_shim.so" -ldl -llog -lm -liconv

echo "=== Testing dlopen() & VST3 GetPluginFactory ==="
python3 -c '
import ctypes
try:
    lib = ctypes.CDLL("/data/data/com.termux/files/home/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so")
    print("SUCCESS: Android linker loaded Polymorph.so cleanly!")
    factory = lib.GetPluginFactory
    print("SUCCESS: VST3 GetPluginFactory entrypoint verified:", factory)
except Exception as e:
    print("LINKER ERROR:", e)
'
