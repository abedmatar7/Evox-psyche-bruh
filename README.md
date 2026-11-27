# Evolution X 17 for the Xiaomi 12X (psyche)

A reproducible build workspace for **Evolution X 17.0 (Android 17)** on the
Xiaomi 12X — codename **psyche**, Snapdragon 870 (SM8250), model 2112123AG.

This repository is deliberately small. It is **not** an AOSP checkout. It
contains the pinned local manifest for every device-specific project, the
compatibility patch that makes the tree build against Evolution X's signing
layout, and scripts to initialize, sync, build, sign, and publish the ROM.

> **Build status**
>
> The device stack is aligned with the published
> `EvolutionX-17.0-20260912-psyche-12.1-Unofficial.zip` build, with the
> 2026-09-17 FOD overlay fix from the device tree. Platform projects track
> Evolution X `cnb` (verified 2026-11-27 at `91aacbd`).
>
> The manifest and scripts are statically validated. A full ROM build needs a
> Linux host with several hundred GiB free and was **not** executed in the
> Windows workspace where this repository was prepared. Treat the first build
> as a bring-up: verify calls, data, Wi-Fi, Bluetooth, NFC, camera, fingerprint,
> and face unlock before publishing.

## Pinned stack

| Project | Path | Revision | Commit date |
| --- | --- | --- | --- |
| psyche device tree (`bq2`) | `device/xiaomi/psyche` | [`25b1977`](https://github.com/xiaomi-psyche-dev/android_device_xiaomi_psyche/commit/25b1977746f12eb4fd7eaff5de805db960491270) | 2026-09-17 |
| SM8250 common device tree | `device/xiaomi/sm8250-common` | [`d86f3fa`](https://github.com/xiaomi-psyche-dev/android_device_xiaomi_sm8250-common/commit/d86f3fac89714512b2a850a20db152232f633805) | 2026-09-12 |
| Xiaomi hardware interfaces | `hardware/xiaomi` | [`e0b0fa0`](https://github.com/xiaomi-psyche-dev/android_hardware_xiaomi/commit/e0b0fa0cf9b5a5c5f174a1c3a6e8d63cc361c1d1) | 2026-09-01 |
| Kernel (4.19 Kona) | `kernel/xiaomi/sm8250` | [`559d3b2`](https://github.com/xiaomi-psyche-dev/android_kernel_xiaomi_sm8250/commit/559d3b2e15ae0eea53c264fd20a71fd8c351f4a3) | 2026-08-26 |
| SM8250 common vendor | `vendor/xiaomi/sm8250-common` | [`29fffed`](https://github.com/xiaomi-psyche-dev/proprietary_vendor_xiaomi_sm8250-common/commit/29fffeddca237747e21f21ec498777c068e71c94) | 2026-08-18 |
| psyche vendor (GitLab) | `vendor/xiaomi/psyche` | [`aacc837`](https://gitlab.com/mtkpapa/proprietary_vendor_xiaomi_psyche/-/commit/aacc83767d3293f7b70cd6cc74b05b9d942ac0ce) | 2026-02-05 |
| MIUI camera (GitLab) | `vendor/xiaomi/camera` | [`3334400`](https://gitlab.com/mtkpapa/vendor_xiaomi_camera/-/commit/3334400326fd2f408b794642ba750cb0e03c796e) | 2026-02-01 |

The platform is `Evolution-X/manifest`, branch `cnb`, target release `cp2a`.
Every device project is pinned to a full commit SHA in
`local_manifests/evolution_psyche.xml`.

## Requirements

| Resource | Minimum | Recommended |
| --- | --- | --- |
| OS | Ubuntu 22.04/24.04 x86_64 (or WSL2) | Native Ubuntu 24.04 |
| CPU | 8 cores | 16+ cores |
| RAM | 16 GiB | 32 GiB |
| Swap | 16 GiB if RAM < 32 GiB | 32 GiB |
| Disk | 250 GiB free | 500 GiB NVMe |
| Time | 3-5 h first build | 1.5-3 h with ccache |

AOSP does not build natively on Windows. Use Linux, or WSL2 with the tree
inside the Linux filesystem (not `/mnt/c`).

### Ubuntu packages

```bash
sudo apt-get update
sudo apt-get install -y \
  bc bison build-essential ccache curl flex git git-lfs gnupg gperf \
  imagemagick lib32z1-dev libc6-dev-i386 libelf-dev libgl1-mesa-dev \
  libncurses-dev libssl-dev libxml2-utils lz4 lzop pngcrush rsync \
  schedtool squashfs-tools xsltproc unzip zip zlib1g-dev
```

If your distribution has different 32-bit package names, install the
equivalent AOSP host dependencies. `./scripts/check-host.sh` verifies the
important ones.

## Quick start

```bash
git clone https://github.com/YOUR_ACCOUNT/evolutionx-psyche.git
cd evolutionx-psyche

./scripts/check-host.sh   # host, disk, RAM, tools
./scripts/init.sh         # repo init + local manifest
./scripts/sync.sh         # ~200 GiB download; applies the patch; verifies pins
./scripts/build.sh        # lunch + m evolution; checks the zip
```

The default tree is `$HOME/evolutionx-psyche`. Override it for any command:

```bash
EVO_TREE=/mnt/android/evo ./scripts/init.sh
EVO_TREE=/mnt/android/evo ./scripts/sync.sh
EVO_TREE=/mnt/android/evo ./scripts/build.sh
```

If you already have a synced tree and only want to install this manifest:

```bash
cp local_manifests/evolution_psyche.xml \
  "$EVO_TREE/.repo/local_manifests/evolution_psyche.xml"
repo sync -c -j"$(nproc)" --force-sync
./scripts/patch.sh
./scripts/verify.sh
```

## What the scripts do

| Script | Purpose |
| --- | --- |
| `scripts/check-host.sh` | Checks Linux, x86_64, tools, free disk, RAM/swap, inotify limit. |
| `scripts/init.sh` | Installs the `repo` launcher if needed, runs `repo init -b cnb --git-lfs`, installs the local manifest. |
| `scripts/sync.sh` | `repo sync -c --force-sync`; then applies the patch and verifies every pinned SHA. |
| `scripts/patch.sh` | Removes the device tree's hardcoded `vendor/lineage-priv/keys/keys.mk` include. |
| `scripts/verify.sh` | Compares each checkout's `HEAD` with the manifest pin and checks required files. |
| `scripts/keys.sh` | Clones the Evolution X keys template and generates signing keys. |
| `scripts/build.sh` | Sources `envsetup.sh`, lunches `lineage_psyche-cp2a-userdebug`, runs `m evolution`, checks the zip. |
| `scripts/ota.sh` | Builds `ota/psyche.json` with size, MD5, SHA256, and the download URL. |

### Why the patch is required

The `bq2` device tree contains:

```make
# Inherit keys
$(call inherit-product, vendor/lineage-priv/keys/keys.mk)
```

That path is a LineageOS private-keys path, not Evolution X's
`vendor/evolution-priv/keys`. On a clean Evolution X checkout the file does
not exist, and `inherit-product` is a fatal parse error. Evolution X already
includes `vendor/evolution-priv/keys/keys.mk` optionally in
`vendor/lineage/config/evolution.mk`. The patch removes the duplicate hard
include, so unofficial builds work and official builds still sign correctly.

## Signing

Unofficial builds use the AOSP test keys. For release builds:

```bash
./scripts/sync.sh
./scripts/keys.sh
EVO_BUILD_TYPE=Official ./scripts/build.sh
```

`keys.sh` generates the keys under `$EVO_TREE/vendor/evolution-priv/keys`
using the official Evolution X template. Back that directory up offline;
never commit it. Losing the keys breaks OTA updates for existing users.

## Output

```text
out/target/product/psyche/EvolutionX-17.0-YYYYMMDD-psyche-12.4-Unofficial.zip
out/target/product/psyche/EvolutionX-17.0-YYYYMMDD-psyche-12.4-Unofficial.zip.sha256sum
```

The version suffix comes from Evolution X `config/version.mk`; it is `12.4`
at the time of writing and will change when upstream bumps it. The zip
contains the ROM; `boot.img`, `dtbo.img`, and `vendor_boot.img` are in the
same directory.

## OTA metadata and publishing

Upload the zip to HTTPS storage, then:

```bash
./scripts/ota.sh \
  out/target/product/psyche/EvolutionX-17.0-YYYYMMDD-psyche-12.4-Unofficial.zip \
  https://downloads.example.com/psyche/EvolutionX-17.0-YYYYMMDD-psyche-12.4-Unofficial.zip \
  "Your Name" yourgithub
```

This writes `ota/psyche.json` in the format used by the Evolution X Updater:
one `response` entry with `oem`, `device`, `filename`, `download`,
`timestamp`, `md5`, `sha256`, `size`, `version`, `buildtype`, and
`initial_installation_images`. Host the JSON at a stable URL and point your
Updater/OTA configuration at it.

## Flashing

See [`docs/FLASH.md`](docs/FLASH.md) for the exact fastboot and recovery
commands, firmware requirements, first-install data wipe, and update
procedure.

Short version:

```bash
fastboot flash boot boot.img
fastboot flash dtbo dtbo.img
fastboot flash vendor_boot vendor_boot.img
fastboot reboot recovery
# Format data on first install, then Apply update -> Apply from ADB:
adb sideload EvolutionX-17.0-YYYYMMDD-psyche-12.4-Unofficial.zip
```

## Updating and reproducibility

See [`docs/MAINTENANCE.md`](docs/MAINTENANCE.md). The short rule: update the
device tree, common tree, vendor, kernel, and `hardware/xiaomi` together,
then run `./scripts/sync.sh` and `./scripts/verify.sh`. Device projects are
pinned; the platform still tracks `cnb`. After a good build, snapshot the
full platform manifest with `repo manifest -r`.

## Repository layout

```text
local_manifests/evolution_psyche.xml   pinned device stack
patches/                               compatibility patches
scripts/                               check, init, sync, patch, verify, keys, build, ota
docs/                                  flashing, troubleshooting, maintenance
ota/psyche.json.example                Updater JSON shape
.github/workflows/validate.yml         XML + shellcheck CI
```

## Notes

- This is an **unofficial** build. Do not present it as an official Evolution X
  release unless you have been granted maintainer status.
- The proprietary blobs are fetched from public mirrors; they are not
  redistributed in this repository. Make sure you have the right to
  redistribute any build you publish.
- The bootloader must be unlocked. Never relock it with custom AVB keys.
- The build is only as reproducible as the upstream platform branch; pin a
  `repo manifest -r` snapshot for releases.

## Credits

Device trees and blobs: [mtkpapa](https://github.com/mtkpapa) and
[xiaomi-psyche-dev](https://github.com/xiaomi-psyche-dev). Platform:
[Evolution X](https://github.com/Evolution-X), based on
[LineageOS](https://github.com/LineageOS) and AOSP. Kernel and vendor work
include contributions from the SM8250 community.
