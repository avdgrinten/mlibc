#include "mlibc-asm/helpers.h"

#define FLAGS 4
#define STACK FLAGS+4
#define PTID STACK+4
#define CTID PTID+4
#define TLS CTID+4

.section .text

PROC_START(__mlibc_spawn_thread)
	push %ebx
	.cfi_def_cfa_offset 8
	.cfi_rel_offset ebx, 0
	push %esi
	.cfi_def_cfa_offset 12
	.cfi_rel_offset esi, 0
	push %edi
	.cfi_def_cfa_offset 16
	.cfi_rel_offset edi, 0

	xor %eax, %eax
	mov 12+FLAGS(%esp), %ebx
	mov 12+STACK(%esp), %ecx
	mov 12+PTID(%esp), %edx
	/* On x86-32 tls and child_tid have to be reversed */
	mov 12+TLS(%esp), %esi
	mov 12+CTID(%esp), %edi
	mov $120, %al

	int $0x80

	test %eax, %eax
	jnz LABEL(parent_exit)

	/* Child: we are on the new thread's stack, there is no caller to unwind to. */
	.cfi_remember_state
	.cfi_undefined %eip
	xor %ebp, %ebp
	.cfi_undefined %ebp

	call 1f
1:
	pop %ebx
	addl $_GLOBAL_OFFSET_TABLE_+[.-1b], %ebx

	call __mlibc_enter_thread@plt
	hlt

LABEL(parent_exit):
	.cfi_restore_state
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
PROC_END(__mlibc_spawn_thread)

GNU_STACK_NOTE()
