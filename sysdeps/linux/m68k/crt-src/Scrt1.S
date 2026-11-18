#include "mlibc-asm/helpers.h"

.section .text

.type main, %function
.type __mlibc_entry, %function

PROC_START(_start)
	.cfi_undefined 24 /* return address */
	suba.l %fp, %fp
	move.l %sp, %d0
	lea _GLOBAL_OFFSET_TABLE_@GOTPC (%pc), %a5
	move.l main@GOT(%a5), -(%sp)
	move.l %d0, -(%sp)
	jbsr __mlibc_entry@PLTPC
PROC_END(_start)

GNU_STACK_NOTE()
