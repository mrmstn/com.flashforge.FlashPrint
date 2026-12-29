#include <errno.h>
#include <ifaddrs.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/socket.h>
int main(void)
{
    struct ifaddrs *l = NULL; int n = 0, bad = 0;
    int want[3] = { AF_INET, AF_UNSPEC, AF_INET };
    int rc = getifaddrs(&l);
    if (getenv("FAKE_FAIL")) {
        int ok = rc == -1 && errno == ENOMEM && l == NULL;
        puts(ok ? "PASS error passed through" : "FAIL error"); return !ok;
    }
    for (struct ifaddrs *i = l; i; i = i->ifa_next, n++)
        if (n > 2 || !i->ifa_addr || i->ifa_addr->sa_family != want[n]) bad = 1;
    bad |= rc != 0 || n != 3;
    puts(bad ? "FAIL list" : "PASS list"); return bad;
}
