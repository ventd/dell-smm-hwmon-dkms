# ventd downstream fork

This is the [ventd](https://github.com/ventd/ventd) project's downstream packaging of `dell-smm-hwmon` — the in-tree Linux driver for Dell laptops' SMM BIOS fan/temp interface. Upstream is `drivers/hwmon/dell-smm-hwmon.c` in `torvalds/linux` (maintained by Pali Rohár and Armin Wolf).

ventd ships this fork because three upstream issues make the in-tree driver hostile to a fan-control daemon on most Dell hardware. The patches are small and intended to be upstreamed to LKML.

## What this fork adds over upstream

The patch set against upstream is intentionally minimal so we can keep rebasing cleanly when the in-tree driver changes. The ventd-specific changes live on the `ventd` branch:

1. **`fix: distinguish EOPNOTSUPP from EINVAL in dell_smm_call()`** — upstream collapses two distinct SMM rejection modes into `-EINVAL` (function-unimplemented vs argument-rejected). Without this distinction, graceful fallback is impossible to express. Foundation for fix #2.
2. **`fix: pwm_enable=2 (auto restore) no longer EINVAL on non-whitelist Dells`** — upstream's auto-restore fallback calls `i8k_set_fan(channel, I8K_FAN_AUTO)`, which BIOS rejects on every Dell *not* in `i8k_whitelist_fan_control` (most Latitudes, Inspirons, Vostros). Fall back to `set_fan(i8k_fan_max)` — the same safe-overheat value the manual-mode guard already uses.
3. **`fix: pwm_enable=1 (manual) no longer slams fan to i8k_fan_max`** — upstream's defensive "set fan to max so it doesn't overheat if userspace forgets to write pwm_input" causes an audible fan spike on every manual-mode transition for daemons that immediately write their target PWM. Make the SMM-layer side-effect a no-op; the fan keeps its prior BIOS-driven speed if userspace never follows up.

That's the whole patch set. Anything else of broad value gets sent upstream to LKML first.

## How ventd uses this fork

The DKMS module installs into `/lib/modules/$(uname -r)/updates/dkms/`, which `depmod` prefers over `/kernel/drivers/hwmon/`. The in-tree driver remains on disk; the OOT version simply wins at module-load time. No blacklist drop-in is needed (and would be wrong — same module name, same DMI aliases).

ventd's installer pins to a specific tag of this repo and fetches the source via the per-driver release mechanism baked into the `ventd` binary (`internal/hwmon/autoload.go: knownDriverNeeds["dell_smm"]`). Once unpacked, ventd's preflight runs `dkms install`, the new module overrides the in-tree one on next boot (or on explicit `modprobe -r dell_smm_hwmon && modprobe dell_smm_hwmon`).

If you're not a ventd user and just want a patched in-tree driver, build from this repo's `ventd` branch with `make build && sudo make install`, or `sudo make dkms/install` for a persistent install.

## Syncing with upstream

```sh
# Upstream source is torvalds/linux drivers/hwmon/dell-smm-hwmon.c.
# Pull fresh source onto main (verbatim), then rebase ventd:
git checkout main
# Update dell-smm-hwmon.c, include/uapi/linux/i8k.h, UPSTREAM.rst from
# the new linux release and refresh UPSTREAM_SHA.
git commit -am "sync: torvalds/linux @ <new-sha>"
git checkout ventd
git rebase main
```

Tag new ventd releases off the `ventd` branch as `v<kernel-major.minor.patch>-ventd.<n>`.
