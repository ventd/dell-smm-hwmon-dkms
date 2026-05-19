# dell-smm-hwmon (out-of-tree)

Out-of-tree / DKMS build of the in-tree Linux `dell-smm-hwmon` driver, maintained for the [ventd](https://github.com/ventd/ventd) fan-control daemon so that fixes and instrumentation can be shipped to users without waiting on a stable-kernel backport.

The driver is an unmodified copy of `drivers/hwmon/dell-smm-hwmon.c` from upstream Linux — see `UPSTREAM_SHA` for the exact source commit. Local patches (when present) are documented under `patches/`.

## Build

```sh
make build           # one-shot build against the running kernel
sudo make install    # install module into /lib/modules
```

## DKMS

```sh
sudo make dkms/install
sudo make dkms/clean   # uninstall
```

## License

GPL-2.0-or-later (matches upstream `dell-smm-hwmon.c`).
