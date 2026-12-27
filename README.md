<p align="center"><img src="docs/assets/banner.svg" alt="KAndroid: native Android apps in KingCobra" width="100%"></p>

<p align="center"><a href="README.md">Home</a> · <a href="API.md">API</a> · <a href="CLI.md">CLI</a> · <a href="ARCHITECTURE.md">Architecture</a> · <a href="NOT_DONE.md">Not done</a> · <a href="LICENSE">License</a></p>

**KAndroid** is a native Android development kit for the [KingCobra](https://github.com/DivyanshuSinha136) language. You write the app in KingCobra, run one command, and get a signed APK. Building needs no Java, Gradle or Android SDK: the `kandroid` tool compiles the code, wraps it as a shared library, writes the manifest and resources, and signs the package itself.

Author: **Divyanshu Sinha** · Version **1.3.0** · License **MIT** · Runs on a **Motorola Edge 40 Neo** (Android 15).

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## <img src="docs/assets/icons/rocket.svg" width="28" alt=""> Quick start

You need the KingCobra compiler **kcs 2.10.2 or later** (on `PATH`, or set `KCS`).

```bash
# Linux
./build.sh && bin/kandroid doctor
# Windows
build.bat && bin\kandroid.exe doctor
```

```bash
kandroid new demo --template counter
cd demo
kandroid run --sim --shot a.png   # preview on your computer
kandroid run                      # build, install and launch on the phone
kandroid debug                    # same, plus live log and crash report
```

On the phone, turn on **USB debugging** and tap **Allow** the first time.

## <img src="docs/assets/icons/ui.svg" width="28" alt=""> A first app

```kingcobra
import "kandroid.kc";

var count: int;
var label: *View;

fn kd_main(app: *App) -> int {
    let s = Screen.new(app, "Counter");
    s.title("Counter");
    label = s.heading("Count: 0");
    s.button("+1").on_click(fn(id: int) { count += 1; label.set_text(f"Count: {count}"); });
    return s.run();
}
```

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## <img src="docs/assets/icons/plug.svg" width="28" alt=""> Features

| Area | What you get |
|---|---|
| UI | Smoke UI widgets (buttons, switches, sliders, inputs, tabs, lists, dialogs), dark and light themes, a small `lite` widget set, a raw canvas |
| Input | Touch, keys, Back, soft keyboard |
| Device | Toast, share, links, clipboard, battery, rotation, vibration patterns, notifications, flashlight, location, Bluetooth serial, USB host, NFC and biometric state |
| Java access | `kj_*` JNI functions to call Android classes from KingCobra |
| Tooling | Build, sign, inspect, install, logcat, crash reports with function names, screenshots |
| Own USB link | Talks the ADB protocol itself; `adb` is only a fallback |
| Simulator | Runs headless on your computer with scripted taps and PNG screenshots |

## <img src="docs/assets/icons/build.svg" width="28" alt=""> Project layout

```
demo/
  kcs.toml         project and [android] settings
  kandroid.toml    optional overlay (wins over kcs.toml)
  src/main.kc      defines fn kd_main(app: *App) -> int
  assets/          optional, packed into the APK
  build/android/   the APK and symbol files
```

## <img src="docs/assets/icons/phone.svg" width="28" alt=""> Configuration

```toml
[package]
name    = "demo"
version = "0.1.0"
entry   = "src/main.kc"

[android]
package     = "com.example.demo"
label       = "Demo"
min-sdk     = 24
target-sdk  = 36
abis        = ["arm64-v8a"]        # add "x86_64" for emulators
modules     = ["ui", "haptics"]    # see: kandroid modules
orientation = "unspecified"
# permissions = ["INTERNET"]
# icon = "icon.png"

[android.render]
scale = 100                         # 50 renders half size: faster
fps   = 60
theme = "dark"

# [android.signing]
# key = "release.key"               # made by: kandroid keygen release.key
```

Precedence: `kcs.toml` < `kandroid.toml` < `--config FILE` < command-line flags.

## <img src="docs/assets/icons/shield.svg" width="28" alt=""> Releasing

```bash
kandroid keygen release.key          # keep this file private and backed up
# add [android.signing] key = "release.key" to kcs.toml
kandroid build --release             # sets debuggable = false
```

The APK is for direct installation. Google Play needs an AAB, which is not produced (see [NOT_DONE.md](NOT_DONE.md)).

## <img src="docs/assets/icons/bug.svg" width="28" alt=""> Examples and documents

`examples/` holds `hello`, `counter`, `sensors`, `lite`, `blank`, `controls` and `device`.

| Document | Contents |
|---|---|
| [API.md](API.md) | Every public type and function |
| [CLI.md](CLI.md) | Every command and option |
| [ARCHITECTURE.md](ARCHITECTURE.md) | How builds, the runtime and USB work |
| [NOT_DONE.md](NOT_DONE.md) | Limits and missing pieces |
| [docs/guide.md](docs/guide.md) | Longer usage guide, simulator script, writing modules |
| [CHANGELOG.md](CHANGELOG.md) | Version history |
| [COPYRIGHT](COPYRIGHT) | Authorship and third-party material |

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

<p align="center"><img src="docs/assets/footer.svg" alt="KAndroid, © 2026 Divyanshu Sinha, MIT License" width="100%"></p>
