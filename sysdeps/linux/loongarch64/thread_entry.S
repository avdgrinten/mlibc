#include "mlibc-asm/helpers.h"

.section .text

PROC_START(__mlibc_spawn_thread)
	// __mlibc_spawn_thread(flags, stack, pid_out, child_tid, tls)
	//                         a0,     a1,     a2,        a3,  a4
	//           syscall(NR_clone, flags, stack, ptid, ctid, tls)
	//                         a7,    a0,    a1,   a2,  a3,   a4

	addi.d $a7, $zero, 220 // NR_clone
	syscall 0
	bnez $a0, LABEL(parent)

	// Child: we are on the new thread's stack, there is no caller to unwind to.
	.cfi_remember_state
	.cfi_undefined 1 // $ra
	.cfi_undefined 22 // $fp
	ld.d $a0, $sp, 0
	ld.d $a1, $sp, 8
	addi.d $sp, $sp, 8
	bstrins.d $sp, $sp, 3, 0
	// Not a tail call: $ra still holds the parent's return address.
	bl __mlibc_enter_thread
	break 0

LABEL(parent):
	.cfi_restore_state
	ret
PROC_END(__mlibc_spawn_thread)

GNU_STACK_NOTE()
