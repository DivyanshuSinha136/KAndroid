# How an APK is cooked

1. `kcs` compiles `kd_entry.kc` (generated: imports `kd_gen.kc`, `kandroid.kc`, your entry, a padding function) with `--target=aarch64` / `--target=linux`.
   kcs only produces static executables there, not shared objects.
2. **Padding loop**: the distance between the code segment and the data segment must be a multiple of 16 KiB for Android 15+ devices. The generated
   `kd_pad_fn` (nops) is resized and the program recompiled until the layout is aligned.
3. **Wrapper (`src/elfso.kc`)**: builds a new ELF around the image: ELF header, `R+X` LOAD, `RW` LOAD, `.dynamic` LOAD, `GNU_STACK`; `DT_HASH`, `DT_NEEDED`, `DT_SONAME`,
   `R_*_RELATIVE` relocations for every 8-aligned pointer-looking word in the data segment (so avoid unusual static initialisers), and a GOT (`kd_got`, magic `KANDROID`) with
   `GLOB_DAT` relocations for imports (all `WEAK`). Float-returning imports go through `@retf32/@retf64` thunks. Exported entry stubs call `main(cmd,a,b,c,d,e)`:
   `ANativeActivity_onCreate`=1, `JNI_OnLoad`=2, `JNI_OnUnload`=3.
4. **Manifest** is binary AXML (UTF-16 pools, resource-id sorted attributes, `hasCode=false`, `NativeActivity`, `android.app.lib_name`); `resources.arsc` maps `@mipmap/ic_launcher`.
5. **ZIP** stored (uncompressed), libraries aligned to 16 KiB so they can be mapped directly.
6. **APK Signature Scheme v2** with ECDSA P-256 / SHA-256; self-signed X.509 certificate generated from the key; key file `~/.kandroid/debug.key` (mode 0600).

## Runtime

`ANativeActivity_onCreate` installs callbacks, creates a command pipe and an ack pipe and starts the **app thread** (`pthread_create`).
UI-thread callbacks only write 16-byte commands (and wait for an ack when a window / input queue goes away). The app thread owns the `ALooper`, drains commands/input/sensors,
converts them to `Event`s and runs `kd_main`. stdout/stderr are redirected to logcat by a reader thread. The heap is only touched on the app thread.

## Tests

`tests/run_tests.sh` builds the tool, builds all templates, runs the simulator, verifies APKs (`tools/apkverify.py`), runs the wrapper loaders (`tests/wrap`)
and the Unicorn Android emulation (`tests/emu/android_emu.py`). Needs python3 with `unicorn`, `capstone`, `cryptography`, `androguard`, `pillow`.
