#!/bin/sh
# Docker (and GitHub runners) set the iptables FORWARD chain policy to DROP,
# which silently breaks dnsmasq forwarding to upstream. Accept forwarded traffic for the guest subnet.
# Print the direction (-s/-d) of each rule added, so nat-cleanup.sh removes only those.
for dir in -s -d; do
    sudo iptables -C FORWARD $dir 172.44.0.0/24 -j ACCEPT 2>/dev/null \
        || { sudo iptables -I FORWARD $dir 172.44.0.0/24 -j ACCEPT && echo "$dir"; }
done
