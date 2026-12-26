# GMHaptics

Rich vibration for GameMaker: an engine that follows the gas, a heartbeat, an explosion that rolls away. You describe it once, and each phone plays it as well as it can. Functions start with **`haptics_`**.

- **Patterns** of taps and buzzes, with strength, sharpness, fades and curves
- **23 ready effects**, and the phone's own feedback for menus
- **Loops that change while they play**
- **AHAP files**, Apple's format, on every platform; and patterns made from a sound
- **An off switch and a strength** for your options menu
- **Made-up phones** for tests on your desk

```gml
haptics_play_effect(HapticsEffect.HeavyHit, 1, false);

// an engine that follows the gas
engine = haptics_play_effect(HapticsEffect.Engine, 1, true);
haptics_set_player(engine, lerp(0.2, 1, gas), 0);   // Step: as often as you like

// your own
hit = haptics_pattern_create();
haptics_pattern_add_tap(hit, 0, 1, 0.8);                    // time, intensity, sharpness
haptics_pattern_add_buzz(hit, 20, 400, 0.7, 0.2, 0, 300);   // time, length, intensity, sharpness, fade in, fade out
haptics_play(hit, 1, false);
```

![The demo with all effects and the picture of a pattern](docs/pictures/demo.png)

[The guide](docs/GUIDE.md) explains everything. [Notes for developers](docs/HANDOFF.md) say how it is built and tested.

## When to use it

**A good choice for:**

- Phone games with detailed vibration: engines that follow the gas, heartbeats, explosions that fade.
- One set of vibration patterns for iPhone and Android, with an off switch and strength for your options menu.

**Better with something else:**

- One short buzz or a menu click on phones: YoYo Games' GMEXT-MobileUtils is enough.
- Vibration of gamepads: use GameMaker's gamepad_set_vibration, or GMSDLGamepad for more controllers.
- Web games on iPhones: browsers there can't vibrate, and on Android they only switch it on and off.

## Platforms

| Platform | How | Self-test on 2026-12-21 |
|---|---|---|
| iOS 15+ | Core Haptics: strength, sharpness, curves. UIKit for the system's feedback. iPhone 8 and later; iPads have no motor | 383 of 383 checks on an iPhone 13 (iOS 27), 344 of 344 in the simulator, which can't vibrate |
| Android 6+ (arm64, armv7, x86_64) | VibrationEffect: strength over time (Android 8), the motor's ready clicks (Android 12), smooth lines (Android 16), where the phone has them | 383 of 383 on a Pixel 9 (Android 17) and in the Android 15 emulator |
| HTML5 | `navigator.vibrate`, on and off only: Chrome, Edge and Samsung Internet on Android. Never on iPhones or in Firefox | 344 of 344 in Edge on Windows |
| macOS | clicks of a Force Touch trackpad, while a finger is on it | 344 of 344 on a Mac without a trackpad |
| Windows, Linux | nothing: every function that plays answers `NotSupported`. For controllers use `gamepad_set_vibration` | 344 of 344 on both |

The self-test compares what made-up phones of six kinds are asked for, so the same 344 checks run everywhere (real phones and Android have 39 more, for the motor), and the effects have the same checksum everywhere. Beyond that:

- Apple's own Core Haptics, on a Mac, accepts every ready effect and every AHAP file that GMHaptics wrote in the test, and GMHaptics reads what Apple writes (279 checks).
- Android's own list of what it vibrated (`dumpsys vibrator_manager`, emulator): clicks, waves and the system's feedback arrive with the strengths and times we asked for, also a hit over a running engine, which then goes on.
- A browser that says it is a phone: `navigator.vibrate` gets each pattern, nothing before the first tap on the page, and silence when the player leaves.

**In the hand, on 2026-12-21:** one person felt the demo on an iPhone 13 and a Pixel 9 and found it good: the ready effects, the three strengths of taps, a hit over a running engine, the vibration that follows a finger, drawn patterns, and loops that stop.

**Never tried:** the smooth lines of Android 16 (the Pixel 9 has none), a real trackpad, a real phone's browser, Android phones older than Android 15, the phones' own vibration settings, silent and battery saver modes, a phone call during play. [This list](docs/PHONE_CHECKLIST.md) says what to check with a phone in the hand.

## What the player's settings do

- **Android 13 and later:** effects and patterns count as media vibration, and Android applies the phone's setting for that. The system's feedback (`haptics_feedback`) follows "touch feedback".
- **iPhone:** `haptics_feedback` is Apple's own feedback. For patterns, Apple's documents don't say whether "System Haptics" switches them off, and we have not tried it.
- **Browser:** a web page can't know.

No system tells the game that vibration is off. Give your players a switch: `haptics_set_enabled` and `haptics_set_strength`.

## Is there something like it already?

Looked up on 2026-12-20 and 21: YoYo Games' GitHub, GitHub in general, the Marketplace and itch.io. Nobody else uses the name GMHaptics.

| | |
|---|---|
| [GMEXT-MobileUtils](https://github.com/YoYoGames/GMEXT-MobileUtils) (YoYo Games) | one vibration of a given length, and the ready clicks of Android and iOS. **If that is all you need, take it.** No patterns, curves, loops, live changes, AHAP or strength |
| [GMEXT-Interhaptics](https://github.com/YoYoGames/GMEXT-Interhaptics) (YoYo Games) | Windows only, for Razer's devices, with Razer's own SDK |
| OnzaEstudio on itch.io: [Android Vibration](https://onzaestudio.itch.io/android-vibrator), [Haptics HTML5](https://onzaestudio.itch.io/haptics-html5-gms-2) | one for Android (lengths, on and off patterns, ready clicks), one for browsers (fades, heartbeat). Two sets of functions, no iOS |
| [vibrate](https://navidrct.itch.io/vibrate) on itch.io | Android, without a description |
| [Good Vibes](https://github.com/mrdaneeyul/good-vibes) | patterns with curves for controllers, not for phones |
| Marketplace: "haptics" by GamePhase and others | Android only, or single vibrations; several are from the time of GameMaker 1.4 |

## Support

GMHaptics is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

Free, also in games you sell. Your credits must show the line

    Uses GMHaptics by Kaguva Games

See [LICENSE](LICENSE) and [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt). GMHaptics is not made or endorsed by Apple, Google or YoYo Games.
