# Patch notes for `iDroid++.apk`

Input APK: `iDroid-plus-0.10.3.apk`
Input SHA-256: `265c34bdb93025a7cadd6e2034408c3c69c68a528cfaf14c41a76f197b53c1f1`

Latest output APK: `iDroid++.apk`
Latest SHA-256: `30d845db571ef68ee569fcdc7725bb8b3c92173f2aa256e30086938146216cbe`
Latest size: `30,581,744` bytes

Earlier superseded builds: UI-only size-estimate build SHA-256 `af9a9b7eceb34ac9e87d0291e843dad62116591da92e4b028f802d0756ee750e`; phantom-check bypass build SHA-256 `ca8cf2fea829cb93a8d1719b0c34c93ac27a76f157989b73cfdefe2933220b26`; enlarged-icon build SHA-256 `b4bba57b91ab5cad9a738a0f6c5f8f5b5fa88d13a398d71995a3cfd86b81e039`; rounded-icon build SHA-256 `2dfb88d9b7f6559f90257f9c10e2a0a6c3d52df3337794c3320dd85da2541db0`; original patched build SHA-256 `a97776faad6032336a42ad868350880c08b76cd8524fb36d2f2e7b9df8966d9c`.

Android package retained from upstream: `com.antutu.ABenchMark`
`versionName`: `0.10.3`, `versionCode`: `990`, ABI: `arm64-v8a`.

## 1. Linux kernel minimum version lowered to 4.14

- File: `apktool/smali/dev/idroid/panel/Setup.smali`
- Method: `kernelMinVersion(Boolean)` returns `4.14`; `kernelOk(...)` uses the 4.14 comparison constants.
- Effect: the device check accepts a 4.14 kernel instead of the upstream newer kernel floor.
- Limitation: this only changes the Android setup check. It cannot make an unsupported kernel feature work if the guest or runtime later needs it.

## 2. Brand changed to `iDroid++`

- Files: `apktool/smali/dev/idroid/panel/SettingsActivity.smali`; `apktool/res/values*/strings.xml`.
- Change: About-screen hardcoded title is `iDroid++`; UI strings that referred to the modified build as `iDroid+` were updated to `iDroid++`; upstream `iDroid` references were retained where they identify upstream attribution.
- Effect: launcher/About/welcome wording in the patched build shows `iDroid++`.

## 3. GPU/Vulkan unsupported setup gate bypassed toward CPU rendering

- File: `apktool/smali/dev/idroid/panel/Gpu.smali`
- Methods: `cpuAllowed(Context, File)` returns `true`; `cpuChosen(Context)` returns `true`.
- Effect: the setup flow keeps the CPU-rendering fallback path available on devices whose GPU/Vulkan stack is rejected by upstream detection.
- Limitation: CPU rendering remains slower and less compatible than Vulkan/GPU rendering. This patch does not implement missing Vulkan 1.3 support or replace the GPU driver.

## 4. Firmware download parallelism and reader buffer increased

- Files: `FirmwareConnections.smali`, `FirmwareConnectionChooser.smali`, `FirmwareDownload.smali`.
- Change: default range-connection count `32` (`0x20`); choices `1, 2, 4, 16, 32`; invalid preference falls back to `32`; per-reader download buffer `1 MiB` (`0x100000`).
- Limitation: throughput is still bounded by Apple CDN speed, local Wi-Fi/mobile network, router/ISP throttling, and phone storage. If 32 connections trigger throttling or disconnection, choose 16 or 1 in the connection setting.

## 5. Automatic startup update prompt disabled

- File: `apktool/smali/dev/idroid/panel/UpdateCheck.smali`
- Method: `onLaunch(Activity)` returns immediately.
- Effect: the app no longer performs the launch-time update check/offer dialog on startup.
- Limitation: this bundle does not remove every internal update-check helper; it disables the automatic launch prompt.

## 6. About-screen “All versions” entry removed

