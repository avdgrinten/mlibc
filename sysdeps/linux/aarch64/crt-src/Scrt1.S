#include "mlibc-asm/helpers.h"

.section .text
PROC_START(_start)
	.cfi_undefined x30
	mov x0, sp
	adr x1, main

	bl __mlibc_entry
	brk #0
PROC_END(_start)

GNU_STACK_NOTE()
