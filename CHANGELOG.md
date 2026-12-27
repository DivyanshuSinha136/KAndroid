# Changelog

## 1.3.0
- Phone commands talk to the phone over USB themselves (WinUSB on Windows, usbfs on Linux): no adb needed.  adb is used when that fails, or with `--use-adb` / KANDROID_USE_ADB.
- CLI debugging: `debug`, `crash`, `symbolize`, `anr`, `meminfo`, `screenshot`, `restart`, `clear`, `uninstall`, `install --grant`, `logcat --clear`.  Builds write symbol files for readable backtraces (docs/DEBUGGING.md).
- `logcat` on a stopped app shows only this app's newest crash.  `build` prints the NDK in use; `doctor` warns when KANDROID_NDK overrides it and reports the device.
- Device features (`ndk/hal/features.kc`) with new modules notifications, camera (torch), location (last known), nfc and biometrics (state only), bluetooth (paired devices, serial), usb (host, bulk), plus vibration patterns and runtime permissions.  Example: `examples/device`.
- New public JNI API (`kj_*` in `ndk/abi/jni.kc`): strings, instance and static calls, object creation, local frames, system services. The app thread now detaches from the VM before exiting.
- New HAL device `app.hal.device`: toast, open_url, share, battery, orientation.  The `clipboard` module now uses the Android system clipboard.
- `Screen`: radio, chip, button_icon, stepper, confirm.  Example in `examples/controls`.
- Fixed the soft keyboard not opening for text fields: it is now shown through `InputMethodManager` on the UI thread (`ANativeActivity_showSoftInput` is ignored by recent Android), and the drawing area shrinks while the keyboard is up so it does not cover the field.
- Fixed the app freezing on the first touch ("isn't responding"): `AInputQueue_finishEvent` was called without the queue argument.
- Fixed a SIGSEGV in `glReadPixels` shortly after launch: the OpenGL renderer is now off on Android (CPU rasterizer), because kcs's ARM64 function-pointer calls do not pass a 7th and later argument in registers.
- Fixed a SIGSEGV (fault addr 0x0) on the first touch, and apps never drawing: a C `int` returned through `callp` was not sign-extended, so `AInputQueue_getEvent` = -1 looked like success (null event) and `ALooper_pollOnce` = -3 (timeout) never ended the event loop. New `kd_i32()` in `ndk/abi/abi.kc` wraps int results in the Android HAL and JNI helpers. Rebuild and reinstall your app.
- Fixed the crash on launch ("keeps stopping") on real devices: the libraries had no ELF section headers, and Android's linker refuses that for apps targeting API 26+ (`dlopen failed: ... has invalid e_shstrndx`, thrown from NativeActivity.onCreate). `libapp.so` now carries a proper section table (`.hash`, `.dynsym`, `.dynstr`, `.rela.dyn`, `.text`, `.data`, `.bss`, `.dynamic`, `.shstrtab`) whose `.dynamic` matches PT_DYNAMIC, as bionic requires. `tools/apkverify.py` and the emulator's loader now apply the same checks as bionic's `ReadElfHeader` / `ReadSectionHeaders` / `ReadDynamicSection`, so this cannot come back unnoticed.
- Android 14 / 15 / 16 / 17: default `target-sdk` is now 36 (API 37 accepted); the manifest opts out of predictive back (`enableOnBackInvokedCallback="false"`), so the Back key still reaches the app on Android 16+; safe-area handling for edge-to-edge windows (status bar, navigation bar, display cutout): the app sees only the safe area, drawing and touch are offset for it, margins repeat the picture border, insets are re-read on layout / configuration changes and are not applied twice when the system already offsets the content.
- `kandroid run --sim --insets L,T,R,B` previews the safe area on the PC; `kandroid inspect` reports 16 KiB alignment of the libraries; `kandroid explain android`.
- `tools/apkverify.py` now follows the Android spec (ECDSA is 0x0201) and rejects the old 0x0403; the test suite gained checks for the manifest, the signature id and the insets.
- Fixed `new` failing with "unknown template" (empty list) when `KANDROID_NDK` pointed at the install root. Both the root and `ndk/` now work, and a wrong value is ignored.
- `doctor` checks the templates folder.
- Fixed the APK signature: the v2 block used algorithm id 0x0403 (a TLS number) instead of 0x0201, so Android refused every APK with "No supported signatures found" (INSTALL_PARSE_FAILED_NO_CERTIFICATES). Checked with an independent verifier.
- `logcat` on an app that is not running now dumps the crash and loader messages (AndroidRuntime, DEBUG, libc, linker) instead of streaming the whole log.
- A failing kcs now prints its exact command line and names common Windows crash codes (0xC00000FD = stack overflow in kcs).
- The CPU pre-check reads the ABIs that are really inside the APK, so installing an old build for another ABI is caught.
- With several devices connected, `install`, `run` and `launch` now say so and point to `--device SERIAL` instead of passing on the raw adb error.
- `install` and `run` now read the phone's CPU list first and stop with a clear message when it has no arm64-v8a or x86_64 (32-bit-only phones such as the Galaxy J4+).
- Fixed `build`/`run` failing with "kcs failed (exit -1)" on Windows: the program search found the Linux binary `kcs` (it sits next to `kcs.exe` in the KCC `bin/` folder) and tried to start it. Windows now always uses `kcs.exe` (also for `kcs` in kcs.toml or KCS), and a program that cannot be started is reported as "cannot start <path>".
- Fixed Windows file I/O: kcs's `afile_*` builtins return -38 on Windows, so `new` reported success without writing `kcs.toml` or `src/`, and `build` could not read or write anything. KAndroid now uses kernel32 directly there, and `new` fails loudly if a write fails.

