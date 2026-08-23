# Scripts for Bincompat go-httpbin on Unikraft

These are companion instructions to the main instructions in the [`README`](../README.md).

Use scripts as quick actions for building and running the bincompat go-httpbin application on Unikraft:

**Note**: Run scripts from the application directory.

## Build for <plat> / <arch>:

```console
./.scripts/build/<plat>.<arch>
```

e.g.:

```console
./.scripts/build/qemu.x86_64
./.scripts/build/fc.x86_64
```

## Build for <plat> / <arch> using a different compiler

```console
CC=/path/to/compiler ./.scripts/build/<plat>.<arch>
```

e.g.

```console
CC=/usr/bin/gcc-12 ./.scripts/build/qemu.x86_64
CC=/usr/bin/clang ./.scripts/build/qemu.x86_64
CC=/usr/bin/gcc-12 ./.scripts/build/fc.x86_64
CC=/usr/bin/clang ./.scripts/build/fc.x86_64
```

Building the kernel runs the build script of `../elfloader-net/`, which starts with `make distclean`.
So the kernels are rebuilt from scratch each time, and only the kernel for the last built platform is kept.
For example, after `./.scripts/build/fc.x86_64`, run `./.scripts/build/qemu.x86_64` again before `./.scripts/run/qemu.x86_64`.
This also removes any kernel you built by hand in `../elfloader-net/`.

## Run on <plat> / <arch>

```console
./.scripts/run/<plat>.<arch>
```

e.g.

```console
./.scripts/run/qemu.x86_64
./.scripts/run/fc.x86_64
```
