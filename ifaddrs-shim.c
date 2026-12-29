/*
 * Work around FlashPrint crashing when it searches for printers:
 * https://github.com/flathub/com.flashforge.FlashPrint/issues/17
 *
 * FlashPrint reads ifa->ifa_addr->sa_family for every entry returned by
 * getifaddrs(). ifa_addr is NULL for interfaces without a link-layer address,
 * such as WireGuard and other tun devices, see getifaddrs(3).
 *
 * This library is loaded with LD_PRELOAD and points those entries at an
 * AF_UNSPEC address instead, which FlashPrint ignores. The list itself is left
 * alone, so that freeifaddrs() keeps working.
 *
 * Remove this once FlashPrint checks for NULL itself.
 */

#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <ifaddrs.h>
#include <stddef.h>
#include <sys/socket.h>

typedef int (*getifaddrs_fn)(struct ifaddrs **);

/* Zero-initialised, so ss_family is AF_UNSPEC */
static struct sockaddr_storage unspec_addr;

int getifaddrs(struct ifaddrs **ifap)
{
    getifaddrs_fn real_getifaddrs = (getifaddrs_fn)dlsym(RTLD_NEXT, "getifaddrs");

    if (real_getifaddrs == NULL) {
        errno = ENOSYS;
        return -1;
    }

    int ret = real_getifaddrs(ifap);
    if (ret != 0)
        return ret;

    for (struct ifaddrs *ifa = *ifap; ifa != NULL; ifa = ifa->ifa_next) {
        if (ifa->ifa_addr == NULL)
            ifa->ifa_addr = (struct sockaddr *)&unspec_addr;
    }

    return 0;
}
