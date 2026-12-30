#!/bin/sh

elfloader_base="elfloader-net"

if ! test -d workdir; then
    mkdir workdir
fi

ln -sfn "../../$elfloader_base/workdir" workdir/base

build_elfloader_base()
{
    (
        cd "../$elfloader_base" &&
        ./setup.sh &&
        "./.scripts/build/$1"
    ) || exit 1
}
