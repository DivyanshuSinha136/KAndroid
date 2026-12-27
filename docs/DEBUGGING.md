# Debugging a KAndroid app

Run these in the project folder.

| command | what it does |
|---|---|
| `kandroid debug` | build, install, launch and follow the log; when the app dies, shows the crash with function names. `--no-build`, `--attach` (already running), `--all` (debug-level lines) |
| `kandroid crash` | the newest crash of this app |
| `kandroid symbolize log.txt` | add function names to a saved backtrace |
| `kandroid anr` | the newest "isn't responding" record |
| `kandroid logcat` | follow the app's log (`--clear` empties the log first) |
| `kandroid meminfo`, `screenshot [file]` | memory use, screen capture |
| `kandroid restart`, `clear`, `uninstall` | app control; `install --grant` grants runtime permissions |
| `kandroid doctor` | tools, NDK in use, connected device |

`kandroid build` writes `build/android/symbols-<abi>.txt`.  Names are right only for the APK from that same build.
Print your own messages with `kd_log("...")`.

## USB without adb

`kandroid` speaks the ADB protocol itself.  Turn on USB debugging, plug the phone in and tap **Allow** the first time
(this computer's key is stored in `~/.kandroid/adbkey.bin`; keep it private).

* Only one program can hold the phone: stop a running adb server with `adb kill-server`.
* Windows needs the phone's ADB USB driver (WinUSB), from Google or the phone maker.  Linux needs permission on the USB device (udev rule).
* `kandroid devices` lists what it finds.  On Windows the id shown can differ from adb's serial.  `-s ID` picks a phone.
* `--use-adb` forces adb.  Wireless debugging is not supported.
