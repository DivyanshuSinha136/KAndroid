<p align="center"><img src="docs/assets/banner.svg" alt="KAndroid: native Android apps in KingCobra" width="100%"></p>

<p align="center"><a href="README.md">Home</a> · <a href="API.md">API</a> · <a href="CLI.md">CLI</a> · <a href="ARCHITECTURE.md">Architecture</a> · <a href="NOT_DONE.md">Not done</a> · <a href="LICENSE">License</a></p>

# Command-line reference

```
kandroid <command> [options]
```

**Global options:** `-C DIR` project directory · `--config FILE` extra overlay · `-q` quiet · `--no-color`

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## Project

| Command | Description |
|---|---|
| `new <name>` | Create a project. `--template hello\|counter\|sensors\|lite\|blank`, `--package com.me.app` |
| `init` | Create `kcs.toml` and `src/` here |
| `check` | Validate the config and compile for the simulator |
| `config` | Show resolved settings |
| `modules` | List modules, their imports and permissions |

## Build and run

| Command | Description |
|---|---|
| `build` | Make the APK and symbol files. `--release`, `--abi arm64-v8a,x86_64`, `--key FILE` |
| `run` | Build, install and launch |
| `run --sim` | Run on this computer. `--script "..."`, `--size 360x720`, `--insets L,T,R,B`, `--frames N`, `--shot FILE` |
| `install` | Install the last APK. `--grant` grants runtime permissions |
| `launch`, `stop`, `restart` | Start, force stop, restart the app |
| `clear`, `uninstall` | Delete app data, remove the app |

Simulator script: `frames N; tap X Y; down X Y; move X Y; up; key CODE; text STR; back; sensor T X Y Z; shot FILE; quit`.

## Debug

| Command | Description |
|---|---|
| `debug` | Build, install, launch, follow the log and report a crash. `--no-build`, `--attach`, `--all` |
| `logcat` | Follow this app's log. `--clear` empties it first |
| `crash` | Newest crash of this app, with function names |
| `symbolize <file>` | Add function names to a saved backtrace |
| `anr` | Newest "isn't responding" record |
| `meminfo` | Memory use |
| `screenshot [file]` | Save the screen as PNG |
| `devices` | List connected phones |

Function names come from `build/android/symbols-<abi>.txt` and are correct only for the APK built from the same source.

## Tools

| Command | Description |
|---|---|
| `doctor` | Check the compiler, keys, NDK in use and the phone |
| `keygen [file]` | Create a signing key |
| `sign <apk>` | Re-sign with the configured key |
| `inspect <apk>` | Entries, ABIs, permissions, signing |
| `targets` | Supported ABIs and API levels |
| `explain <topic>` | Short guides |
| `completions bash\|zsh\|fish` | Shell completion |
| `version`, `help` | |

## Connecting to the phone

`kandroid` speaks the ADB protocol over USB itself. Turn on USB debugging, plug in, and tap **Allow**. Its key is stored in `~/.kandroid/adbkey.bin`; keep it private.

* Only one program can use the phone: stop an adb server with `adb kill-server`.
* Windows needs the phone's ADB (WinUSB) driver. Linux needs USB permission (a udev rule).
* `-s ID` or `--device ID` picks a phone.
* `--use-adb` (or `KANDROID_USE_ADB=1`) uses `adb`. It is also used automatically when the direct link fails.

## Environment variables

| Variable | Meaning |
|---|---|
| `KCS` | Path to the compiler |
| `KANDROID_NDK` | NDK folder; overrides the one beside the tool |
| `ANDROID_HOME`, `ANDROID_SDK_ROOT` | Where to find `adb` |
| `KANDROID_USE_ADB` | Always use `adb` |
| `KANDROID_COLOR`, `NO_COLOR` | Color output |

## Troubleshooting

| Symptom | Fix |
|---|---|
| Old behaviour after an update | Run `kandroid doctor`; check the version and NDK path, and unset `KANDROID_NDK` |
| `no phone found` | Cable, USB debugging, driver; `kandroid devices` |
| `in use by another program` | `adb kill-server` |
| Crash | `kandroid crash` or `kandroid debug` |

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

<p align="center"><img src="docs/assets/footer.svg" alt="KAndroid, © 2026 Divyanshu Sinha, MIT License" width="100%"></p>
