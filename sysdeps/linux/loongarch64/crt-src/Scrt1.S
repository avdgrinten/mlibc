#include "mlibc-asm/helpers.h"

.extern __mlibc_entry@plt

.section .text
PROC_START(_start)
	.cfi_undefined 1 // $ra
	move $a0, $sp
	la $a1, main
	bl %plt(__mlibc_entry)
	break 0
PROC_END(_start)

GNU_STACK_NOTE()
