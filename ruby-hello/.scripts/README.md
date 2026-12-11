# Scripts for Ruby Hello on Unikraft

Follow the [setup instructions](../README.md#quick-setup-with-scripts) and run
the scripts from the application directory. Each of QEMU (`qemu`), Firecracker
(`fc`) and Xen (`xen`) has an `x86_64` and an `arm64` target.

## Build

```console
./.scripts/build/qemu.x86_64
CC=aarch64-linux-gnu-gcc JOBS=4 ./.scripts/build/qemu.arm64
```

Each script starts with `make distclean`, so it replaces any previous build.
`CC` overrides the target C compiler and `JOBS` sets the number of parallel
build jobs. A cross-build needs the target toolchain and may require setting
`CROSS_COMPILE` for the other tools.

## Run

```console
./.scripts/run/qemu.x86_64
./.scripts/run/qemu.arm64
```

Docker with BuildKit exports an initrd root filesystem for the selected
architecture. Cross-platform Docker builds need a builder that can execute
the selected architecture, for example through registered emulation.

Firecracker requires KVM access on the target architecture. Xen requires a
Xen host with `xl` and the permissions to start a guest. See the [app
documentation](../README.md#run) for the platform requirements and
[the test instructions](test/README.md) for automated checks.
