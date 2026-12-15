#!/bin/sh

build_lua()
{
    target="$1"
    shift
    if test -n "${CC:-}"; then
        set -- "CC=$CC"
    elif test -n "${CROSS_COMPILE:-}"; then
        set -- "CROSS_COMPILE=$CROSS_COMPILE"
    else
        case "$target" in
            *.arm64)
                if test "$(uname -m)" != "aarch64"; then
                    set -- "CROSS_COMPILE=aarch64-linux-gnu-"
                fi
                ;;
        esac
    fi

    make distclean &&
    UK_DEFCONFIG="$(pwd)/.scripts/defconfig/$target" make defconfig &&
    make "$@" prepare &&
    make "$@" -j "${JOBS:-$(nproc)}"
}

build_initrd()
(
    tmp=$(mktemp workdir/initrd.XXXXXX) || exit 1
    trap 'rm -f -- "$tmp"' 0
    trap 'exit 1' HUP INT TERM

    # Pack filesystem as an initial ramdisk CPIO file.
    # Only replace initrd.cpio once the new archive is complete.
    ./workdir/unikraft/support/scripts/mkcpio "$tmp" ./rootfs/ &&
    mv "$tmp" initrd.cpio
)
