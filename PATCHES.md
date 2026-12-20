# Patch notes for `iDroid++-0.10.3-kernel-4.14.apk`

Input APK: `iDroid-plus-0.10.3.apk`
Input SHA-256: `265c34bdb93025a7cadd6e2034408c3c69c68a528cfaf14c41a76f197b53c1f1`

Output APK: `iDroid++-0.10.3-kernel-4.14.apk`
Output SHA-256: `a97776faad6032336a42ad868350880c08b76cd8524fb36d2f2e7b9df8966d9c`

Android package retained from upstream: `com.antutu.ABenchMark`
`versionName`: `0.10.3`, `versionCode`: `990`, ABI: `arm64-v8a`.

## 1. Linux kernel minimum version lowered to 4.14

- Files:
  - `apktool/smali/dev/idroid/panel/Setup.smali`
- Methods:
  - `kernelMinVersion(Boolean)` returns `4.14`;
  - `kernelOk(...)` uses the 4.14 comparison constants.
- Effect: the device check accepts a 4.14 kernel instead of the upstream newer kernel floor.
- Limitation: this only changes the Android setup check. It cannot make an unsupported kernel feature work if the guest or runtime later needs it.

## 2. Brand changed to `iDroid++`

- Files:
  - `apktool/smali/dev/idroid/panel/SettingsActivity.smali`;
  - `apktool/res/values*/strings.xml`.
- Change:
  - About-screen hardcoded title is `iDroid++`;
  - UI strings that referred to the modified build as `iDroid+` were updated to `iDroid++`;
  - upstream `iDroid` references were retained.
- Effect: launcher/About/welcome wording in the patched build shows `iDroid++`.

## 3. GPU/Vulkan unsupported setup gate bypassed toward CPU rendering

- File:
  - `apktool/smali/dev/idroid/panel/Gpu.smali`
- Methods:
  - `cpuAllowed(Context, File)` returns `true`;
  - `cpuChosen(Context)` returns `true`.
- Effect: the setup flow keeps the CPU-rendering fallback path available on devices whose GPU/Vulkan stack is rejected by upstream detection.
- Limitation: CPU rendering remains slower and less compatible than Vulkan/GPU rendering. This patch does not implement missing Vulkan 1.3 support or replace the GPU driver.

## 4. Firmware download parallelism and reader buffer increased

- Files:
  - `apktool/smali/dev/idroid/panel/FirmwareConnections.smali`;
  - `apktool/smali/dev/idroid/panel/FirmwareConnectionChooser.smali`;
  - `apktool/smali/dev/idroid/panel/FirmwareDownload.smali`.
- Change:
  - default range-connection count: `32` (`0x20`);
  - available choices: `1, 2, 4, 16, 32`;
  - invalid preference falls back to `32`;
  - per-reader download buffer: `1 MiB` (`0x100000`).
- Effect: more parallel range requests and larger local I/O buffer than the previous patched 16-connection/512 KiB build.
- Limitation: throughput is still bounded by Apple CDN speed, local Wi-Fi/mobile network, router/ISP throttling, and phone storage. If 32 connections trigger throttling or disconnection, choose 16 or 1 in the connection setting.

## 5. Automatic startup update prompt disabled

- File:
  - `apktool/smali/dev/idroid/panel/UpdateCheck.smali`
- Method:
  - `onLaunch(Activity)` returns immediately.
- Effect: the app no longer performs the launch-time update check/offer dialog on startup.
- Limitation: this bundle does not remove every internal update-check helper; it disables the automatic launch prompt.

## 6. About-screen “All versions” entry removed

- File:
  - `apktool/smali/dev/idroid/panel/SettingsActivity.smali`
- Change:
  - the About row that opened the releases/all-versions view was removed;
  - its settings search-index entry was also removed.
- Reason: this patched distribution is published as a single patched test build rather than a maintained multi-version release channel.

## 7. Setup free-space check bypassed

- File:
  - `apktool/smali/dev/idroid/panel/Setup.smali`
- Method:
  - private `storageOk(Context, J)` returns `true`.
- Effect: the setup wizard does not block “Next” solely because the estimated free-space requirement is above available storage.
- Important limitation: this removes the setup warning/gate only. It does not create storage. If the real firmware download, extraction or guest image write exceeds physical free space, the download or installation can still fail with a storage-full error.

## Unchanged runtime limitations

- Missing ARM software features listed by the setup check, such as `jscvt`, `paca`, `pacg`, or `sha3`, are executed by software fallback; this increases CPU load and slowness.
- watchOS/macOS/iPadOS/iOS guest unpacking and preparation remain local CPU/storage-bound tasks. Download parallelism does not significantly speed decompression, cryptographic verification, or image writes.
- The supplied APK is debug-signed and intended for private testing.
