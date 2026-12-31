# License and third-party notices

Original XR6P10 project code and documentation in this repository are licensed
under `GPL-2.0-only` (GNU General Public License version 2 only), as selected
by the project owner. The full text is in [LICENSE](LICENSE). This grant does
not select a later GPL version.

The project does not assert a blanket license over third-party work. Keep
upstream and file-level notices and applicable terms:

- The public [upstream device base](https://github.com/deadman96385/android_device_vizio_XR6P10)
  at `9735ec4bc22907347f4a9951ba5f833dd1a1563a` reports no repository-wide
  license. The checkout and its stock kernel binary are not bundled here.
  The patches are published as project-authored changes against that base;
  upstream material retains its own terms.
- The [LineageOS kernel](https://github.com/LineageOS/android_kernel_cyanogen_msm8916)
  is GPL-2.0-only; preserve applicable upstream notices and source obligations.
  The packed output uses stock device trees; this repository does not grant
  rights to those trees or to proprietary Qualcomm/Vizio components.
- [Settings](https://github.com/LineageOS/android_packages_apps_Settings) and
  [Trebuchet](https://github.com/LineageOS/android_packages_apps_Trebuchet)
  have Apache-2.0 module notices. The unchanged notice is retained at
  [source/build/APK-NOTICE.txt](source/build/APK-NOTICE.txt). This does not
  clear transitive dependencies or the two launcher JARs; see
  [APK provenance](source/build/APK-PROVENANCE.txt).
- The pinned LineageOS/AOSP manifest references third-party projects; their
  individual licenses and notices apply. No firmware or binary redistribution
  rights are granted by this notice.

The historical kernel/vendor patch exports preserve their original text,
including two early `Cargo.toml` entries that say `Apache-2.0`. For those
project-authored Rust helpers, the owner's subsequent explicit choice of
`GPL-2.0-only` applies to the original work in this repository; the recorded
earlier field is not a blanket grant for third-party firmware or code.
Upstream file-level SPDX notices, including BSD-3-Clause on an embedded
upstream `lk2nd` patch, retain their own terms.
