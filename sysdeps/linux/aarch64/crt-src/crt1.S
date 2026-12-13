#include "mlibc-asm/helpers.h"

.section .text
PROC_START(_start)
	.cfi_undefined x30
	mov x0, sp
	adrp x1, main
	add x1, x1, :lo12:main
	bl __mlibc_entry
PROC_END(_start)

GNU_STACK_NOTE()
