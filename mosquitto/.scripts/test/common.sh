#!/bin/bash

topic="test/unikraft"
message="Hello from Mosquitto on Unikraft!"

clean_up()
{
    {
    # Clean up any previous instances.
    sudo pkill -9 qemu-system
    sudo pkill -9 firecracker

    # Remove previously created network interfaces.
    sudo ip link set dev tap0 down
    sudo ip link del dev tap0
    sudo ip link set dev virbr0 down
    sudo ip link del dev virbr0
    } > /dev/null 2>&1
}

start_instance()
{
    # Start instance.
    setsid --fork "$start_command" < /dev/null 1>&2 &
    if test $? -ne 0; then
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

test_mqtt_retained()
{
    host="$1"
    port="$2"

    # -r retains the message, so the broker stores it and hands it to the
    # next subscriber.
    timeout 10 mosquitto_pub -h "$host" -p "$port" -t "$topic" -m "$message" -r 1>&2
    if test $? -ne 0; then
        echo "Cannot publish to $host:$port" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi

    # -C 1 exits after the first message, -W 5 gives up after five seconds.
    mosquitto_sub -h "$host" -p "$port" -t "$topic" -C 1 -W 5 | grep -Fqx "$message"
    if test $? -ne 0; then
        echo "Wrong or no retained message from $host:$port" 1>&2
        echo "FAILED"
        clean_up
        exit 1
    fi

    # An empty retained message clears the stored one, so a re-run starts
    # clean.
    timeout 10 mosquitto_pub -h "$host" -p "$port" -t "$topic" -n -r 1>&2
}

end_with_success()
{
    echo "PASSED"
    clean_up
    exit 0
}

start_command="$1"
