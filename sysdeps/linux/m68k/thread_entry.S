#include "mlibc-asm/helpers.h"

.section .text
/* int (int flags, void *stack, void *pid_out, void *child_tid, void *tcb); */

PROC_START(__mlibc_spawn_thread)
	movem.l %d2-%d5, -(%sp)
	.cfi_def_cfa_offset 20
	.cfi_rel_offset 2, 0 /* %d2 */
	.cfi_rel_offset 3, 4 /* %d3 */
	.cfi_rel_offset 4, 8 /* %d4 */
	.cfi_rel_offset 5, 12 /* %d5 */

	move.l #120, %d0
	movem.l 20(%sp), %d1-%d5
	trap #0

	tst.l %d0
	beq 1f

	.cfi_remember_state
	movem.l (%sp)+, %d2-%d5
	.cfi_def_cfa_offset 4
	.cfi_restore 2
	.cfi_restore 3
	.cfi_restore 4
	.cfi_restore 5
	rts

1:
	/* Child: we are on the new thread's stack, there is no caller to unwind to. */
	.cfi_restore_state
	.cfi_undefined 24 /* return address */
	jbsr __mlibc_enter_thread@PLTPC
	illegal
PROC_END(__mlibc_spawn_thread)

GNU_STACK_NOTE()
