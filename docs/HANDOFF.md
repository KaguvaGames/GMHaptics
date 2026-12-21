# Notes for developers

E = `source/GMHaptics_gml/extensions/GMHaptics`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMHaptics_API` and most of `E/GMHaptics.yy` from it |
| `S/src/core/ghp_pattern.*`, `ghp_effects.cpp` | taps, buzzes, curves; the ready effects |
| `S/src/core/ghp_ahap.cpp`, `ghp_sound.cpp` | AHAP files; patterns from sounds |
| `S/src/core/ghp_plan.cpp` | everything that plays now, made into one order for a device that plays one thing at a time |
| `S/src/core/ghp_engine.*` | players, options, events, the thread, the made-up devices |
| `S/src/platform/ghp_<system>.*` | what is left for each system: `Device::run`, or `start` / `change` / `stop` on iOS |
| `E/AndroidSource/Java/GMHapticsPhone.java` | the calls of VibrationEffect |
| `S/src/native/GMHaptics_native.cpp` | the functions of the spec |
| `tools/web` | the same C++ as WebAssembly: `build_wasm.sh` (needs emsdk), `bridge.js`, `browser.js`, `make_web.py` -> `E/GMHaptics.js` |
| `scripts/scr_ghp_*`, `objects/obj_ghp_app` | the demo and the self-test. `tools/gen_demo_yy.py` makes their .yy files |

## How it works

- Every change marks the engine dirty; its thread then makes a plan from all voices. In browsers `tick()` does this once a frame.
- Devices that mix (iOS) get each voice. For the others `plan()` mixes: the strongest wins. One loop alone becomes one order that repeats; a loop with something short over it becomes an order up to the end of the short one, and then a new one.
- `Caps` says what a device can do. `repeats = false` (browsers, where only 99 steps are allowed) makes the engine renew a loop's order every 10 seconds.
- **iOS:** a curve of Core Haptics changes everything in its pattern, but a fade belongs to one buzz. So each buzz that fades is a pattern of its own, and all of them start at the same moment. Taps get the curves' values baked in. Without curves or fades, `haptics_set_player` is a dynamic parameter; with them, the players are made anew and seek to where they were.
- **Android:** a composition with one primitive that the phone lacks plays nothing at all, so each kind is asked for first. Envelopes (API 36) are called by name, so that games build with older SDKs too.
- **Android:** while a loop plays, Android ignores an order that ends ("ignored_for_ongoing" in `dumpsys vibrator_manager`), also from the same game. `GMHapticsPhone.room` stops our loop first.
- **Browsers:** the engine has its own `requestAnimationFrame`. GameMaker collects events only when the game has set a callback, so nothing may depend on that.
- A feedback on Android replaces the vibration that plays; the engine asks for that again 200 ms later.

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh`. It also runs `tools/sync_yy.py`, which puts the iOS frameworks, Android's permission and the HTML5 file back into the .yy |
| Windows | `tools/windows/ghp_build.ps1`; with Igor and the self-test: `ghp_task.ps1` |
| Linux | `tools/linux/sync.sh`, `ghp_build.sh` |
| macOS, with the self-test | `tools/mac/ghp_run_mac.sh` |
| Android | `tools/windows/ghp_android.ps1 -Ndk <folder>`, then `ghp_apk.ps1` |
| iOS | `tools/mac/ghp_ios_build.sh`, then `ghp_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `run_web.sh` |

Never run `gm-cli resourcetool` on the project.

## Test

- `bash tests/run.sh`: the C++ alone. `SAN=1` and `SAN=thread` for the sanitizers. With any argument it prints what each effect becomes on each kind of phone: read that after changing an effect.
- `bash tests/apple.sh` on a Mac: Core Haptics accepts every pattern and every AHAP file we write, and we read what Apple writes.
- The demo tests itself with `GMHAPTICS_AUTOTEST=1`, `-autotest` or `?autotest=1` and writes `gmhaptics_autotest_log.txt` (last line `RESULT=PASS` or `FAIL`). All platforms must print the same checksum.
- `tools/web/run_built.sh <work folder> plan_phone.json`: a browser that says it is a phone; writes down each `navigator.vibrate`.
- `tools/mac/ghp_emu.sh`: an Android emulator; writes down what Android's vibrator service got.
- [PHONE_CHECKLIST.md](PHONE_CHECKLIST.md): what only a hand can tell.

## Traps that cost time

- Igor's frameworks list comes from `tools/sync_yy.py`: change it there, or the next extgen run undoes it.
- Core Haptics counts curves as part of a pattern's duration, and a tap as 0 ms.
- `id` is a type in Objective-C++: a parameter with that name hides it.
- ninja waits for ever ("still dirty after 100 tries") when files come from a machine whose clock is ahead.
