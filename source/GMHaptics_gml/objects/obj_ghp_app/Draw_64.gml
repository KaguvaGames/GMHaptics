draw_clear(DEMO_BACK);
if (scene != undefined) scene.draw();
for (var _i = 0; _i < 3; _i++)
{
    var _w = DEMO_W / 3;
    demo_box(_i * _w + 3, 4, _w - 6, 48, _i == page ? #4a4f8c : DEMO_PANEL);
    demo_text((_i + 0.5) * _w, 13, names[_i], c_white, 21, fa_center);
}
if (page == 2)
{
    var _t = global.ht_state, _n = array_length(_t.lines);
    demo_text(24, 66, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? DEMO_GOOD : #e07a5f, 22);
    for (var _i = max(0, _n - 26); _i < _n; _i++) demo_text(24, 104 + (_i - max(0, _n - 26)) * 22, _t.lines[_i], DEMO_TEXT, 16);
}
else if (page >= 0)
{
    var _info = haptics_get_info();
    demo_text(24, 640, _info.backend == "test" ? "Nothing here can vibrate: a made-up phone stands in, and the screen shows what it would do"
        : $"{_info.backend}: {demo_level_name(_info.level)}{_info.primitives ? ", ready clicks" : ""}{_info.envelopes ? ", smooth lines" : ""}", DEMO_SOFT, 18);
    if (_info.touch_setting == 0) demo_text(24, 670, "Touch feedback is switched off in this phone's settings: the system's own feedback stays silent", DEMO_HOT, 18);
}