## 1.2.0
- `kcs.toml` for KAndroid itself (`kcs build --release`, `kcs install .`), `install.sh` / `install.bat`, root `kandroid.kc`.
- Windows host support: `kandroid.exe` (kernel32 layer in `src/sys_win.kc`; Linux layer moved to `src/sys_posix.kc`), `build.bat`, Windows simulator (`sim-app.exe`), `.exe` / `;` / drive-letter handling, ANSI colour enabled on the console, `%USERPROFILE%` as home.
- The NDK's simulator, PNG writer and Smoke UI file layer use portable `kd_open_r/kd_open_w/kd_mkdir/kd_env` instead of raw Linux system calls.
- `clean` no longer shells out to `rm`.
- Windows is compile-tested only (no Windows machine available).

## 1.1.0
- Smoke UI 2.1.0 vendored in `ndk/smoke/` and modified: Android backend (replaces X11 and Win32), EGL + OpenGL ES 3.0 GPU renderer (replaces the KGPU/WGL paths), density-independent UI scale, Android syscall layer, soft keyboard, Back button.
- Module `ui` is now Smoke UI; the earlier small widget set is the `lite` module (`Ui`, `Button`, ...), template `lite`.
- Class-style `Screen` / `View` wrappers over Smoke UI; templates hello, counter, sensors use them.
- HAL: the Android display blit forces an opaque alpha.
- Not included: KGPU renderer, 3D view (`ui_view3d` returns 0).


## 1.0.0
- `kandroid` CLI: new, init, check, config, modules, build, run (device or `--sim`), install, launch, stop, logcat, devices, doctor, keygen, inspect, targets, explain, clean, completions.
- Cooks APKs from KingCobra sources with kcs 2.10.2+: static ELF -> Android shared object wrapper (arm64-v8a, x86_64), 16 KiB page-size aware.
- NativeActivity glue written in KingCobra (command pipe, app thread, ALooper, ANativeWindow, AInputQueue).
- HAL (display, input, sensors, storage, audio, haptics, clipboard, power, clock) as interfaces with Android, simulator and null back ends.
- SVG render engine (software canvas + SVG subset) and class-style widgets.
- APK writer: binary manifest, resources.arsc, stored ZIP, APK Signature Scheme v2 (ECDSA P-256), generated icon.
- Module manifests (`ndk/modules/*.toml`), project templates, `kcs.toml` `[android]` tables + optional `kandroid.toml`.
