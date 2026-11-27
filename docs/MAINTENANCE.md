# Maintaining the psyche build

## Branch map

| Purpose | Repository | Branch |
| --- | --- | --- |
| Evolution X platform (Android 17) | `Evolution-X/manifest` | `cnb` |
| Evolution X platform (Android 16) | `Evolution-X/manifest` | `bka` |
| psyche device tree (EvoX 17 bringup) | `xiaomi-psyche-dev/android_device_xiaomi_psyche` | `bq2` |
| Shared SM8250 device tree | `xiaomi-psyche-dev/android_device_xiaomi_sm8250-common` | `lineage-24.0` |
| Kernel | `xiaomi-psyche-dev/android_kernel_xiaomi_sm8250` | `lineage-24.0` |
| Shared vendor | `xiaomi-psyche-dev/proprietary_vendor_xiaomi_sm8250-common` | `lineage-24.0` |
| psyche vendor | `mtkpapa/proprietary_vendor_xiaomi_psyche` (GitLab) | `lineage-24.0` |
| MIUI camera | `mtkpapa/vendor_xiaomi_camera` (GitLab) | `aosp-16` |

`cnb` is Android 17 / target release `cp2a`. If Evolution X opens a new
platform branch, update `EVO_MANIFEST_BRANCH` and `EVO_TARGET_RELEASE` in
`scripts/lib.sh`, then rebuild and test before publishing.

## Updating a pinned project

1. Find the new commit:

```bash
git ls-remote https://github.com/xiaomi-psyche-dev/android_device_xiaomi_psyche refs/heads/bq2
git ls-remote https://github.com/xiaomi-psyche-dev/android_device_xiaomi_sm8250-common refs/heads/lineage-24.0
```

2. Edit the `revision` in `local_manifests/evolution_psyche.xml`.
3. Re-sync and verify:

```bash
rm -rf .repo/local_manifests/evolution_psyche.xml  # optional, sync.sh installs it
./scripts/sync.sh
./scripts/verify.sh
```

4. Build, test calls/data/Wi-Fi/Bluetooth/camera/fingerprint, then commit.

Do not update one half of a pair blindly. The device tree, common tree,
vendor, kernel, and hardware/xiaomi must be tested together.

## Freeze the platform for a release

Device projects are already pinned by SHA. The platform manifest still
tracks the `cnb` branch, so a later sync can move it. After a successful
build, snapshot the complete manifest:

```bash
repo manifest -r -o snapshots/manifest-$(date +%F).xml
git add snapshots/
```

To rebuild that release later, restore the snapshot into the tree's
`.repo/manifests` and `repo sync` (or use `repo init -m`). Keep the
snapshot in the release notes.

## Release checklist

- [ ] `./scripts/check-host.sh` passes.
- [ ] `./scripts/sync.sh` passes and `./scripts/verify.sh` reports all pins OK.
- [ ] `./scripts/patch.sh` applied (no `vendor/lineage-priv/keys` line).
- [ ] Build succeeds; zip passes `unzip -t`.
- [ ] Clean flash tested: boot, calls, mobile data, Wi-Fi, Bluetooth, NFC, camera, fingerprint, face unlock, charging.
- [ ] Dirty flash/update from the previous build tested.
- [ ] OTA JSON generated with correct size, MD5, SHA256, and HTTPS URL.
- [ ] Signing keys backed up offline; `vendor/evolution-priv/keys` never committed.
- [ ] Changelog and manifest snapshot committed.

## Signing keys

Never commit `vendor/evolution-priv/keys` or the generated `releasekey`,
`platform`, `shared`, `media`, `networkstack`, `sdk_sandbox`, `bluetooth`
keys. They are the identity of the ROM. Losing them means existing users
cannot take OTA updates without a data wipe.

The `keys.sh` template is cloned from
`Evolution-X/vendor_evolution-priv_keys-template`; generating keys is a
one-time operation per maintainer.
