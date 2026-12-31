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

## Recovery

Restore from a known-good backup with the same procedure and tools used to create it, only after confirming the target partition and device. Do not flash a backup from a different device or revision. A TWRP image is not itself a stock-recovery replacement; preserve the original recovery separately and verify compatibility before installing TWRP.

1. In TWRP, use **Backup** to select the partitions you intend to change and a backup destination outside the tablet if possible. Confirm the backup completed and copy it off-device; do not share it.
2. For a locally built Pie image, verify the sparse and expanded system hashes in [ARTIFACTS.txt](../source/build/ARTIFACTS.txt), then confirm the image layout and the exact device revision.
3. If your exact device exposes compatible fastboot, the following commands flash only boot and system. Do not add `-w` or erase userdata; do not substitute an unrelated recovery image.

   ```sh
   fastboot devices
   fastboot getvar product
   fastboot flash boot boot.img
   fastboot flash system system.img
   fastboot reboot
   ```

4. If fastboot is unavailable or reports a different product, stop. Use the recovery method verified for your exact tablet instead; the project does not assume all XR6P10 revisions share a bootloader.
5. To restore, boot into the known-compatible recovery, select the backup from that same device, restore only the partitions changed, and reboot. Keep a separate stock recovery and a known-good boot path available if recovery itself was changed.
