# Assemble a flashable ROM from your own backup

The Rust assembler takes private stock inputs from a device you own and
produces the 32-bit Pie `boot.img`, `system.img` and `SHA256SUMS`. It does not
upload anything. It is not a prebuilt ROM download and does not grant rights
to redistribute its output. The 64-bit draft is not used.

## Inputs

Prepare a raw stock backup from your own XR6P10. The assembler recognizes:

| Partition | Accepted filenames |
| --- | --- |
| Stock kernel or boot | `kernel`, `kernel.img`, `boot.img`, `boot.emmc.win` |
| Stock system | `system.img`, `system.emmc.win` |

Raw split backups ending in `000`, `001`, etc. are joined in order. The
kernel must match `5e39aac02cfabd963371e6749b95d13671e5245831d2aac9bd7bdfa1e51b84a6`.
An Android `boot.img` is accepted if its kernel payload matches that hash;
the helper extracts the kernel at the Android page boundary. The stock kernel
contains the two Vizio DTBs used by this build.

The system must be raw ext4 or Android sparse. If it is sparse, install
`simg2img`; the helper converts it locally. A TWRP `system.ext4.win` is
normally a filesystem tar archive, not raw ext4, and is rejected. If that is
your only backup, restore it to your own stock device, then make a raw
partition backup from the stock device before running the assembler. Do not
use `userdata`, `persist`, or factory partitions as inputs; keep them private.

## Build

Use a case-sensitive Linux checkout of the pinned LineageOS 16.0 source, with
`repo sync` and Android build dependencies installed. Also install Rust/Cargo,
GCC 4.8 `arm-eabi-`, `sha256sum`, and `simg2img` if your backup is sparse.
See [the build recipe](../source/build/BUILD.txt) and [CI guide](ci.md).

```sh
cargo run --release --manifest-path tools/rom-assembler/Cargo.toml -- \
  --backup /private/xr6p10-stock-backup \
  --output /private/xr6p10-rom \
  --build-root /work/lineage16 \
  --work-root /work/xr6p10-temp \
  --cross /opt/arm-eabi-4.8/bin/arm-eabi-
```

Use `--prepare-only` instead of `--build-root`, `--work-root` and `--cross`
to validate and prepare stock inputs without building. The output directory
must be private and writable. The helper does not overwrite flashable output
files that already exist. The build invokes `tools/build-rom.sh`, which
reconstructs the current device series and `9353c970` primary-only ports
snapshot, extracts 82 checked vendor inputs from your stock system, builds
the kernel and then builds `bootimage systemimage`.

The output is private, not a public release. Verify `SHA256SUMS` and the
expanded system filesystem before flashing; see [flash and restore](build-and-flash.md).
It is not byte-identical to the historical installed images: the public
recipe documents the incremental build and historical repacking differences.

## Standalone assembler binary

A static Linux x86-64 executable for the assembler is also provided as an
optional release asset; it is not a ROM or recovery image. It contains only
this project-authored tool and Rust standard-library support, with no
third-party Cargo dependencies. It was built with Rust 1.100.0 using
`x86_64-unknown-linux-musl`. The corresponding source is in
`tools/rom-assembler/` and [the repository](https://github.com/Brett-D/vizio-xr6p10-lineageos).
It still needs a checkout of this repository to run the build script, plus
`bash`, `sha256sum` and, for sparse stock system input, `simg2img`.
