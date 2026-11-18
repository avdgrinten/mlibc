#include "mlibc-asm/helpers.h"

.extern __mlibc_entry

.section .text
PROC_START(_start)
	.cfi_undefined 1 // $ra
	move $a0, $sp
	la $a1, main
	b __mlibc_entry
	break 0
PROC_END(_start)

GNU_STACK_NOTE()
