#include <mlibc-asm/helpers.h>

.global __mlibcTlsdescStatic
.hidden __mlibcTlsdescStatic
.type __mlibcTlsdescStatic, @function
__mlibcTlsdescStatic:
	ld a0, 8(a0)
	jr t0

.global __mlibcTlsdescDynamic
.hidden __mlibcTlsdescDynamic
.type __mlibcTlsdescDynamic, @function
__mlibcTlsdescDynamic:
	addi sp, sp, -16
	sd t1, 0(sp)
	sd t2, 8(sp)

	ld t1, 8(a0) // TlsdescData *
	ld t2, 8(t1) // addend
	ld a0, 0(t1) // tlsIndex

	slli a0, a0, 3 // tlsIndex * 8

	ld t1, -112(tp) // tp->dtvPointers
	add a0, a0, t1 // &dtvPointers[tlsIndex]
	ld a0, 0(a0) // dtvPointers[tlsIndex]

	add a0, a0, t2 // dtvPointers[tlsIndex] + addend
	sub a0, a0, tp // result - tp

	ld t1, 0(sp)
	ld t2, 8(sp)
	addi sp, sp, 16
	jr t0

GNU_STACK_NOTE()
