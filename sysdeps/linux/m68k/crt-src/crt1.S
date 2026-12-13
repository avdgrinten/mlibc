#include "mlibc-asm/helpers.h"

.section .text

.type main, %function
.type __mlibc_entry, %function

PROC_START(_start)
	.cfi_undefined 24 /* return address */
	suba.l %fp, %fp
	move.l %sp, %d0
	move.l #main, -(%sp)
	move.l %d0, -(%sp)
	jsr __mlibc_entry
PROC_END(_start)

GNU_STACK_NOTE()
