#!/bin/sh

test_target()
{
    target="$1"
    printf "%-46s ... " "build.$target"
    if ! "./.scripts/build/$target" > "$log_dir/build.$target" 2>&1; then
        echo "FAILED"
        return 1
    fi
    echo "PASSED"

    case "$target" in
        xen.*)
            return 0
            ;;
        fc.*)
            if test "${target#fc.}" != "$host_arch" ||
                ! command -v "firecracker-$(uname -m)" > /dev/null 2>&1 ||
                ! test -r /dev/kvm || ! test -w /dev/kvm; then
                printf '    %-42s ... SKIPPED (%s)\n' \
                    "run.$target" "requires native architecture, Firecracker and KVM"
                return 0
            fi
            ;;
    esac

    printf "    %-42s ... " "run.$target"
    ./.scripts/test/wrapper.sh "./.scripts/run/$target" \
        2> "$log_dir/run.$target"
}

case "$#" in
    0)
        set -- qemu.x86_64 qemu.arm64 fc.x86_64 fc.arm64 xen.x86_64 xen.arm64
        ;;
    1)
        case "$1" in
            qemu.x86_64|qemu.arm64|fc.x86_64|fc.arm64|xen.x86_64|xen.arm64) ;;
            *) echo "Unknown target: $1" >&2; exit 1 ;;
        esac
        ;;
    *)
        echo "Usage: $0 [<platform>.<architecture>]" >&2
        exit 1
        ;;
esac

./setup.sh || exit 1
log_dir=.scripts/test/log
mkdir -p "$log_dir" || exit 1
host_arch=$(uname -m)
if test "$host_arch" = aarch64; then
    host_arch=arm64
fi

result=0
for target do
    test_target "$target" || result=1
done
exit "$result"
