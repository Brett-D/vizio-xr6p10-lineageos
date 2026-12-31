# Build, flash, and restore

This is a 32-bit Android 9 (Pie) development project for the Vizio XR6P10. The 64-bit work is separate and unverified. No stock images or proprietary Vizio/Qualcomm blobs are distributed here. A full ROM cannot be offered for download without explicit redistribution rights for everything it contains.

## What you must provide

- A stock XR6P10 device that you own and can back up.
- The original stock/vendor firmware or blobs from that device. Do not obtain them from a public mirror of unknown provenance.
- A working recovery appropriate for the exact model and boot mode.
- A computer with Android Platform Tools (`adb` and `fastboot`), sufficient storage for backups, and a way to verify SHA-256 hashes.

Do not publish serial numbers, Wi-Fi/Bluetooth identifiers, calibration files, raw backups, or any data recovered from the device. Keep those private and keep a second offline copy of backups.

## Before flashing

1. Confirm the device is an XR6P10 and record its current partition layout and boot mode privately.
2. Back up the original device before attempting any changes. Preserve the original recovery, boot, and system images, and do not overwrite the only copy.
3. Confirm that any proposed image is explicitly compatible with the exact hardware revision and boot mode. Do not assume the 32-bit Pie state is interchangeable with the 64-bit draft.
4. Verify an asset's published SHA-256 before using it. An unpublished or unverified asset is not a release.
5. Keep the stock recovery and a known-good way to restore the device available before flashing an experimental image.

## Reproducible ROM boundary

Source patches and build recipes can be published; a built ROM that embeds proprietary stock/vendor files cannot be published merely because it was built locally. Any public recipe must have an explicit step for the user to extract required files from their own stock device, and must not check those files into Git. The absence of a full ROM release does not mean a ROM is available from another link or embedded in a source archive.

Follow the [full build recipe](../source/build/BUILD.txt) and its [pinned manifest](../source/build/lineage-16.0-resolved.xml). It includes the exact upstream revisions, device/kernel/vendor patch snapshots, private stock extraction, feature flags and image checks. The [GitHub Actions guide](ci.md) explains public validation and the opt-in self-hosted build. For device patch replay on Windows, use `git am --keep-cr` to preserve upstream CRLF context in the first patch; the public validator does this automatically.

## Artifact and license status

| Local development item | Status |
| --- | --- |
| Pie boot `7d52cf60a629702b0828193edad4c7b0ca3097baedb34c51a51a193ef73939ac` | Installed touch-boost `4bace50` boot; not a published asset. |
| System-only audio `9353c970` | Installed primary-only system; not a published asset. The sibling `4bace50` system is superseded. |
| High-fidelity `6bac579` | Experimental hold; not installed and not a release. |
| Standalone launcher and Settings APKs | Not published here unless their source and redistribution rights are verified. |
| TWRP `p21`, hash `f4e727b415f8cb48b79064b6878d5c2a643f888a4ede077a4bb2f64673369bd9` | Current tablet recovery hash reported by development; redistribution is not authorized by that hash alone. |

The recovery image must not be uploaded solely because TWRP is open source. The exact recovery source, device configuration, kernel source and corresponding GPL source/rights must be verified, and proprietary blobs must not be redistributed without explicit rights. The same policy applies to any other binary, including APKs and ROMs.

## Working TWRP: scope and prerequisites

