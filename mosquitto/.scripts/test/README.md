# Testing Mosquitto on Unikraft

These are companion instructions to the main instructions in the [`README`](../../README.md).
Use these scripts to test Mosquitto on Unikraft.
They need the Mosquitto clients (`mosquitto_pub` and `mosquitto_sub`), from the `mosquitto-clients` package on Debian/Ubuntu, or the `mosquitto` package on Arch and Fedora.

**Note**: Run scripts from the application directory.

Use the `all.sh` script to test all builds and all available runs:

```console
./.scripts/test/all.sh
```

The command prints out a summary of the passed or failed tests.
The `arm64` and Xen targets are only built, not run.

Logs are stored in the `./.scripts/test/log/` directory.

Use the `single.sh` script to only run a query test for a running instance.
That is, first run the instance, e.g:

```console
./.scripts/run/qemu.x86_64
```

And then query it with the `single.sh` script:

```console
./.scripts/test/single.sh
```

It publishes a retained message to `172.44.0.2:1883`, reads it back with a new subscriber, then clears it.
