/// @desc The page, and the autotest
if (os_browser != browser_not_a_browser && (page_w != browser_width || page_h != browser_height))
{
    // as large as the page allows
    page_w = browser_width;
    page_h = browser_height;
    var _scale = min(page_w / DEMO_W, page_h / DEMO_H);
    window_set_size(floor(DEMO_W * _scale), floor(DEMO_H * _scale));
    window_center();
}
if (!splat_is_ready()) exit; // browsers: for a moment after the start
if (show)
{
    var _look = environment_get_variable("GMSPLAT_LOOK"); // for the page "scan", x,y,z,yaw,pitch;... : one picture from each place
    if (_look != "")
    {
        if (page.view == undefined)
        {
            page.step(1 / 60);
            exit;
        }
        var _list = string_split(_look, ";");
        if (frames >= array_length(_list))
        {
            game_end();
            exit;
        }
        var _p = string_split(_list[frames], ",");
        page.ex = real(_p[0]);
        page.ey = real(_p[1]);
        page.ez = real(_p[2]);
        page.yaw = real(_p[3]);
        page.pitch = real(_p[4]);
        page.view.reveal_radius = -1;
        frames++;
        exit;
    }
    page.step(1 / 60);
    if (page.time > 0) frames++;
    if (frames > show_seconds * 60) game_end();
    exit;
}
if (page != undefined) page.step(min(delta_time / 1000000, 0.1));
if (!autotest)
{
    if (page != undefined && keyboard_check_pressed(vk_escape)) open_page("menu");
    exit;
}

// the autotest: each page for a while, and a picture of it
frames++;
if (turn < 0)
{
    if (frames < 30) exit; // let the window appear
    turn = 0;
    frames = 0;
    open_page(order[0]);
    exit;
}
var _name = order[turn];
var _scene = page != undefined && variable_struct_exists(page, "stage");
if ((_name == "tests" && !global.sp_state.done) || (_scene && global.sp_scan != -2 && page.time < 4 && current_time - page.opened < 40000) || (_name == "scan" && global.sp_scan != -2 && (page.view == undefined || page.time < 9) && current_time - page.opened < 40000)) // simulators without a graphics card are very slow
{
    frames = 0;
    exit;
}
if (frames == 10) shot = _name;
if (frames < (os_browser == browser_not_a_browser ? 13 : 60)) exit; // in a browser the picture is taken from outside, a little later
frames = 0;
if ((_name == "scan" || _scene) && array_length(page.speed) > 0)
{
    array_sort(page.speed, true);
    var _n = array_length(page.speed), _info = os_get_info(), _card = "";
    if (_info >= 0)
    {
        _card = _info[? "video_adapter_description"] ?? (_info[? "gl_renderer_string"] ?? "");
        ds_map_destroy(_info);
    }
    sp_log($"  speed: {_name}, {_n} pictures{_scene ? "" : $" of {splat_cloud_get_size(page.cloud)} splats"}, middle {page.speed[_n div 2]} ms, slowest of 20: {page.speed[floor(_n * 0.95)]} ms, {surface_get_width(application_surface)} x {surface_get_height(application_surface)}, {_card}");
}
turn++;
if (turn < array_length(order))
{
    open_page(order[turn]);
    exit;
}
var _t = global.sp_state;
// the exact number, so that a run that leaves something out is no PASS
var _result = _t.failed == 0 && _t.passed == SP_CHECKS ? "PASS" : "FAIL";
var _text = $"{splat_get_version()}, on os {os_type}, browser {os_browser}\n";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
_text += $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
show_debug_message($"GSP: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
open_page("menu");
autotest = false;
if (os_browser == browser_not_a_browser)
{
    var _f = file_text_open_write("gmsplat_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
    if (os_type == os_android) open_page("scan"); // the emulator's script takes a picture of it
    else if (os_type != os_ios) game_end(); // an iPhone app does not end itself: the log is in the file
}
