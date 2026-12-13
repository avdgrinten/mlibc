#include "mlibc-asm/helpers.h"

.weak __global_pointer$
.hidden __global_pointer$

.section .text
PROC_START(_start)
	.cfi_undefined ra
	# Load gp.
.option push
.option norelax
	lla gp, __global_pointer$
.option pop

	mv a0, sp
	la a1, main
	call __mlibc_entry@plt
	unimp
PROC_END(_start)

# Load gp from .preinit_array since it may be used by the executable's .init_array.
# We still load it in _start to account for static binaries. This matches glibc's behavior.
load_gp:
.option push
.option norelax
	lla gp, __global_pointer$
.option pop
	ret

.section .preinit_array,"aw"
	.balign 8
	.dword load_gp

GNU_STACK_NOTE()
