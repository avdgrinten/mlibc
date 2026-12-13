#include "mlibc-asm/helpers.h"
#include "syscallnos.h"

.section .text

// Unwinders look up the caller's FDE at (return address - 1). This nop is not
// covered by any FDE, so that lookup fails instead of hitting whatever function
// precedes this file, and unwinders fall back to recognizing the instruction
// sequence below as a signal trampoline. Do not change that sequence.
	nop

PROC_START_NOCFI(__mlibc_signal_restore)
PROC_ALIAS(__mlibc_signal_restore, __mlibc_signal_restore_rt)
	mov x8, #__NR_rt_sigreturn
	svc 0
	brk #0
PROC_END_NOCFI(__mlibc_signal_restore)
PROC_END_NOCFI(__mlibc_signal_restore_rt)

GNU_STACK_NOTE()
