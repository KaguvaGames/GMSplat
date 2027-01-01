// The demo's buttons and texts, its 3D view and its models. The pages are in scr_sp_pages, the autotest in scr_sp_tests.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the Android and iOS scripts turn it on: there are no environment variables
#macro Autotest:DEMO_AUTOTEST true // the configuration Autotest does too
#macro DEMO_BACK #12161f
#macro DEMO_PANEL #1b2230
#macro DEMO_LINE #2d3850
#macro DEMO_TEXT #e8eef8
#macro DEMO_SOFT #8b9ab5
#macro DEMO_HOT #ffb454
#macro DEMO_COOL #5cc8ff
#macro DEMO_GOOD #7bdc9a
#macro DEMO_BAD #ff7a7a

/// @param {Real} _size height of the letters' line in pixels
function demo_text(_x, _y, _text, _color = DEMO_TEXT, _size = 24, _align = fa_left)
{
    draw_set_font(fnt_sp);
    draw_set_halign(_align);
    var _s = _size / 32;
    draw_text_transformed_color(_x, _y, _text, _s, _s, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_round(_x, _y, _w, _h, _color, _r = 12)
{
    draw_roundrect_color_ext(_x, _y, _x + _w - 1, _y + _h - 1, _r, _r, _color, _color, false);
}
function demo_dot(_x, _y, _r, _color) { draw_circle_color(_x, _y, _r, _color, _color, false); }
function demo_mouse_in(_x, _y, _w, _h)
{
    return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
}
/// A button: true when it was clicked or touched just now
function demo_button(_x, _y, _w, _h, _text, _lit = false, _size = 24)
{
    var _over = demo_mouse_in(_x, _y, _w, _h);
    demo_round(_x, _y, _w, _h, _lit ? #2c6e93 : (_over ? #35435f : #27324a));
    demo_text(_x + _w / 2, _y + _h / 2 - _size * 0.68, _text, _lit ? c_white : DEMO_TEXT, _size, fa_center);
    return _over && mouse_check_button_pressed(mb_left) && !obj_sp_app.autotest;
}
/// A slider. Returns the value it has now
function demo_slider(_key, _x, _y, _w, _name, _value, _low, _high, _digits = 2)
{
    static _held = "";
    if (!mouse_check_button(mb_left)) _held = "";
    if (mouse_check_button_pressed(mb_left) && demo_mouse_in(_x - 10, _y, _w + 20, 56) && !obj_sp_app.autotest) _held = _key;
    if (_held == _key) _value = lerp(_low, _high, clamp((device_mouse_x_to_gui(0) - _x) / _w, 0, 1));
    var _at = _x + _w * clamp((_value - _low) / (_high - _low), 0, 1);
    demo_text(_x, _y, _name, DEMO_SOFT, 20);
    demo_text(_x + _w, _y, string_format(_value, 1, _digits), DEMO_TEXT, 20, fa_right);
    demo_round(_x, _y + 36, _w, 8, DEMO_LINE, 6);
    demo_round(_x, _y + 36, max(8, _at - _x), 8, DEMO_COOL, 6);
    demo_dot(_at, _y + 40, 11, c_white);
    return _value;
}
/// 23,358
function demo_count(_n)
{
    var _t = string_format(_n, 1, 0), _out = "";
    while (string_length(_t) > 3)
    {
        _out = "," + string_copy(_t, string_length(_t) - 2, 3) + _out;
        _t = string_copy(_t, 1, string_length(_t) - 3);
    }
    return _t + _out;
}
/// 12.3 KB
function demo_bytes(_n)
{
    if (_n < 1000) return $"{round(_n)} bytes";
    if (_n < 1000000) return string_format(_n / 1000, 1, 1) + " KB";
    return string_format(_n / 1000000, 1, 2) + " MB";
}

// ------------------------------------------------------------------------------------------------------------------- the scan

/// The cactus: the large scan on computers, the small one on phones and in browsers
function demo_small() { return os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios; }
/// The big scenes use fewer splats on phones, in browsers and on graphics chips built into the processor (Intel, except Arc)
function demo_light()
{
    static _weak = undefined;
    if (_weak == undefined)
    {
        _weak = false;
        var _info = os_type == os_windows && !demo_small() ? os_get_info() : -1;
        if (_info >= 0)
        {
            var _card = string_lower(string(_info[? "video_adapter_description"] ?? ""));
            _weak = string_pos("intel", _card) > 0 && string_pos("arc", _card) == 0;
            ds_map_destroy(_info);
        }
    }
    return _weak || demo_small();
}
function demo_scan_count() { return demo_small() ? DEMO_SMALL : DEMO_LARGE; }
#macro DEMO_LARGE 695779
#macro DEMO_SMALL 139410
/// Loads it in the background into global.sp_scan: -1 while it loads
function demo_load()
{
    if (variable_global_exists("sp_scan") && global.sp_scan > 0) return;
    global.sp_scan = -1;
    var _file = demo_small() ? "splat_demo/cactus_small.spz" : "splat_demo/cactus.spz";
    if (!splat_load_async(_file, function(_cloud, _message)
    {
        global.sp_scan = _cloud;
        if (_cloud < 0)
        {
            global.sp_scan = -2;
            show_debug_message("GSP: the scan: " + _message);
        }
    })) global.sp_scan = -2;
}

/// A ball of triangles, smooth, for shd_sp_ball
function demo_ball()
{
    static _ball = undefined;
    if (_ball != undefined) return _ball;
    static _format = undefined; // statics are set before anything else of the function runs
    vertex_format_begin();
    vertex_format_add_position_3d();
    _format = vertex_format_end();
    _ball = vertex_create_buffer();
    vertex_begin(_ball, _format);
    var _n = 24, _corner = [0, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0, 1];
    for (var _i = 0; _i < _n * 2; _i++) for (var _j = 0; _j < _n; _j++) for (var _k = 0; _k < 12; _k += 2)
    {
        var _a = (_i + _corner[_k]) / _n * pi, _b = (_j + _corner[_k + 1]) / _n * pi;
        vertex_position_3d(_ball, cos(_a) * sin(_b), sin(_a) * sin(_b), cos(_b));
    }
    vertex_end(_ball);
    vertex_freeze(_ball);
    return _ball;
}
