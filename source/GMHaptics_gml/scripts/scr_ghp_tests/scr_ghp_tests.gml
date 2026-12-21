// The autotest. Made-up devices (haptics_test_device) write down what they were asked for, so every kind of phone is checked on
// every platform. The real motor plays each effect for a moment, and nothing may fail.

function ht_start()
{
    global.ht_state = { passed: 0, failed: 0, lines: [], part: "", index: -1, frames: 0, done: false, before: 0, bad: 0, time: 0, wait: undefined, parts: [], s: {}, events: [] };
    array_push(global.ht_state.parts, ["the real device", ht_real], ["the real motor", ht_motor], ["wrong arguments", ht_arguments], ["patterns", ht_patterns], ["all effects", ht_effects],
        ["AHAP", ht_ahap], ["from a sound", ht_sound], ["orders: trackpad", ht_trackpad], ["orders: on and off", ht_onoff], ["orders: strength", ht_strength], ["orders: ready clicks", ht_ready],
        ["orders: smooth lines", ht_lines], ["orders: Core Haptics", ht_full], ["ending by itself", ht_ends], ["for ever", ht_forever], ["live changes", ht_live], ["two at once", ht_two],
        ["strength and off switch", ht_switch], ["leaving the app", ht_leave], ["the system stops it", ht_system], ["the device starts anew", ht_reset], ["broken", ht_broken],
        ["feedback", ht_feedback], ["many", ht_many], ["shutdown", ht_shutdown]);
}

/// Call every frame until global.ht_state.done
function ht_step()
{
    var _t = global.ht_state;
    if (_t.done) return;
    _t.frames++;
    if (_t.wait != undefined)
    {
        var _w = _t.wait;
        if (!_w())
        {
            if (get_timer() - _t.time < 20000000) return;
            ht_ok(false, "this never ended");
        }
        _t.wait = undefined;
    }
    if (_t.index >= 0) ht_log($"{_t.part}: {_t.passed + _t.failed - _t.before} checks, {_t.failed - _t.bad} failed, {(get_timer() - _t.time) div 1000} ms");
    _t.index++;
    _t.frames = 0;
    if (_t.index >= array_length(_t.parts)) { _t.part = ""; _t.done = true; return; }
    _t.part = _t.parts[_t.index][0];
    _t.before = _t.passed + _t.failed;
    _t.bad = _t.failed;
    _t.time = get_timer();
    _t.s = {};
    var _f = _t.parts[_t.index][1];
    _t.wait = _f();
}

