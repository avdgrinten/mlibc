#include <mlibc-asm/helpers.h>

.global __mlibcTlsdescStatic
.hidden __mlibcTlsdescStatic
.type __mlibcTlsdescStatic, @function
__mlibcTlsdescStatic:
	ld.d $a0, $a0, 8
	ret

.global __mlibcTlsdescDynamic
.hidden __mlibcTlsdescDynamic
.type __mlibcTlsdescDynamic, @function
__mlibcTlsdescDynamic:
	addi.d $sp, $sp, -16
	st.d $t0, $sp, 0
	st.d $t1, $sp, 8

	ld.d $t0, $a0, 8 // TlsdescData *
	ld.d $t1, $t0, 8 // addend
	ld.d $a0, $t0, 0 // tlsIndex

	slli.d $a0, $a0, 3 // tlsIndex * 8

	ld.d $t0, $tp, -112 // tp->dtvPointers. See asserts in tcb.hpp.
	add.d $a0, $a0, $t0 // &dtvPointers[tlsIndex]
	ld.d $a0, $a0, 0 // dtvPointers[tlsIndex]

	add.d $a0, $a0, $t1 // dtvPointers[tlsIndex] + addend
	sub.d $a0, $a0, $tp // result - tp

	ld.d $t0, $sp, 0
	ld.d $t1, $sp, 8
	addi.d $sp, $sp, 16
	ret

GNU_STACK_NOTE()
