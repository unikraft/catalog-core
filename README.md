# Catalog Core

This is a catalog of Unikraft applications that are set up, configured, built and run using first principles tools: Make, GCC, Clang, Kconfig, QEMU, Firecracker, Xen.
Each directory belongs to a given application and it typically consists of source code, `Makefile`, `Makefile.uk`, filesystem and a `README.md` file with instructions.
When documenting sample outputs in an application `README.md`, keep the `Powered by` Unikraft ASCII logo but omit the Unikraft release name, version, and commit hash line (which depends on the Unikraft checkout).

This catalog is targeted towards Unikraft core developers (i.e. developers of [`unikraft` core repository](https://github.com/unikraft/unikraft) or [library repositories](https://github.com/search?q=topic%3Alibrary+org%3Aunikraft&type=Repositories)), maintainers, testers and those who want to learn about the [internals of Unikraft](https://unikraft.org/docs/internals).
Application and tooling developers and general users should use the [official `catalog` repository](https://github.com/unikraft/catalog).

In order to use this catalog, clone this repository, run the `setup.sh` script and enter the preferred application directory:

```console
git clone https://github.com/unikraft/catalog-core
cd catalog-core/
./setup.sh
cd <application-directory>
```

Inside the directory, follow the instructions in the application `README.md`.

To check out the repositories cloned by `setup.sh` at a given Unikraft release, run `checkout-to-release.sh` with the release version (e.g. `0.20.0` or `RELEASE-0.20.0`):

```console
./checkout-to-release.sh 0.20.0
```

The version must be a full Unikraft release (e.g. `0.20.0`, not `0.20`); otherwise the script exits with an error and lists the known releases.

Repositories without that release are checked out at the closest older `RELEASE-*` tag.
Repositories with no older `RELEASE-*` tag are skipped, and the script exits with an error.
Repositories without any `RELEASE-*` tag are skipped.
A summary of these repositories is printed at the end of the output.
If tags cannot be fetched (e.g. no network), the tags already available locally are used.

The repositories are left in detached HEAD state.
To go back to the development branch of a repository, check out `staging`:

```console
git -C repos/<repository> checkout staging
```

The applications in this repository are developed against `staging`.
A release checkout reproduces an older release, and some applications may not build or run with it.
Older releases may also need an older compiler (e.g. `0.21.0` does not build with GCC 15).
Pass it as `CC` to `make` (`make CC=gcc-<version>`) or to the build scripts (`CC=/usr/bin/gcc-<version> ./.scripts/build/<plat>.<arch>`, see each application's `.scripts/README.md`).
For AArch64, use the matching cross-compiler (`CC=/usr/bin/aarch64-linux-gnu-gcc-<version>`).

GCC 15 defaults to the C23 standard, which breaks the build of applications that use `libmusl`, such as `nginx` and `redis`.
The build stops with errors such as `posix_spawn.c: error: pointer type mismatch in conditional expression`.
The root cause is in the core build, and [unikraft#1783](https://github.com/unikraft/unikraft/pull/1783) fixes it there.
Until that pull request is merged, select the C17 standard (or use an older GCC, as above):

```console
UK_CFLAGS=-std=gnu17 make -j $(nproc)
```

This leaves `CC` alone, so it is the same for native and cross builds.
For AArch64, also pass the cross-compiler:

```console
UK_CFLAGS=-std=gnu17 make CC=aarch64-linux-gnu-gcc -j $(nproc)
```

The build scripts take the same variable:

```console
UK_CFLAGS=-std=gnu17 ./.scripts/build/<plat>.<arch>
```

For AArch64, also pass `CC=aarch64-linux-gnu-gcc`.
Passing the option through `CC` (`CC="gcc -std=gnu17"`) also works.

Clang is not affected by this (checked by building `sqlite` with Clang 21).

Before and while you are using this catalog, read about the [internals of Unikraft](https://unikraft.org/docs/internals).

## Requirements

In order to set up, configure, build and run applications on Unikraft using first principles, the following packages are required:

* `build-essential` / `base-devel` / `@development-tools` (the meta-package that includes `make`, `gcc` and other development-related packages)
* `g++`
* `sudo`
* `flex`
* `bison`
* `git`
* `wget`
* `curl`
* `uuid-runtime`
* `qemu-system-x86`
* `qemu-system-arm`
* `qemu-kvm`
* `sgabios`
* `gcc-aarch64-linux-gnu`
* `g++-aarch64-linux-gnu`
* `bsdcpio`

The required GCC for building unikraft depends on the target architecture:
* **ARM:** GCC >= 8
* **x86_64:** GCC >= 11

On Ubuntu/Debian or other `apt`-based distributions, use the following command to install the requirements:

```console
sudo apt -y update
sudo apt install -y --no-install-recommends \
  build-essential \
  sudo \
  gcc-aarch64-linux-gnu \
  g++-aarch64-linux-gnu \
  libncurses-dev \
  libyaml-dev \
  flex \
  bison \
  git \
  wget \
  curl \
  uuid-runtime \
  qemu-kvm \
  qemu-system-x86 \
  qemu-system-arm \
  sgabios \
  libarchive-tools
```

### QEMU

For running applications with QEMU bridged networking, use the command below:

```console
test -d /etc/qemu || sudo mkdir /etc/qemu
echo "allow all" | sudo tee /etc/qemu/bridge.conf
```

It enables QEMU bridged networking.

### Docker

Certain applications require [Docker](https://www.docker.com/) to build the application and / or the application filesystem.

To install Docker, follow the [official instructions](https://docs.docker.com/engine/install/).
Also follow the [post-install instructions](https://docs.docker.com/engine/install/linux-postinstall/).
The post-install instructions are required to run Docker as a non-root user.

Validate you have a correct Docker installation by running, as an ordinary user (i.e. not `root`):

```console
docker run hello-world
```

In case of a correct Docker installation, the above command will print out a longer "Hello, World!"-like message.

### Clang

Unikraft supports Clang.
If you plan to use it, install the `clang` package.

On Ubuntu/Debian or other `apt`-based distributions, use the following command to install it:

```console
sudo apt install -y clang
```

Note that Clang >= 14 is required for building Unikraft.

### Firecracker

Unikraft support [Firecracker](https://firecracker-microvm.github.io/).
To install Firecracker, use the commands below in a downloads or packages directory that will store the package archive:

```console
release_url="https://github.com/firecracker-microvm/firecracker/releases"
latest=v1.7.0
curl -L ${release_url}/download/${latest}/firecracker-${latest}-$(uname -m).tgz | tar -xz
sudo cp release-${latest}-$(uname -m)/firecracker-${latest}-$(uname -m) /usr/local/bin/firecracker-${latest}-$(uname -m)
sudo ln -sfn /usr/local/bin/firecracker-${latest}-$(uname -m) /usr/local/bin/firecracker-$(uname -m)
```

Note that Firecracker requires KVM support.
The system must have KVM enabled and the user must be able to use KVM.
Typically, that means the user needs to be part of the `kvm` group.
This can be done using:

```
sudo usermod -a -G kvm $USER
```

It may be that you are required to log out and log back in, for the change to take effect.

### Xen

Unikraft supports Xen.
If you plan to run the application on Xen, you need a system with Xen installed.
Then install the Xen toolstack.

On Ubuntu/Debian or other `apt`-based distributions, use the following command to install the Xen toolstack:

```console
sudo apt install -y xen-utils
```

## Scripted Runs and Testing

To make it easy to quickly build, run and test Unikraft applications, you may use pre-created scripts.

### Scripted Runs

For scripted runs, switch to the `scripts` branch of the repository:

```console
git checkout -b scripts origin/scripts
```

Then use the scripts in the `.scripts/` directory of each application.
The build scripts are in the `.scripts/build/` directory and the run scripts are in the `.scripts/run/` directory.
If preparing the filesystem fails, the scripts stop and keep the `initrd.cpio` file from the previous build.
Fix the error and build again before running the application, otherwise it may start with the old filesystem.

See instructions in the `.scripts/README.md` file about running scripts.
As noted in `.scripts/README.md` file, scripts are run from the application directory.

To run a QEMU run script in the background, redirect its standard input.
Otherwise, QEMU is stopped when it tries to access the terminal:

```console
./.scripts/run/qemu.x86_64 < /dev/null &
```

### Testing

To test applications, switch to the `test` branch of the repository:

```console
git checkout -b test origin/test
```

Test all applications by running:

```console
./test.overall.sh
```

To test individual applications, navigate to each application directory and run the scripts in the `.scripts/test/` directory.

Build and run logs from running tests are stored in the `.scripts/test/log/` directory.

See instructions in the `.scripts/test/README.md` file about running scripts.
As noted in the `.scripts/test/README.md` file, scripts are run from the application directory.
