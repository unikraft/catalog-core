#!/bin/sh

failed=0

test_build()
{
    printf "%-46s ... " build."$1"
    if ./.scripts/build/"$1" > ./.scripts/test/log/build."$1" 2>&1; then
        echo "PASSED"
        return 0
    fi
    echo "FAILED"
    failed=1
    return 1
}

test_build_run()
{
    if ! test_build "$1"; then
        printf "    %-42s ... " run."$1"
        echo "SKIPPED"
        return
    fi

    printf "    %-42s ... " run."$1"
    ./.scripts/test/wrapper.sh ./.scripts/run/"$1" 2> ./.scripts/test/log/run."$1" || failed=1
}

./setup.sh || exit 1
test -d ./.scripts/test/log || mkdir ./.scripts/test/log
test_build_run qemu.x86_64
test_build_run fc.x86_64
exit "$failed"
