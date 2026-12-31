Vizio XR6P10 device source handoff
==================================

Pie (LineageOS 16.0, Android 9, ARM32)

Upstream: https://github.com/deadman96385/android_device_vizio_XR6P10
Branch: android-6.0
Base: 9735ec4bc22907347f4a9951ba5f833dd1a1563a
Original device tip: a3cf1b1ed95bfd30a0133ca9530426515bd084f1
Tree after 21 patches: 4db9259bd30e1ec05fc8bb70627e20a89f1de1cc
Tree after the working delta: 1e32d2fdba41416e59b92279426f00143663c300

Apply pie/0001.patch through pie/0021.patch in numeric order with git am
on a clean copy of the exact base. Then use git apply --index on
pie/0022-working-tree.diff. The latter is NOT a commit: it contains the
current power HAL interaction hints, boostpulse policy and audio/power
documentation. Do not omit it or apply it twice. The manifest maps each
mail patch to its original commit. Author headers use the GitHub no-reply
address; replayed commit hashes may differ. The trees above include the
unchanged base files. All 21 intermediate trees and the working delta were
verified by replay against the original base in a disposable Git index.

The existing upstream kernel binary is not included in the series. Do not
copy the upstream checkout or binary into a new source-only publication.
The "kernel" path in the base is for Omni/TWRP; Pie requires its own kernel.
The generated vendor tree, kernel port and ROM build materials are separate.
README.md in the applied tree describes the dependencies and feature flags.
The nested Settings patch is for packages/apps/Settings, not this repository.
The sensors/calmodule.cfg file lists module names only; it is not calibration.

ARM64 (LineageOS 23.2, Android 16)

arm64-sizing/ is a SEPARATE source root, not patch 23. Keep in a separate
branch or source archive, never inside an active Pie or TWRP device tree.
Otherwise Android can discover duplicate products and Soong modules.
See arm64-sizing/feasibility.txt and arm64-sizing/health-contract.txt.
No flashable OS, device dumps, firmware, signed binaries, per-unit calibration
or private vendor inputs are included. These materials are not a release.
