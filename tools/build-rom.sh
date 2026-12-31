#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
for variable in XR6P10_BUILD_ROOT XR6P10_WORK_ROOT XR6P10_STOCK_KERNEL XR6P10_STOCK_SYSTEM XR6P10_CROSS; do
  if [[ -z "${!variable:-}" ]]; then
    echo "Missing required runner variable: $variable" >&2
    exit 1
  fi
done
for variable in XR6P10_BUILD_ROOT XR6P10_WORK_ROOT; do
  [[ -d "${!variable}" ]] || { echo "$variable must be an existing directory" >&2; exit 1; }
done
for variable in XR6P10_STOCK_KERNEL XR6P10_STOCK_SYSTEM; do
  [[ -f "${!variable}" ]] || { echo "$variable must be an existing private file" >&2; exit 1; }
done
[[ -f "$XR6P10_BUILD_ROOT/build/envsetup.sh" ]] || { echo "XR6P10_BUILD_ROOT is not an Android checkout" >&2; exit 1; }
[[ -x "${XR6P10_CROSS}gcc" ]] || { echo "XR6P10_CROSS must end in a usable arm-eabi- GCC prefix" >&2; exit 1; }
XR6P10_BUILD_ROOT=$(cd "$XR6P10_BUILD_ROOT" && pwd -P)
XR6P10_WORK_ROOT=$(cd "$XR6P10_WORK_ROOT" && pwd -P)

base=9735ec4bc22907347f4a9951ba5f833dd1a1563a
upstream=https://github.com/deadman96385/android_device_vizio_XR6P10.git
device="$XR6P10_BUILD_ROOT/device/vizio/XR6P10"
vendor="$XR6P10_BUILD_ROOT/vendor/vizio/XR6P10"
kernel="$XR6P10_BUILD_ROOT/kernel/vizio/XR6P10"
ports=$(mktemp -d "$XR6P10_WORK_ROOT/ports.XXXXXX")
kout=$(mktemp -d "$XR6P10_WORK_ROOT/kernel-output.XXXXXX")
mkdir -p "$XR6P10_BUILD_ROOT/device/vizio" "$XR6P10_BUILD_ROOT/kernel/vizio"

apply_if_needed() {
  local checkout=$1 patch=$2
  if ! git -C "$checkout" apply --reverse --check "$patch" 2>/dev/null; then
    git -C "$checkout" apply --check "$patch"
    git -C "$checkout" apply "$patch"
  fi
}

if [[ ! -e "$device" || -z "$(find "$device" -mindepth 1 -print -quit)" ]]; then
  git clone --quiet --no-checkout "$upstream" "$device"
  git -C "$device" -c core.autocrlf=false checkout --quiet --detach "$base"
  git -C "$device" -c user.name='Brett-D' \
    -c user.email='5797754+Brett-D@users.noreply.github.com' \
    am --keep-cr --whitespace=nowarn --quiet "$root"/source/device/pie/[0-9][0-9][0-9][0-9].patch
  git -C "$device" apply --index "$root/source/device/pie/0022-working-tree.diff"
fi
[[ "$(git -C "$device" rev-parse --show-toplevel)" == "$device" ]] || { echo "Device checkout must be a dedicated Git repository" >&2; exit 1; }
for entry in 'power/power.c:0947f87e64de9a2ed66a53a3d77ed861ebc0f759' \
             'power/sepolicy/genfs_contexts:ef85374615444c8c91938ef4987ececac9cda701' \
             'power/sepolicy/hal_power_default.te:a41f4d60799e01c5f16c9095bf270036e04de127'; do
  path=${entry%%:*}; hash=${entry#*:}
  [[ "$(git hash-object "$device/$path")" == "$hash" ]] || { echo "Unexpected current device source: $path" >&2; exit 1; }
done
apply_if_needed "$device" "$root/source/build/device-root-default.patch"
[[ "$(git hash-object "$device/device.mk")" == eba68b68d57159a7beaf6958bbe1bec4b7c5c796 ]] || { echo "Unexpected device.mk" >&2; exit 1; }
apply_if_needed "$XR6P10_BUILD_ROOT/packages/apps/Settings" "$device/patches/settings-optional-hotspot.patch"
apply_if_needed "$XR6P10_BUILD_ROOT/packages/apps/Trebuchet" "$root/source/build/trebuchet-shelf-cache.patch"

git clone --quiet --no-checkout "$upstream" "$ports"
git -C "$ports" -c core.autocrlf=false checkout --quiet --detach "$base"
for patch in "$root"/source/kernel/patches/[0-9][0-9][0-9][0-9]-*.patch; do
  name=${patch##*/}; number=${name%%-*}
  [[ $number -le 25 ]] || break
  git -C "$ports" -c user.name='Brett-D' \
    -c user.email='5797754+Brett-D@users.noreply.github.com' \
    am --keep-cr --whitespace=nowarn --quiet "$patch"
done

if [[ ! -e "$kernel" || -z "$(find "$kernel" -mindepth 1 -print -quit)" ]]; then
  git clone --quiet -b lineage-16.0 https://github.com/LineageOS/android_kernel_cyanogen_msm8916.git "$kernel"
fi
git -C "$kernel" rev-parse --verify '7ac9a15c55f441060e83a3b0b6a9b4573cefeea7^{commit}' >/dev/null
if [[ -z "$(git -C "$kernel" status --porcelain --untracked-files=no)" ]]; then
  git -C "$kernel" checkout --quiet --detach 7ac9a15c55f441060e83a3b0b6a9b4573cefeea7
fi
unset CHARGE_LIMIT TARGET_KERNEL_CONFIG USE_CCACHE
JOBS=4 bash "$ports/kernel-port/build.sh" "$kernel" "$XR6P10_STOCK_KERNEL" "$kout" "$XR6P10_CROSS"
cargo run --release --manifest-path "$ports/kernel-port/packager/Cargo.toml" -- \
  pack "$XR6P10_STOCK_KERNEL" "$kout/arch/arm/boot/zImage" "$device/zImage-dtb"
cargo run --release --manifest-path "$ports/kernel-port/packager/Cargo.toml" -- \
  verify "$device/zImage-dtb"

if [[ -e "$vendor" && -n "$(find "$vendor" -mindepth 1 -print -quit)" ]]; then
  [[ -f "$vendor/XR6P10-vendor.mk" ]] || { echo "Existing vendor output is not from the extractor" >&2; exit 1; }
else
  cargo run --release --manifest-path "$ports/vendor-port/extractor/Cargo.toml" -- \
    "$XR6P10_STOCK_SYSTEM" "$vendor"
fi

cd "$XR6P10_BUILD_ROOT"
export OUT_DIR=out-xr6p10-primary
export XR6P10_VENDOR_FEATURES='gpu wlan sensors audio bluetooth video battery'
export XR6P10_TAP_TO_WAKE=true XR6P10_TMD27713=true XR6P10_VIBRATOR=true WITH_SU=true
source build/envsetup.sh
lunch lineage_XR6P10-userdebug
m -j4 bootimage systemimage
echo "ROM output remains private under OUT_DIR; no upload is performed."
