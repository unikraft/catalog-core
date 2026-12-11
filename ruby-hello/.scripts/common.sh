#!/bin/sh

build_ruby()
{
    target="$1"
    shift
    if test -n "${CC:-}"; then
        set -- "CC=$CC"
    fi

    make distclean &&
    UK_DEFCONFIG="$(pwd)/.scripts/defconfig/$target" make defconfig &&
    make "$@" prepare &&
    make "$@" -j "${JOBS:-$(nproc)}"
}

build_initrd()
(
    build_dir=$(mktemp -d workdir/initrd.XXXXXX) || exit 1
    trap 'rm -rf -- "$build_dir"' 0
    trap 'exit 1' HUP INT TERM

    # Only replace initrd.cpio once the new archive is complete.
    docker build --platform "$1" -o "$build_dir/rootfs" -f Dockerfile . &&
    ./workdir/unikraft/support/scripts/mkcpio \
        "$build_dir/initrd.cpio" "$build_dir/rootfs" &&
    mv "$build_dir/initrd.cpio" initrd.cpio
)
