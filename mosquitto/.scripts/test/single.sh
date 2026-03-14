#!/bin/sh

. ./.scripts/test/common.sh

default_host=172.44.0.2
default_port=1883

if test $# -eq 0; then
    echo "Host and port unspecified." 1>&2
    host="$default_host"
    port="$default_port"
elif test $# -eq 2; then
    host="$1"
    port="$2"
else
    echo "Unknown arguments." 1>&2
    echo "Usage: $0 [<hostname> <port>]" 1>&2
    exit 1
fi
echo "Using as remote $host:$port" 1>&2

# Query non-localhost (NAT networking) instance.
if test ! "$host" = "localhost" -a ! "$host" = "127.0.0.1"; then
    test_ping "$host"
fi

# Publish a retained message, then read it back with a new subscriber.
test_mqtt_retained "$host" "$port"
