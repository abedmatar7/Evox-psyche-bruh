# Flashing Evolution X on the Xiaomi 12X (psyche)

> **Read this first.** These instructions are only for the Xiaomi 12X
> (`psyche`, model 2112123AG). Flashing the wrong image, locking the
> bootloader with custom keys, or mixing firmware can hard-brick the phone.
> You need an unlocked bootloader and a full backup.

## 1. Requirements

- Xiaomi 12X (`psyche`) with an **unlocked bootloader**.
- Linux, macOS, or Windows with Android platform-tools (`adb`, `fastboot`).
- The build outputs from `out/target/product/psyche/`:
  - `boot.img`
  - `dtbo.img`
  - `vendor_boot.img`
  - `EvolutionX-17.0-YYYYMMDD-psyche-*.zip`
- A USB cable that supports data, not a charge-only cable.
- 60-80% battery.

## 2. Firmware

The device tree is built against the Xiaomi firmware fingerprint
`Xiaomi/psyche_global/psyche:13/TKQ1.221114.001/V816.0.8.0.TLDMIXM`.
Before the first install, flash a complete, recent `psyche` firmware
package for your region (Global/EEA/China) with MiFlash or the official
fastboot package. Do not mix firmware from different regions if you rely
on VoLTE, VoWiFi, or carrier aggregation.

The ROM zip contains system, product, system_ext, vendor, and odm. It does
**not** contain the bootloader, modem, xbl, or other firmware partitions.

## 3. Enter fastboot

```bash
adb devices
adb reboot bootloader
# or: power off, then hold Power + Volume Down
fastboot devices
```

If `fastboot devices` is empty, install/update platform-tools and try a
different USB port (prefer USB 2.0 on the host).

## 4. Flash the boot images

From the directory that contains the images:

```bash
fastboot flash boot boot.img
fastboot flash dtbo dtbo.img
fastboot flash vendor_boot vendor_boot.img
fastboot reboot recovery
```

If `fastboot reboot recovery` is not supported by your bootloader, run
`fastboot reboot` and immediately hold **Power + Volume Up** until the
Evolution X recovery appears.

## 5. First install: format data, then sideload

Switching from MIUI/HyperOS or another ROM requires a data wipe because the
signing keys and encryption state change.

1. In Evolution X recovery, choose **Factory reset** →
   **Format data/factory reset** and confirm (type `yes` if asked).
2. Choose **Apply update** → **Apply from ADB**.
3. On the host:

```bash
adb devices
adb sideload EvolutionX-17.0-YYYYMMDD-psyche-12.4-Unofficial.zip
```

4. When sideload finishes, choose **Reboot system now**.

Do **not** flash the ROM zip with `fastboot flash`; it is a recovery
sideload package.

## 6. First boot

First boot can take 5-10 minutes. The phone may reboot once while
finalizing the update. Do not unplug it or force power-off during this
window.

## 7. Updates

For an update of the same ROM:

1. Flash the matching `boot.img`, `dtbo.img`, and `vendor_boot.img`.
2. Boot recovery, choose **Apply update** → **Apply from ADB**, and
   sideload the new zip.
3. Do **not** format data for a normal update.

If you use the Updater app, install the OTA it offers; it uses the same
package and signing keys.

## 8. Restore stock

If you need to go back, flash a complete official `psyche` fastboot ROM
with MiFlash in **clean all** mode. Do not relock the bootloader until the
phone boots stock and you have verified the firmware.

## 9. Never do this

- Do not run `fastboot flashing lock` on a custom-key build. The bootloader
  will reject the unsigned images and may leave the phone unusable.
- Do not flash `boot.img` from another device or another ROM.
- Do not skip the matching `vendor_boot.img` on a VAB device.
- Do not mix a 12X (`psyche`) zip with a 12 (`cupid`) or 12S (`mayfly`) zip.
