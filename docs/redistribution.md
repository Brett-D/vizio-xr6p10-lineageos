# What blocks public ROM distribution

No public authorization covering the complete XR6P10 stock/vendor set was
found. The project owner has not supplied a Vizio or Qualcomm grant for it.
Publicly mirrored stock firmware or forum download links are not a license.
The following are separate rights checks; a single GPL notice does not clear
the complete ROM.

The owner explicitly selected `GPL-2.0-only` for original project work. That
is recorded in [NOTICE.md](../NOTICE.md) and does not grant rights to
third-party Qualcomm or Vizio blobs. The [GNU GPLv2 FAQ](https://www.gnu.org/licenses/old-licenses/gpl-2.0-faq.html#MereAggregation)
describes mere aggregation as separate programs distributed side by side;
it does not change their individual licenses. The Linux kernel
[COPYING](https://github.com/LineageOS/android_kernel_cyanogen_msm8916/blob/lineage-16.0/COPYING)
is GPL-2.0-only; source patches are public. The exact corresponding kernel
source and build materials are needed for binary distribution, but are not
permission to distribute embedded third-party firmware or Vizio DTBs.

| Component | Evidence and remaining blocker |
| --- | --- |
| `boot.img` and packed kernel | The [kernel packager](../source/kernel/patches/0001-Add-an-Android-9-kernel-build-for-the-XR6P10.patch) appends two Vizio DTBs from the stock kernel hash `5e39aac02cfabd963371e6749b95d13671e5245831d2aac9bd7bdfa1e51b84a6`. The packed kernel/DTB hash is `7e7ad6708b00807eb127794e5c1442e5923abcaec36ca969fe5593a2b15ea933`. No per-DTB redistribution grant or corresponding Vizio DTB source was verified. The LineageOS kernel is GPL-2.0-only; a binary distribution also needs corresponding source/config, patches, toolchain information and build/install materials. |
| `system.img` vendor inputs | The [build recipe](../source/build/BUILD.txt) and [rights notes](../source/build/REDISTRIBUTION.txt) identify 82 checked stock inputs and 78 selected files for the current features, including firmware, graphics libraries, audio calibration and sensor/vendor executables. Matching hashes proves identity, not redistribution rights. |
| Adreno A420 firmware | The stock `a420_pfp.fw` hash `cca23b697d4a08d8146893985f8196960106a936de74d9a60d6e70cca79d46eb` is byte-identical to the public [linux-firmware file](https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/qcom/a420_pfp.fw). [WHENCE](https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/WHENCE) marks it redistributable under `LICENSE.qcom` and `NOTICE.qcom`; a [license mirror](https://github.com/chewitt/linux-firmware/blob/master/LICENSE.qcom) requires binary-only redistribution, Qualcomm-chipset use, inclusion of the license, and preservation of notices. The stock `a420_pm4.fw` hash `1ceae8d135274534f109d3cbc12d775cb6d8878e4cdb039a72f6aebf29528e98` differs from the current public file hash `52eced2d9a908651d3f34ad5f68fc5f17d2c46c00b20530bbf1bedd54e5d5512`; the match for PFP does not clear PM4. |
| Other Qualcomm firmware | A [Qualcomm QCCSDK-QCC74x binary license](https://docs.qualcomm.com/bundle/publicresource/80-58740-7/topics/license-binaries.md) is explicitly for that SDK/product. It is not evidence for the XR6P10 WCNSS, audio or other stock blobs. No applicable per-file grant was verified for those. |
| Vizio stock and TWRP | No Vizio authorization for redistribution of the stock images, DTBs, calibration or factory partitions was found. The public [Omni device configuration](https://github.com/deadman96385/android_device_vizio_XR6P10/blob/android-6.0/BoardConfig.mk) selects `device/vizio/XR6P10/kernel` and [its product](https://github.com/deadman96385/android_device_vizio_XR6P10/blob/android-6.0/omni_XR6P10.mk) copies that same prebuilt; the [tracked binary](https://github.com/deadman96385/android_device_vizio_XR6P10/blob/android-6.0/kernel) is 15,453,686 bytes, Git blob `4abb726d14c10d638e7955c653f0924ce5a114fc`. The exact `p21` build source, manifest, config, kernel and DTB provenance are not verified. [TWRP's upstream NOTICE](https://github.com/omnirom/android_bootable_recovery/blob/android-9.0/NOTICE) and [twrp.cpp](https://github.com/omnirom/android_bootable_recovery/blob/android-9.0/twrp.cpp) say GPL-3.0-or-later, not GPL-2.0-only; [Android.mk](https://github.com/omnirom/android_bootable_recovery/blob/android-9.0/Android.mk) is Apache-2.0, and dependencies can have other licenses. The Linux kernel is separately GPL-2.0-only. No public TWRP image is cleared by these notices. |
| APKs and transitive dependencies | [APK provenance](../source/build/APK-PROVENANCE.txt) identifies Apache-2.0 module notices but two launcher JARs without verified embedded license/notice provenance: `libGoogleFeed.jar` and `sysui_shared.jar`. The standalone APKs remain unpublished. |

The historical [AndroidFileHost upload](https://androidfilehost.com/?fid=1899786940962574376)
by `deadman96385` lists `XR6P10-TWRP.zip`, 12.7 MB, MD5
`7abffe2eaafac02e81fd26c17f54b306`, uploaded 2019-09-02. The author's
[XDA thread](https://xdaforums.com/t/rom-twrp-root-vizio-smartcast-tablets.3984337/)
and [page 2](https://xdaforums.com/t/rom-twrp-root-vizio-smartcast-tablets.3984337/page-2)
provide historical context. The listing has no redistribution grant, SHA-256,
source manifest or license evidence; it does not show that the ZIP contains
the `p21` hash `f4e727b415f8cb48b79064b6878d5c2a643f888a4ede077a4bb2f64673369bd9`.
The [device repository](https://github.com/deadman96385/android_device_vizio_XR6P10/tree/android-6.0)
also has no repository-wide license or redistribution statement. Prior public
availability is not permission to rehost. The original listing is linked
for context only; the unverified binary is not published here.

## Public distribution options

1. **Recommended now:** publish source and the [ROM assembler](assemble-rom.md).
   Each user supplies their own stock backup; the assembler builds private
   `boot.img`/`system.img` and hashes locally. This avoids redistributing the
   stock blobs or private calibration.
2. **Public source delta:** the [kernel/vendor patch series](../source/kernel/MANIFEST.md)
   and [build patches](../source/build/BUILD.txt) are already public. A binary
   delta against the stock ROM has not been cleared: it could include
   proprietary added bytes, and its base inputs still need rights. No
   standalone open-source-only image has been verified to boot this tablet;
   the current path uses stock DTBs and selected vendor inputs.
3. **Public full ROM:** obtain explicit, component-specific redistribution
   rights (or verify matching public licenses for every byte), preserve
   notices, and provide corresponding GPL source/config/build materials.
   Only then consider GitHub Releases. GitHub's 2 GiB per-asset limit is not
   the blocker; the current sparse system image is about 614 MB.
