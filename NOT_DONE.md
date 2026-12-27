<p align="center"><img src="docs/assets/banner.svg" alt="KAndroid: native Android apps in KingCobra" width="100%"></p>

<p align="center"><a href="README.md">Home</a> · <a href="API.md">API</a> · <a href="CLI.md">CLI</a> · <a href="ARCHITECTURE.md">Architecture</a> · <a href="NOT_DONE.md">Not done</a> · <a href="LICENSE">License</a></p>

# Not done

What is missing or limited in 1.3.0, so you can plan around it.

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## <img src="docs/assets/icons/plug.svg" width="28" alt=""> Needs a Java helper

A KAndroid APK contains no Java code, so Android cannot call back into it. Adding a small `classes.dex` through the build tool would unlock these:

| Missing | Available now |
|---|---|
| Fingerprint / face prompt | `kd_biometric_status` only |
| NFC tag reading and writing | `kd_nfc_state` only |
| BLE scanning and GATT, classic discovery | Paired devices and serial (SPP) |
| Live location updates | Last known position |
| Permission result callback | Poll with `kd_permission` |
| Activity results (file picker, photo from camera app) | none |
| Notification tap actions, services, broadcast receivers | Post and cancel only |

## <img src="docs/assets/icons/phone.svg" width="28" alt=""> Device and UI gaps

* **Camera:** flashlight only. Preview and capture could use the native camera library.
* **Audio:** 16-bit output only; no recording.
* **Text input:** key events only. Expect basic Latin characters; no emoji, Indic or CJK composition, autocorrect or cursor selection from the keyboard.
* **Accessibility:** widgets are drawn by the app, so TalkBack cannot see them.
* **No** WebView, maps, in-app purchases, home screen widgets, or multiple activities.
* **USB host:** bulk endpoints only, up to 16 KiB per transfer.
* **Bluetooth:** `connect` blocks the app thread; a long wait can trigger "isn't responding".

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## <img src="docs/assets/icons/ui.svg" width="28" alt=""> Performance and rendering

* **GPU rendering is off.** OpenGL calls with more than six arguments crash because of the kcs ARM64 function-pointer limit. The fix belongs in the compiler (KCC).
* Drawing is on the CPU. The first frame on a 1080 x 2400 screen can take a few seconds. Lower `android.render.scale` to speed it up.
* The 3D view and KGPU/Vulkan renderer are not included.

## <img src="docs/assets/icons/usb.svg" width="28" alt=""> Tooling gaps

* No wireless debugging, `adb` pairing, port forwarding or file push/pull.
* The built-in link handles one stream at a time, and does not report shell exit codes.
* No breakpoints or step debugger; use logs and symbolized crashes.
* No line numbers in backtraces, only function names.
* No shared `adb` key: the phone asks you to allow `kandroid` separately.

## <img src="docs/assets/icons/build.svg" width="28" alt=""> Packaging and platforms

* No AAB, so no Google Play upload.
* ECDSA signing only; no v3/v4 signature or key rotation.
* Targets `arm64-v8a` and `x86_64` only (no 32-bit `armeabi-v7a`). Minimum Android 7.0.
* Binaries are provided for Linux and Windows.
* Resources are limited to the icon and assets: no XML layouts or translated strings.

## <img src="docs/assets/icons/bug.svg" width="28" alt=""> Testing gaps

* The `sim insets` test fails now and then because of timing.
* Not every device feature has an automated test against real Android behaviour; fake Java and fake phone stand-ins are used.
* Windows-specific code has no automated tests.

## <img src="docs/assets/icons/rocket.svg" width="28" alt=""> Suggested order

1. Fix the kcs argument-passing limit, then turn the GPU back on.
2. Add the Java helper (`classes.dex`).
3. Camera preview and audio input.
4. Better text input.
5. AAB output and wireless debugging.

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

<p align="center"><img src="docs/assets/footer.svg" alt="KAndroid, © 2026 Divyanshu Sinha, MIT License" width="100%"></p>
