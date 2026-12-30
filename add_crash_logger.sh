#!/data/data/com.termux/files/usr/bin/bash
set -e

python3 - "$HOME/make_self_extracting_vst3.sh" << 'PYEOF'
s = open(sys.argv[1]).read() if False else open("/data/data/com.termux/files/home/make_self_extracting_vst3.sh").read()

crash_code = """#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <stdbool.h>
#include <stdlib.h>
#include <signal.h>
#include <ucontext.h>
#include <sys/stat.h>

static void segv_handler(int sig, siginfo_t *info, void *ucontext) {
    FILE *f = fopen("/storage/emulated/0/Download/polymorph_crash.log", "w");
    if (f) {
        fprintf(f, "CRASH SIGNAL: %d at addr=%p\\n", sig, info ? info->si_addr : NULL);
        ucontext_t *uc = (ucontext_t *)ucontext;
        void *pc = (void *)uc->uc_mcontext.pc;
        void *lr = (void *)uc->uc_mcontext.regs[30];
        Dl_info d_pc = {0}, d_lr = {0};
        dladdr(pc, &d_pc);
        dladdr(lr, &d_lr);
        fprintf(f, "PC=%p (%s + 0x%zx in %s)\\n", pc, d_pc.dli_sname ? d_pc.dli_sname : "?",
                d_pc.dli_saddr ? (size_t)pc - (size_t)d_pc.dli_saddr : 0,
                d_pc.dli_fname ? d_pc.dli_fname : "?");
        fprintf(f, "LR=%p (%s + 0x%zx in %s)\\n", lr, d_lr.dli_sname ? d_lr.dli_sname : "?",
                d_lr.dli_saddr ? (size_t)lr - (size_t)d_lr.dli_saddr : 0,
                d_lr.dli_fname ? d_lr.dli_fname : "?");
        fflush(f);
        fclose(f);
    }
    _exit(128 + sig);
}
"""

s = s.replace("""#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <stdbool.h>
#include <sys/stat.h>""", crash_code)

s = s.replace("if (real_handle) return;", """if (real_handle) return;
    struct sigaction sa;
    memset(&sa, 0, sizeof(sa));
    sa.sa_sigaction = segv_handler;
    sa.sa_flags = SA_SIGINFO | SA_RESETHAND;
    sigaction(SIGSEGV, &sa, NULL);
    sigaction(SIGABRT, &sa, NULL);
    sigaction(SIGBUS, &sa, NULL);""")

open("/data/data/com.termux/files/home/make_self_extracting_vst3.sh", "w").write(s)
