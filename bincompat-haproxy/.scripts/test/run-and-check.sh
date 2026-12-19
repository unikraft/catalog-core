#!/bin/sh

. ../.scripts/cleanup.sh

bridge="$UK_BRIDGE"
host_ip="172.44.0.1"
guest_ip="172.44.0.3"
guest_mac="52:54:00:12:34:57"
port="8080"

qemu_pid=""

cleanup()
{
    if test -n "$qemu_pid"; then
        uk_stop_process_group "$qemu_pid"
        wait "$qemu_pid" 2>/dev/null
    fi
    uk_teardown_created_ifaces
}

trap cleanup EXIT
trap 'cleanup; exit 130' INT TERM

uk_setup_bridge "$bridge" "$host_ip/24" || exit 1

# The test address must be free: a stale instance would otherwise answer the
# request and make the test pass without starting a new unikernel.
code=$(curl --connect-timeout 1 --max-time 2 -s -o /dev/null -w "%{http_code}" "http://$guest_ip:$port/" 2>/dev/null)
if test "$code" = "200"; then
    echo "An instance is already running on $guest_ip:$port." 1>&2
    echo "FAILED"
    exit 1
fi

setsid sudo qemu-system-x86_64 \
    -nographic -m 256 -cpu max \
    -netdev bridge,id=en0,br="$bridge" \
    -device virtio-net-pci,netdev=en0,mac="$guest_mac" \
    -append "elfloader_qemu-x86_64 netdev.ip=$guest_ip/24:$host_ip::: vfs.fstab=[ \"initrd0:/:extract::ramfs=1:\" ] -- /usr/bin/haproxy -db -f /etc/haproxy/haproxy.conf" \
    -kernel workdir/base/build/elfloader_qemu-x86_64 \
    -initrd ./initrd.cpio \
    < /dev/null > ./.scripts/test/log/run.qemu.x86_64 2>&1 &
qemu_pid=$!

i=0
while test "$i" -lt 30; do
    if ! sudo kill -0 "$qemu_pid" 2>/dev/null; then
        echo "QEMU exited before the endpoint answered." 1>&2
        echo "FAILED"
        exit 1
    fi

    code=$(curl --connect-timeout 1 --max-time 2 -s -o /dev/null -w "%{http_code}" "http://$guest_ip:$port/" 2>/dev/null)
    if test "$code" = "200"; then
        echo "PASSED"
        exit 0
    fi

    i=$((i + 1))
    sleep 1
done

echo "FAILED"
exit 1
