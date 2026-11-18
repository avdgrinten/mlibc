#include "mlibc-asm/helpers.h"

.section .text
.global __mlibc_syscall_begin
.global __mlibc_syscall_end
PROC_START(__mlibc_do_asm_cp_syscall)
	push %ebx
	.cfi_def_cfa_offset 8
	.cfi_rel_offset ebx, 0
	push %esi
	.cfi_def_cfa_offset 12
	.cfi_rel_offset esi, 0
	push %edi
	.cfi_def_cfa_offset 16
	.cfi_rel_offset edi, 0
	push %ebp
	.cfi_def_cfa_offset 20
	.cfi_rel_offset ebp, 0
	mov 24(%esp), %ebx
	mov 28(%esp), %ecx
	mov 32(%esp), %edx
	mov 36(%esp), %esi
	mov 40(%esp), %edi
	mov 44(%esp), %ebp
	mov %gs:0x18, %al
__mlibc_syscall_begin:
	/* tcbCancelEnableBit && tcbCancelTriggerBit */
	and $((1 << 0) | (1 << 2)), %al
	cmp $((1 << 0) | (1 << 2)), %al
	je LABEL(cancel)
	mov 20(%esp), %eax
	int $0x80
__mlibc_syscall_end:
	.cfi_remember_state
	pop %ebp
	.cfi_def_cfa_offset 16
	.cfi_restore ebp
	pop %edi
	.cfi_def_cfa_offset 12
	.cfi_restore edi
	pop %esi
	.cfi_def_cfa_offset 8
	.cfi_restore esi
	pop %ebx
	.cfi_def_cfa_offset 4
	.cfi_restore ebx
	ret

LABEL(cancel):
	.cfi_restore_state
	/* We never return, so leave the saved registers on the stack and use
	 * %ebp as the CFA register; this keeps the CFI valid after realigning. */
	mov %esp, %ebp
	.cfi_def_cfa_register ebp
	/* Restore the caller's %ebx (the GOT pointer) for the PLT call. */
	mov 12(%ebp), %ebx
	/* align the stack as required by SysV ABI. */
	and $-16, %esp
	call __mlibc_do_cancel@PLT
	hlt
PROC_END(__mlibc_do_asm_cp_syscall)

GNU_STACK_NOTE()
