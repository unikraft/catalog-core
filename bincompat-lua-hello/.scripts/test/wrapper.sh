#!/bin/sh

if test $# -ne 1; then
    echo "Unknown arguments." 1>&2
    echo "Usage: $0 <start_command>" 1>&2
    exit 1
fi

start_command="$1"
output_file=$(mktemp) || exit 1
trap 'rm -f "$output_file" firecracker.socket' EXIT

fail()
{
    echo "$1" 1>&2
    echo "FAILED"
    exit 1
}

# Run the instance in the foreground and keep its whole output.
# On timeout, only the process group started here is stopped.
timeout -k 5 120 "$start_command" > "$output_file" 2>&1 < /dev/null
status=$?
cat "$output_file" 1>&2

# 124 and 137 mean the instance was still running at timeout (the ELF Loader
# has no shutdown mechanism); the output is still checked.
if test "$status" -ne 0 && test "$status" -ne 124 && test "$status" -ne 137; then
    fail "Instance exited with status $status."
fi

for line in "Hello from Lua on Unikraft!" "Lua 5.4" "sum=5050 pi=3.14"; do
    grep -qF "$line" "$output_file" || fail "Missing expected output: $line"
done

echo "PASSED"
exit 0
