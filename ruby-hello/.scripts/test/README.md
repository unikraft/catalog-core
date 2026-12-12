# Testing Ruby Hello on Unikraft

Run the scripts from the application directory after the
[catalog setup](../../README.md#quick-setup-with-scripts).

```console
./.scripts/test/all.sh qemu.x86_64
./.scripts/test/all.sh
```

The suite builds both architectures for QEMU, Firecracker and Xen. It runs
QEMU on both architectures and Firecracker where the target matches the host
architecture and KVM is accessible. Xen is build-tested by this suite. The
optional target limits the suite to one configuration.

The wrapper checks the guest console for `Hello, world!`. It gives the run
script 180 seconds by default, including Docker image preparation. Set
`RUBY_HELLO_TEST_TIMEOUT` to a longer duration if the first pull is slow.
Logs are stored in `./.scripts/test/log/`.
