#include "mlibc-asm/helpers.h"
#include "syscallnos.h"

.section .text

// The kernel computes the signal frame from the user stack pointer, assuming that
// only the return address (pretcode) has been popped, so nothing else may be popped here.
// Note that current m68k kernels ignore sa_restorer and always return through an
// on-stack trampoline; these are kept so that the restorer is correct if it is used.

PROC_START_NOCFI(__mlibc_signal_restore)
	moveq #__NR_sigreturn, %d0
	trap #0
	illegal
PROC_END_NOCFI(__mlibc_signal_restore)

PROC_START_NOCFI(__mlibc_signal_restore_rt)
	move.l #__NR_rt_sigreturn, %d0
	trap #0
	illegal
PROC_END_NOCFI(__mlibc_signal_restore_rt)

GNU_STACK_NOTE()
