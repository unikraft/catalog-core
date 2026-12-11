#!/bin/sh

if test "$#" -ne 1; then
    echo "Usage: $0 <start-command>" >&2
    exit 1
fi

log=$(mktemp) || exit 1
trap 'rm -f -- "$log"' 0
trap 'exit 1' HUP INT TERM

result=0
timeout --kill-after=5 "${RUBY_HELLO_TEST_TIMEOUT:-180}" "$1" \
    < /dev/null > "$log" 2>&1 || result=$?
cat "$log" >&2
if { test "$result" -eq 0 || test "$result" -eq 124; } &&
    ./.scripts/test/single.sh "$log"; then
    echo "PASSED"
else
    echo "FAILED"
    exit 1
fi
