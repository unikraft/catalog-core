# Scripts for Ruby Hello on Unikraft

Follow the [setup instructions](../README.md#quick-setup-with-scripts) and run
the scripts from the application directory. Each of QEMU (`qemu`), Firecracker
(`fc`) and Xen (`xen`) has an `x86_64` and an `arm64` target.

## Build

```console
./.scripts/build/qemu.x86_64
JOBS=4 ./.scripts/build/qemu.arm64
```

Each script starts with `make distclean`, so it replaces any previous build.
`JOBS` sets the number of parallel jobs for the unikernel build. It does not
limit the build of Ruby for the host, where `lib-ruby` sets its own number of jobs.

To cross-build for AArch64 on an x86_64 host, install the `aarch64-linux-gnu-`
toolchain, with GCC 13 or newer. With older versions, the `lib-ruby` build fails
with `decimal floating-point not supported for this target`. Unikraft selects
the toolchain by itself, so do not set `CC`.
`CC` is only for native builds, for example
`CC=gcc-12 ./.scripts/build/qemu.x86_64`: it is also used to build Ruby for the
host, so a cross-compiler fails with `cannot run C compiled programs`.

## Run

```console
./.scripts/run/qemu.x86_64
./.scripts/run/qemu.arm64
```

Docker with BuildKit exports an initrd root filesystem for the selected
architecture. No command runs inside the target image, so this works for
AArch64 on an x86_64 host without emulation.

Firecracker requires KVM access on the target architecture. On AArch64, use
Firecracker 1.16 or newer: earlier versions do not pass a random seed to the
guest in the device tree. Xen requires a Xen host with `xl` and the permissions
to start a guest. See the [app documentation](../README.md#run) for the platform
requirements and [the test instructions](test/README.md) for automated checks.

## Random Seed

Ruby needs a random seed at boot. Each defconfig selects a source available on
its platform. When configuring manually, set the same option:

| Target | Source | Option |
|---|---|---|
| `qemu.x86_64`, `fc.x86_64` | CPU (`RDRAND` / `RDSEED`) | enabled by default |
| `xen.x86_64` | CPU (`RDRAND` / `RDSEED`) | `CONFIG_LIBUKRANDOM_LCPU=y` |
| `qemu.arm64`, `fc.arm64` | device tree (`/chosen/rng-seed`) | `CONFIG_LIBUKRANDOM_LCPU=n` |
| `xen.arm64` | `random.seed` in [`xen.arm64.cfg`](../xen.arm64.cfg) | `CONFIG_LIBUKRANDOM_CMDLINE_SEED=y` |

The AArch64 defconfigs for KVM disable `CONFIG_LIBUKRANDOM_LCPU`. It builds the
image for Armv8.5, which crashes or hangs on older CPUs, such as the Cortex-A76.
The seed in `xen.arm64.cfg` is a fixed value, only suitable for testing.
