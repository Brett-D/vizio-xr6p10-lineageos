# vizio-xr6p10-lineageos

Unofficial Vizio XR6P10 LineageOS and TWRP development, build instructions, and recovery documentation.

This repository publishes open-source development work and reproducible instructions. It does **not** distribute Vizio or Qualcomm proprietary firmware, stock images, private calibration, or a complete flashable ROM that embeds those materials. Users must provide the stock firmware from their own device. The status of individual release assets is documented separately; a source checkout alone is not a flashable ROM.

## Current development state

The current verified state is the 32-bit Android 9 (Pie) development path. The 64-bit draft is separate and is not a verified replacement. Do not flash the 64-bit draft based on this repository's 32-bit status.

The installed Pie boot comes from touch-boost `4bace50`, with SHA-256 `7d52cf60a629702b0828193edad4c7b0ca3097baedb34c51a51a193ef73939ac`. The installed system is the later primary-only audio state `9353c970`, with artifact SHA-256 `d9cc7e1e335b63465f4b0df8a9587c55075ec1ba947d3ddb71c29f720d757ae0`; its expanded image has SHA-256 `c287feedbc3eac5f637630807c890976a9d07924800b452f012c5b481c5ddf45`. The sibling `4bace50` system is superseded. The `6bac579` high-fidelity set is an experimental hold and is not installed.

These identifiers are build provenance, not permission to download or redistribute a complete ROM. See [build and flashing](docs/build-and-flash.md) for the redistribution boundary and recovery precautions.

## Source and build

- [Device patch series and manifest](source/device/README.txt): 21 ordered Pie commits plus the current working-tree delta, against upstream base `9735ec4bc22907347f4a9951ba5f833dd1a1563a`. The separate ARM64 sizing material is experimental, not a Pie patch.
- [Kernel and vendor patch manifest](source/kernel/MANIFEST.md): public patches and the exact `9353c970` primary-only snapshot.
- [Reproducible build recipe](source/build/BUILD.txt), [resolved LineageOS manifest](source/build/lineage-16.0-resolved.xml), and [artifact index](source/build/ARTIFACTS.txt).
- [CI and self-hosted build](docs/ci.md): GitHub validates and packages public source; a separate opt-in self-hosted workflow builds from private stock inputs.
- [ROM assembler](docs/assemble-rom.md): takes a user's own raw stock backup, prepares the private inputs, and builds `boot.img`, `system.img` and checksums locally.

## Recovery and safety

- Confirm the exact tablet model and its current partition layout before changing anything.
- Back up the device first. Keep the raw backups and any identifiers on your own storage; do not post them publicly.
- The repository does not include a stock firmware download or an unrestricted recovery image.
- Flashing the wrong image can make the tablet unbootable. Do not assume that an image built for another Vizio model, or a 64-bit draft, is compatible.
- Follow the [complete backup, clean/dirty install, restore and stock-fastboot restrictions](docs/build-and-flash.md). The tested stock bootloader does not support `fastboot boot`, `continue` or `reboot`; do not assume it supports flashing.

## Releases

See [GitHub Releases](https://github.com/Brett-D/vizio-xr6p10-lineageos/releases). No firmware binaries are committed to Git or Git LFS. GitHub allows up to 2 GiB per release asset; the current sparse system image is about 614 MB, so size is not the blocker. Rights and provenance are.

When a complete, redistributable set is independently cleared, a maintainer can publish it with:

```sh
gh release create xr6p10-pie-YYYYMMDD \
  --repo Brett-D/vizio-xr6p10-lineageos \
  --title "XR6P10 Pie: YYYY-MM-DD" \
  --notes "Verified, redistributable XR6P10 Pie build; see repository documentation." \
  boot.img system.img SHA256SUMS
```

Only add TWRP if its exact kernel source, GPL obligations, and device-tree/other component rights are verified; do not add stock or vendor firmware without explicit redistribution rights. The command is an example, not a claim that these binaries are available. If rights are unavailable, users must build locally and extract their own stock/vendor inputs. The public workflow does not upload a full ROM. See [exact rights blockers and public-license evidence](docs/redistribution.md); a public firmware match for one Adreno file does not clear the ROM.

## License

Original project code and documentation are licensed [GPL-2.0-only](LICENSE), as selected by the project owner. Upstream and third-party materials retain their own licenses and attribution; see [NOTICE.md](NOTICE.md).
