# Scripts for Lua 5.4 Hello on Unikraft

Follow the [setup instructions](../README.md#quick-setup-aka-tldr) and run the scripts from the application directory.
Each of QEMU (`qemu`), Firecracker (`fc`) and Xen (`xen`) has an `x86_64` and an `arm64` target.

## Build

```console
./.scripts/build/qemu.x86_64
JOBS=4 ./.scripts/build/qemu.arm64
```

Each script starts with `make distclean`, so it replaces any previous build.
`JOBS` sets the number of parallel jobs for the unikernel build.

To cross-build for AArch64 on an `x86_64` host, install the `aarch64-linux-gnu-` toolchain.
The build script sets `CROSS_COMPILE=aarch64-linux-gnu-` automatically unless `CC` or `CROSS_COMPILE` is already set.

To use a different compiler on a native build, pass `CC`:

```console
CC=clang ./.scripts/build/qemu.x86_64
CC=gcc-12 ./.scripts/build/qemu.x86_64
```

## Run

```console
./.scripts/run/qemu.x86_64
./.scripts/run/qemu.arm64
```

Each run script packs `./rootfs/` into `initrd.cpio` before starting the guest.
Firecracker requires KVM access on the target architecture.
Xen requires a Xen host with `xl` and the permissions to start a guest.
See the [app documentation](../README.md#run) for the platform requirements and [the test instructions](test/README.md) for automated checks.
