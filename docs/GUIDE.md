# GMHaptics: the guide

- [How it works](#how-it-works)
- [Playing](#playing) · [Live changes](#live-changes) · [Patterns](#patterns) · [AHAP files](#ahap-files) · [From a sound](#from-a-sound)
- [Options menu](#options-menu) · [Events and errors](#events-and-errors) · [What each device does](#what-each-device-does)
- [Tests without a phone](#tests-without-a-phone) · [All functions](#all-functions)

## How it works

A **pattern** is made of two things:

- a **tap**: one short knock;
- a **buzz**: a vibration that lasts, and can fade in and out.

Each has an **intensity** (how strong) and a **sharpness** (0 = round and soft, 1 = crisp), both from 0 to 1. Two curves can bend the whole pattern: one multiplies the intensity, one is added to the sharpness. **All times are milliseconds.**

You make a pattern once. An iPhone plays it as it is. Other devices get as close as they can, see [what each device does](#what-each-device-does).

Nothing waits for the device: a thread of its own talks to it, and keeps the time when a frame of the game is slow. In a browser this happens once per frame.

## Playing

```gml
haptics_tap(0.8, 0.5);                                  // one knock: intensity, sharpness
haptics_buzz(300, 0.6, 0.2);                            // 300 ms
haptics_play_effect(HapticsEffect.Explosion, 1, false); // effect, strength, loop
engine = haptics_play_effect(HapticsEffect.Engine, 0.6, true);
haptics_stop(engine);
haptics_stop_all();
```

These functions return the number of a **player** (1 or more), or a `HapticsError` below 0. You can ignore it for short effects.

**The ready effects:** Tap, LightTap, HeavyTap, DoubleTap, Success, Warning, Error, HeavyHit, Explosion, Gunshot, Laser, Footstep, Landing, Coin, PowerUp, PowerDown, GlassBreak, Countdown (three short and one long, a second apart). Engine, Heartbeat, Rain, Purr and Alarm are made to loop.

**The system's own feedback** feels the same as in other apps of this phone. Use it for menus:

```gml
haptics_feedback(HapticsFeedback.Selection);   // a value moved by one step
haptics_feedback(HapticsFeedback.Success);
```

It returns a `HapticsError`, not a player. Where the system has no such feedback, a similar pattern plays.

`haptics_prepare()` wakes the device a moment before you need it. On an iPhone the first effect after a pause then comes without delay.

Up to 64 players can go on at the same time.

## Live changes

```gml
// Step: the engine follows the gas
haptics_set_player(engine, lerp(0.2, 1, gas), gas - 0.5);
```

`haptics_set_player(player, intensity, sharpness)` multiplies the pattern's intensity (0 to 1) and adds to its sharpness (-1 to 1). You may call it every frame: the extension passes on only as many changes as the device can take.

Patterns with curves or fades cost more to change on an iPhone, because Core Haptics must start them anew. For something that changes all the time, use a loop without them. The looping effects are made that way, except Purr, which swells and fades.

`haptics_get_output()` tells how strong everything together is right now. A picture can shake along with it.

## Patterns

```gml
hit = haptics_pattern_create();
haptics_pattern_add_tap(hit, 0, 1, 0.8);                    // time, intensity, sharpness
haptics_pattern_add_buzz(hit, 20, 400, 0.7, 0.2, 0, 300);   // time, length, intensity, sharpness, fade in, fade out
haptics_pattern_set_sharpness_curve(hit, [0, 0, 400, -0.2]);// [time, value, time, value...]

haptics_play(hit, 1, false);
haptics_pattern_destroy(hit);                               // what plays goes on
```

- Curves are straight lines between their points. Before the first point and after the last one the value stays as it is there. `[]` removes a curve.
- `haptics_pattern_set_length` makes room for a pause at the end of a loop.
- `haptics_pattern_from_effect` gives a copy of a ready effect to change.
- `haptics_pattern_get_info` returns `length`, `taps`, `buzzes` and `skipped`, or `undefined`. With `haptics_pattern_get_intensity` and `haptics_pattern_get_sharpness` you can draw a pattern, as the demo does.
- Limits: 10 minutes, 8192 taps and buzzes, 16384 points of a curve, 10000 patterns.

## AHAP files

AHAP is Apple's text format for haptic patterns, and several editors write it. Here such a file plays on every platform:

```gml
var _b = buffer_load("boom.ahap");
boom = haptics_pattern_from_ahap(buffer_read(_b, buffer_text));
buffer_delete(_b);
```

`haptics_pattern_to_ahap` gives the text of your pattern. Sounds inside AHAP files are left out; `haptics_pattern_get_info(p).skipped` counts what was. Put the file's name in lower case: on iPhones and Linux, capitals matter.

## From a sound

```gml
var _b = buffer_load("explosion.wav");
rumble = haptics_pattern_from_wav(_b);
buffer_delete(_b);
```

The loudness becomes the intensity, beats become taps, and high sounds feel sharper than low ones. `.wav` files with 8, 16, 24 or 32 bits work; packed ones (ADPCM) don't. For samples that your game made or recorded: `haptics_pattern_from_sound(buffer, offset, size, sample_rate, channels, HapticsSamples.S16)`; `size` -1 means up to the end.

Make the pattern while loading, not in the middle of play, and start sound and pattern together.

## Options menu

Not everyone likes vibration, and for some people it is a problem. Give players a switch and a slider:

```gml
haptics_set_enabled(false);   // silence at once; everything that plays answers SwitchedOff
haptics_set_strength(0.5);    // for everything, also for what plays now
```

The extension doesn't save them: put them into your settings file. `haptics_shutdown` sets both back.

## Events and errors

```gml
haptics_set_callback(function(_e)   // a HapticsEvent
{
    if (_e.type == HapticsEventType.Failed) show_debug_message(_e.message);
    if (_e.type == HapticsEventType.Ended && _e.reason == HapticsReason.AppLeft) show_debug_message("the player left");
});
```

| Reason | |
|---|---|
| Finished | played to its end |
| Game | you stopped it |
| AppLeft | the player left the app. It doesn't come back by itself: start your loops again |
| System | the system stopped it, such as for a phone call |
| Error | the device failed; a `Failed` event with the words came before |

| Error | |
|---|---|
| NotSupported | nothing here can vibrate |
| InvalidArgument | `haptics_last_error()` says which one |
| InvalidPattern | no pattern has this number |
| SwitchedOff | `haptics_set_enabled(false)` |
| Unavailable | the player is in another app |
| Failed | too many players or patterns, or the device refused |

## What each device does

`haptics_get_info().level` says what to expect:

| Level | Where | What a pattern becomes |
|---|---|---|
| Full | iPhone 8 and later; Android 16 phones with smooth lines | everything: strength, sharpness, curves |
| Strength | most Android phones | the strength over time. Sharpness has no effect, except that taps get shorter when they are sharper |
| OnOff | simple Android phones; Android 7 and older; browsers | taps get shorter when they are weaker, and buzzes become pulses |
| Clicks | Mac with a Force Touch trackpad | each tap is one click of three strengths, a buzz a row of clicks |
| None | Windows, Linux, iPads, iPhones with a browser | nothing |

On Android, a pattern of taps alone uses the motor's ready clicks where the phone has them (`primitives`), and a buzz that changes uses smooth lines where it has them (`envelopes`).

When several things play at the same time, an iPhone mixes them. Elsewhere the extension does, and the strongest one wins at each moment.

### The phone's own settings

| | |
|---|---|
| Android 13 and later, patterns and effects | they are marked as media vibration (Android's advice for games), and the system applies its own setting for that. `haptics_set_usage(HapticsUsage.Touch)` puts them under "touch feedback" instead |
| Android 8 to 12 | marked as game sound (`USAGE_GAME`), or as touch feedback |
| Android, `haptics_feedback` | always under the phone's "touch feedback" setting. `haptics_get_info().touch_setting` is 0 when that is off |
| iPhone, `haptics_feedback` | Apple's system feedback: iOS decides |
| iPhone, patterns | Apple's documents don't say what happens when "System Haptics" is off. We have not tried it, so don't count on either |
| Browser | nothing to ask or read. The system may stay silent without telling |
| Mac | the trackpad's setting counts, and the system leaves clicks out while no finger is on it |

No system tells a game "vibration is off", so always have your own switch.

### Good to know

- **iPhone and the microphone:** iOS is silent while a game records. `haptics_allow_while_recording(true)` changes that; the microphone may then hear the motor.
- **Low Power Mode, battery saver and a hot phone** can take vibration away without a word.
- **Browsers:** only Chromium's browsers on Android have it (Chrome, Edge, Samsung Internet). It starts after the player's first tap on the page, and browsers refuse it to a game inside a frame of another site, as on most game portals: a `Failed` event says so once you try. Firefox took it out, Safari never had it. There is a trick with a hidden switch that makes iPhones tick once; we leave it out, as Apple can end it any day.
- **Controllers** don't belong here: use `gamepad_set_vibration`.

## Tests without a phone

A made-up device takes the place of the real one, and writes down what it was asked for:

```gml
haptics_test_device(HapticsTestDevice.Strength);
haptics_play_effect(HapticsEffect.DoubleTap, 1, false);
// a frame later
show_debug_message(haptics_test_get_orders());   // ["0 wave 18:179 92:0 18:179"]
haptics_test_device(HapticsTestDevice.None);
```

| Order | |
|---|---|
| `wave 18:179 92:0` | milliseconds : strength 0 to 255 |
| `switch on31 off79` | milliseconds |
| `ready +0 click 0.70 +98 click 0.70` | pause, kind (click, tick, lowtick, thud), strength |
| `envelope from 0.90 20:0.90/0.87` | sharpness at the start; milliseconds : intensity / sharpness to reach |
| `trackpad generic` | alignment (weak), generic, level (strong) |
| `start 3 x0.80 s+0.00 at 0 loop`, `change ...`, `stop 3` | for devices that mix: player, strength, sharpness, position in ms |
| `feedback 6`, `cancel` | |

The number in front is the time in ms since `haptics_test_device`, and `repeat` at the end means for ever. The real device's orders are there too, after `haptics_test_device(HapticsTestDevice.None)`. `haptics_test_event` makes a phone call, a restart of the haptic server, a failure and more.

## All functions

| | |
|---|---|
| `haptics_is_supported()`, `haptics_get_info()`, `haptics_get_version()` | the device; `HapticsInfo`: supported, level, mixes, primitives, envelopes, touch_setting, resonance (Hz, 0 = unknown), backend |
| `haptics_last_error()` | why the last function returned an error; "" after a success |
| `haptics_set_callback(callback)`, `haptics_clear_callback()` | [events](#events-and-errors) |
| `haptics_prepare()` | wakes the device |
| `haptics_set_enabled(yes)`, `haptics_get_enabled()`, `haptics_set_strength(0..1)`, `haptics_get_strength()` | [options](#options-menu) |
| `haptics_set_usage(usage)` | Android: which setting of the phone counts |
| `haptics_allow_while_recording(yes)` | iPhone |
| `haptics_tap(intensity, sharpness)`, `haptics_buzz(length, intensity, sharpness)`, `haptics_play_effect(effect, strength, loop)`, `haptics_play(pattern, strength, loop)` | play; return a player |
| `haptics_feedback(feedback)` | the system's own |
| `haptics_stop(player)`, `haptics_stop_all()`, `haptics_is_playing(player)`, `haptics_get_position(player)` | players |
| `haptics_set_player(player, intensity, sharpness)`, `haptics_get_output()` | [live](#live-changes) |
| `haptics_pattern_create()`, `_destroy(pattern)`, `_add_tap(...)`, `_add_buzz(...)`, `_set_intensity_curve(pattern, points)`, `_set_sharpness_curve(pattern, points)`, `_set_length(pattern, length)`, `_get_info(pattern)`, `_get_intensity(pattern, time)`, `_get_sharpness(pattern, time)` | [patterns](#patterns) |
| `haptics_pattern_from_effect(effect)`, `_from_ahap(text)`, `_to_ahap(pattern)`, `_from_sound(...)`, `_from_wav(buffer)` | from other things |
| `haptics_shutdown()` | everything stops; patterns, callback and options are gone |
| `haptics_test_device(device)`, `haptics_test_event(event)`, `haptics_test_get_orders()` | [tests](#tests-without-a-phone) |