function ht_log(_line) { array_push(global.ht_state.lines, _line); show_debug_message("GHP: " + _line); }
function ht_ok(_good, _what)
{
    if (_good) { global.ht_state.passed++; return true; }
    global.ht_state.failed++;
    if (global.ht_state.failed - global.ht_state.bad <= 12) ht_log($"  FAILED {global.ht_state.part}: {_what}   [{haptics_last_error()}]");
    return false;
}
function ht_same(_value, _expected, _what) { return ht_ok(_value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function ht_near(_value, _expected, _what, _by = 0.0001) { return ht_ok(abs(_value - _expected) <= _by, $"{_what}: {_value}, expected {_expected}"); }
/// A HapticsError, with words in haptics_last_error when it isn't Ok
function ht_code(_code, _expected, _what) { return ht_ok(_code == _expected && (haptics_last_error() != "") == (_expected != 0), $"{_what}: {_code}, expected {_expected}"); }
/// ms since this part began
function ht_ms() { return (get_timer() - global.ht_state.time) / 1000; }

/// A new made-up device, and the events into global.ht_state.events
function ht_device(_kind)
{
    ht_code(haptics_test_device(_kind), HapticsError.Ok, "test_device");
    ht_listen();
}
/// The events go into a new list: late ones of the part before don't get in
function ht_listen()
{
    global.ht_state.events = [];
    haptics_set_callback(method({ list: global.ht_state.events }, function(_e) { array_push(list, _e); }));
}
/// What the made-up device was asked for, without the times
function ht_orders()
{
    var _list = haptics_test_get_orders();
    for (var _i = 0; _i < array_length(_list); _i++) _list[_i] = string_delete(_list[_i], 1, string_pos(" ", _list[_i]));
    return _list;
}
/// Plays effects on a made-up device, one after the other, and compares what it is asked for. _list: [effect, loop, order...]
function ht_plays(_kind, _list)
{
    var _s = global.ht_state.s;
    _s.kind = _kind;
    _s.list = _list;
    _s.next = 0;
    _s.player = 0;
    _s.since = 0;
    return function()
    {
        var _s = global.ht_state.s;
        if (_s.player == 0)
        {
            if (_s.next >= array_length(_s.list)) return true;
            ht_device(_s.kind);
            _s.player = haptics_play_effect(_s.list[_s.next][0], 1, _s.list[_s.next][1]);
            ht_ok(_s.player > 0, "play_effect");
            _s.since = current_time;
            return false;
        }
        var _orders = ht_orders();
        if (array_length(_orders) == 0 || current_time - _s.since < 60) return false;
        ht_same(string_replace(_orders[0], $"start {_s.player} ", "start "), _s.list[_s.next][2], $"effect {_s.list[_s.next][0]}");
        haptics_stop_all();
        _s.player = 0;
        _s.next++;
        return false;
    };
}

// ------------------------------------------------------------------------------------------------ the real thing

function ht_real()
{
    haptics_test_device(HapticsTestDevice.None);
    var _i = haptics_get_info();
    ht_same(haptics_get_version(), "1.0.0", "version");
    ht_same(_i.supported, haptics_is_supported(), "supported");
    ht_same(_i.supported, _i.level != HapticsLevel.None, "level");
    ht_ok(_i.backend != "", "backend");
    ht_ok(_i.touch_setting >= -1, "touch setting");
    ht_ok(_i.resonance >= 0, "resonance");
    ht_log($"  {_i.backend}: level {_i.level}, mixes {_i.mixes}, ready clicks {_i.primitives}, smooth lines {_i.envelopes}, touch setting {_i.touch_setting}, resonance {_i.resonance}");
    if (_i.supported) return;
    // nothing to vibrate: everything says so, and nothing breaks
    ht_code(haptics_tap(1, 1), HapticsError.NotSupported, "tap");
    ht_code(haptics_buzz(100, 1, 1), HapticsError.NotSupported, "buzz");
    ht_code(haptics_play_effect(HapticsEffect.Rain, 1, true), HapticsError.NotSupported, "play_effect");
    ht_code(haptics_feedback(HapticsFeedback.Success), HapticsError.NotSupported, "feedback");
    ht_code(haptics_prepare(), HapticsError.NotSupported, "prepare");
    ht_code(haptics_set_usage(HapticsUsage.Touch), HapticsError.Ok, "set_usage");
    ht_code(haptics_set_usage(HapticsUsage.Game), HapticsError.Ok, "set_usage back");
    ht_same(haptics_get_output(), 0, "output");
    haptics_stop_all();
}

/// Each effect for a moment on the real motor, if there is one
function ht_motor()
{
    ht_listen();
    if (!haptics_is_supported()) return;
    if (os_browser != browser_not_a_browser) return; // it waits for a tap on the page: tried from outside, tools/web/plan_phone.json
    ht_code(haptics_prepare(), HapticsError.Ok, "prepare");
    ht_code(haptics_set_usage(HapticsUsage.Touch), HapticsError.Ok, "usage: touch");
    ht_code(haptics_set_usage(HapticsUsage.Game), HapticsError.Ok, "usage: game");
    var _s = global.ht_state.s;
    _s.next = 0;
    _s.since = -1000;
    _s.loop = 0;
    return function()
    {
        var _s = global.ht_state.s;
        if (current_time - _s.since < 150) return false;
        _s.since = current_time;
        if (_s.next < 23) ht_ok(haptics_play_effect(_s.next, 0.7, _s.next >= HapticsEffect.Engine) > 0, $"effect {_s.next}");
        else if (_s.next == 23) { haptics_stop_all(); _s.loop = haptics_play_effect(HapticsEffect.Engine, 1, true); }
        else if (_s.next < 28) ht_code(haptics_set_player(_s.loop, 1 - (_s.next - 23) * 0.2, 0.1), HapticsError.Ok, "set_player");
        else if (_s.next == 28) { ht_ok(haptics_is_playing(_s.loop) && haptics_get_output() > 0, "it plays"); haptics_stop_all(); }
        else if (_s.next < 43) ht_code(haptics_feedback(_s.next - 29), HapticsError.Ok, $"feedback {_s.next - 29}");
        if (_s.next mod 3 == 2 && _s.next < 23) haptics_stop_all();
        _s.next++;
        if (_s.next < 46) return false;
        var _events = global.ht_state.events, _failed = "";
        for (var _i = 0; _i < array_length(_events); _i++) if (_events[_i].type == HapticsEventType.Failed) _failed += _events[_i].message + "; ";
        ht_same(_failed, "", "failures");
        ht_ok(array_length(_events) >= 23, "each one ended");
        return true;
    };
}

// ------------------------------------------------------------------------------------------------ patterns

function ht_arguments()
{
    ht_device(HapticsTestDevice.Full);
    var _bad = HapticsError.InvalidArgument, _p = haptics_pattern_create();
    ht_code(haptics_tap(1.1, 0), _bad, "tap 1.1");
    ht_code(haptics_tap(0.5, -1), _bad, "tap sharpness -1");
    ht_code(haptics_tap(NaN, 0), _bad, "tap NaN");
    ht_code(haptics_buzz(0, 1, 1), _bad, "buzz 0 ms");
    ht_code(haptics_buzz(600001, 1, 1), _bad, "buzz too long");
    ht_code(haptics_buzz(infinity, 1, 1), _bad, "buzz infinity");
    ht_code(haptics_play_effect(23, 1, false), _bad, "effect 23");
    ht_code(haptics_play_effect(-1, 1, false), _bad, "effect -1");
    ht_code(haptics_play_effect(HapticsEffect.Tap, 2, false), _bad, "strength 2");
    ht_code(haptics_feedback(14), _bad, "feedback 14");
    ht_code(haptics_set_strength(-0.1), _bad, "set_strength");
    ht_code(haptics_set_strength(NaN), _bad, "set_strength NaN");
    ht_code(haptics_set_usage(2), _bad, "set_usage");
    ht_code(haptics_stop(999999), _bad, "stop");
    ht_code(haptics_set_player(999999, 1, 0), _bad, "set_player");
    ht_code(haptics_set_player(1, 1, 2), _bad, "set_player sharpness");
    ht_code(haptics_play(999999, 1, false), HapticsError.InvalidPattern, "play");
    ht_code(haptics_play(_p, 1, false), _bad, "play an empty pattern");
    ht_code(haptics_pattern_destroy(0), HapticsError.InvalidPattern, "destroy");
    ht_code(haptics_pattern_add_tap(0, 0, 1, 1), HapticsError.InvalidPattern, "add_tap to nothing");
    ht_code(haptics_pattern_add_tap(_p, -1, 1, 1), _bad, "add_tap time");
    ht_code(haptics_pattern_add_buzz(_p, 0, 100, 1, 1, 60, 60), _bad, "add_buzz fades too long");
    ht_code(haptics_pattern_add_buzz(_p, 0, 100, 1, 1, -1, 0), _bad, "add_buzz fade below 0");
    ht_code(haptics_pattern_set_intensity_curve(_p, [0, 1, 5]), _bad, "curve of 3 numbers");
    ht_code(haptics_pattern_set_intensity_curve(_p, [10, 1, 5, 1]), _bad, "curve backwards");
    ht_code(haptics_pattern_set_intensity_curve(_p, [0, -0.5]), _bad, "intensity curve below 0");
    ht_code(haptics_pattern_set_sharpness_curve(_p, [0, 1.5]), _bad, "sharpness curve above 1");
    ht_code(haptics_pattern_set_length(_p, -1), _bad, "set_length");
    ht_same(haptics_pattern_get_info(0), undefined, "info of nothing");
    ht_same(haptics_pattern_get_intensity(0, 0), -1, "intensity of nothing");
    ht_same(haptics_pattern_to_ahap(0), "", "AHAP of nothing");
    ht_same(haptics_get_position(1), -1, "position of nothing");
    ht_ok(!haptics_is_playing(1), "nothing plays");
    ht_code(haptics_test_device(9), _bad, "test_device");
    ht_code(haptics_test_event(9), _bad, "test_event");
    ht_code(haptics_pattern_destroy(_p), HapticsError.Ok, "destroy");
    ht_code(haptics_pattern_destroy(_p), HapticsError.InvalidPattern, "destroy twice");
}

function ht_patterns()
{
    var _p = haptics_pattern_create();
    ht_ok(_p > 0, "create");
    ht_code(haptics_pattern_add_tap(_p, 500, 1, 0.5), 0, "add_tap");
    ht_code(haptics_pattern_add_buzz(_p, 0, 400, 0.8, 0.2, 100, 200), 0, "add_buzz");
    var _i = haptics_pattern_get_info(_p);
    ht_same(_i.taps, 1, "taps");
    ht_same(_i.buzzes, 1, "buzzes");
    ht_same(_i.length, 520, "length");
    ht_near(haptics_pattern_get_intensity(_p, 50), 0.4, "fading in");
    ht_near(haptics_pattern_get_intensity(_p, 150), 0.8, "loud");
    ht_near(haptics_pattern_get_intensity(_p, 300), 0.4, "fading out");
    ht_same(haptics_pattern_get_intensity(_p, 450), 0, "between");
    ht_same(haptics_pattern_get_intensity(_p, 505), 1, "tap");
    ht_near(haptics_pattern_get_sharpness(_p, 150), 0.2, "sharpness");
    ht_code(haptics_pattern_set_intensity_curve(_p, [100, 1, 200, 0.5]), 0, "intensity curve");
    ht_near(haptics_pattern_get_intensity(_p, 150), 0.6, "with a curve");
    ht_near(haptics_pattern_get_intensity(_p, 505), 0.5, "the tap too");
    ht_code(haptics_pattern_set_sharpness_curve(_p, [0, 0, 400, -1]), 0, "sharpness curve");
    ht_near(haptics_pattern_get_sharpness(_p, 40), 0.1, "duller");
    ht_same(haptics_pattern_get_sharpness(_p, 300), 0, "not below 0");
    ht_code(haptics_pattern_set_intensity_curve(_p, []), 0, "no curve");
    ht_near(haptics_pattern_get_intensity(_p, 150), 0.8, "without it");
    ht_code(haptics_pattern_set_length(_p, 1000), 0, "set_length");
    ht_same(haptics_pattern_get_info(_p).length, 1000, "longer");
    haptics_pattern_destroy(_p);
}

function ht_effects()
{
    // the same numbers on every platform
    var _sum = 7;
    for (var _e = 0; _e < 23; _e++)
    {
        var _p = haptics_pattern_from_effect(_e), _i = haptics_pattern_get_info(_p);
        ht_ok(_p > 0 && _i.taps + _i.buzzes > 0 && _i.length > 0, $"effect {_e}");
        for (var _t = 0; _t < _i.length; _t += 5)
            _sum = (_sum * 31 + round(haptics_pattern_get_intensity(_p, _t) * 1000) + round(haptics_pattern_get_sharpness(_p, _t) * 1000) * 7) mod 1000003;
        haptics_pattern_destroy(_p);
    }
    ht_log($"  checksum {_sum}");
    ht_same(haptics_pattern_from_effect(23), HapticsError.InvalidArgument, "effect 23");
}

function ht_ahap()
{
    var _wrong = ["", "{", "[1, 2]", "{\"Pattern\": 3}", "{\"Pattern\": [}", "hello"];
    for (var _i = 0; _i < array_length(_wrong); _i++) ht_code(haptics_pattern_from_ahap(_wrong[_i]), HapticsError.InvalidArgument, $"not AHAP: {_wrong[_i]}");
    // json_stringify as a game would do it
    var _file = { Version: 1.0, Pattern: [
        { Event: { Time: 0.0, EventType: "HapticTransient", EventParameters: [{ ParameterID: "HapticIntensity", ParameterValue: 0.8 }, { ParameterID: "HapticSharpness", ParameterValue: 0.4 }] } },
        { Event: { Time: 0.015, EventType: "HapticContinuous", EventDuration: 0.25, EventParameters: [{ ParameterID: "HapticIntensity", ParameterValue: 0.6 }] } },
        { Event: { Time: 0, EventType: "AudioCustom", EventWaveformPath: "a.wav", EventParameters: [] } },
        { ParameterCurve: { ParameterID: "HapticIntensityControl", Time: 0.1, ParameterCurveControlPoints: [{ Time: 0, ParameterValue: 1 }, { Time: 0.1, ParameterValue: 0 }] } }] };
    var _p = haptics_pattern_from_ahap(json_stringify(_file)), _info = haptics_pattern_get_info(_p);
    ht_ok(_p > 0, "from_ahap");
    ht_same(_info.taps, 1, "taps");
    ht_same(_info.buzzes, 1, "buzzes");
    ht_same(_info.skipped, 1, "the sound is skipped");
    ht_near(_info.length, 265, "length");
    ht_near(haptics_pattern_get_intensity(_p, 60), 0.6, "buzz");
    ht_near(haptics_pattern_get_intensity(_p, 150), 0.3, "curve");
    haptics_pattern_destroy(_p);
    for (var _e = 0; _e < 23; _e++) // there and back
    {
        var _a = haptics_pattern_from_effect(_e), _text = haptics_pattern_to_ahap(_a), _b = haptics_pattern_from_ahap(_text), _most = 0;
        var _ia = haptics_pattern_get_info(_a), _ib = haptics_pattern_get_info(_b);
        ht_ok(_ib != undefined && _ia.taps == _ib.taps && _ia.buzzes == _ib.buzzes, $"effect {_e} there and back");
        ht_ok(is_struct(json_parse(_text)), $"effect {_e}: GameMaker reads it");
        haptics_pattern_destroy(_a);
        haptics_pattern_destroy(_b);
    }
}

function ht_sound()
{
    // half a second of silence, a beat, and a tone of 200 Hz that fades away in a second. As numbers of three kinds and as a WAV file
    var _rate = 22050, _n = _rate * 2, _b = [buffer_create(_n * 2, buffer_fixed, 1), buffer_create(_n * 4, buffer_fixed, 1), buffer_create(_n, buffer_fixed, 1), buffer_create(44 + _n * 2, buffer_fixed, 1)];
    var _w = _b[3], _start = _rate div 2, _end = _start + _rate;
    buffer_write(_w, buffer_text, "RIFF"); buffer_write(_w, buffer_u32, 36 + _n * 2); buffer_write(_w, buffer_text, "WAVEfmt ");
    buffer_write(_w, buffer_u32, 16); buffer_write(_w, buffer_u16, 1); buffer_write(_w, buffer_u16, 1); buffer_write(_w, buffer_u32, _rate);
    buffer_write(_w, buffer_u32, _rate * 2); buffer_write(_w, buffer_u16, 2); buffer_write(_w, buffer_u16, 16); buffer_write(_w, buffer_text, "data"); buffer_write(_w, buffer_u32, _n * 2);
    for (var _i = 0; _i < _n; _i++)
    {
        var _v = _i >= _start && _i < _end ? 0.9 * sin(_i * 2 * pi * 200 / _rate) * (_end - _i) / _rate : 0, _s = round(_v * 32767);
        buffer_write(_b[0], buffer_s16, _s);
        buffer_write(_b[1], buffer_f32, _v);
        buffer_write(_b[2], buffer_u8, round(_v * 127) + 128);
        buffer_write(_w, buffer_s16, _s);
    }
    for (var _k = 0; _k < 4; _k++)
    {
        var _p = _k < 3 ? haptics_pattern_from_sound(_b[_k], 0, -1, _rate, 1, _k) : haptics_pattern_from_wav(_w), _i = haptics_pattern_get_info(_p);
        if (!ht_ok(_p > 0, $"sound {_k}")) continue;
        ht_same(_i.taps, 1, $"sound {_k}: beats");
        ht_near(_i.length, 2000, $"sound {_k}: length", 1);
        ht_same(haptics_pattern_get_intensity(_p, 250), 0, $"sound {_k}: silence");
        ht_ok(haptics_pattern_get_intensity(_p, 540) > 0.9, $"sound {_k}: loud");
        ht_ok(haptics_pattern_get_intensity(_p, 1300) < 0.6 && haptics_pattern_get_intensity(_p, 1300) > 0.2, $"sound {_k}: fading");
        haptics_pattern_destroy(_p);
    }
    var _half = haptics_pattern_from_sound(_b[0], _n, _n, _rate, 1, HapticsSamples.S16);
    ht_near(haptics_pattern_get_info(_half).length, 1000, "a part of it", 1);
    haptics_pattern_destroy(_half);
    ht_code(haptics_pattern_from_sound(_b[0], 0, _n * 2 + 1, _rate, 1, HapticsSamples.S16), HapticsError.InvalidArgument, "longer than the buffer");
    ht_code(haptics_pattern_from_sound(_b[0], _n * 3, -1, _rate, 1, HapticsSamples.S16), HapticsError.InvalidArgument, "offset outside");
    ht_code(haptics_pattern_from_sound(_b[0], 0, -1, 5, 1, HapticsSamples.S16), HapticsError.InvalidArgument, "sample rate 5");
    ht_code(haptics_pattern_from_sound(_b[0], 0, -1, _rate, 0, HapticsSamples.S16), HapticsError.InvalidArgument, "no channels");
    ht_code(haptics_pattern_from_sound(_b[0], 0, -1, _rate, 1, 7), HapticsError.InvalidArgument, "samples 7");
    ht_code(haptics_pattern_from_wav(_b[0]), HapticsError.InvalidArgument, "no WAV");
    for (var _k = 0; _k < 4; _k++) buffer_delete(_b[_k]);
}

// ------------------------------------------------------------------------------------------------ what the devices are asked for

function ht_trackpad() { return ht_plays(HapticsTestDevice.Clicks, [[HapticsEffect.HeavyTap, false, "trackpad level"], [HapticsEffect.LightTap, false, "trackpad alignment"], [HapticsEffect.Tap, false, "trackpad generic"]]); }
function ht_onoff()
{
    return ht_plays(HapticsTestDevice.OnOff, [[HapticsEffect.DoubleTap, false, "switch on31 off79 on31"], [HapticsEffect.HeavyHit, false, "switch on40 off10 on30 off20 on21 off29 on14"],
        [HapticsEffect.Success, false, "switch on27 off103 on40"]]);
}
function ht_strength()
{
    return ht_plays(HapticsTestDevice.Strength, [[HapticsEffect.DoubleTap, false, "wave 18:179 92:0 18:179"], [HapticsEffect.Heartbeat, true, "wave 26:255 144:0 26:166 664:0 repeat"],
        [HapticsEffect.HeavyHit, false, "wave 23:255 12:204 20:189 20:160 20:131 20:102 20:73 20:44 20:15"], [HapticsEffect.Alarm, false, "wave 250:255 250:0 250:255"]]);
}
function ht_ready()
{
    return ht_plays(HapticsTestDevice.Primitives, [[HapticsEffect.DoubleTap, false, "ready +0 click 0.70 +98 click 0.70"], [HapticsEffect.Heartbeat, false, "ready +0 click 1.00 +158 click 0.65"],
        [HapticsEffect.Footstep, false, "ready +0 lowtick 0.40 +48 click 0.20"], [HapticsEffect.HeavyHit, false, "wave 23:255 12:204 20:189 20:160 20:131 20:102 20:73 20:44 20:15"]]);
}
function ht_lines()
{
    return ht_plays(HapticsTestDevice.Envelopes, [[HapticsEffect.Laser, false, "envelope from 1.00 20:0.70/0.92 80:0.70/0.59 100:0.00/0.10 20:0.00/0.10"],
        [HapticsEffect.PowerDown, false, "envelope from 0.90 20:0.90/0.87 20:0.90/0.84 540:0.00/0.00 20:0.00/0.00"], [HapticsEffect.Tap, false, "ready +0 click 0.65"]]);
}
function ht_full() { return ht_plays(HapticsTestDevice.Full, [[HapticsEffect.HeavyHit, false, "start x1.00 s+0.00 at 0"], [HapticsEffect.Engine, true, "start x1.00 s+0.00 at 0 loop"]]); }

// ------------------------------------------------------------------------------------------------ playing

function ht_ends()
{
    ht_device(HapticsTestDevice.Strength);
    var _s = global.ht_state.s;
    _s.player = haptics_play_effect(HapticsEffect.Alarm, 1, false);
    _s.most = 0;
    _s.reached = -1;
    ht_ok(haptics_is_playing(_s.player), "it plays at once");
    return function()
    {
        var _s = global.ht_state.s;
        _s.most = max(_s.most, haptics_get_output());
        _s.reached = max(_s.reached, haptics_get_position(_s.player));
        var _e = global.ht_state.events;
        if (array_length(_e) == 0) return false;
        ht_same(_e[0].player, _s.player, "player");
        ht_same(_e[0].type, HapticsEventType.Ended, "type");
        ht_same(_e[0].reason, HapticsReason.Finished, "reason");
        ht_ok(!haptics_is_playing(_s.player), "it is over");
        ht_same(_s.most, 1, "output");
        ht_ok(_s.reached > 700 && _s.reached <= 1000, "position");
        ht_same(array_length(ht_orders()), 1, "one order, and no cancel at the end");
        return true;
    };
}
function ht_forever()
{
    ht_device(HapticsTestDevice.Strength);
    global.ht_state.s.player = haptics_play_effect(HapticsEffect.Engine, 1, true);
    return function()
    {
        if (ht_ms() < 1200) return false;
        var _p = global.ht_state.s.player;
        ht_ok(haptics_is_playing(_p), "still there");
        ht_same(array_length(ht_orders()), 1, "one order that repeats");
        ht_ok(haptics_get_position(_p) <= 480, "position goes round");
        ht_code(haptics_stop(_p), 0, "stop");
        ht_code(haptics_stop(_p), 0, "stop twice");
        ht_ok(!haptics_is_playing(_p), "stopped");
        global.ht_state.time = get_timer();
        global.ht_state.wait = undefined;
        array_insert(global.ht_state.parts, global.ht_state.index + 1, ["for ever: the end", function()
        {
            return function()
            {
                if (ht_ms() < 100) return false;
                var _o = ht_orders();
                ht_same(_o[array_length(_o) - 1], "cancel", "cancel");
                ht_same(global.ht_state.events[0].reason, HapticsReason.Game, "reason");
                return true;
            };
        }]);
        return true;
    };
}
function ht_live()
{
    ht_device(HapticsTestDevice.Full);
    var _s = global.ht_state.s;
    _s.player = haptics_play_effect(HapticsEffect.Engine, 1, true);
    _s.i = 0;
    return function()
    {
        var _s = global.ht_state.s;
        if (ht_ms() < 50) return false;
        if (_s.i < 30) { _s.i++; if (_s.i mod 5 == 0) ht_code(haptics_set_player(_s.player, _s.i / 30, _s.i / 30 - 0.5), 0, "set_player"); return false; }
        if (_s.i < 40) { _s.i++; return false; }
        var _o = ht_orders(), _last = _o[array_length(_o) - 1];
        ht_ok(string_pos($"change {_s.player} x1.00 s+0.50 at ", _last) == 1 && string_pos(" loop", _last) > 0, _last);
        ht_ok(array_length(_o) >= 4 && array_length(_o) <= 7, $"{array_length(_o)} orders");
        haptics_stop_all();
        return true;
    };
}
function ht_two()
{
    // a hit over a running engine: one mixed order, then the engine alone again
    ht_device(HapticsTestDevice.Strength);
    var _s = global.ht_state.s;
    _s.engine = haptics_play_effect(HapticsEffect.Engine, 0.5, true);
    _s.hit = 0;
    return function()
    {
        var _s = global.ht_state.s;
        if (ht_ms() < 100) return false;
        if (_s.hit == 0) { _s.hit = haptics_play_effect(HapticsEffect.HeavyTap, 1, false); return false; }
        if (ht_ms() < 400) return false;
        var _o = ht_orders();
        ht_same(array_length(_o), 3, "orders");
        ht_ok(string_pos("wave 22:255 1:", _o[1]) == 1 && string_pos("repeat", _o[1]) == 0, _o[1]);
        ht_ok(string_pos("repeat", _o[2]) > 0 && string_pos(":255", _o[2]) == 0, _o[2]);
        ht_ok(haptics_is_playing(_s.engine) && !haptics_is_playing(_s.hit), "the engine goes on");
        haptics_stop_all();
        return true;
    };
}
function ht_switch()
{
    ht_device(HapticsTestDevice.Strength);
    ht_code(haptics_set_strength(0.5), 0, "set_strength");
    ht_same(haptics_get_strength(), 0.5, "get_strength");
    ht_ok(haptics_get_enabled(), "enabled");
    global.ht_state.s.player = haptics_play_effect(HapticsEffect.Alarm, 0.5, true);
    return function()
    {
        if (ht_ms() < 60) return false;
        ht_same(ht_orders()[0], "wave 250:64 250:0 250:64 250:0 repeat", "half of a half");
        haptics_set_enabled(false);
        ht_ok(!haptics_get_enabled(), "switched off");
        ht_ok(!haptics_is_playing(global.ht_state.s.player), "that stops all");
        ht_code(haptics_tap(1, 1), HapticsError.SwitchedOff, "tap");
        ht_code(haptics_feedback(HapticsFeedback.Success), HapticsError.SwitchedOff, "feedback");
        haptics_set_enabled(true);
        ht_ok(haptics_tap(1, 1) > 0, "on again");
        ht_code(haptics_set_strength(1), 0, "full strength");
        haptics_stop_all();
        return true;
    };
}
function ht_leave()
{
    ht_device(HapticsTestDevice.Full);
    var _p = haptics_play_effect(HapticsEffect.Rain, 1, true);
    ht_code(haptics_test_event(HapticsTestEvent.AppLeft), 0, "leave");
    ht_ok(!haptics_is_playing(_p), "silence");
    ht_code(haptics_tap(1, 1), HapticsError.Unavailable, "tap");
    ht_code(haptics_test_event(HapticsTestEvent.AppBack), 0, "back");
    ht_ok(!haptics_is_playing(_p), "it doesn't come back by itself");
    ht_ok(haptics_tap(1, 1) > 0, "a new one does");
    return function()
    {
        var _e = global.ht_state.events;
        if (array_length(_e) < 2) return false;
        ht_same(_e[0].reason, HapticsReason.AppLeft, "reason");
        ht_same(_e[1].reason, HapticsReason.Finished, "the new one");
        return true;
    };
}
function ht_system()
{
    ht_device(HapticsTestDevice.Full);
    haptics_play_effect(HapticsEffect.Purr, 1, true);
    ht_code(haptics_test_event(HapticsTestEvent.Stopped), 0, "a phone call");
    ht_ok(haptics_tap(1, 1) > 0, "the next one plays");
    return function()
    {
        if (array_length(global.ht_state.events) == 0) return false;
        ht_same(global.ht_state.events[0].reason, HapticsReason.System, "reason");
        return true;
    };
}
function ht_reset()
{
    ht_device(HapticsTestDevice.Full);
    var _s = global.ht_state.s;
    _s.player = haptics_play_effect(HapticsEffect.Purr, 1, true);
    _s.told = false;
    return function()
    {
        var _s = global.ht_state.s;
        if (ht_ms() < 200) return false;
        if (!_s.told) { _s.told = true; ht_code(haptics_test_event(HapticsTestEvent.Reset), 0, "reset"); return false; }
        if (ht_ms() < 300) return false;
        var _o = ht_orders();
        ht_same(array_length(_o), 2, "started twice");
        var _at = real(string_digits(string_delete(_o[1], 1, string_pos(" at ", _o[1]))));
        var _raw = haptics_test_get_orders(); // these still have their times
        var _passed = real(string_copy(_raw[1], 1, string_pos(" ", _raw[1]) - 1)) - real(string_copy(_raw[0], 1, string_pos(" ", _raw[0]) - 1));
        ht_ok(_passed > 0 && abs(_at - _passed) <= 2, $"from where it was: {_raw[0]} / {_raw[1]}");
        ht_ok(haptics_is_playing(_s.player), "the game notices nothing");
        haptics_stop_all();
        return true;
    };
}
function ht_broken()
{
    ht_device(HapticsTestDevice.Strength);
    ht_code(haptics_test_event(HapticsTestEvent.Broken), 0, "broken");
    global.ht_state.s.player = haptics_tap(1, 1);
    return function()
    {
        var _e = global.ht_state.events;
        if (array_length(_e) < 2) return false;
        ht_same(_e[0].type, HapticsEventType.Failed, "failed");
        ht_same(_e[0].player, global.ht_state.s.player, "player");
        ht_same(_e[0].message, "the test device is broken", "message");
        ht_same(_e[1].type, HapticsEventType.Ended, "ended");
        ht_same(_e[1].reason, HapticsReason.Error, "reason");
        ht_same(haptics_last_error(), "the test device is broken", "last_error");
        ht_ok(haptics_tap(1, 1) > 0, "the next one plays");
        return true;
    };
}
function ht_feedback()
{
    // a phone without feedback of its own plays our patterns instead
    ht_device(HapticsTestDevice.OnOff);
    for (var _i = 0; _i < 14; _i++) ht_code(haptics_feedback(_i), 0, $"feedback {_i}");
    return function()
    {
        if (ht_ms() < 300) return false;
        var _o = ht_orders(), _asked = 0, _played = 0;
        for (var _i = 0; _i < array_length(_o); _i++) if (string_pos("feedback", _o[_i]) == 1) _asked++; else if (string_pos("switch on", _o[_i]) == 1) _played++;
        ht_same(_asked, 14, "asked for");
        ht_ok(_played > 0, "played");
        return true;
    };
}
function ht_many()
{
    ht_device(HapticsTestDevice.Strength);
    var _good = 0;
    for (var _i = 0; _i < 64; _i++) if (haptics_play_effect(_i mod 23, 1, true) > 0) _good++;
    ht_same(_good, 64, "64 at once");
    ht_code(haptics_tap(1, 1), HapticsError.Failed, "one more");
    haptics_stop_all();
    ht_ok(haptics_tap(1, 1) > 0, "room again");
    var _p = [];
    repeat (200) array_push(_p, haptics_pattern_create());
    for (var _i = 0; _i < 200; _i++) if (haptics_pattern_destroy(_p[_i]) != 0) _good = -1;
    ht_same(_good, 64, "200 patterns");
    return function() { if (array_length(global.ht_state.events) < 65) return false; ht_same(array_length(global.ht_state.events), 65, "an event for each"); return true; };
}
function ht_shutdown()
{
    ht_device(HapticsTestDevice.Full);
    haptics_set_strength(0.2);
    var _p = haptics_pattern_create(), _v = haptics_play_effect(HapticsEffect.Engine, 1, true);
    haptics_shutdown();
    ht_ok(!haptics_is_playing(_v), "silence");
    ht_same(haptics_pattern_get_info(_p), undefined, "patterns are gone");
    ht_same(haptics_get_strength(), 1, "strength");
    ht_ok(haptics_get_info().backend != "test", "the real device");
    haptics_shutdown();
    var _new = haptics_pattern_create();
    ht_ok(_new > 0, "and it works again");
    haptics_pattern_destroy(_new);
}
