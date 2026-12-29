#!/bin/sh
# Runs inside the SDK sandbox: tests/run.sh <path to ifaddrs-shim.so>
set -eu
shim=$1
dir=$(dirname "$0")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

cc -shared -fPIC -o "$tmp/fake.so" "$dir/fake-getifaddrs.c"
cc -o "$tmp/test" "$dir/test-ifaddrs-shim.c"

# The test has to fail without the shim, otherwise it proves nothing.
if LD_PRELOAD="$tmp/fake.so" "$tmp/test" >/dev/null; then
    echo "FAIL: test passes without the shim"
    exit 1
fi
LD_PRELOAD="$shim:$tmp/fake.so" "$tmp/test"
FAKE_FAIL=1 LD_PRELOAD="$shim:$tmp/fake.so" "$tmp/test"
