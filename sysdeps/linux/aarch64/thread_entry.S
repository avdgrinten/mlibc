#include "mlibc-asm/helpers.h"

.section .text

PROC_START(__mlibc_spawn_thread)
	// __mlibc_spawn_thread(flags, stack, pid_out, child_tid, tls)
	//                         x0,     x1,     x2,        x3,  x4
	//           syscall(NR_clone, flags, stack, ptid, tls, ctid)
	//                         x8,    x0,    x1,   x2,  x3,   x4

	// Swap x3 <-> x4
	mov x5, x4
	mov x4, x3
	mov x3, x5

	mov x8, 220 // NR_clone
	svc 0
	cbnz x0, LABEL(parent)

	// Child: we are on the new thread's stack, there is no caller to unwind to.
	.cfi_remember_state
	.cfi_undefined x30
	.cfi_undefined x29
	ldp x0, x1, [sp], #16

	bl __mlibc_enter_thread
	brk #0

LABEL(parent):
	.cfi_restore_state
	ret
PROC_END(__mlibc_spawn_thread)

GNU_STACK_NOTE()
