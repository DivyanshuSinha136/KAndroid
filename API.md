<p align="center"><img src="docs/assets/banner.svg" alt="KAndroid: native Android apps in KingCobra" width="100%"></p>

<p align="center"><a href="README.md">Home</a> · <a href="API.md">API</a> · <a href="CLI.md">CLI</a> · <a href="ARCHITECTURE.md">Architecture</a> · <a href="NOT_DONE.md">Not done</a> · <a href="LICENSE">License</a></p>

# API reference

Start every app with `import "kandroid.kc";` and define:

```kingcobra
fn kd_main(app: *App) -> int
```

It runs on the **app thread**. Call every function in this document from that thread unless stated otherwise.

**Contents:** [App](#app) · [Events](#events) · [Screen and View](#screen-and-view) · [HAL](#hal) · [Device features](#device-features) · [JNI](#jni) · [Canvas](#canvas) · [Lite UI](#lite-ui) · [Core helpers](#core-helpers) · [Modules](#modules)

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

## App

| Member | Description |
|---|---|
| `app.hal` | Hardware layer, see [HAL](#hal) |
| `app.width`, `app.height` | Safe drawing area in pixels (status bar, navigation bar, cutout and keyboard excluded) |
| `app.size(&w, &h)` | Same, through pointers |
| `app.dp(v)` | Density-independent pixels to pixels |
| `app.seconds()` | Seconds since start |
| `app.set_fps(n)` | 1 to 240 |
| `app.set_user(p)` | Store your own pointer |
| `app.on_frame(f)`, `app.on_event(f)`, `app.on_lifecycle(f)` | Register callbacks |
| `app.push(ev)` | Queue an event |
| `app.run()` | Run the frame loop with the callbacks |
| `app.run_with(dyn Lifecycle(&x))` | Run the loop with your object |
| `app.quit()` | Leave the loop |

```kingcobra
interface Lifecycle {
    fn on_lifecycle(self, app: *App, lc: int);
    fn on_event(self, app: *App, ev: *Event) -> bool;   // true = handled
    fn on_frame(self, app: *App, dt_ms: int);
}
```

The global `kd_app` refers to the running app, which is convenient inside click callbacks.

## Events

`Event { kind, id, a, b, x, y, z, t }`, where `t` is milliseconds since start.

| Kind | Meaning |
|---|---|
| `EV_TOUCH_DOWN`, `EV_TOUCH_MOVE`, `EV_TOUCH_UP`, `EV_TOUCH_CANCEL` | `x`, `y` in the safe area; `id` is the finger |
| `EV_KEY_DOWN`, `EV_KEY_UP` | Android key codes such as `KEY_ENTER`, `KEY_DEL`, `KEY_DPAD_UP` |
| `EV_TEXT` | `a` is a typed code point |
| `EV_BACK` | Return true from `on_event` to consume |
| `EV_RESIZE` | `a` width, `b` height |
| `EV_SENSOR` | `a` sensor type, `x y z` values |
| `EV_FOCUS` | `a` is 1 gained, 0 lost |
| `EV_LIFECYCLE` | `a` is `LC_CREATE`, `LC_START`, `LC_RESUME`, `LC_PAUSE`, `LC_STOP`, `LC_DESTROY`, `LC_LOW_MEMORY`, `LC_WINDOW_READY`, `LC_WINDOW_LOST` or `LC_CONFIG` |

`ev.is_touch()` and `ev.is_key()` test the group.

## Screen and View

Module `ui`. `Screen.new(app, title)` creates the screen and `s.run()` shows it.

**Screen setup:** `scale(percent)`, `theme(id)`, `accent(rgb)`, `on_back(fn() -> bool)`, `quit()`.

**Widgets** (each returns `*View`):

| Call | Widget |
|---|---|
| `title(s)`, `heading(s)`, `label(s)`, `caption(s)`, `paragraph(s)` | Text |
| `button(s)`, `icon_button(icon)`, `button_icon(s, icon)` | Buttons |
| `checkbox(s, on)`, `toggle(s, on)`, `radio(s, group, on)`, `chip(s)` | Choices |
| `slider(lo, hi, v)`, `progress(v)`, `stepper(lo, hi, v)` | Values |
| `input(placeholder)`, `password(placeholder)` | Text fields |
| `tabs(items, sel)`, `select(items, sel)` | Selection |
| `icon(name, size)`, `badge(s, tone)`, `svg(markup, w, h)`, `spacer()`, `divider()` | Decoration |

**Other:** `toast(s)` shows an in-app message. `confirm(title, message, yes)` shows Cancel and OK and calls `yes` on OK. `stepper_value(view)` reads a stepper (up to 16 per app).

**Containers** hold everything added until `s.end()`: `vstack(gap)`, `hstack(gap)`, `card()`, `scroll()`.

**View methods** (setters return the view, so they chain):

| Group | Methods |
|---|---|
| State | `text()`, `set_text(s)`, `value()`, `set_value(v)`, `checked()`, `set_checked(b)`, `selected()` |
| Events | `on_click(fn(id: int))`, `on_change(fn(id: int))` |
| Layout | `size(w, h)`, `width(w)`, `height(h)`, `grow(g)`, `fill()`, `pad(p)`, `gap(g)` |
| Style | `color(rgb)`, `radius(r)`, `font_size(px)`, `bold()`, `wrap()` |
| Visibility | `show()`, `hide()`, `enable(b)`, `focus()`, `remove()` |

The procedural Smoke UI `ui_*` functions remain available and can be mixed in.

## HAL

Reached through `app.hal`. A disabled module gives a harmless null device, and `available()` tells you which you have.

| Field | Methods |
|---|---|
| `display` | `is_ready()`, `size(&w,&h)`, `dpi()`, `present(px, w, h)` (0xAARRGGBB), `set_scale(pct)` |
| `input` | `pump(app, timeout_ms)`, `show_keyboard(b)` |
| `sensors` | `available(kind)`, `enable(kind, hz)`, `disable(kind)`, `read(kind, &v[0])` |
| `storage` | `files_dir()`, `cache_dir()`, `read_asset(name, &size)` (free the result) |
| `audio` | `available()`, `open(rate, channels)`, `write(pcm, frames)`, `close()` |
| `haptics` | `available()`, `vibrate(ms)`, `cancel()` |
| `clipboard` | `available()`, `get()` (free the result), `set(text)` |
| `power` | `keep_awake(b)`, `finish()`, `fullscreen(b)` |
| `clock` | `now_ns()`, `sleep_ms(ms)` |
| `device` | `toast(text, long)`, `open_url(url)`, `share(text)`, `battery()` (0 to 100, or -1), `orientation(mode)` with `KD_ORIENT_ANY`, `KD_ORIENT_LANDSCAPE`, `KD_ORIENT_PORTRAIT` |

`app.hal.platform` is `"android"` or `"sim"`.

## Device features

Enable the matching module. In the simulator these return "not available".

| Function | Returns and notes |
|---|---|
| `kd_permission(name)` | true when granted |
| `kd_ask_permission(name)` | shows the dialog; check again later |
| `kd_notify(id, title, text)` | false if permission is missing (it is requested) or Android < 8 |
| `kd_notify_cancel(id)` | |
| `kd_vibrate_pattern(&ms, count, repeat)` | pause/buzz pairs; `repeat` -1 plays once |
| `kd_vibrate_stop()` | |
| `kd_torch(on)` | camera flash |
| `kd_location(&lat, &lon)` | last known position; false when none |
| `kd_nfc_state()` | -1 none, 0 off, 1 on |
| `kd_biometric_status()` | 0 ready, 1 busy, 11 none enrolled, 12 no hardware, -1 unknown |
| `kd_bt_enabled()` | |
| `kd_bt_paired(buf, cap)` | count, or -1 without permission; `buf` gets "name  address" lines |
| `kd_bt_connect(address)` | serial (SPP) connection; blocks until done |
| `kd_bt_send(data, len)`, `kd_bt_recv(buf, cap)`, `kd_bt_close()` | `recv` never blocks |
| `kd_usb_list(buf, cap)` | count; "vendor:product name" lines |
| `kd_usb_open(index)` | 0 open, 1 permission dialog shown, -1 failed |
| `kd_usb_write(data, len, ms)`, `kd_usb_read(buf, cap, ms)`, `kd_usb_close()` | bulk transfers |

```kingcobra
if (!kd_notify(1, "Done", "Your task finished")) { kd_log("allow notifications and retry"); }
```

## JNI

Android only; not available in the simulator. `args` is an int array with one slot per Java argument. Java exceptions are cleared and the call returns 0. Wrap work in `kj_push` and `kj_pop`.

| Function | Purpose |
|---|---|
| `kj_env()` | `JNIEnv` of this thread |
| `kj_push(env)`, `kj_pop(env)` | local reference frame |
| `kj_delete`, `kj_global`, `kj_delete_global` | references |
| `kj_string(env, s)`, `kj_cstr(env, js, buf, cap)` | strings |
| `kj_class(env, name)`, `kj_method(env, obj, name, sig)` | lookup |
| `kj_obj`, `kj_int`, `kj_long`, `kj_bool`, `kj_void` `(env, obj, name, sig, args)` | instance calls |
| `kj_static_obj`, `kj_static_int`, `kj_static_void` `(env, class, name, sig, args)` | static calls |
| `kj_new(env, class, sig, args)` | constructor |
| `kj_service(env, context, name)` | `getSystemService` |

```kingcobra
let env = kj_env();
if (env != 0 && kj_push(env)) {
    var a: int[1]; a[0] = -5;
    let n = kj_static_int(env, "java/lang/Math", "abs", "(I)I", &a[0]);
    kj_pop(env);
}
```

C functions returning `int` through `callp` must be wrapped in `kd_i32()`. On ARM64, do not call C function pointers with more than six arguments (see [NOT_DONE.md](NOT_DONE.md)).

## Canvas

`ndk/gfx/canvas.kc` draws into a pixel buffer.

`attach(px, w, h)`, `clip(x,y,w,h)`, `unclip()`, `clear(c)`, `put`, `rect`, `rrect`, `rrect_line`, `circle`, `ring`, `line`, `polygon`, `fill_paths`, `glyph`, `text(x, y, s, size, c)`, `text_width(s, size)`.

Colors: `kd_rgb(r,g,b)`, `kd_rgba(r,g,b,a)`. Present the buffer with `app.hal.display.present`.

## Lite UI

Module `lite`: a small widget set without Smoke UI. `Ui.new(app)` then `label`, `button`, `toggle`, `slider`, `progress`, `svg`, and `run()`. Themes: `theme_dark()`, `theme_light()`. Implement `interface Widget { draw, event, hit }` for your own widgets and `add` them.

## Core helpers

`kd_log(msg)` and `kd_logf(msg)` (error level) write to logcat. Also `kd_min`, `kd_max`, `kd_clamp`, `kd_sleep_ms`, `kd_now_ns`, and `kd_png_write(path, px, w, h)`.

## Modules

| Module | Provides | Permissions |
|---|---|---|
| `audio` | 16-bit PCM output through AAudio (Android 8.0+) | none |
| `biometrics` | Biometric availability | USE_BIOMETRIC |
| `bluetooth` | Paired devices and serial (RFCOMM) connections | BLUETOOTH, BLUETOOTH_CONNECT |
| `camera` | Camera flash (torch) | none |
| `clipboard` | The Android system text clipboard, through JNI | none |
| `core` | Activity glue, looper, window, input, assets, logging (always on) | none |
| `haptics` | Vibration through JNI | VIBRATE |
| `lite` | KAndroid Lite UI: small SVG engine and class-style widgets (Ui, Label, Button, Toggle, Slider, Progress, SvgView) - no GPU | none |
| `location` | Last known position | ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION |
| `nfc` | NFC on/off state | NFC |
| `notifications` | Post and cancel notifications | POST_NOTIFICATIONS |
| `sensors` | Accelerometer, gyroscope, light, ... through ASensorManager | none |
| `ui` | Smoke UI 2.1 (modified for Android): SVG widgets, software rasterizer or OpenGL ES through EGL, touch input, soft keyboard | none |
| `usb` | USB host: list devices and bulk transfers | none |

<p align="center"><img src="docs/assets/divider.svg" alt="" width="100%"></p>

<p align="center"><img src="docs/assets/footer.svg" alt="KAndroid, © 2026 Divyanshu Sinha, MIT License" width="100%"></p>
