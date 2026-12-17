#include <errno.h>
#include <limits.h>
#include <linux/futex.h>
#include <mlibc/all-sysdeps.hpp>
#include <mlibc/wrappers.h>

int mlibc_futex(int *uaddr, int futex_op, int val, const struct timespec *timeout) {
	// The futex sysdeps do not distinguish between private and shared futexes.
	switch (futex_op & ~FUTEX_PRIVATE_FLAG) {
		case FUTEX_WAIT:
			if (int e = mlibc::sysdep<FutexWait>(uaddr, val, timeout); e) {
				errno = e;
				return -1;
			}
			return 0;
		case FUTEX_WAKE:
			if (val <= 0)
				return 0;
			// Waking more waiters than requested is fine since waiters must tolerate spurious wakeups.
			if (int e = mlibc::sysdep<FutexWake>(uaddr, val > 1); e) {
				errno = e;
				return -1;
			}
			return 0;
		default:
			errno = ENOSYS;
			return -1;
	}
}
