#include "mlibc-asm/helpers.h"

.section .text
PROC_START(_start)
	.cfi_undefined rip
	mov %rsp, %rdi
	lea main(%rip), %rsi
	call __mlibc_entry
PROC_END(_start)

GNU_STACK_NOTE()
