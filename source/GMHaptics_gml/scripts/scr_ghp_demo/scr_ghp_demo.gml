// The demo's pages: all the ready effects, and patterns made by a finger. obj_ghp_app shows one at a time.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the build scripts turn it on for phones, which have no environment variables
#macro DEMO_BACK #14161f
#macro DEMO_PANEL #1f2331
#macro DEMO_KEY #2c3247
#macro DEMO_TEXT #e8eaf4
#macro DEMO_SOFT #939ab5
#macro DEMO_HOT #ff8a5c
#macro DEMO_GOOD #7fd1a0

/// _size: the letters' height in pixels
function demo_text(_x, _y, _text, _color = DEMO_TEXT, _size = 20, _align = fa_left)
{
    draw_set_font(fnt_ghp);
    draw_set_halign(_align);
    var _s = _size / 32;
    draw_text_transformed_color(_x, _y, _text, _s, _s, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_box(_x, _y, _w, _h, _color)
{
    draw_set_color(_color);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 14, 14, false);
    draw_set_color(c_white);
}
function demo_inside(_x, _y, _w, _h) { return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h); }
/// A button on the screen: true when it was clicked or touched just now
function demo_click(_x, _y, _w, _h, _text, _color = DEMO_KEY)
{
    var _over = demo_inside(_x, _y, _w, _h);
    demo_box(_x, _y, _w, _h, _over && mouse_check_button(mb_left) ? #59628a : _color);
    demo_text(_x + _w / 2, _y + _h / 2 - 14, _text, DEMO_TEXT, 20, fa_center);
    return _over && mouse_check_button_pressed(mb_left);
}
/// Without a motor the demo uses a made-up phone: the same calls, and the screen shows what it would do
function demo_stand_in()
{
    if (!haptics_is_supported()) haptics_test_device(HapticsTestDevice.Strength);
}
function demo_level_name(_level) { return ["nothing", "clicks only", "on and off only", "strength", "strength and sharpness"][_level]; }

/// A picture of a pattern: height is intensity, colour is sharpness. _at: ms where it plays now, or -1
function demo_pattern(_x, _y, _w, _h, _pattern, _at)
{
    demo_box(_x, _y, _w, _h, DEMO_PANEL);
    var _info = haptics_pattern_get_info(_pattern);
    if (_info == undefined || _info.length <= 0) return;
    var _n = 200, _wide = (_w - 24) / _n;
    draw_primitive_begin(pr_trianglelist);
    for (var _i = 0; _i < _n; _i++)
    {
        if (_i == _n / 2) { draw_primitive_end(); draw_primitive_begin(pr_trianglelist); } // one primitive takes 1000 points
        // the strongest moment of each stripe, so that no short tap gets lost
        var _most = 0, _sharp = 0;
        for (var _k = 0; _k < 4; _k++)
        {
            var _t = (_i + _k / 4) / _n * _info.length, _v = haptics_pattern_get_intensity(_pattern, _t);
            if (_v > _most) { _most = _v; _sharp = haptics_pattern_get_sharpness(_pattern, _t); }
        }
        if (_most <= 0) continue;
        var _x1 = _x + 12 + _i * _wide, _x2 = _x1 + max(1, _wide - 1), _y1 = _y + _h - 10 - _most * (_h - 24), _y2 = _y + _h - 10, _c = merge_color(#5a7dff, DEMO_HOT, _sharp);
        draw_vertex_color(_x1, _y1, _c, 1); draw_vertex_color(_x2, _y1, _c, 1); draw_vertex_color(_x1, _y2, _c, 1);
        draw_vertex_color(_x2, _y1, _c, 1); draw_vertex_color(_x2, _y2, _c, 1); draw_vertex_color(_x1, _y2, _c, 1);
    }
    draw_primitive_end();
    if (_at >= 0) demo_box(_x + 11 + _at / _info.length * (_w - 24), _y + 6, 3, _h - 12, c_white);
    demo_text(_x + _w - 12, _y + 8, $"{round(_info.length)} ms", DEMO_SOFT, 18, fa_right);
}

// ------------------------------------------------------------------------------------------------ all effects

function DemoEffects() constructor
{
    demo_stand_in();
    effects = ["Tap", "Light tap", "Heavy tap", "Double tap", "Success", "Warning", "Error", "Heavy hit", "Explosion", "Gunshot", "Laser", "Footstep",
        "Landing", "Coin", "Power up", "Power down", "Glass", "Countdown", "Engine", "Heartbeat", "Rain", "Purr", "Alarm"];
    feedbacks = ["Light", "Medium", "Heavy", "Soft", "Rigid", "Selection", "Success", "Warning", "Error", "Toggle on", "Toggle off", "Long press", "Key", "Drag"];
    shown = haptics_pattern_from_effect(HapticsEffect.Explosion);
    player = 0;   // what was pressed last: the picture shows where it is
    loop = 0;     // the loop that goes on under the other effects, and which effect it is
    loop_effect = -1;
    note = "";
    dot = 0;
    sliding = false;

    static stop = function()
    {
        haptics_stop_all();
        loop = 0;
        loop_effect = -1;
        note = "";
    };
    static press = function(_effect)
    {
        haptics_pattern_destroy(shown);
        shown = haptics_pattern_from_effect(_effect);
        if (_effect >= HapticsEffect.Engine) // these go on, also under other effects, until the same button or Stop
        {
            var _again = haptics_is_playing(loop) && loop_effect == _effect;
            stop();
            if (_again) return;
            loop = haptics_play_effect(_effect, 1, true);
            loop_effect = _effect;
            player = loop;
        }
        else player = haptics_play_effect(_effect, 1, false);
        note = player > 0 ? effects[_effect] : haptics_last_error();
    };
    static step = function() { dot = lerp(dot, haptics_get_output(), 0.5); };
    static draw = function()
    {
        var _looping = haptics_is_playing(loop);
        for (var _i = 0; _i < array_length(effects); _i++)
        {
            var _color = _i < HapticsEffect.Engine ? DEMO_KEY : (_looping && loop_effect == _i ? #7a5cc8 : #3a3357);
            if (demo_click(24 + (_i mod 6) * 206, 66 + (_i div 6) * 66, 198, 58, effects[_i], _color)) press(_i);
        }
        if (_looping && demo_click(24 + 5 * 206, 66 + 3 * 66, 198, 58, "Stop", #6b3340)) stop();
        demo_text(24, 336, "The system's own feedback", DEMO_SOFT, 18);
        for (var _i = 0; _i < array_length(feedbacks); _i++)
            if (demo_click(24 + (_i mod 7) * 176.6, 366 + (_i div 7) * 56, 168, 48, feedbacks[_i])) note = haptics_feedback(_i) == HapticsError.Ok ? feedbacks[_i] : haptics_last_error();

        demo_pattern(24, 486, 760, 130, shown, haptics_get_position(player));
        demo_box(796, 486, 460, 130, DEMO_PANEL);
        var _strong = haptics_get_strength();
        demo_text(816, 496, $"Strength {round(_strong * 100)}%", DEMO_TEXT, 20);
        demo_box(816, 548, 290, 10, DEMO_KEY);
        demo_box(816, 548, 290 * _strong, 10, DEMO_HOT);
        draw_circle_color(816 + 290 * _strong, 553, 18, DEMO_HOT, DEMO_HOT, false);
        if (mouse_check_button_pressed(mb_left)) sliding = demo_inside(796, 520, 330, 70);
        if (!mouse_check_button(mb_left)) sliding = false;
        if (sliding) haptics_set_strength(round(clamp((device_mouse_x_to_gui(0) - 816) / 290, 0, 1) * 20) / 20);
        var _on = haptics_get_enabled();
        if (demo_click(1140, 522, 100, 60, _on ? "On" : "Off", _on ? #2f6b55 : #6b3340)) haptics_set_enabled(!_on);
        var _x = 1226 + random_range(-6, 6) * dot;
        draw_circle_color(_x, 652, 8 + 16 * dot, DEMO_HOT, DEMO_HOT, false);
        demo_text(1180, 638, note, DEMO_TEXT, 20, fa_right);
    };
    static clean = function() { haptics_stop_all(); haptics_pattern_destroy(shown); };
}

// ------------------------------------------------------------------------------------------------ made by a finger

#macro PAD_STEPS 40
#macro PAD_LENGTH 2000

/// Left: an engine that follows the finger. Right: draw how strong, then feel it
function DemoFinger() constructor
{
    demo_stand_in();
    engine = 0;
    gas = 0.5;
    edge = 0;
    line = array_create(PAD_STEPS + 1, 0);
    for (var _i = 0; _i <= PAD_STEPS; _i++) line[_i] = abs(sin(_i / PAD_STEPS * pi * 2)) * (1 - _i / PAD_STEPS * 0.6);
    before = -1;
    drawn = -1;
    player = 0;

    static play = function()
    {
        if (drawn >= 0) haptics_pattern_destroy(drawn);
        drawn = haptics_pattern_create();
        haptics_pattern_add_buzz(drawn, 0, PAD_LENGTH, 1, 0.4, 0, 0);
        var _points = [];
        for (var _i = 0; _i <= PAD_STEPS; _i++) array_push(_points, _i * PAD_LENGTH / PAD_STEPS, line[_i]);
        haptics_pattern_set_intensity_curve(drawn, _points);
        haptics_stop(player);
        player = haptics_play(drawn, 1, false);
    };
    static step = function()
    {
        var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
        if (mouse_check_button(mb_left) && demo_inside(24, 110, 600, 440))
        {
            if (!haptics_is_playing(engine)) engine = haptics_play_effect(HapticsEffect.Engine, 1, true);
            gas = clamp((_mx - 24) / 600, 0.1, 1);
            edge = clamp((330 - _my) / 220, -1, 1);
            haptics_set_player(engine, gas, edge);
        }
        else if (engine > 0) { haptics_stop(engine); engine = 0; }

        if (mouse_check_button(mb_left) && demo_inside(650, 110, 606, 440))
        {
            var _at = clamp(round((_mx - 662) / 582 * PAD_STEPS), 0, PAD_STEPS), _v = clamp((538 - _my) / 410, 0, 1), _from = before < 0 ? _at : before;
            for (var _i = min(_from, _at); _i <= max(_from, _at); _i++) line[_i] = _v;
            before = _at;
        }
        else if (before >= 0) { before = -1; play(); }
    };
    static draw = function()
    {
        demo_text(24, 70, "Engine: hold and move", DEMO_TEXT, 22);
        demo_box(24, 110, 600, 440, DEMO_PANEL);
        demo_text(40, 516, "weak", DEMO_SOFT, 18);
        demo_text(608, 516, "strong", DEMO_SOFT, 18, fa_right);
        demo_text(40, 120, "sharp", DEMO_SOFT, 18);
        demo_text(40, 484, "dull", DEMO_SOFT, 18);
        var _on = haptics_is_playing(engine), _x = 24 + gas * 600, _y = 330 - edge * 220, _shake = _on ? haptics_get_output() * 5 : 0;
        if (_on) draw_circle_color(_x + random_range(-_shake, _shake), _y + random_range(-_shake, _shake), 24 + 30 * gas, DEMO_HOT, merge_color(DEMO_HOT, #5a7dff, 0.5 - edge / 2), false);
        else draw_circle_color(_x, _y, 24, DEMO_KEY, DEMO_KEY, false);

        demo_text(650, 70, "Draw how strong, let go to feel it", DEMO_TEXT, 22);
        demo_box(650, 110, 606, 440, DEMO_PANEL);
        draw_primitive_begin(pr_trianglestrip);
        for (var _i = 0; _i <= PAD_STEPS; _i++)
        {
            var _px = 662 + _i / PAD_STEPS * 582;
            draw_vertex_color(_px, 538, #3a3357, 1);
            draw_vertex_color(_px, 538 - line[_i] * 410, merge_color(#5a7dff, DEMO_HOT, line[_i]), 1);
        }
        draw_primitive_end();
        var _at = haptics_get_position(player);
        if (_at >= 0) demo_box(661 + _at / PAD_LENGTH * 582, 118, 3, 424, c_white);
        if (demo_click(1096, 566, 160, 54, "Again")) play();
    };
    static clean = function() { haptics_stop_all(); if (drawn >= 0) haptics_pattern_destroy(drawn); };
}
