<p align="center"><img src="docs/assets/banner.svg" alt="KAndroid: native Android apps in KingCobra" width="100%"></p>

<p align="center"><a href="README.md">Home</a> · <a href="API.md">API</a> · <a href="CLI.md">CLI</a> · <a href="ARCHITECTURE.md">Architecture</a> · <a href="NOT_DONE.md">Not done</a> · <a href="LICENSE">License</a></p>

# Architecture

KAndroid has two halves: the **tool** (`src/`), which runs on your computer, and the **NDK** (`ndk/`), which is compiled into your app.

```mermaid
flowchart LR
  A[your .kc files] --> C[kcs compiler]
  N[ndk/] --> C
  C --> W[ELF to .so wrapper]
  W --> Z[ZIP + manifest + resources]
  Z --> S[APK v2 signing]
  S --> P[phone over USB]
```

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## <img src="docs/assets/icons/build.svg" width="28" alt=""> Source map

| Path | Role |
|---|---|
| `src/main.kc` | Command dispatch |
| `src/config.kc`, `src/toml.kc` | Configuration |
| `src/build.kc` | Build pipeline |
| `src/elfso.kc` | Turns the compiler's executable into `libapp.so` |
| `src/axml.kc` | Binary manifest and resources |
| `src/sign.kc` | APK Signature Scheme v2 |
| `src/debug.kc` | Crash reports, symbols, debug sessions |
| `src/adbnative.kc`, `src/usb_win.kc`, `src/usb_posix.kc` | ADB protocol and USB |
| `ndk/abi` | Entry points, imports, JNI |
| `ndk/app` | `App`, events, frame loop |
| `ndk/hal` | Android and simulator hardware layers |
| `ndk/gfx`, `ndk/smoke`, `ndk/lite` | Drawing and UI |
| `ndk/modules` | Module manifests |
| `vendor/ktls` | ECDSA, SHA-2 and big-number code |

## <img src="docs/assets/icons/rocket.svg" width="28" alt=""> Build pipeline

1. **Compile.** A generated `kd_entry.kc` imports the module table, the NDK and your entry file. `kcs` compiles it with `-g` for `aarch64` or `linux` (x86_64). kcs produces static executables, not shared objects.
2. **Align.** The gap between code and data must suit 16 KiB pages, so a padding function is resized and the program recompiled until it does.
3. **Wrap.** `elfso.kc` builds a new ELF around the image: program headers, `.dynamic`, hash and symbol tables, relocations, section headers, and a table (`kd_got`) that the Android loader fills with imported functions. Imports are weak, so a missing one can be tested with `kd_has`.
4. **Symbols.** The compiler's symbol table is written to `build/android/symbols-<abi>.txt` and left out of the library.
5. **Package.** Binary manifest (`NativeActivity`, `hasCode=false`), `resources.arsc`, assets, then a ZIP with libraries stored and aligned.
6. **Sign.** APK Signature Scheme v2 with ECDSA P-256 and SHA-256. The debug key is `~/.kandroid/debug.key`.

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## <img src="docs/assets/icons/phone.svg" width="28" alt=""> Runtime threads

```mermaid
sequenceDiagram
  participant UI as UI thread
  participant App as App thread
  participant J as Android (Java)
  UI->>App: lifecycle and window commands (pipe)
  App-->>UI: acknowledge when a window or input queue goes away
  App->>App: input, events, kd_main, drawing
  App->>J: JNI calls (clipboard, location, USB ...)
  App->>UI: keyboard and toast requests (second pipe)
  UI->>J: InputMethodManager, Toast
```

* `ANativeActivity_onCreate` installs callbacks, creates the pipes and starts the app thread.
* UI callbacks only write small commands. The app thread owns its `ALooper`, the heap and your code.
* The UI thread's looper watches a second pipe, because the keyboard and toasts must run there.
* stdout and stderr are redirected to logcat.
* Safe-area insets, including the keyboard, are read through JNI and shrink the drawing area.

## <img src="docs/assets/icons/ui.svg" width="28" alt=""> Drawing

Smoke UI turns widgets into vector shapes. On Android the **CPU rasterizer** draws them into a buffer, which is copied into the `ANativeWindow`. `android.render.scale` draws at a lower resolution for speed. The OpenGL ES path exists in the source but is switched off (see [NOT_DONE.md](NOT_DONE.md)).

## <img src="docs/assets/icons/shield.svg" width="28" alt=""> The C boundary

* A C `int` result defines only the low 32 bits of the register, so results are sign-extended with `kd_i32()`.
* Float results go through `kd_callf32` / `kd_callf64` thunks.
* kcs on ARM64 passes only six arguments in registers through a function pointer, so imports called that way take six or fewer.
* A thread that attached to the Java VM detaches before it exits.

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## <img src="docs/assets/icons/usb.svg" width="28" alt=""> ADB over USB

```mermaid
sequenceDiagram
  participant K as kandroid
  participant P as phone (adbd)
  K->>P: CNXN
  P->>K: AUTH token
  K->>P: signature (RSA-2048)
  P->>K: AUTH token (unknown key)
  K->>P: public key, you tap Allow
  P->>K: CNXN
  K->>P: OPEN shell / exec
  P->>K: OKAY, WRTE ..., CLSE
```

Each message is a 24-byte header plus payload. Windows uses WinUSB, found by the ADB interface GUID; Linux uses usbfs, found by interface class `ff/42/01`. Install streams the APK to `cmd package install`. The existing commands build `adb`-style argument lists, so the same code runs over either link.

## <img src="docs/assets/icons/bug.svg" width="28" alt=""> Tests

`tests/run_tests.sh` builds the tool and templates, runs the simulator, verifies APKs (`tools/apkverify.py`), loads the wrapped libraries (`tests/wrap`) and drives the ARM64 library in a Unicorn-based fake Android (`tests/emu`). It needs Python 3 with `unicorn`, `capstone`, `cryptography`, `androguard` and `pillow`.

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

<p align="center"><img src="docs/assets/footer.svg" alt="KAndroid, © 2026 Divyanshu Sinha, MIT License" width="100%"></p>
