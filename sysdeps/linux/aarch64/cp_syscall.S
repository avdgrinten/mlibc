#include "mlibc-asm/helpers.h"

.section .text
.global __mlibc_syscall_begin
.global __mlibc_syscall_end
PROC_START(__mlibc_do_asm_cp_syscall)
	mov x8, x0
	mov x0, x1
	mov x1, x2
	mov x2, x3
	mov x3, x4
	mov x4, x5
	mov x5, x6

	mrs x7, tpidr_el0
	ldr w7, [x7, #-72] // Tcb::cancelBits. See asserts in tcb.hpp.
__mlibc_syscall_begin:
	// tcbCancelEnableBit && tcbCancelTriggerBit
	mov x9, #((1 << 0) | (1 << 2))
	and x7, x7, x9
	cmp x7, x9
	b.eq LABEL(cancel)
	svc 0
__mlibc_syscall_end:
	ret

LABEL(cancel):
	// Tail call, so that x30 still holds our caller's return address
	// and unwinding out of __mlibc_do_cancel works.
	b __mlibc_do_cancel
	brk #0
PROC_END(__mlibc_do_asm_cp_syscall)

GNU_STACK_NOTE()
