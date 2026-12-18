#!/bin/sh
# Undo the host changes made by the run scripts: remove the guest subnet
# MASQUERADE and FORWARD ACCEPT rules (see forward-accept.sh) and restore the
# previous IP forwarding setting. The run scripts call this on exit.
# Usage: nat-cleanup.sh <bridge or tap interface> <previous ip_forward value>
sudo iptables -t nat -D POSTROUTING -s 172.44.0.0/24 ! -o "$1" -j MASQUERADE 2>/dev/null
for dir in -s -d; do
    sudo iptables -D FORWARD $dir 172.44.0.0/24 -j ACCEPT 2>/dev/null
done
test -n "$2" && sudo sysctl -qw net.ipv4.ip_forward="$2"
