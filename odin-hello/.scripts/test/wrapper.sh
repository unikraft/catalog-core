#!/bin/sh

if test $# -ne 1; then
    echo "Unknown arguments." 1>&2
    echo "Usage: $0 <start_command>" 1>&2
    exit 1
fi

# The instance exits after printing; the timeout stops it if it hangs.
# Keep only the two expected lines.
out=$(timeout 60 "$1" < /dev/null 2>&1 | grep -E "Hello from Odin!|Hello again but via libc!")
echo "$out" 1>&2
if ! echo "$out" | grep -q "Hello from Odin!" || ! echo "$out" | grep -q "Hello again but via libc!"; then
    echo "Wrong message printed." 1>&2
    echo "FAILED"
    exit 1
fi

echo "PASSED"
