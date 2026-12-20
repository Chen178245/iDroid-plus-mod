# iDroid++ 0.10.3 — unofficial patched source notes

English summary: this public repository records the patches, checksums, attribution and build notes for an unofficial debug-signed modification based on upstream **iDroid-plus** and **iDroid**. It does **not** include Apple firmware; firmware is downloaded by the app from Apple servers under Apple’s license terms.

> [!WARNING]
> Experimental modification for testing only. It is not affiliated with, endorsed by, or supported by Apple, Google, tiann, hmascs, or the upstream iDroid project.

## Repository contents

- `PATCHES.md` — every patch, affected Smali/resource file, behavior and limitation.
- `release/SHA256SUMS.txt` — SHA-256 checksums for the patched APK and original input APK.
- `release/APK.md` — visible APK download entry, mirror and checksum.
- `LEGAL.md` — upstream attribution, license and trademark note.
- `scripts/push-to-github.sh` — optional local script for pushing a full Apktool-decoded bundle and attaching the APK to a GitHub Release.

## Latest APK

- Filename: `iDroid++.apk`
- Size: `30,581,744` bytes
- SHA-256: `ca8cf2fea829cb93a8d1719b0c34c93ac27a76f157989b73cfdefe2933220b26`

The full Apktool-decoded bundle (`smali/`, `res/`, manifest, upstream `LICENSE`/`NOTICES`, and patched APK) is packaged locally as `iDroid-plus-mod-github-bundle.zip`. Its checksum and delivery mirror are recorded in `release/APK.md` after each release.

The GitHub connector available in this session exposes Git file creation but does not expose a binary Release-asset upload tool. The APK and full decompiled source directory are therefore not committed as Git objects; use the archive/checksum above or attach them manually to a GitHub Release.

## Upstream attribution

- Upstream iDroid: <https://github.com/tiann/iDroid>
- iDroid-plus: <https://github.com/hmascs/iDroid-plus>
- Upstream website: <https://idroid.run>

iDroid, Apple, iPhone, iPad, Apple Watch, macOS, watchOS, iPadOS and other names or trademarks belong to their respective owners. The upstream code license does not grant rights to those names or icons.

## Repackaging note

The full bundle is **decompiled Smali**, not the original Gradle Java source tree. To rebuild an APK from it you need:

- Java 11;
- Apktool 2.10.0;
- Android SDK build-tools `zipalign` and `apksigner`.

The supplied APK is signed with a local debug key for testing only. It must not be treated as an official or release-signed build.

## Firmware and compatibility

The app does not ship iOS, iPadOS, macOS or watchOS firmware. The guest firmware is downloaded from Apple servers during setup.

The patches relax some setup gates and adjust local download behavior. They do **not** add missing CPU instructions, increase physical RAM, create extra storage, or remove the real CPU/storage limits of the Android device.
