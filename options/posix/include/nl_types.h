#ifndef NL_TYPES_H
#define NL_TYPES_H

#ifdef __cplusplus
extern "C" {
#endif

#include <bits/nl_item.h>

#define NL_SETD 1
#define NL_CAT_LOCALE 1

typedef void *nl_catd;

#ifndef __MLIBC_ABI_ONLY

nl_catd catopen(const char *__name, int __flag);
char *catgets(nl_catd __catd, int __set_id, int __msg_id, const char *__s);
int catclose(nl_catd __catd);

#endif /* !__MLIBC_ABI_ONLY */

#ifdef __cplusplus
}
#endif

#endif /* NL_TYPES_H */
