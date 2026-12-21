# Odin Hello on Unikraft

Build and run an [Odin](https://odin-lang.org/) Hello program on Unikraft.
Follow the instructions below to set up, configure, build and run Odin Hello.
Make sure you installed the [requirements](../README.md#requirements).

## Requirements

Besides the [common requirements](../README.md#requirements), you need the [Odin compiler](https://odin-lang.org/docs/install/), version `dev-2026-08` or newer.
Check the installed version with:

```console
odin version
```

Building for `AArch64` needs [unikraft#1870](https://github.com/unikraft/unikraft/pull/1870), & also [unikraft#1875](https://github.com/unikraft/unikraft/pull/1875) when building with Clang.

## Quick Setup (aka TLDR)

For a quick setup, run the commands below.
Note that you still need to install the [requirements](#requirements).
Before everything, make sure you run the [top-level `setup.sh` script](../setup.sh).

To build and run the application for `x86_64` (QEMU), use the commands below:

```console
./setup.sh
./.scripts/build/qemu.x86_64
./.scripts/run/qemu.x86_64
```

This will configure, build and run the application.
It prints one hello message via Odin's `stdlib` and one via musl's `printf`:

```text
Booting from ROM..Powered by
o.   .o       _ _               __ _
Oo   Oo  ___ (_) | __ __  __ _ ' _) :_
oO   oO ' _ `| | |/ /  _)' _` | |_|  _)
oOo oOO| | | | |   (| | | (_) |  _) :_
 OoOoO ._, ._:_:_,\_._,  .__,_:_, \___)
Hello from Odin!
Hello again but via libc!
```

To do the same for `AArch64`, run the commands below:

```console
./setup.sh
./.scripts/build/qemu.arm64
./.scripts/run/qemu.arm64
```

Similar to the `x86_64` build, this will result in the hello messages being printed.

Information about every step and about other types of builds is detailed below.

## Set Up

Set up the required repositories.
For this, you have two options:

1. Use the `setup.sh` script:

   ```console
   ./setup.sh
   ```

   It will create symbolic links to the required repositories in `../repos/`.
   Be sure to run the [top-level `setup.sh` script](../setup.sh).

   If you want to use a custom variant of repositories (e.g. apply your own patch, make modifications), update it accordingly in the `../repos/` directory.

2. Have your custom setup of repositories in the `workdir/` directory.
   Clone, update and customize repositories to your own needs.

## Clean

While not strictly required, it is safest to clean the previous build artifacts:

```console
make distclean
```

## Configure

To configure the kernel, apply the defconfig for your target:

```console
UK_DEFCONFIG=$PWD/.scripts/defconfig/qemu.x86_64 make defconfig
```

Or, use `make menuconfig` to configure interactively.

The end result will be the creation of the `.config` configuration file.

## Build

Build the application for the current configuration:

```console
make -j $(nproc)
```

This results in the creation of the `workdir/build/` directory storing the build artifacts.
The unikernel application image file is `workdir/build/odin-hello_<plat>-<arch>`, where `<plat>` is the platform name (`qemu`, `fc`), and `<arch>` is the architecture (`x86_64` or `arm64`).

## Run

Run the resulting image using the corresponding platform tool.
Firecracker requires KVM support.

A successful run will show a message such as the one in the [Quick Setup](#quick-setup-aka-tldr) section.

### Run on QEMU/x86_64

```console
qemu-system-x86_64 -nographic -m 8 -cpu max -kernel workdir/build/odin-hello_qemu-x86_64
```

### Run on QEMU/ARM64

```console
qemu-system-aarch64 -nographic -machine virt -cpu max -m 8 -kernel workdir/build/odin-hello_qemu-arm64
```

### Run on Firecracker/x86_64

```console
rm -f firecracker.socket
firecracker-x86_64 --config-file fc.x86_64.json --api-sock firecracker.socket
```

The user running the above command must be able to use KVM.
Typically this means being part of the `kvm` group.
Otherwise, run the command above as root or prefixed by `sudo`.

### Run on Firecracker/ARM64

```console
rm -f firecracker.socket
firecracker-aarch64 --config-file fc.arm64.json --api-sock firecracker.socket
```

The user running the above command must be able to use KVM.
Typically this means being part of the `kvm` group.
Otherwise, run the command above as the `root` account or prefixed by `sudo`.

## Test

To build, run and test all targets, use:

```console
./.scripts/test/all.sh
```

Logs are stored in `.scripts/test/log/`.

## Clean Up

Doing a new configuration, or a new build may require cleaning up the configuration and build artifacts.

In order to remove the build artifacts, use:

```console
make clean
```

In order to remove fetched files also, that is the removal of the `workdir/build/` directory, use:

```console
make properclean
```

In order to remove the generated `.config` file as well, use:

```console
make distclean
```
