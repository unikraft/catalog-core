#!/bin/sh

. ./.scripts/test/common.sh

if test $# -ne 1; then
    echo "Unknown arguments." 1>&2
    echo "Usage: $0 <start_command>" 1>&2
    exit 1
fi

# Clean up previous instances.
clean_up

output_file=$(mktemp) || exit 1
clean_up_with_log()
{
    clean_up
    rm -f -- "$output_file"
}
trap clean_up_with_log EXIT
trap 'clean_up_with_log; exit 130' INT TERM

fail()
{
    echo "$1" 1>&2
    echo "FAILED"
    exit 1
}

# Start instance in the parent shell so UK_INSTANCE_PID stays tracked.
start_instance > "$output_file" 2>&1

# The instance exits after printing. Give up if it is still running after 60s.
timeout --foreground 60 tail --pid="$UK_INSTANCE_PID" -f /dev/null
if test $? -eq 124; then
    cat "$output_file" 1>&2
    fail "Instance timed out."
fi

wait "$UK_INSTANCE_PID"
status=$?
UK_INSTANCE_PID=""
cat "$output_file" 1>&2
test "$status" -eq 0 || fail "Instance exited with status $status."

for message in "Hello from Odin!" "Hello again but via libc!"; do
    grep -qF "$message" "$output_file" || fail "Missing message: $message"
done

# Stop instance.
end_with_success
