#!/bin/sh

config="scripts/run/fc-x86_64-initrd.json"

if test $# -eq 1; then
    config="$1"
fi

rootfs="rootfs"
test -d "$rootfs" || mkdir "$rootfs"

# Clean up any previous instances.
sudo pkill -f qemu-system
sudo pkill -f firecracker
sudo kraft stop --all
sudo kraft rm --all

# Create CPIO archive to be used as the initrd.
old="$PWD"
# Only replace rootfs.cpio once the new archive is complete.
# Use a file list instead of a pipeline, which would hide a failure of find.
files=$(mktemp) || exit 1
trap 'rm -f "$files"' EXIT
cd "$rootfs" || exit 1
find . -print > "$files" || exit 1
bsdcpio -o --format newc < "$files" > "$old"/rootfs.tmp.cpio || exit 1
cd "$old" || exit 1
mv rootfs.tmp.cpio rootfs.cpio || exit 1

# Remove previously created files.
sudo rm -f /tmp/firecracker.log
> /tmp/firecracker.log
sudo rm -f /tmp/firecracker.socket
firecracker-x86_64 \
        --api-sock /tmp/firecracker.socket \
        --config-file "$config"
