# Testing Bincompat C HTTP server on Unikraft

These are companion instructions to the main instructions in the [`README`](../../README.md) and to the scripted run instructions in the [`.scripts/README`](../README.md).
Use these scripts to test the bincompat C HTTP server on Unikraft.

**Note**: Run scripts from the application directory.

Use the `all.sh` script to test all builds and all available runs:

```console
./.scripts/test/all.sh
```

Logs are stored in the `./.scripts/test/log/` directory.

The run tests start the virtual machine in the background (via `setsid`) and use `sudo` to set up networking and to start QEMU.
`sudo` cannot ask for a password in the background, so you need to be able to run `sudo` without a password.
