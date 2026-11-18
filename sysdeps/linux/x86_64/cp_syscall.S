#include "mlibc-asm/helpers.h"

.section .text
.global __mlibc_syscall_begin
.global __mlibc_syscall_end

PROC_START(__mlibc_do_asm_cp_syscall)
	mov %rdi, %rax
	mov %rsi, %rdi
	mov %rdx, %rsi
	mov %rcx, %rdx
	mov %r8, %r10
	mov %r9, %r8
	mov 8(%rsp), %r9
	mov %fs:0x30, %r11
__mlibc_syscall_begin:
	/* tcbCancelEnableBit && tcbCancelTriggerBit */
	and $((1 << 0) | (1 << 2)), %r11
	cmp $((1 << 0) | (1 << 2)), %r11
	je LABEL(cancel)
	syscall
__mlibc_syscall_end:
	ret

LABEL(cancel):
	/* Set up a frame pointer so that the CFI stays valid after realigning. */
	push %rbp
	.cfi_adjust_cfa_offset 8
	.cfi_rel_offset rbp, 0
	mov %rsp, %rbp
	.cfi_def_cfa_register rbp
	/* align the stack as required by SysV ABI. */
	and $-16, %rsp
	call __mlibc_do_cancel
	hlt
PROC_END(__mlibc_do_asm_cp_syscall)

GNU_STACK_NOTE()
