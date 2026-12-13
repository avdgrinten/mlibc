#include "mlibc-asm/helpers.h"
#include "syscallnos.h"

.section .text

PROC_START(__mlibc_spawn_thread)
	xor %eax, %eax
	/* The rest of the args are already in the right registers,
	* only need to fixup rcx to r10
	*/
	mov %rcx, %r10
	mov $__NR_clone, %rax
	syscall
	test %eax, %eax
	jnz 1f

	/* Child: we are on the new thread's stack, there is no caller to unwind to. */
	.cfi_remember_state
	.cfi_undefined rip
	xor %ebp, %ebp
	.cfi_undefined rbp
	pop %rdi
	pop %rsi
	call __mlibc_enter_thread
	hlt

	.cfi_restore_state
1:
	ret
PROC_END(__mlibc_spawn_thread)

GNU_STACK_NOTE()

