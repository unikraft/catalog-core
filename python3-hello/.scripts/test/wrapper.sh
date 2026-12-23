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

# Start instance in the parent shell so UK_INSTANCE_PID stays tracked.
start_instance_timeout > "$output_file" 2>&1
wait "$UK_INSTANCE_PID"
UK_INSTANCE_PID=""
grep "Hello from Unikraft!" "$output_file" 1>&2
if test $? -ne 0; then
    echo "Wrong message printed." 1>&2
    echo "FAILED"
    clean_up
    exit 1
fi

# Stop instance.
end_with_success