- File: `apktool/smali/dev/idroid/panel/SettingsActivity.smali`
- Change: the About row that opened the releases/all-versions view and its settings search-index entry were removed.
- Reason: this patched distribution is published as a single patched test build rather than a maintained multi-version release channel.

## 7. Setup free-space check bypassed

- File: `apktool/smali/dev/idroid/panel/Setup.smali`
- Method: private `storageOk(Context, J)` returns `true`.
- Effect: the setup wizard does not block “Next” solely because the estimated free-space requirement is above available storage.
- Important limitation: this removes the setup warning/gate only. It does not create storage. If the real firmware download, extraction or guest image write exceeds physical free space, the download or installation can still fail with a storage-full error.

## 8. About-screen source entries point to this patched repository

- File: `apktool/smali/dev/idroid/panel/SettingsActivity.smali`
- Changed values:
  - `SOURCE` and `UPSTREAM_SOURCE` now use `https://github.com/Chen178245/iDroid-plus-mod`;
  - displayed source labels show `github.com/Chen178245/iDroid-plus-mod`;
  - both About-screen source click handlers open the patched repository.
- Note: `UpdateCheck.smali` and `UpdateSite.smali` still contain upstream release API URLs because the automatic update prompt is disabled in patch 5; those endpoints are not opened from the About source entry.

## 9. Launcher icon changed from a black square to masked launcher icons

- Files: `apktool/AndroidManifest.xml`; `apktool/res/mipmap-*/ic_launcher.png`; `apktool/res/mipmap-*/ic_launcher_round.png`.
- Change: density-specific rounded-square and circular PNG icons were added; `android:roundIcon` was declared. The original adaptive-icon XML was removed from the launcher resource configuration. The robot/Apple artwork inside the icon is scaled to about `1.18×` to reduce empty margin and make the Android robot appear larger.
- Effect: the launcher uses transparent-corner masked PNGs instead of showing the upstream adaptive icon as an unmasked black square on this Huawei/Android launcher, and the inner artwork is less small/blurry at common launcher sizes.
- Limitation: this masks the icon outline; it does not change the underlying CPU, GPU, storage or firmware compatibility limits.

## 10. Setup phantom/child-process warning bypassed

- File: `apktool/smali/dev/idroid/panel/Setup.smali`
- Method: `phantom(Context)` returns `Phantom.OFF` instead of reporting an unverified/active phantom-process restriction.
- Effect: the Background setup step treats the child-process limit check as non-blocking, shows the lifted/non-warning state, and keeps `Next` available; on a later relaunch this state also lets the wizard skip the Background gate.
- Limitation: this bypasses the App setup warning only. It does not grant ADB/root privileges or change Android's real `activity_manager` phantom-process monitoring. If the guest is later killed because the host enforces the process limit, the upstream developer-option or ADB commands are still required on the device.

## 11. Download-size estimate remains real

- File: `apktool/smali/dev/idroid/panel/SetupActivity.smali`
- The welcome row still calls `Device.downloadTotal()`; there is no fixed 5 GB or 10.8 GB UI-only constant.
- Effect: the “需下载” estimate uses the upstream sum of the selected firmware member sizes, matching the real download path as closely as the upstream implementation does.
- Limitation: an App patch cannot shrink an Apple IPSW or its required on-device preparation. The real downloaded member ranges, IPSW `ipswSize`, storage consumption and integrity checks remain upstream values.

## 12. Distribution filename

- The delivered APK is named `iDroid++.apk`. Internal `versionName` remains `0.10.3` and `versionCode` remains `990`; the filename change does not change the internal app version.

## Unchanged runtime limitations

- Missing ARM software features listed by the setup check, such as `jscvt`, `paca`, `pacg`, or `sha3`, are executed by software fallback; this increases CPU load and slowness.
- watchOS/macOS/iPadOS/iOS guest unpacking and preparation remain local CPU/storage-bound tasks. Download parallelism does not significantly speed decompression, cryptographic verification, or image writes.
- The supplied APK is debug-signed and intended for private testing.
