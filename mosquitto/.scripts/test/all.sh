#!/bin/sh

test_build()
{
    printf "%-46s ... " build."$1"
    ./.scripts/build/"$1" > ./.scripts/test/log/build."$1" 2>&1
    rc=$?
    if test $rc -eq 0; then
        echo "PASSED"
    else
        echo "FAILED"
    fi
    return $rc
}

test_build_run()
{
    test_build "$1" || return 1

    printf "    %-42s ... " run."$1"
    ./.scripts/test/wrapper.sh ./.scripts/run/"$1" 2> ./.scripts/test/log/run."$1"
}

./setup.sh
test -d ./.scripts/test/log || mkdir ./.scripts/test/log
test_build_run qemu.x86_64 || exit 1
test_build_run qemu.arm64 || exit 1
test_build_run fc.x86_64 || exit 1
test_build fc.arm64 || exit 1
test_build xen.x86_64 || exit 1
test_build xen.arm64 || exit 1
