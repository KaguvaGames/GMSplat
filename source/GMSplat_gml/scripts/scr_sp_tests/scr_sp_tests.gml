// The self-test: every function, wrong input, damaged files, work in the background, and pictures. A little of it in each frame.

#macro SP_CHECKS (os_browser == browser_not_a_browser ? 124 : 113) // all checks of the self-test: browsers save no .spz

function sp_tests_start()
{
    global.sp_state = {
        lines: [], passed: 0, failed: 0, bad: 0, done: false, part: "", index: -1, at: 0, steps: [], wait: undefined, since: 0, seed: 1, shared: {}, began: current_time,
        parts: [["Basics", sp_basics], ["Making and changing", sp_changes], ["Files", sp_files], ["Rays", sp_rays], ["Wrong input", sp_wrong], ["Damaged files", sp_damage],
            ["In the background", sp_background], ["Drawing", sp_drawing], ["A real scan", sp_scan], ["Nothing left over", sp_left]]
    };
}
function sp_tests_step()
{
    var _t = global.sp_state;
    if (_t.done) return;
    if (_t.wait != undefined)
    {
        var _ready = _t.wait();
        if (!_ready && current_time - _t.since < 120000) return;
        sp_ok(_ready, "waited 2 minutes in vain");
        _t.wait = undefined;
    }
    var _began = current_time;
    while (_t.wait == undefined && current_time - _began < 12)
    {
        if (_t.at < array_length(_t.steps))
        {
            var _step = _t.steps[_t.at];
            _t.at++;
            _step();
            continue;
        }
        if (_t.index >= 0) sp_log($"{_t.part}: {_t.failed == _t.bad ? "ok" : "FAILED"}");
        _t.index++;
        if (_t.index >= array_length(_t.parts))
        {
            _t.done = true;
            sp_log($"{_t.passed} passed, {_t.failed} failed, {(current_time - _t.began) div 1000} seconds");
            return;
        }
        _t.part = _t.parts[_t.index][0];
        _t.bad = _t.failed;
        _t.at = 0;
        _t.steps = [_t.parts[_t.index][1]];
    }
}
function sp_log(_line)
{
    array_push(global.sp_state.lines, _line);
    show_debug_message("GSP: " + _line);
}
function sp_ok(_good, _what)
{
    if (_good)
    {
        global.sp_state.passed++;
        return true;
    }
    global.sp_state.failed++;
    if (global.sp_state.failed - global.sp_state.bad <= 20) sp_log($"  FAILED {global.sp_state.part}: {_what}   [{splat_last_error()}]");
    return false;
}
function sp_same(_value, _expected, _what) { return sp_ok(is_array(_expected) ? is_array(_value) && array_equals(_value, _expected) : _value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function sp_near(_value, _expected, _what, _far = 0.0001) { return sp_ok(abs(_value - _expected) <= _far, $"{_what}: {string_format(_value, 1, 7)}, expected {string_format(_expected, 1, 7)}"); }
/// _value is this SplatError, and the extension says so in words too
function sp_error(_value, _expected, _what)
{
    var _code = splat_last_error_code();
    return sp_ok(!is_struct(_value) && !is_undefined(_value) && _value == _expected && _code == _expected && splat_last_error() != "", $"{_what}: {_value}, code {_code}, expected {_expected}");
}
/// undefined, and the same
function sp_nothing(_value, _expected, _what)
{
    var _code = splat_last_error_code();
    return sp_ok(is_undefined(_value) && _code == _expected && splat_last_error() != "", $"{_what}: {_value}, code {_code}, expected {_expected}");
}
/// Another step of this part, in a later frame perhaps
function sp_then(_step) { array_push(global.sp_state.steps, _step); }
/// The next step waits until this returns true
function sp_until(_test)
{
    global.sp_state.wait = _test;
    global.sp_state.since = current_time;
}
/// Random whole numbers 0 to _n - 1, the same on every platform
function sp_random(_n)
{
    global.sp_state.seed = (global.sp_state.seed * 16807) mod 2147483647;
    return global.sp_state.seed mod _n;
}
/// Writes one splat as in a .splat file: y down in there, so what we want at (x, y, z) is written as (x, -z, y)
function sp_splat(_b, _x, _y, _z, _sx, _sy, _sz, _color, _alpha = 255)
{
    buffer_write(_b, buffer_f32, _x);
    buffer_write(_b, buffer_f32, -_z);
    buffer_write(_b, buffer_f32, _y);
    buffer_write(_b, buffer_f32, _sx);
    buffer_write(_b, buffer_f32, _sz);
    buffer_write(_b, buffer_f32, _sy);
    buffer_write(_b, buffer_u8, color_get_red(_color));
    buffer_write(_b, buffer_u8, color_get_green(_color));
    buffer_write(_b, buffer_u8, color_get_blue(_color));
    buffer_write(_b, buffer_u8, _alpha);
    buffer_write(_b, buffer_u32, $80808000 + 255); // no turn: 127 / 128, 0, 0, 0
}
/// 10 x 10 x 10 splats, one unit apart, from (0, 0, 0)
function sp_block()
{
    var _b = buffer_create(32000, buffer_fixed, 1);
    for (var _i = 0; _i < 1000; _i++) sp_splat(_b, _i mod 10, (_i div 10) mod 10, _i div 100, 0.1, 0.1, 0.1, make_color_rgb(_i mod 256, 100, 200), 55 + _i div 5);
    var _c = splat_load_buffer(_b);
    buffer_delete(_b);
    return _c;
}
function sp_one(_x, _y, _z, _size, _color, _alpha = 255)
{
    var _b = buffer_create(32, buffer_fixed, 1);
    sp_splat(_b, _x, _y, _z, _size, _size, _size, _color, _alpha);
    var _c = splat_load_buffer(_b);
    buffer_delete(_b);
    return _c;
}

function sp_basics()
{
    sp_same(splat_get_version(), "GMSplat 1.0.0", "version");
    sp_ok(splat_is_ready(), "ready");
    sp_same(splat_get_cloud_count(), 0, "no clouds");
    var _c = sp_block();
    sp_ok(_c > 0, "a cloud");
    sp_same(splat_last_error_code(), SplatError.Ok, "no error");
    sp_same(splat_last_error(), "", "no message");
    sp_same(splat_get_cloud_count(), 1, "one cloud");
    sp_ok(splat_cloud_exists(_c), "it exists");
    sp_same(splat_cloud_get_size(_c), 1000, "its size");
    var _i = splat_cloud_get_info(_c);
    sp_same(_i.count, 1000, "count");
    sp_same(_i.format, SplatFormat.Splat, "format");
    sp_same(_i.degree, 0, "degree");
    sp_same(_i.bounds, [0, 0, 0, 9, 9, 9], "bounds");
    sp_near(_i.focus[0], 4.5, "middle x", 0.51);
    sp_near(_i.focus[2], 4.5, "middle z", 0.51);
    sp_ok(_i.focus[3] > 4 && _i.focus[3] < 8, "radius");
    var _d = splat_cloud_copy(_c);
    sp_ok(_d > 0 && _d != _c, "a copy");
    sp_same(splat_cloud_destroy(_c), SplatError.Ok, "destroy");
    sp_ok(!splat_cloud_exists(_c), "it is gone");
    sp_same(splat_cloud_get_size(_d), 1000, "the copy stays");
    splat_cloud_destroy(_d);
}
function sp_changes()
{
    var _c = sp_block(), _v = splat_cloud_get_info(_c).version;
    sp_same(splat_cloud_transform(_c, matrix_build(10, 20, 30, 0, 0, 0, 2, 2, 2)), SplatError.Ok, "move and scale");
    var _i = splat_cloud_get_info(_c);
    sp_same(_i.bounds, [10, 20, 30, 28, 38, 48], "bounds after that");
    sp_ok(_i.version > _v, "the version goes up");
    splat_cloud_transform(_c, matrix_build(0, 0, 0, 0, 0, 90, 1, 1, 1));
    var _p = matrix_transform_vertex(matrix_build(0, 0, 0, 0, 0, 90, 1, 1, 1), 10, 20, 30);
    var _b = splat_cloud_get_info(_c).bounds;
    sp_ok(abs(_b[0] - _p[0]) < 0.001 || abs(_b[3] - _p[0]) < 0.001, "a turn: x");
    sp_ok(abs(_b[1] - _p[1]) < 0.001 || abs(_b[4] - _p[1]) < 0.001, "a turn: y");
    splat_cloud_destroy(_c);

    _c = sp_block();
    sp_same(splat_cloud_crop_box(_c, -1, -1, -1, 4.5, 20, 20, true), 500, "crop box, inside");
    sp_same(splat_cloud_crop_box(_c, 20, 20, 1.5, -1, -1, -1, false), 100, "crop box, outside, corners the other way round");
    sp_same(splat_cloud_get_size(_c), 400, "what is left");
    splat_cloud_destroy(_c);
    _c = sp_block();
    sp_same(splat_cloud_crop_ball(_c, 0, 0, 0, 1.1, true), 996, "crop ball, inside");
    sp_same(splat_cloud_crop_ball(_c, 0, 0, 0, 0.5, false), 1, "crop ball, outside");
    splat_cloud_destroy(_c);
    _c = sp_block();
    sp_same(splat_cloud_remove_faint(_c, 155 / 255), 500, "remove the faint ones");
    sp_same(splat_cloud_reduce(_c, 100), 400, "reduce");
    sp_same(splat_cloud_reduce(_c, 100), 0, "nothing to reduce");
    var _d = sp_block();
    sp_same(splat_cloud_append(_c, _d), SplatError.Ok, "append");
    sp_same(splat_cloud_append(_c, _c), SplatError.Ok, "append itself");
    sp_same(splat_cloud_get_size(_c), 2200, "both");
    splat_cloud_destroy(_c);
    splat_cloud_destroy(_d);
}
function sp_files()
{
    var _c = sp_block(), _desktop = os_browser == browser_not_a_browser;
    var _b = splat_save_buffer(_c, SplatFormat.Splat);
    sp_same(buffer_get_size(_b), 32000, ".splat: size");
    var _d = splat_load_buffer(_b);
    sp_same(splat_cloud_get_info(_d).bounds, [0, 0, 0, 9, 9, 9], ".splat: bounds");
    var _e = splat_save_buffer(_d, SplatFormat.Splat);
    sp_same(buffer_md5(_e, 0, 32000), buffer_md5(_b, 0, 32000), ".splat: the same bytes after a round");
    buffer_delete(_e);
    buffer_delete(_b);
    splat_cloud_destroy(_d);
    _b = splat_save_buffer(_c, SplatFormat.Spz);
    if (_desktop)
    {
        sp_ok(_b >= 0 && buffer_get_size(_b) < 8000, ".spz: small");
        _d = splat_load_buffer(_b);
        var _i = splat_cloud_get_info(_d);
        sp_same(_i.format, SplatFormat.Spz, ".spz: format");
        sp_same(_i.count, 1000, ".spz: count");
        sp_near(_i.bounds[5], 9, ".spz: bounds", 0.001);
        splat_cloud_destroy(_d);
        buffer_delete(_b);
        sp_same(splat_save(_c, "gmsplat_test.spz"), SplatError.Ok, "save .spz");
        _d = splat_load("gmsplat_test.spz");
        sp_same(splat_cloud_get_size(_d), 1000, "load it");
        splat_cloud_destroy(_d);
        sp_same(splat_save(_c, "gmsplat_test.splat"), SplatError.Ok, "save .splat");
        _d = splat_load("gmsplat_test.splat", SplatFormat.Splat);
        sp_same(splat_cloud_get_info(_d).format, SplatFormat.Splat, "load that");
        splat_cloud_destroy(_d);
        file_delete("gmsplat_test.spz");
        file_delete("gmsplat_test.splat");
    }
    else
    {
        sp_same(_b, -1, "browsers say that they can't save .spz");
        sp_same(splat_last_error_code(), SplatError.NotPossible, "and why");
    }
    splat_cloud_destroy(_c);
    // a .ply, as training programs write it
    var _names = ["x", "y", "z", "f_dc_0", "f_dc_1", "f_dc_2", "opacity", "scale_0", "scale_1", "scale_2", "rot_0", "rot_1", "rot_2", "rot_3"], _head = "ply\nformat binary_little_endian 1.0\nelement vertex 1\n";
    for (var _i = 0; _i < 14; _i++) _head += "property float " + _names[_i] + "\n";
    _b = buffer_create(1024, buffer_grow, 1);
    buffer_write(_b, buffer_text, _head + "end_header\n");
    var _numbers = [1, 2, 3, 0, 0, 0, 20, -1, -1, -1, 1, 0, 0, 0];
    for (var _i = 0; _i < 14; _i++) buffer_write(_b, buffer_f32, _numbers[_i]);
    _d = splat_load_buffer(_b, 0, buffer_tell(_b));
    buffer_delete(_b);
    sp_same(splat_cloud_get_info(_d).bounds, [1, 3, -2, 1, 3, -2], ".ply: z goes up");
    sp_same(splat_cloud_get_info(_d).format, SplatFormat.Ply, ".ply: format");
    splat_cloud_destroy(_d);
}
function sp_rays()
{
    var _c = sp_block();
    var _h = splat_cloud_raycast(_c, 5, 5, 20, 0, 0, -3, 100, 0.5);
    sp_ok(_h != undefined, "a hit");
    sp_near(_h.distance, 11, "how far", 0.01);
    sp_near(_h.z, 9, "where", 0.01);
    sp_same(color_get_green(_h.colour), 100, "its colour");
    sp_same(splat_cloud_raycast(_c, 5.5, 5.5, 20, 0, 0, -1, 100, 0.5), undefined, "between the splats");
    sp_same(splat_cloud_raycast(_c, 5, 5, 20, 0, 0, 1, 100, 0.5), undefined, "the other way");
    sp_same(splat_cloud_raycast(_c, 5, 5, 20, 0, 0, -1, 10, 0.5), undefined, "too short");
    splat_cloud_transform(_c, matrix_build(0, 0, 100, 0, 0, 0, 1, 1, 1));
    sp_near(splat_cloud_raycast(_c, 5, 5, 120, 0, 0, -1, 100, 0.5).z, 109, "after a move", 0.01);
    splat_cloud_destroy(_c);
}
function sp_wrong()
{
    var _none = 987654, _c = sp_block(), _m = matrix_build_identity();
    sp_same(splat_cloud_exists(_none), false, "no such cloud");
    sp_error(splat_cloud_destroy(_none), SplatError.InvalidHandle, "destroy nothing");
    sp_error(splat_cloud_copy(_none), SplatError.InvalidHandle, "copy nothing");
    sp_nothing(splat_cloud_get_info(_none), SplatError.InvalidHandle, "info of nothing");
    sp_error(splat_cloud_get_size(_none), SplatError.InvalidHandle, "size of nothing");
    sp_error(splat_cloud_transform(_none, _m), SplatError.InvalidHandle, "transform nothing");
    sp_error(splat_cloud_crop_box(_none, 0, 0, 0, 1, 1, 1, true), SplatError.InvalidHandle, "crop nothing");
    sp_error(splat_cloud_crop_ball(_none, 0, 0, 0, 1, true), SplatError.InvalidHandle, "crop nothing, ball");
    sp_error(splat_cloud_remove_faint(_none, 0.5), SplatError.InvalidHandle, "remove from nothing");
    sp_error(splat_cloud_reduce(_none, 5), SplatError.InvalidHandle, "reduce nothing");
    sp_error(splat_cloud_append(_none, _c), SplatError.InvalidHandle, "append to nothing");
    sp_error(splat_cloud_append(_c, _none), SplatError.InvalidHandle, "append nothing");
    sp_nothing(splat_cloud_raycast(_none, 0, 0, 0, 1, 0, 0, 5, 0.5), SplatError.InvalidHandle, "ray at nothing");
    sp_same(splat_save_buffer(_none), -1, "save nothing");
    sp_error(splat_cloud_transform(_c, [1, 2, 3]), SplatError.InvalidArgument, "half a matrix");
    sp_error(splat_cloud_transform(_c, matrix_build(0, 0, 0, 0, 0, 0, 1, 2, 1)), SplatError.InvalidArgument, "uneven scale");
    sp_error(splat_cloud_transform(_c, matrix_build(0, 0, 0, 0, 0, 0, 0, 0, 0)), SplatError.InvalidArgument, "no scale");
    sp_error(splat_cloud_crop_ball(_c, 0, 0, 0, -1, true), SplatError.InvalidArgument, "negative radius");
    sp_error(splat_cloud_crop_box(_c, NaN, 0, 0, 1, 1, 1, true), SplatError.InvalidArgument, "no number");
    sp_error(splat_cloud_remove_faint(_c, 2), SplatError.InvalidArgument, "alpha 2");
    sp_error(splat_cloud_reduce(_c, 0), SplatError.InvalidArgument, "reduce to 0");
    sp_nothing(splat_cloud_raycast(_c, 0, 0, 0, 0, 0, 0, 5, 0.5), SplatError.InvalidArgument, "ray to nowhere");
    sp_nothing(splat_cloud_raycast(_c, 0, 0, 0, 1, 0, 0, 5, 1), SplatError.InvalidArgument, "solid 1");
    sp_same(splat_save_buffer(_c, SplatFormat.Ply), -1, "save .ply");
    sp_same(splat_last_error_code(), SplatError.InvalidArgument, "that is not possible");
    sp_same(splat_load("no such file.spz"), SplatError.InvalidData, "a file that is not there");
    sp_same(splat_load_async("no such file.spz", function() {}) && os_browser == browser_not_a_browser, false, "the same in the background");
    sp_same(splat_cloud_get_size(_c), 1000, "nothing of that changed the cloud");
    splat_cloud_destroy(_c);
}
function sp_damage()
{
    var _b = buffer_create(100, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 7, 100);
    sp_error(splat_load_buffer(_b), SplatError.InvalidData, "100 bytes of nothing");
    sp_error(splat_load_buffer(_b, 200), SplatError.InvalidArgument, "offset outside");
    sp_error(splat_load_buffer(_b, 0, 200), SplatError.BufferTooSmall, "size outside");
    sp_error(splat_load_buffer(_b, 0, 96, 9), SplatError.InvalidArgument, "unknown format");
    sp_error(splat_load_buffer(_b, 0, 0), SplatError.InvalidData, "no bytes");
    buffer_seek(_b, buffer_seek_start, 0);
    buffer_write(_b, buffer_text, "ply\nformat ascii 1.0\nelement vertex 1\nend_header\n");
    sp_error(splat_load_buffer(_b), SplatError.InvalidData, "a .ply with text");
    buffer_seek(_b, buffer_seek_start, 0);
    buffer_write(_b, buffer_u32, $5053474E);
    buffer_write(_b, buffer_u32, 4);
    sp_error(splat_load_buffer(_b), SplatError.DamagedData, "a broken .spz");
    buffer_delete(_b);
}
function sp_background()
{
    var _s = global.sp_state.shared;
    _s.answers = 0;
    _s.cloud = -1;
    if (os_browser != browser_not_a_browser)
    {
        return; // files come from the server there: the real scan tests that
    }
    var _c = sp_block();
    splat_save(_c, "gmsplat_test.spz");
    splat_cloud_destroy(_c);
    sp_ok(splat_load_async("gmsplat_test.spz", function(_cloud, _message)
    {
        global.sp_state.shared.cloud = _cloud;
        global.sp_state.shared.answers++;
    }), "load in the background");
    sp_until(function() { return global.sp_state.shared.answers > 0; });
    sp_then(function()
    {
        var _s = global.sp_state.shared;
        sp_same(splat_cloud_get_size(_s.cloud), 1000, "it is there");
        splat_cloud_destroy(_s.cloud);
        file_delete("gmsplat_test.spz");
        var _b = buffer_create(33, buffer_fixed, 1);
        buffer_save(_b, "gmsplat_bad.splat");
        buffer_delete(_b);
        splat_load_async("gmsplat_bad.splat", function(_cloud, _message)
        {
            global.sp_state.shared.cloud = _cloud;
            global.sp_state.shared.message = _message;
            global.sp_state.shared.answers++;
        });
        sp_until(function() { return global.sp_state.shared.answers > 1; });
    });
    sp_then(function()
    {
        sp_same(global.sp_state.shared.cloud, SplatError.InvalidData, "a bad file: the callback gets the error");
        file_delete("gmsplat_bad.splat");
    });
}
/// The colour in the middle of a small picture: _views are drawn one after the other, the camera looks along y from (0, -10, 0)
function sp_picture(_views, _x = 64, _y = 64, _ortho = false, _before = undefined)
{
    var _s = surface_create(128, 128), _old = [matrix_get(matrix_view), matrix_get(matrix_projection), matrix_get(matrix_world)];
    surface_set_target(_s);
    draw_clear(c_black);
    matrix_set(matrix_view, matrix_build_lookat(0, -10, 0, 0, 0, 0, 0, 0, 1));
    matrix_set(matrix_projection, _ortho ? matrix_build_projection_ortho(10, 10, 0.1, 100) : matrix_build_projection_perspective_fov(60, 1, 0.1, 100));
    matrix_set(matrix_world, matrix_build_identity());
    if (_before != undefined) _before();
    for (var _i = 0; _i < array_length(_views); _i++)
    {
        _views[_i].wait = true;
        _views[_i].draw();
    }
    surface_reset_target();
    matrix_set(matrix_view, _old[0]);
    matrix_set(matrix_projection, _old[1]);
    matrix_set(matrix_world, _old[2]);
    var _c = surface_getpixel(_s, _x, _y);
    surface_free(_s);
    return _c;
}
function sp_color(_c, _r, _g, _b, _what)
{
    return sp_ok(abs(color_get_red(_c) - _r) <= 3 && abs(color_get_green(_c) - _g) <= 3 && abs(color_get_blue(_c) - _b) <= 3, $"{_what}: {color_get_red(_c)}, {color_get_green(_c)}, {color_get_blue(_c)}, expected {_r}, {_g}, {_b}");
}
/// How bright a splat is this many pixels from its middle, when its standard deviation is _sigma pixels
function sp_bright(_pixels, _sigma) { return 255 * exp(-0.5 * sqr((_pixels + 0.5) / sqrt(sqr(_sigma) + 0.15))); }
function sp_drawing()
{
    var _u = 6.4 / dtan(30); // pixels for 1 unit at a distance of 10
    var _c = sp_one(0, 0, 0, 1, make_color_rgb(255, 128, 32)), _v = new SplatView(_c);
    sp_color(sp_picture([_v]), 255, 128, 32, "one splat, its middle");
    sp_same(_v.drawn, 1, "one was drawn");
    var _k = sp_bright(11, _u), _o = _k / 255;
    sp_color(sp_picture([_v], 75, 64), 255 * _o, 128 * _o, 32 * _o, "one standard deviation to the side");
    sp_color(sp_picture([_v], 64, 75), 255 * _o, 128 * _o, 32 * _o, "one down");
    sp_color(sp_picture([_v], 110, 64), 0, 0, 0, "far beside it");
    _o = sp_bright(13, 12.8) / 255;
    sp_color(sp_picture([_v], 77, 64, true), 255 * _o, 128 * _o, 32 * _o, "a camera without perspective");
    _v.size = 0.1;
    sp_color(sp_picture([_v], 75, 64), 0, 0, 0, "drawn small");
    _v.size = 1;
    _v.alpha = 0.5;
    sp_color(sp_picture([_v]), 128, 64, 16, "half as solid");
    _v.alpha = 1;
    _v.tint = make_color_rgb(128, 255, 0);
    sp_color(sp_picture([_v]), 128, 128, 0, "a tint");
    _v.tint = c_white;
    _v.reveal_radius = 0;
    _v.reveal_x = 5;
    sp_color(sp_picture([_v]), 0, 0, 0, "not there yet");
    _v.reveal_radius = 100;
    sp_color(sp_picture([_v]), 255, 128, 32, "there now");
    _v.reveal_radius = -1;
    splat_cloud_transform(_c, matrix_build(3, 0, 0, 0, 0, 0, 1, 1, 1));
    sp_color(sp_picture([_v]), 3, 1, 0, "it moved away");
    splat_cloud_transform(_c, matrix_build(-3, -30, 0, 0, 0, 0, 1, 1, 1));
    sp_picture([_v]);
    sp_same(_v.drawn, 0, "behind the camera: nothing");
    _v.destroy();
    splat_cloud_destroy(_c);

    // the order: red behind, blue in front, both half solid
    var _far = sp_one(0, 3, 0, 1, c_red, 128), _near = sp_one(0, -3, 0, 1, c_blue, 128);
    splat_cloud_append(_near, _far);
    _v = new SplatView(_near);
    sp_color(sp_picture([_v]), 64, 0, 128, "blue in front of red");
    _v.destroy();
    splat_cloud_append(_far, _near);
    splat_cloud_crop_box(_far, -1, 2, -1, 1, 4, 1, true);
    sp_same(splat_cloud_get_size(_far), 2, "two red ones");
    splat_cloud_destroy(_far);
    splat_cloud_destroy(_near);
    var _l = sp_bright(22, 2 * _u) * sp_bright(0, 0.2 * _u) / 255;
    // long and thin: 2 along x, 0.2 along z
    var _b = buffer_create(32, buffer_fixed, 1);
    sp_splat(_b, 0, 0, 0, 2, 0.2, 0.2, c_white);
    _c = splat_load_buffer(_b);
    buffer_delete(_b);
    _v = new SplatView(_c);
    sp_color(sp_picture([_v], 86, 64), _l, _l, _l, "long along x");
    sp_color(sp_picture([_v], 64, 86), 0, 0, 0, "thin along z");
    splat_cloud_transform(_c, matrix_build(0, 0, 0, 0, 90, 0, 1, 1, 1));
    sp_color(sp_picture([_v], 64, 86), _l, _l, _l, "turned: long along z");
    sp_color(sp_picture([_v], 86, 64), 0, 0, 0, "turned: thin along x");
    _v.destroy();
    splat_cloud_destroy(_c);
    _v = new SplatView(_c);
    sp_same(_v.draw(), false, "a cloud that is gone");
    sp_ok(_v.error != "", "and it says so");
    _v.destroy();
}
function sp_scan()
{
    if (!variable_global_exists("sp_scan") || global.sp_scan < 0) demo_load();
    sp_until(function() { return global.sp_scan != -1; });
    sp_then(function()
    {
        var _i = splat_cloud_get_info(global.sp_scan);
        if (!sp_ok(_i != undefined, "the cactus")) return;
        sp_same(_i.count, demo_scan_count(), "all its splats");
        sp_same(_i.format, SplatFormat.Spz, "from .spz");
        var _h = splat_cloud_raycast(global.sp_scan, _i.focus[0], _i.focus[1], _i.focus[2] + 4, 0, 0, -1, 50, 0.5);
        sp_ok(_h != undefined, "it has a ground");
        sp_log($"  the ground: {_h == undefined ? "none" : _h.z}, middle {_i.focus}");
    });
}
function sp_left()
{
    sp_same(splat_get_cloud_count(), global.sp_scan > 0 ? 1 : 0, "clouds that were forgotten");
}
