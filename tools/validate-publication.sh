#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

awk '/^[0-9a-f]{64}  /' source/device/MANIFEST.txt |
  (cd source/device && sha256sum -c -)
(cd source/kernel && sha256sum -c SHA256SUMS)
(cd source/build && sha256sum -c SHA256SUMS)

python3 - <<'PY'
from pathlib import Path
import xml.etree.ElementTree as ET

manifest = ET.parse("source/build/lineage-16.0-resolved.xml").getroot()
projects = manifest.findall("project")
assert len(projects) == 709, len(projects)
assert all(p.get("revision") for p in projects)
for path in Path("source").rglob("*"):
    if path.is_file():
        assert b"\0" not in path.read_bytes(), path
        assert path.suffix.lower() not in {".img", ".bin", ".apk", ".zip", ".tar", ".gz", ".xz"}, path
print("Verified 709 pinned projects and public text-only source")
PY

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
base=9735ec4bc22907347f4a9951ba5f833dd1a1563a
upstream=https://github.com/deadman96385/android_device_vizio_XR6P10.git
git clone --quiet --no-checkout "$upstream" "$tmp/base"
git clone --quiet --shared --no-checkout "$tmp/base" "$tmp/device"
git -C "$tmp/device" -c core.autocrlf=false checkout --quiet --detach "$base"
git -C "$tmp/device" -c user.name='Brett-D' \
  -c user.email='5797754+Brett-D@users.noreply.github.com' \
  am --keep-cr --whitespace=nowarn --quiet "$root"/source/device/pie/[0-9][0-9][0-9][0-9].patch
test "$(git -C "$tmp/device" rev-parse 'HEAD^{tree}')" = 4db9259bd30e1ec05fc8bb70627e20a89f1de1cc
git -C "$tmp/device" apply --index "$root/source/device/pie/0022-working-tree.diff"
test "$(git -C "$tmp/device" write-tree)" = 1e32d2fdba41416e59b92279426f00143663c300

git clone --quiet --shared --no-checkout "$tmp/base" "$tmp/kernel"
git -C "$tmp/kernel" -c core.autocrlf=false checkout --quiet --detach "$base"
for patch in "$root"/source/kernel/patches/[0-9][0-9][0-9][0-9]-*.patch; do
  git -C "$tmp/kernel" -c user.name='Brett-D' \
    -c user.email='5797754+Brett-D@users.noreply.github.com' \
    am --keep-cr --whitespace=nowarn --quiet "$patch"
done
test -f "$tmp/kernel/kernel-port/build.sh"
test -f "$tmp/kernel/vendor-port/extractor/Cargo.toml"
echo "Verified device and kernel/vendor patch replay"
