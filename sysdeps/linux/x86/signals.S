#include "mlibc-asm/dwarf-helpers.h"
#include "mlibc-asm/helpers.h"
#include "context-offsets.h"
#include "syscallnos.h"

// Describe the interrupted context, whose general purpose registers are
// stored in a struct sigcontext/mcontext_t at %esp + base.
.macro cfi_sigcontext base
	cfi_set_cfa_to_ptr_with_offset DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_ESP)
	cfi_set_prev_reg_value DWARF_REG_EAX, DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_EAX)
	cfi_set_prev_reg_value DWARF_REG_ECX, DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_ECX)
	cfi_set_prev_reg_value DWARF_REG_EDX, DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_EDX)
	cfi_set_prev_reg_value DWARF_REG_EBX, DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_EBX)
	cfi_set_prev_reg_value DWARF_REG_EBP, DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_EBP)
	cfi_set_prev_reg_value DWARF_REG_ESI, DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_ESI)
	cfi_set_prev_reg_value DWARF_REG_EDI, DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_EDI)
	cfi_set_prev_reg_value DWARF_REG_RETURN_ADDRESS, DWARF_REG_ESP, (\base + MCONTEXT_OFFSET_EIP)
.endm

.section .text

// Unwinders look up the FDE of a caller at (return address - 1), so each
// restorer is preceded by a nop that is covered by its signal frame FDE.
// The instruction sequences must not change, as some unwinders also
// pattern-match them to detect signal frames.

.cfi_startproc
.cfi_signal_frame
	cfi_sigcontext SIGFRAME_SIGCONTEXT_OFFSET
	nop

PROC_START_NOCFI(__mlibc_signal_restore)
	popl %eax
	cfi_sigcontext (SIGFRAME_SIGCONTEXT_OFFSET - 4)
	mov $__NR_sigreturn, %eax
	int $0x80
	ud2
PROC_END(__mlibc_signal_restore)

.cfi_startproc
.cfi_signal_frame
	cfi_sigcontext (RT_SIGFRAME_UCONTEXT_OFFSET + UCONTEXT_MCONTEXT_OFFSET)
	nop

PROC_START_NOCFI(__mlibc_signal_restore_rt)
	mov $__NR_rt_sigreturn, %eax
	int $0x80
	ud2
PROC_END(__mlibc_signal_restore_rt)

GNU_STACK_NOTE()
