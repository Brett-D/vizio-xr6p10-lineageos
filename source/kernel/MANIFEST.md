# Kernel and vendor source patches

These are public project-authored patches against the
[upstream device repository](https://github.com/deadman96385/android_device_vizio_XR6P10),
branch `android-6.0`, base `9735ec4bc22907347f4a9951ba5f833dd1a1563a`.
They create `kernel-port/` and `vendor-port/` in that checkout; they are not
patches against the Linux kernel checkout itself. The kernel-port helper
applies its own nested patches to `LineageOS/android_kernel_cyanogen_msm8916`.

`SHA256SUMS` hashes the curated patches. Only the author email headers were
sanitized to the public GitHub no-reply address; the original commit IDs in
the `From` lines remain unchanged. Replayed commit hashes can differ.

## Installed Pie path

- Apply `0001` through `0025` in numeric order for the primary-only snapshot
  `9353c970753be244d8093abce15af746053a983a`.
- `0024` is the touch-boost `4bace50` snapshot. The installed boot comes from
  that snapshot; `0025` changed the primary-only audio policy.
- The installed system is the `9353c970` system, not the sibling
  `4bace50` system. The two installed images are paired as documented in
  [the build recipe](../build/BUILD.txt).
- `0026` and later are not needed for that snapshot. `0029` is
  `6bac5795808979a9de392303c78aef88efa2dcba`, an experimental 24-bit
  audio state; do not mix it with the installed primary-only set.
- `0030` through `0037` are 64-bit feasibility/test work, separate from the
  installed Pie state. `0036` also adds an optional Pie eMMC patch; it is not
  required for the installed snapshot. Do not apply these as part of the
  primary-only build.

```sh
git clone --no-checkout https://github.com/deadman96385/android_device_vizio_XR6P10.git ports
git -C ports checkout --detach 9735ec4bc22907347f4a9951ba5f833dd1a1563a
git -C ports -c user.name='Your Name' -c user.email='you@example.invalid' \
  am --keep-cr /absolute/path/to/source/kernel/patches/0001-*.patch
# Repeat in numeric order through 0025 for the installed primary-only snapshot.
```

The resulting `vendor-port/extractor` requires stock inputs from the user's
own device. It does not grant rights to redistribute the extracted files.
