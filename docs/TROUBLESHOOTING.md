# Troubleshooting

Always start with the build log:

```bash
ls -lt out/build-*.log | head
grep -nE 'FAILED:|error:|Error [0-9]|ninja: build stopped' out/build-*.log | tail -50
```

## Common failures

| Symptom | Cause | Fix |
| --- | --- | --- |
| `No such file or directory: vendor/lineage-priv/keys/keys.mk` | The device tree hardcodes the LineageOS key path. | Run `./scripts/patch.sh`; it is also run by `sync.sh`. |
| `Invalid lunch combo: lineage_psyche-cp2a-userdebug` | `build/envsetup.sh` was not sourced, the platform branch changed, or the product name is wrong. | `source build/envsetup.sh; lunch lineage_psyche-cp2a-userdebug`; run `print_lunch_menu` to list combos. |
| `repo: command not found` | `~/.local/bin` is not in `PATH`. | `export PATH="$HOME/.local/bin:$PATH"` or rerun `./scripts/init.sh`. |
| `fatal: couldn't find remote ref` for a GitLab project | Network/proxy issue or GitLab rate limiting. | Retry `repo sync --force-sync vendor/xiaomi/psyche vendor/xiaomi/camera`. |
| `Killed` during compilation, `signal 9` | Out of RAM or swap. | `EVO_JOBS=8 ./scripts/build.sh`; add 16-32 GiB swap; close other apps. |
| `No space left on device` | AOSP + ccache exceeded the disk. | Free space, `ccache -C`, or move `EVO_TREE` to a larger disk. |
| `java.lang.OutOfMemoryError` | Host JVM heap too small. | `export _JAVA_OPTIONS="-Xmx8g"` and reduce `EVO_JOBS`. |
| `ninja: build stopped: subcommand failed` | The real error is earlier. | Search the log for the first `FAILED:` block, not the last line. |
| `error: external/...` after a platform sync | Upstream `cnb` moved under the pinned device stack. | `repo sync` again; if it persists, discuss/pin the platform manifest (see `docs/MAINTENANCE.md`). |
| `FAILED: .../vendor.img` near 99% | Super partition size, missing blob, or SELinux label. | Check the first failing command in the log; verify `vendor/xiaomi/psyche` synced completely. |
| `adb: sideload connection failed` | Old platform-tools or recovery not in sideload mode. | Update platform-tools; choose **Apply from ADB** again; use a USB 2.0 port. |
| `fastboot: error: Command failed` | Bootloader locked, wrong slot, bad cable, or image too large. | `fastboot devices`; check unlock status; try another cable/port. |

## Clean rebuild

Before a clean rebuild, keep the sync:

```bash
source build/envsetup.sh
lunch lineage_psyche-cp2a-userdebug
m clean
./scripts/build.sh
```

A full `repo sync --force-sync` is slower and only needed when a project is
corrupt. `sync.sh` restores the pinned commits and re-applies the keys patch.

## Capture a useful report

```bash
repo manifest -r -o /tmp/psyche-manifest-$(date +%F).xml
git -C device/xiaomi/psyche log -1 --oneline
sha256sum out/target/product/psyche/EvolutionX-*.zip
tail -n 200 out/build-*.log
```

Do not paste signing keys, `vendor/evolution-priv/keys`, or personal
account tokens into a bug report.
