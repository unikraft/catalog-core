#!/bin/bash

if test -z "$log_file"; then
    log_file="/dev/null"
fi

. ../.scripts/cleanup.sh

clean_up()
{
    uk_clean_up
}

trap clean_up EXIT
trap 'clean_up; exit 130' INT TERM

start_instance()
{
    UK_IFACE_STATE_FILE=$(mktemp)
    export UK_IFACE_STATE_FILE
    # Start instance in its own process group so clean_up stops only this guest.
    setsid "$start_command" < /dev/null 1>&2 &
    UK_INSTANCE_PID=$!
    if test -z "$UK_INSTANCE_PID"; then
        echo "Cannot start instance" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi
}

test_ping()
{
    host="$1"

    # Connect to instance.
    ping -c 1 "$host" 1>&2
    if test $? -ne 0; then
        echo "Cannot ping $host" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi
}

test_curl_connect()
{
    host="$1"
    port="$2"

    # Query instance.
    curl --retry 1 --connect-timeout 1 --max-time 10 "$host":"$port" 1>&2
    if test $? -ne 0; then
        echo "Cannot connect to $host:$port" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi
}

test_curl_check_reply()
{
    host="$1"
    port="$2"
    message="$3"

    # Check server message contents.
    curl --retry 1 --connect-timeout 1 --max-time 10 "$host":"$port" | grep "$message" 1>&2
    if test $? -ne 0; then
        echo "Wrong message from $host:$port" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi
}

test_curl_concurrent()
{
    host="$1"
    port="$2"
    message="$3"
    count="$4"

    # Send concurrent requests and count the correct replies.
    replies=$(seq "$count" | xargs -P "$count" -I{} curl -s --connect-timeout 1 --max-time 10 "$host":"$port" | grep -c "$message")
    if test "$replies" -ne "$count"; then
        echo "Only $replies of $count concurrent requests answered by $host:$port" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi
}

test_netcat_connect()
{
    host="$1"
    port="$2"

    # Check connection.
    netcat -w 3 "$host" "$port" < /dev/null 1>&2
    if test $? -ne 0; then
        echo "Cannot connect to $host:$port" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi
}

test_redis_connect()
{
    host="$1"
    port="$2"

    redis-cli -h "$host" -p "$port" < /dev/null 1>&2
    if test $? -ne 0; then
        echo "Cannot connect client to Redis server at $host:$port" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi
}

test_redis_cli()
{
    host="$1"
    port="$2"

    redis-cli -h "$host" -p "$port" set a 1 1>&2
    redis-cli -h "$host" -p "$port" get a 1>&2
    if test $? -eq 1; then
        echo "FAILED"
        echo "Cannot talk to Redis server at $host:$port" 1>&2
        clean_up
        exit 1
    fi
}

end_with_success()
{
    echo "PASSED"
    clean_up
    exit 0
}

start_command="$1"
