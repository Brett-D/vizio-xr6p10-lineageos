# GitHub Actions and local builds

## Public validation

The `validate` workflow runs on pushes and pull requests to `main` and on
manual dispatch. It verifies all published manifest hashes, parses the pinned
LineageOS manifest, replays the device and kernel/vendor patch series against
the public base, tests the [Rust ROM assembler](assemble-rom.md), and packages
only public source and documentation as a GitHub Actions artifact. It does not
access a tablet or proprietary inputs.

Run it locally on Linux:

```sh
bash tools/validate-publication.sh
```

## Private stock input: self-hosted ROM build

Use the `build-rom` workflow manually on a trusted Linux self-hosted runner
with the labels `self-hosted`, `linux`, `xr6p10`. The workflow defaults to
disabled and requires explicitly setting `build_rom=true`. It never uploads
the resulting ROM to GitHub. Use an isolated runner; the build executes
project source and Android build tooling.

Prepare these runner environment variables before dispatch; do not put paths
or files into workflow inputs, GitHub secrets, or the repository:

| Variable | Meaning |
| --- | --- |
| `XR6P10_BUILD_ROOT` | Existing case-sensitive Linux checkout of the pinned LineageOS 16.0 source, with `repo sync` completed and build dependencies installed. |
| `XR6P10_WORK_ROOT` | Existing writable directory outside the Android checkout for ports, kernel output and logs. |
| `XR6P10_STOCK_KERNEL` | Raw stock kernel payload from the runner owner's tablet, including the two device trees. |
| `XR6P10_STOCK_SYSTEM` | Matching raw ext4 stock system image from the same device. |
| `XR6P10_CROSS` | Absolute GCC 4.8 prefix ending in `arm-eabi-`. |

The build checks stock inputs exist without printing their paths, reconstructs
the `9353c970` primary-only ports snapshot and current device series, applies
the Settings/Trebuchet patches, builds kernel and vendor inputs, and runs
`m -j4 bootimage systemimage`. The output stays under the checkout's
`out-xr6p10-primary` directory. It does not build TWRP or the ARM64 draft.

The same build can be run directly:

```sh
bash tools/build-rom.sh
```

The full Android tree is large; a normal GitHub-hosted runner is not used for
it. The recipe and public CI are available to everyone; private stock/vendor
inputs and generated proprietary outputs are never uploaded by this workflow.
See [build and flash](build-and-flash.md) for safety and redistribution limits.
