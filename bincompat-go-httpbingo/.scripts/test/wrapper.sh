#!/bin/sh

. ./.scripts/test/common.sh

if test $# -ne 1; then
    echo "Unknown arguments." 1>&2
    echo "Usage: $0 <start_command>" 1>&2
    exit 1
fi

host=172.44.0.2
port=8080

# Clean up previous instances.
clean_up

# Start instance.
start_instance

# Wait for start.
sleep 3

test_ping "$host"

curl --retry 1 --connect-timeout 1 --max-time 10 "http://$host:$port/get" | grep '"url"' 1>&2
if test $? -ne 0; then
    echo "Wrong message from $host:$port/get" 1>&2
    echo "FAILED"
    clean_up
    exit 1
fi

curl --retry 1 --connect-timeout 1 --max-time 10 "http://$host:$port/uuid" | grep '"uuid"' 1>&2
if test $? -ne 0; then
    echo "Wrong message from $host:$port/uuid" 1>&2
    echo "FAILED"
    clean_up
    exit 1
fi

# Stop instance.
end_with_success
