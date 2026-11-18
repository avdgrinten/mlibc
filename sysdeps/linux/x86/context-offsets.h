#pragma once

// Offsets of the general purpose registers in mcontext_t (and in the
// identically laid out struct sigcontext), as used in signals.S.
#define MCONTEXT_OFFSET_EDI (4 * 4)
#define MCONTEXT_OFFSET_ESI (5 * 4)
#define MCONTEXT_OFFSET_EBP (6 * 4)
#define MCONTEXT_OFFSET_ESP (7 * 4)
#define MCONTEXT_OFFSET_EBX (8 * 4)
#define MCONTEXT_OFFSET_EDX (9 * 4)
#define MCONTEXT_OFFSET_ECX (10 * 4)
#define MCONTEXT_OFFSET_EAX (11 * 4)
#define MCONTEXT_OFFSET_EIP (14 * 4)

#define UCONTEXT_MCONTEXT_OFFSET 20

// Location of the saved context relative to %esp on entry to the restorer,
// i.e. after the signal handler's ret popped the kernel's pretcode slot.
// struct sigframe { pretcode; int sig; struct sigcontext sc; ... }
#define SIGFRAME_SIGCONTEXT_OFFSET 4
// struct rt_sigframe { pretcode; int sig; siginfo_t *pinfo; void *puc; siginfo_t info; ucontext_t uc; ... }
#define SIGINFO_SIZE 128
#define RT_SIGFRAME_UCONTEXT_OFFSET (12 + SIGINFO_SIZE)