The development tablet's TWRP `p21` image is identified by SHA-256
`f4e727b415f8cb48b79064b6878d5c2a643f888a4ede077a4bb2f64673369bd9`.
This hash is provenance only, not a download or permission to redistribute.
The standalone Omni/TWRP build and Pie's own recovery target are different;
do not flash Pie's `recovery.img` as TWRP. The public device base is
`9735ec4bc22907347f4a9951ba5f833dd1a1563a`, and its
[Omni device configuration](https://github.com/deadman96385/android_device_vizio_XR6P10/blob/android-6.0/BoardConfig.mk)
selects `device/vizio/XR6P10/kernel`, a prebuilt stock kernel. The public
base is not proof that this is the exact kernel used in `p21`.

An older [AndroidFileHost listing](https://androidfilehost.com/?fid=1899786940962574376)
names `XR6P10-TWRP.zip`, uploaded by `deadman96385` on 2019-09-02, 12.7 MB,
MD5 `7abffe2eaafac02e81fd26c17f54b306`. The corresponding
[XDA thread](https://xdaforums.com/t/rom-twrp-root-vizio-smartcast-tablets.3984337/)
is historical context, not a permission grant. The listing supplies no
SHA-256, license or source manifest and does not establish that the ZIP
contains the same image as `p21`; do not assume compatibility or rehost it.

Use an already-known-compatible recovery, a trusted recovery backup from the
same device, or a separately verified source build. Do not write TWRP to the
recovery partition just to try it; the tablet's stock bootloader does not
provide a safe generic fastboot test path. The separate ARM64 `lk2nd` test is
not required for Pie and is not a public TWRP replacement.

## Backup before flashing

1. Use TWRP **Backup** to save boot, recovery, system and, if desired, data
   (userdata) and cache from the same device. Use a destination outside the
   tablet if possible. Check completion and copy the backup off-device; keep
   a second private copy. A normal TWRP filesystem backup is useful for
   restore but is not a raw stock system input for the ROM assembler.
2. For a raw backup on a rooted Android device, use a known-good recovery or
   an already-authorized root method. Confirm the by-name block paths on your
   own device, do not use `/dev/block/mmcblk0` blindly, and use a stable USB
   connection. Example from a trusted shell (files stay on your computer):

   ```sh
   adb devices
   adb shell
   su
   ls -l /dev/block/bootdevice/by-name/boot /dev/block/bootdevice/by-name/recovery /dev/block/bootdevice/by-name/system
   exit
   exit
   adb shell "su -c 'dd if=/dev/block/bootdevice/by-name/boot bs=1M'" > boot.img
   adb shell "su -c 'dd if=/dev/block/bootdevice/by-name/recovery bs=1M'" > recovery.img
   adb shell "su -c 'dd if=/dev/block/bootdevice/by-name/system bs=1M'" > system.img
   ```

   `adb shell` is not binary-safe on every host; if it inserts CRLF or
   otherwise alters bytes, use `adb exec-out` with a compatible, verified
   binary-safe command instead, or back up from TWRP to external storage.
   Check lengths and hashes against a second read before trusting a backup.
   Never post serials, Wi-Fi/Bluetooth identifiers, calibration, `persist`,
   factory partitions or backups.
3. Keep stock recovery separately and know how to restore it before changing
   recovery. A recovery image is not a replacement for the stock bootloader.
4. Use TWRP's ADB option only when available and authorized. If `adb devices`
   reports `unauthorized` or `offline`, stop; do not assume `fastboot` is a
   fallback. If the stock Android `adb` is unavailable, use a known-good
   recovery and its backup UI, not an untested bootloader command.

## Flash Pie: clean or dirty

1. Build locally using the [ROM assembler](assemble-rom.md). Verify
   `SHA256SUMS` and the expanded system hash from
   [ARTIFACTS.txt](../source/build/ARTIFACTS.txt) if comparing to the
   historical installed build. Rebuilt images need not be byte-identical.
   `boot.img` and `system.img` must be the matching pair from the same
   build; do not mix the `6bac579` hold or the superseded `4bace50` system.
2. **Dirty install:** only for an already-working compatible Pie install.
   Preserve `userdata` and do not format it. Install `boot` and `system`
   from the matching pair; do not use a generic `-w` or factory-reset flag.
   A dirty install from stock Android 6 or an unrelated ROM is not supported.
3. **Clean install:** for a first migration from stock or if dirty install
   failed, back up and copy off-device any wanted data, then use TWRP
   **Wipe > Advanced Wipe** to select only `Data`/`userdata` and `Cache`
   (when present). Do not select `System` in a wipe operation when flashing
   a separate system image; do not select `Internal Storage` if it is the
   only copy of your backup. Do not format `persist`, factory partitions or
   the bootloader. Reinstall the matching boot/system pair.
4. **Stock bootloader fastboot:** do not use it as a general flashing path.
   The tested XR6P10 stock bootloader reports `unknown command` for `boot`,
   `continue` and `reboot`; it is not a verified `fastboot flash` interface.
   Do not run `fastboot flash boot`, `fastboot flash system`,
   `fastboot flash recovery`, `fastboot -w`, `fastboot erase`,
   `fastboot oem unlock` or `fastboot reboot-recovery` against the stock
   bootloader as a workaround. `reboot-recovery` can persist a recovery flag
   in `misc`. Do not write `aboot`, `sbl1`, `tz`, `hyp`, `rpm`, `modem`,
   `persist`, `config`, `fsg`, `modemst1`, `modemst2`, `fsc` or other
   bootloader/factory partitions. Never flash an XR6M10 or unrelated
   device image.
5. **TWRP install route:** with a known-compatible TWRP already installed
   and working, use `adb shell` to inspect its `by-name` mappings and use
   TWRP's **Install > Install Image** for `boot.img` and `system.img`,
   selecting only `Boot` and `System` respectively, if that TWRP build
   exposes those options and supports your exact image format. Alternatively,
   copy the locally built images to a trusted external destination and use
   TWRP's image install UI from there. Do not use `adb sideload` for bare
   images: it expects a flashable update ZIP and no such ZIP is published.
6. After flashing, read back the affected partitions and compare the expected
   bytes or hashes if supported. Reboot once; if it cannot boot, return to
   known-good TWRP and restore the saved boot/system, not a random image.
   Keep the charger connected if safe and stop on repeated failures.

## Restore

- Boot the known-compatible TWRP from the same device. Select **Restore** and
  the backup from that exact tablet and revision; restore only changed
  partitions. If you saved raw images instead, restore with the same
  verified tool/procedure that created them and confirm hashes afterward.
- If recovery itself was changed, restore the saved original recovery from
  a known-good path before rebooting. Do not restore a recovery image from
  another tablet or revision. Preserve a second offline copy of backups.
- If TWRP is unavailable and the stock bootloader fastboot is unsupported,
  stop. Do not attempt to recover by flashing bootloader partitions or
  trying generic Qualcomm EDL procedures. Consult the recorded device
  revision and get a verified recovery method first.
