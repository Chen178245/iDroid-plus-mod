# Patch notes for `iDroid++.apk`

Input APK: `iDroid-plus-0.10.3.apk`
Input SHA-256: `265c34bdb93025a7cadd6e2034408c3c69c68a528cfaf14c41a76f197b53c1f1`

Latest output APK: `iDroid++.apk`
Latest SHA-256: `b4bba57b91ab5cad9a738a0f6c5f8f5b5fa88d13a398d71995a3cfd86b81e039`
Latest size: `30,631,020` bytes

Earlier superseded builds: rounded-icon build SHA-256 `2dfb88d9b7f6559f90257f9c10e2a0a6c3d52df3337794c3320dd85da2541db0`; original patched build SHA-256 `a97776faad6032336a42ad868350880c08b76cd8524fb36d2f2e7b9df8966d9c`.

Android package retained from upstream: `com.antutu.ABenchMark`; `versionName`: `0.10.3`, `versionCode`: `990`, ABI: `arm64-v8a`.

## 1. Linux kernel minimum version lowered to 4.14

- File: `apktool/smali/dev/idroid/panel/Setup.smali`; `kernelMinVersion(Boolean)` returns `4.14`.
- Limitation: this only changes the Android setup check. It cannot make an unsupported kernel feature work if the guest or runtime later needs it.

## 2. Brand changed to `iDroid++`

- Files: `SettingsActivity.smali` and `res/values*/strings.xml`. About title and modified-build strings show `iDroid++`; upstream `iDroid` attribution references are retained where applicable.

## 3. GPU/Vulkan unsupported setup gate bypassed toward CPU rendering

- File: `Gpu.smali`; `cpuAllowed(Context, File)` and `cpuChosen(Context)` return `true`.
- Limitation: CPU rendering remains slower and less compatible. This patch does not add Vulkan 1.3 support or replace the GPU driver.

## 4. Firmware download parallelism and reader buffer increased

- Files: `FirmwareConnections.smali`, `FirmwareConnectionChooser.smali`, `FirmwareDownload.smali`.
- Default connections: `32`; choices `1, 2, 4, 16, 32`; reader buffer `1 MiB`.
- Limitation: throughput remains bounded by Apple CDN, network, ISP throttling and phone storage.

## 5. Automatic startup update prompt disabled

- File: `UpdateCheck.smali`; `onLaunch(Activity)` returns immediately. Internal update helpers are not all removed.

## 6. About-screen “All versions” entry removed

- File: `SettingsActivity.smali`; the releases/all-versions row and its search-index entry were removed.

## 7. Setup free-space check bypassed

- File: `Setup.smali`; private `storageOk(Context, J)` returns `true`.
- Important limitation: this does not create storage. Real download, extraction or image-write failures can still occur when physical storage is full.

## 8. About-screen source entries point to this patched repository

- File: `SettingsActivity.smali`; `SOURCE`, `UPSTREAM_SOURCE`, displayed labels and both source click handlers use `https://github.com/Chen178245/iDroid-plus-mod`.
- `UpdateCheck.smali` and `UpdateSite.smali` still contain upstream release API URLs, but the launch update prompt is disabled and those endpoints are not opened from the About source entry.

## 9. Launcher icon changed from a black square to masked, enlarged launcher icons

- Files: `AndroidManifest.xml` and `res/mipmap-*/ic_launcher.png` / `ic_launcher_round.png`.
- Density-specific rounded-square and circular PNG icons were added; `android:roundIcon` was declared. The original adaptive-icon XML was removed from the launcher resource configuration. The robot/Apple artwork inside the icon is scaled to about `1.18×` to reduce empty margin and make the Android robot appear larger.
- Effect: the launcher uses transparent-corner masked PNGs instead of showing the upstream adaptive icon as an unmasked black square, and the inner artwork is less small/blurry at common launcher sizes.
- Limitation: this masks the icon outline and enlarges the existing artwork; it does not change CPU, GPU, storage or firmware compatibility limits.

## 10. Distribution filename

The delivered APK is named `iDroid++.apk`; internal `versionName` remains `0.10.3` and `versionCode` remains `990`.

## Unchanged runtime limitations

Missing ARM features (`jscvt`, `paca`, `pacg`, `sha3`) use software fallback and remain slower. Guest unpacking and preparation remain local CPU/storage-bound; download parallelism does not significantly speed decompression, verification or image writes. The APK is debug-signed and for private testing.
