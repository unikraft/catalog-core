# Testing Lua 5.4 Hello on Unikraft

Run the scripts from the application directory after the [catalog setup](../../README.md#quick-setup-aka-tldr).

```console
./.scripts/test/all.sh qemu.x86_64
./.scripts/test/all.sh
```

The suite builds both architectures for QEMU, Firecracker and Xen.
It runs QEMU on both architectures.
It runs Firecracker only if the target matches the host architecture, the Firecracker binary is in `PATH` and KVM is accessible.
Xen is build-tested by this suite.
The optional target limits the suite to one configuration.

On an `x86_64` host, the AArch64 targets need the `aarch64-linux-gnu-` toolchain and `qemu-system-aarch64`.

The wrapper checks the guest console for `Hello, World!`.
It gives the run script 60 seconds by default.
Set `LUA_HELLO_TEST_TIMEOUT` to override the timeout.
Logs are stored in `./.scripts/test/log/`.
