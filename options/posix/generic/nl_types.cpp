#include <errno.h>
#include <nl_types.h>

nl_catd catopen(const char *, int) {
        errno = ENOENT;
        return reinterpret_cast<nl_catd>(-1);
}

char *catgets(nl_catd, int, int, const char *s) {
        errno = EBADF;
        return const_cast<char *>(s);
}

int catclose(nl_catd) {
        errno = EBADF;
        return -1;
}
