#include "mlibc-asm/helpers.h"

.section .text

.type main, %function
.type __mlibc_entry, %function

PROC_START(_start)
.cfi_undefined eip
	xor %ebp, %ebp
	mov %esp, %ecx

	/* Align the stack to 16-byte boundary per i386 psABI */
	/* Linux seems to be aligning the stack to 16 bytes, but the older ABI didn't require it. */
	and $-16, %esp

	lea -8(%esp), %esp
	push $main
	push %ecx
	call __mlibc_entry
	ud2
PROC_END(_start)

GNU_STACK_NOTE()
