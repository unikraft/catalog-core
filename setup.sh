#!/bin/sh

test -d repos/unikraft || git clone https://github.com/unikraft/unikraft repos/unikraft
test -d repos/libs/musl || git clone https://github.com/unikraft/lib-musl repos/libs/musl
test -d repos/libs/lwip || git clone https://github.com/unikraft/lib-lwip repos/libs/lwip
test -d repos/libs/libcxx || git clone https://github.com/unikraft/lib-libcxx repos/libs/libcxx
test -d repos/libs/libcxxabi || git clone https://github.com/unikraft/lib-libcxxabi repos/libs/libcxxabi
test -d repos/libs/libunwind || git clone https://github.com/unikraft/lib-libunwind repos/libs/libunwind
test -d repos/libs/compiler-rt || git clone https://github.com/unikraft/lib-compiler-rt repos/libs/compiler-rt
test -d repos/libs/nginx || git clone https://github.com/unikraft/lib-nginx repos/libs/nginx
test -d repos/libs/python3 || git clone https://github.com/unikraft/lib-python3 repos/libs/python3
test -d repos/libs/click || git clone https://github.com/unikraft/lib-click.git repos/libs/click
test -d repos/libs/libelf || git clone https://github.com/unikraft/lib-libelf repos/libs/libelf
test -d repos/apps/elfloader || git clone https://github.com/unikraft/app-elfloader repos/apps/elfloader
test -d repos/libs/redis || git clone https://github.com/unikraft/lib-redis repos/libs/redis
test -d repos/libs/wamr || git clone https://github.com/unikraft/lib-wamr repos/libs/wamr
test -d repos/libs/sqlite || git clone https://github.com/unikraft/lib-sqlite repos/libs/sqlite
test -d repos/libs/ruby || git clone https://github.com/unikraft/lib-ruby repos/libs/ruby

# dnsmasq deps. Pinned to feature-branch forks until upstreamed

test -d repos/libs/nettle || git clone -b musl-hogweed-dnssec https://github.com/vTusharr/lib-nettle repos/libs/nettle
test -d repos/libs/dnsmasq || git clone -b dnsmasq-port https://github.com/vTusharr/lib-dnsmasq repos/libs/dnsmasq
