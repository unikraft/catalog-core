#!/bin/sh

. ./.scripts/test/common.sh

if test "$#" -ne 1; then
    echo "Usage: $0 <console-log>" >&2
    exit 1
fi

check_output "$1"
