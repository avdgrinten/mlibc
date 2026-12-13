#include <abi-bits/signal.h>
#include <stddef.h>
#include "context-offsets.h"

// offsets into ucontext_t and struct sigcontext as used in signals.S
static_assert(sizeof(siginfo_t) == SIGINFO_SIZE);
static_assert(offsetof(ucontext_t, uc_mcontext) == UCONTEXT_MCONTEXT_OFFSET);
static_assert(offsetof(mcontext_t, gregs[REG_EDI]) == MCONTEXT_OFFSET_EDI);
static_assert(offsetof(mcontext_t, gregs[REG_ESI]) == MCONTEXT_OFFSET_ESI);
static_assert(offsetof(mcontext_t, gregs[REG_EBP]) == MCONTEXT_OFFSET_EBP);
static_assert(offsetof(mcontext_t, gregs[REG_ESP]) == MCONTEXT_OFFSET_ESP);
static_assert(offsetof(mcontext_t, gregs[REG_EBX]) == MCONTEXT_OFFSET_EBX);
static_assert(offsetof(mcontext_t, gregs[REG_EDX]) == MCONTEXT_OFFSET_EDX);
static_assert(offsetof(mcontext_t, gregs[REG_ECX]) == MCONTEXT_OFFSET_ECX);
static_assert(offsetof(mcontext_t, gregs[REG_EAX]) == MCONTEXT_OFFSET_EAX);
static_assert(offsetof(mcontext_t, gregs[REG_EIP]) == MCONTEXT_OFFSET_EIP);
static_assert(offsetof(struct sigcontext, edi) == MCONTEXT_OFFSET_EDI);
static_assert(offsetof(struct sigcontext, esi) == MCONTEXT_OFFSET_ESI);
static_assert(offsetof(struct sigcontext, ebp) == MCONTEXT_OFFSET_EBP);
static_assert(offsetof(struct sigcontext, esp) == MCONTEXT_OFFSET_ESP);
static_assert(offsetof(struct sigcontext, ebx) == MCONTEXT_OFFSET_EBX);
static_assert(offsetof(struct sigcontext, edx) == MCONTEXT_OFFSET_EDX);
static_assert(offsetof(struct sigcontext, ecx) == MCONTEXT_OFFSET_ECX);
static_assert(offsetof(struct sigcontext, eax) == MCONTEXT_OFFSET_EAX);
static_assert(offsetof(struct sigcontext, eip) == MCONTEXT_OFFSET_EIP);
