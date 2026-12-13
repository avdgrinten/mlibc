#include "mlibc-asm/helpers.h"

.section .text
.global __mlibc_syscall_begin
.global __mlibc_syscall_end
PROC_START(__mlibc_do_asm_cp_syscall)
	movem.l %d2-%d5, -(%sp)
	.cfi_def_cfa_offset 20
	.cfi_rel_offset 2, 0 /* %d2 */
	.cfi_rel_offset 3, 4 /* %d3 */
	.cfi_rel_offset 4, 8 /* %d4 */
	.cfi_rel_offset 5, 12 /* %d5 */
	jbsr __m68k_read_tp@PLTPC
	/* cancelBits is at TP - 0x702C; LSB at -0x7029 */
	move.b -0x7029(%a0), %d0
__mlibc_syscall_begin:
	/* tcbCancelEnableBit && tcbCancelTriggerBit */
	andi.b #0x5, %d0
	cmpi.b #0x5, %d0
	beq LABEL(cancel)
	movem.l 20(%sp), %d0-%d5/%a0
	trap #0
__mlibc_syscall_end:
	.cfi_remember_state
	movem.l (%sp)+, %d2-%d5
	.cfi_def_cfa_offset 4
	.cfi_restore 2
	.cfi_restore 3
	.cfi_restore 4
	.cfi_restore 5
	rts

LABEL(cancel):
	.cfi_restore_state
	movem.l (%sp)+, %d2-%d5
	.cfi_def_cfa_offset 4
	.cfi_restore 2
	.cfi_restore 3
	.cfi_restore 4
	.cfi_restore 5
	jbsr __mlibc_do_cancel@PLTPC
	illegal
PROC_END(__mlibc_do_asm_cp_syscall)

GNU_STACK_NOTE()
