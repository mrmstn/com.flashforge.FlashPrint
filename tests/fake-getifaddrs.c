/* Fake libc: list with [normal, NULL, normal], or an error. */
#include <errno.h>
#include <ifaddrs.h>
#include <stdlib.h>
#include <netinet/in.h>
struct sockaddr_in fake_addr = { .sin_family = AF_INET };
static struct ifaddrs e[3];
int getifaddrs(struct ifaddrs **out)
{
    if (getenv("FAKE_FAIL")) { errno = ENOMEM; return -1; }
    for (int i = 0; i < 3; i++) {
        e[i].ifa_next = i < 2 ? &e[i + 1] : NULL;
        e[i].ifa_addr = i == 1 ? NULL : (struct sockaddr *)&fake_addr;
    }
    *out = e;
    return 0;
}
