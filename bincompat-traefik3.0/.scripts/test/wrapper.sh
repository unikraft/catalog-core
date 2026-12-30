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

# Wait for the guest and Traefik dashboard to become ready.
# Extracting the initrd under TCG (without KVM) can take several seconds.
tries=0
while test "$tries" -lt 60; do
    if ! kill -0 "-$UK_INSTANCE_PID" > /dev/null 2>&1 &&
        ! sudo -n kill -0 -- "-$UK_INSTANCE_PID" > /dev/null 2>&1; then
        echo "Instance exited before the dashboard answered." 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi

    if curl --silent --show-error --fail --connect-timeout 1 --max-time 5 \
        "http://$host:$port/dashboard/" | grep -q '<title>Traefik</title>'; then
        end_with_success
    fi

    tries=$((tries + 1))
    sleep 1
done

echo "Dashboard did not return expected reply from $host:$port/dashboard/" 1>&2
echo "FAILED"
clean_up
exit 1
