# KAndroid guide

## 1. Project layout

```
myapp/
  kcs.toml          project + [android] settings
  kandroid.toml     optional overlay (same keys; wins over kcs.toml)
  src/main.kc       entry: defines fn kd_main(app: *App) -> int
  assets/           optional, packed as APK assets
```

`kandroid new myapp [--template hello|counter|sensors|blank] [--package com.me.app]` creates it.

## 2. kcs.toml

```toml
[package]
name = "myapp"            version = "0.1.0"      entry = "src/main.kc"
[android]
package = "com.me.myapp"  label = "My App"
min-sdk = 24              target-sdk = 36        # min-sdk must be >= 24 (APK v2 signatures)
abis = ["arm64-v8a", "x86_64"]
modules = ["ui", "sensors"]
orientation = "portrait"  fullscreen = false
permissions = ["INTERNET"]
icon = "icon.png"         assets = "assets"
[android.render]  scale = 100   fps = 60   theme = "dark"
[android.signing] key = "release.key"   subject = "Me"
[android.build]   opt = 2   defines = ["X"]   kcs = "/path/to/kcs"   flags = []
```

Unknown keys produce a warning with a "did you mean" suggestion (`kandroid config` shows the resolved values).
Order of precedence: `kcs.toml` < `kandroid.toml` < `--config FILE` < command-line flags.

## 3. Commands

`kandroid help` lists everything. The important ones: `build [--release] [--abi ...] [--key FILE]`, `run [--sim]`,
`install`, `launch`, `logcat` (filtered to your app's pid), `doctor`, `keygen`, `inspect <apk>`, `explain <topic>`.

## 4. The App

```kingcobra
struct App { hal: Hal, width, height, fps, ... }
app.size(&w,&h)  app.dp(n)  app.seconds()  app.quit()  app.set_fps(n)  app.push(event)
app.run_with(dyn Lifecycle(&mine))    // or app.run() after app.set_user(...)
```

Frame loop: each iteration pumps events (`on_event`/`on_lifecycle`) then calls `on_frame(app, dt_ms)` and sleeps to the target fps.
Events (`Event{kind,id,a,b,x,y,z,t}`): `EV_TOUCH_DOWN/MOVE/UP/CANCEL`, `EV_KEY_DOWN/UP`, `EV_TEXT`, `EV_BACK`, `EV_RESIZE`, `EV_SENSOR`, `EV_FOCUS`, `EV_LIFECYCLE` (see `ndk/app/event.kc`).

Naming rule learned the hard way: do not give a struct *field* the same name as a method it implements for an interface (kcs resolves it to the field).
`is_ready` is used instead of `ready` for the same family of reasons.

## 5. HAL

`app.hal.display.present(pixels, w, h)` (0xAARRGGBB), `app.hal.input.show_keyboard(b)`, `sensors.enable(SENSOR_ACCELEROMETER, hz)` / `read(kind, &v[0])`,
`storage.files_dir()/read_asset(name,&size)`, `audio.open(rate,ch)/write(pcm,frames)`, `haptics.vibrate(ms)`, `clipboard.get()/set(t)`, `power.keep_awake(b)/finish()/fullscreen(b)`, `clock.now_ns()`.
Disabled modules supply null devices; `available()` tells you what you got.

## 6. Smoke UI, SVG and widgets

Module `ui` is Smoke UI (vendored in `ndk/smoke`). Widgets become SVG, drawn by the CPU rasterizer (on Android the OpenGL ES path is switched off, see NOT_DONE.md). Both styles work and can be mixed:

```kingcobra
let s = Screen.new(app, "Title");       // class style
let b = s.button("Go");  b.fill().on_click(fn(id: int) { ... });
ui_label("procedural style");           // every Smoke ui_* function is available
s.run();
```

* Sizes are logical px; `dpi/160` is applied for you, `s.scale(120)` / `ui_scale(120)` enlarges everything by 20 %.
* Containers (`vstack hstack card scroll`) hold what is added until `s.end()`.
* Touch is a mouse; a vertical drag over a non-draggable widget scrolls. Text fields open the soft keyboard. Back: `s.on_back(fn() -> bool {...})` (return true if handled), otherwise it closes popups, then the app.
* On Android rendering is always on the CPU in this version.
* Module `lite` is the small original widget set (`Ui`, `Button`, ...): no GPU, ~1/10 of the code.
* Not included: KGPU renderer, `ui_view3d`.

## 7. Simulator

`kandroid run --sim [--size 360x720] [--frames N] [--script "..."] [--shot out.png]`
Script: `frames N | tap X Y | down X Y | move X Y | up | key CODE | text STR | back | sensor T X Y Z | shot FILE | quit`.
Use it for UI regression tests: the output is deterministic.

## 8. Writing a module

Create `ndk/modules/foo.toml`:
```toml
name = "foo"
description = "..."
permissions = ["android.permission.CAMERA"]
imports = ["libcamera2ndk.so:ACameraManager_create"]
```
Every import gets a constant `KDI_<symbol>` in the generated table; call it with `callp(kd_imp(KDI_ACameraManager_create), ...)`,
test with `kd_has(...)`. Float returns use `kd_callf32/kd_callf64`. Code can be guarded with `#ifdef KD_MOD_FOO`.

## Android 14, 15, 16, 17 and later

KAndroid targets **API 36 (Android 16) by default** and accepts 37 (Android 17); `min-sdk` stays 24 (Android 7.0).  What it does for the newer releases, so that one APK behaves on all of them:

| Android | What changed for apps | What KAndroid does |
|---|---|---|
| 14 (34) | activities must state `android:exported` | the launcher activity is `exported="true"` |
| 15 (35) | edge to edge for apps targeting 35; 16 KB-page devices need 16 KiB aligned native libraries | libraries are laid out for 4 KiB **and** 16 KiB pages (`kandroid inspect` shows it); the safe-area handling below |
| 16 (36) | edge to edge cannot be opted out of; predictive back is on by default and `KEYCODE_BACK` stops arriving | `android:enableOnBackInvokedCallback="false"` on application and activity, so `EV_BACK` keeps working |
| 17 (37) | stricter native code loading (read-only files), local-network permission | nothing to change: libraries are loaded from the read-only APK |

**Safe area.**  Since Android 15 an app is drawn behind the status bar, the navigation bar and the display cutout.  KAndroid reads those insets (`WindowInsets`, through JNI) and tells your app only about the safe part of the window: `app.width` / `app.height`, drawing and touch coordinates are relative to it, so existing apps need no change.  The margins repeat the border of your picture, so the bars sit on your background.  When the system already keeps the content clear of the bars (older targets, non edge-to-edge windows) that offset is subtracted, so nothing is inset twice.  Insets are read again when the layout changes (rotation, folding, split screen).

Preview it on the PC: `kandroid run --sim --insets 0,48,0,32 --shot a.png` (left, top, right, bottom in pixels; script taps stay in window coordinates).  `kandroid explain android` prints a short version of this section.

The Back key: with `enableOnBackInvokedCallback="false"` Android 16+ still sends it to NativeActivity, but Google calls the opt-out temporary.  A NativeActivity app has no Java code to register a back callback, so if a future release removes the opt-out, Back will close the app instead of reaching `EV_BACK`.

