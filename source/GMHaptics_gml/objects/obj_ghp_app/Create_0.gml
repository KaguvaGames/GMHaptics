/// The demo's controller: shows one page at a time, and runs the autotest
names = ["Effects", "Your finger", "Tests"];
page = -1;
scene = undefined;
draw_set_circle_precision(48);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);
random_set_seed(current_time);

// Unattended run: GMHAPTICS_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every page,
// then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMHAPTICS_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = [2, 0, 1];
turn = -1;
frames = 0;
shot = "";

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    switch (_page)
    {
        case 0: scene = new DemoEffects(); break;
        case 1: scene = new DemoFinger(); break;
        case 2: haptics_test_device(HapticsTestDevice.None); ht_start(); break;
    }
};

write_log = function(_text)
{
    if (os_browser != browser_not_a_browser) return;
    var _f = file_text_open_write("gmhaptics_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
};
if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GHP: exception {_e.longMessage}");
    var _text = "";
    if (variable_global_exists("ht_state")) for (var _i = 0; _i < array_length(global.ht_state.lines); _i++) _text += global.ht_state.lines[_i] + "\n";
    write_log($"{_text}{_e.longMessage}\nRESULT=FAIL\n");
    return 1;
});
else open_page(0);
