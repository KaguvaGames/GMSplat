// DemoStage: camera, surroundings, real shadows (also of the scan's splats), a mirror in the floor, and the finish of the picture.
// DemoShape: models made in code. The scenes are in scr_sp_cut, scr_sp_flight, scr_sp_dance and scr_sp_fur.

enum Mood { Studio, Desert, Party, Morning }
enum Pass { Main, Shadow, Mirror }

function smooth(_t)
{
    _t = clamp(_t, 0, 1);
    return _t * _t * (3 - 2 * _t);
}
/// 0 to 1, a little too far, and back
function overshoot(_t)
{
    _t = clamp(_t, 0, 1) - 1;
    return 1 + 2.4 * _t * _t * _t + 1.4 * _t * _t;
}
/// The same "random" number, 0 to 1, for the same number
function demo_dice(_n) { return frac(abs(dsin(_n * 7919.13 + 31.7)) * 4375.85); }

/// A matrix from a place and the three directions of a thing: right, ahead, up (each [x, y, z])
function demo_matrix(_x, _y, _z, _r, _a, _u, _s = 1)
{
    return [_r[0] * _s, _r[1] * _s, _r[2] * _s, 0, _a[0] * _s, _a[1] * _s, _a[2] * _s, 0, _u[0] * _s, _u[1] * _s, _u[2] * _s, 0, _x, _y, _z, 1];
}
function demo_cross(_a, _b) { return [_a[1] * _b[2] - _a[2] * _b[1], _a[2] * _b[0] - _a[0] * _b[2], _a[0] * _b[1] - _a[1] * _b[0]]; }
function demo_unit(_a)
{
    var _l = max(point_distance_3d(0, 0, 0, _a[0], _a[1], _a[2]), 0.000001);
    return [_a[0] / _l, _a[1] / _l, _a[2] / _l];
}

/// A model made in code: spin() and block(), then finish(). m: where the part is in the model
function DemoShape() constructor
{
    static format = undefined;
    if (format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        format = vertex_format_end();
    }
    buffer = vertex_create_buffer();
    vertex_begin(buffer, format);
    corners = 0;
    static corner = function(_p, _n, _color, _gloss)
    {
        vertex_position_3d(buffer, _p[0], _p[1], _p[2]);
        vertex_normal(buffer, _n[0], _n[1], _n[2]);
        vertex_colour(buffer, _color, _gloss);
        corners++;
    };
    static turned = function(_m, _n)
    {
        return demo_unit([_n[0] * _m[0] + _n[1] * _m[4] + _n[2] * _m[8], _n[0] * _m[1] + _n[1] * _m[5] + _n[2] * _m[9], _n[0] * _m[2] + _n[1] * _m[6] + _n[2] * _m[10]]);
    };
    /// Turns an outline around z. outline: [radius, z] from below to above. colors: one, or a list for stripes around it
    static spin = function(_outline, _colors, _gloss = 0.2, _m = matrix_build_identity(), _round = 24)
    {
        var _rows = array_length(_outline), _list = is_array(_colors) ? _colors : [_colors], _count = array_length(_list);
        var _places = [], _ways = [];
        for (var _i = 0; _i < _rows; _i++)
        {
            var _a = _outline[max(_i - 1, 0)], _b = _outline[min(_i + 1, _rows - 1)], _o = _outline[_i];
            var _nr = _b[1] - _a[1], _nz = _a[0] - _b[0], _line = [], _way = [];
            for (var _j = 0; _j <= _round; _j++)
            {
                var _c = dcos(_j * 360 / _round), _s = dsin(_j * 360 / _round);
                array_push(_line, matrix_transform_vertex(_m, _o[0] * _c, _o[0] * _s, _o[1]));
                array_push(_way, turned(_m, [_nr * _c, _nr * _s, _nz]));
            }
            array_push(_places, _line);
            array_push(_ways, _way);
        }
        for (var _i = 0; _i < _rows - 1; _i++) for (var _j = 0; _j < _round; _j++)
        {
            var _color = _list[(_j * _count) div _round];
            corner(_places[_i][_j], _ways[_i][_j], _color, _gloss);
            corner(_places[_i][_j + 1], _ways[_i][_j + 1], _color, _gloss);
            corner(_places[_i + 1][_j + 1], _ways[_i + 1][_j + 1], _color, _gloss);
            corner(_places[_i][_j], _ways[_i][_j], _color, _gloss);
            corner(_places[_i + 1][_j + 1], _ways[_i + 1][_j + 1], _color, _gloss);
            corner(_places[_i + 1][_j], _ways[_i + 1][_j], _color, _gloss);
        }
        return self;
    };
    static ball = function(_x, _y, _z, _rx, _ry, _rz, _color, _gloss = 0.2, _round = 24)
    {
        var _outline = [];
        for (var _i = 0; _i <= 12; _i++) array_push(_outline, [max(dsin(_i * 15), 0.0001), -dcos(_i * 15)]);
        return spin(_outline, _color, _gloss, matrix_build(_x, _y, _z, 0, 0, 0, _rx, _ry, _rz), _round);
    };
    static block = function(_x1, _y1, _z1, _x2, _y2, _z2, _color, _gloss = 0.2, _m = matrix_build_identity())
    {
        static _sides = [[1, 2, 0], [2, 0, 1], [0, 1, 2]];
        var _low = [_x1, _y1, _z1], _high = [_x2, _y2, _z2];
        for (var _i = 0; _i < 6; _i++)
        {
            var _s = _sides[_i div 2], _n = [0, 0, 0], _p = [];
            _n[_s[2]] = _i mod 2 == 0 ? 1 : -1;
            for (var _j = 0; _j < 4; _j++)
            {
                var _v = [0, 0, 0];
                _v[_s[0]] = (_j == 1 || _j == 2) ? _high[_s[0]] : _low[_s[0]];
                _v[_s[1]] = _j >= 2 ? _high[_s[1]] : _low[_s[1]];
                _v[_s[2]] = _i mod 2 == 0 ? _high[_s[2]] : _low[_s[2]];
                array_push(_p, matrix_transform_vertex(_m, _v[0], _v[1], _v[2]));
            }
            _n = turned(_m, _n);
            corner(_p[0], _n, _color, _gloss);
            corner(_p[1], _n, _color, _gloss);
            corner(_p[2], _n, _color, _gloss);
            corner(_p[0], _n, _color, _gloss);
            corner(_p[2], _n, _color, _gloss);
            corner(_p[3], _n, _color, _gloss);
        }
        return self;
    };
    static finish = function()
    {
        vertex_end(buffer);
        vertex_freeze(buffer);
        return buffer;
    };
}

/// The views of one scan: what the camera sees, its shadow and its mirror image. Each keeps its own order of the splats.
/// _dark: a smaller copy for the shadow and the mirror
function DemoCloud(_cloud, _dark = _cloud) constructor
{
    main = new SplatView(_cloud);
    dark = new SplatView(_dark);
    dark.tint = c_black;
    dark.cull = false;
    twin = undefined;
    small = _dark;
    static destroy = function()
    {
        main.destroy();
        dark.destroy();
        if (twin != undefined) twin.destroy();
    };
}

/// _page has solids(stage) and clouds(stage): they call body() and cloud(), for each pass again
function DemoStage(_mood) constructor
{
    mood = _mood;
    time = 0;
    wait = false;                // films: every picture waits for its own order
    ex = 0; ey = -5; ez = 2;
    tx = 0; ty = 0; tz = 1;
    fov = 45;
    lean = 0;                    // the camera's roll in degrees
    sun = demo_unit([0.45, -0.5, 0.85]);
    sun_tone = [0.95, 0.88, 0.74];
    shade_x = 0; shade_y = 0; shade_z = 0; shade_size = 8; shade_pixels = 1024; shade_soft = 1;
    mirror = 0.3;                // how much the floor mirrors: 0 = none
    haze = 0;
    beat = [0, 0, 1, 0];
    touch = [];                  // x, y, radius, how dark: where things touch the floor
    glow = 0.5; glow_from = 0.6; blur = 0; sharp = 0.5;
    veil = [0, 0, 0, 0];
    gain = 1.15;                 // how bright the whole picture is
    pass = Pass.Main;
    floor_ = true;
    shade = -1; shade2 = -1; canvas = -1; near_ = -1; near2 = -1; wide = -1; wide2 = -1;
    camera = camera_create();
    sx = [0, 0, 0, 0];
    sy = [0, 0, 0, 0];

    static names = ["u_eye", "u_sun", "u_mood", "u_shade_x", "u_shade_y", "u_beat", "u_dark", "u_tone", "u_sun_tone"];
    static handles = function(_shader)
    {
        var _u = {};
        for (var _i = 0; _i < array_length(names); _i++) _u[$ names[_i]] = shader_get_uniform(_shader, names[_i]);
        _u.shade = shader_get_sampler_index(_shader, "u_shade");
        return _u;
    };
    world_u = handles(shd_sp_world);
    solid_u = handles(shd_sp_solid);
    soft_step = shader_get_uniform(shd_sp_soft, "u_step");
    finish_u = shader_get_uniform(shd_sp_post, "u_finish");
    veil_u = shader_get_uniform(shd_sp_post, "u_veil");
    gain_u = shader_get_uniform(shd_sp_post, "u_gain");
    post_near = shader_get_sampler_index(shd_sp_post, "u_near");
    post_wide = shader_get_sampler_index(shd_sp_post, "u_wide");

    static look = function(_ex, _ey, _ez, _tx, _ty, _tz, _fov = 45, _lean = 0)
    {
        ex = _ex; ey = _ey; ez = _ez;
        tx = _tx; ty = _ty; tz = _tz;
        fov = _fov;
        lean = _lean;
    };
    static placed = function(_m) { return pass == Pass.Mirror ? matrix_multiply(_m, matrix_build(0, 0, 0, 0, 0, 0, 1, 1, -1)) : _m; };
    /// Draws a model. Not called solid: in browsers that name is the built-in variable. _glow: 0 = lit by the sun, 1 = shines by itself. _sand: the ground, which gets the shadows
    static body = function(_buffer, _m, _tone = c_white, _glow = 0, _sand = false)
    {
        if (pass == Pass.Shadow)
        {
            if (_sand) return;
            shader_set(shd_sp_flat);
        }
        else
        {
            shader_set(shd_sp_solid);
            var _u = solid_u;
            shader_set_uniform_f(_u.u_eye, ex, ey, ez);
            shader_set_uniform_f(_u.u_sun, sun[0], sun[1], sun[2]);
            shader_set_uniform_f(_u.u_sun_tone, sun_tone[0], sun_tone[1], sun_tone[2]);
            shader_set_uniform_f(_u.u_mood, mood, time, _sand, haze);
            shader_set_uniform_f(_u.u_tone, color_get_red(_tone) / 255, color_get_green(_tone) / 255, color_get_blue(_tone) / 255, _glow);
            shader_set_uniform_f_array(_u.u_shade_x, sx);
            shader_set_uniform_f_array(_u.u_shade_y, sy);
            texture_set_stage(_u.shade, surface_get_texture(shade));
            gpu_set_tex_filter_ext(_u.shade, true);
            gpu_set_tex_repeat_ext(_u.shade, false);
        }
        matrix_set(matrix_world, placed(_m));
        vertex_submit(_buffer, pr_trianglelist, -1);
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
    };
    /// Draws a scan (a DemoCloud)
    static cloud = function(_views, _m, _tint = c_white, _alpha = 1, _size = 1)
    {
        var _v = _views.main;
        if (pass == Pass.Shadow) _v = _views.dark;
        else
        {
            if (pass == Pass.Mirror)
            {
                if (_views.twin == undefined) _views.twin = new SplatView(_views.small);
                _v = _views.twin;
            }
            _v.tint = _tint;
        }
        _v.alpha = _alpha;
        _v.size = _size;
        _v.wait = wait;
        matrix_set(matrix_world, placed(_m));
        _v.draw();
        matrix_set(matrix_world, matrix_build_identity());
    };
    /// Sorts a list of structs with x, y, z: the farthest from the camera first. Scans that don't touch can be drawn in that order
    static far_first = function(_list)
    {
        var _z = pass == Pass.Mirror ? -1 : 1;
        for (var _i = array_length(_list) - 1; _i >= 0; _i--)
        {
            var _o = _list[_i];
            _o.far = point_distance_3d(_o.x, _o.y, _o.z * _z, ex, ey, ez);
        }
        array_sort(_list, function(_a, _b) { return sign(_b.far - _a.far); });
    };
    static ready = function(_s, _w, _h, _depth = false)
    {
        if (surface_exists(_s) && surface_get_width(_s) == _w && surface_get_height(_s) == _h) return _s;
        if (surface_exists(_s)) surface_free(_s);
        var _was = surface_get_depth_disable();
        surface_depth_disable(!_depth);
        _s = surface_create(_w, _h);
        surface_depth_disable(_was);
        return _s;
    };
    static soften = function(_from, _a, _b, _width)
    {
        // _from, smaller, into _a, blurred
        gpu_set_blendenable(false);
        surface_set_target(_b);
        draw_surface_stretched(_from, 0, 0, surface_get_width(_b), surface_get_height(_b));
        surface_reset_target();
        shader_set(shd_sp_soft);
        for (var _i = 0; _i < 2; _i++)
        {
            var _to = _i == 0 ? _a : _b, _source = _i == 0 ? _b : _a;
            shader_set_uniform_f(soft_step, _i == 0 ? _width / surface_get_width(_a) : 0, _i == 0 ? 0 : _width / surface_get_height(_a));
            surface_set_target(_to);
            draw_surface(_source, 0, 0);
            surface_reset_target();
        }
        shader_reset();
        gpu_set_blendenable(true);
        return _b;
    };
    static draw = function(_page)
    {
        var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface);
        var _old = [matrix_get(matrix_view), matrix_get(matrix_projection)];
        gpu_push_state();
        gpu_set_texfilter(true);
        gpu_set_texrepeat(false);
        gpu_set_cullmode(cull_noculling);
        // 1: what the sun sees
        shade = ready(shade, shade_pixels, shade_pixels);
        shade2 = ready(shade2, shade_pixels, shade_pixels);
        var _back = [-sun[0], -sun[1], -sun[2]], _right = demo_unit(demo_cross([0, 0, 1], _back)), _up = demo_cross(_back, _right), _s = shade_size;
        sx = [_right[0] / _s, _right[1] / _s, _right[2] / _s, 0.5 - (_right[0] * shade_x + _right[1] * shade_y + _right[2] * shade_z) / _s];
        sy = [_up[0] / _s, _up[1] / _s, _up[2] / _s, 0.5 - (_up[0] * shade_x + _up[1] * shade_y + _up[2] * shade_z) / _s];
        pass = Pass.Shadow;
        surface_set_target(shade);
        draw_clear_alpha(c_black, 0);
        camera_set_view_mat(camera, matrix_build_lookat(shade_x + sun[0] * 100, shade_y + sun[1] * 100, shade_z + sun[2] * 100, shade_x, shade_y, shade_z, 0, 0, 1));
        camera_set_proj_mat(camera, matrix_build_projection_ortho(_s, _s, 1, 200));
        camera_apply(camera);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        _page.solids(self);
        _page.clouds(self);
        surface_reset_target();
        gpu_set_ztestenable(false);
        matrix_set(matrix_world, matrix_build_identity());
        soft_shade();

        // 2: the picture
        canvas = ready(canvas, _w, _h, true);
        surface_set_target(canvas);
        draw_clear(c_black);
        var _d = demo_unit([tx - ex, ty - ey, tz - ez]), _r = demo_unit(demo_cross(_d, [0, 0, 1])), _u = demo_cross(_r, _d), _c = dcos(lean), _n = dsin(lean);
        camera_set_view_mat(camera, matrix_build_lookat(ex, ey, ez, tx, ty, tz, _u[0] * _c + _r[0] * _n, _u[1] * _c + _r[1] * _n, _u[2] * _c + _r[2] * _n));
        camera_set_proj_mat(camera, matrix_build_projection_perspective_fov(-fov, _w / _h, 0.03, 400));
        camera_apply(camera);
        around(0);
        if (mirror > 0 && floor_)
        {
            pass = Pass.Mirror;
            gpu_set_ztestenable(true);
            gpu_set_zwriteenable(true);
            _page.solids(self);
            _page.clouds(self);
            draw_clear_depth(1);
        }
        if (floor_) around(1);
        pass = Pass.Main;
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        _page.solids(self);
        _page.clouds(self);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        surface_reset_target();

        // 3: the finish
        near_ = ready(near_, _w div 3, _h div 3);
        near2 = ready(near2, _w div 3, _h div 3);
        wide = ready(wide, _w div 10, _h div 10);
        wide2 = ready(wide2, _w div 10, _h div 10);
        var _soft = soften(canvas, near_, near2, 0.9 * _h / 2160), _wide = soften(_soft, wide, wide2, 1.5 * _h / 2160);
        matrix_set(matrix_view, _old[0]); // the Draw event's own camera: it shows the whole room
        matrix_set(matrix_projection, _old[1]);
        gpu_set_blendenable(false);
        shader_set(shd_sp_post);
        shader_set_uniform_f(finish_u, glow, glow_from, blur, sharp);
        shader_set_uniform_f(veil_u, veil[0], veil[1], veil[2], veil[3]);
        shader_set_uniform_f(gain_u, gain);
        texture_set_stage(post_near, surface_get_texture(_soft));
        texture_set_stage(post_wide, surface_get_texture(_wide));
        gpu_set_tex_filter_ext(post_near, true);
        gpu_set_tex_filter_ext(post_wide, true);
        draw_surface_stretched(canvas, 0, 0, room_width, room_height);
        shader_reset();
        gpu_pop_state();
    };
    static soft_shade = function()
    {
        gpu_set_blendenable(false);
        shader_set(shd_sp_soft);
        for (var _i = 0; _i < 2; _i++)
        {
            shader_set_uniform_f(soft_step, _i == 0 ? shade_soft / shade_pixels : 0, _i == 0 ? 0 : shade_soft / shade_pixels);
            surface_set_target(_i == 0 ? shade2 : shade);
            draw_surface(_i == 0 ? shade : shade2, 0, 0);
            surface_reset_target();
        }
        shader_reset();
        gpu_set_blendenable(true);
    };
    /// The surroundings (0) or the floor (1)
    static around = function(_floor)
    {
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        gpu_set_blendenable(true);
        gpu_set_blendmode(bm_normal);
        shader_set(shd_sp_world);
        var _u = world_u, _dark = array_create(64, 0), _n = min(array_length(touch), 16);
        for (var _i = 0; _i < _n; _i++) array_copy(_dark, _i * 4, touch[_i], 0, 4);
        shader_set_uniform_f(_u.u_eye, ex, ey, ez);
        shader_set_uniform_f(_u.u_sun, sun[0], sun[1], sun[2]);
        shader_set_uniform_f(_u.u_mood, mood, time, _floor, mirror);
        shader_set_uniform_f_array(_u.u_beat, beat);
        shader_set_uniform_f_array(_u.u_shade_x, sx);
        shader_set_uniform_f_array(_u.u_shade_y, sy);
        shader_set_uniform_f_array(_u.u_dark, _dark);
        texture_set_stage(_u.shade, surface_get_texture(shade));
        gpu_set_tex_filter_ext(_u.shade, true);
        gpu_set_tex_repeat_ext(_u.shade, false);
        matrix_set(matrix_world, matrix_build(ex, ey, ez, 0, 0, 0, 100, 100, 100));
        vertex_submit(demo_ball(), pr_trianglelist, -1);
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
    };
    static destroy = function()
    {
        var _all = [shade, shade2, canvas, near_, near2, wide, wide2];
        for (var _i = 0; _i < array_length(_all); _i++) if (surface_exists(_all[_i])) surface_free(_all[_i]);
        camera_destroy(camera);
    };
}

// -------------------------------------------------------------------------------------------------- the scan, ready for the scenes

/// A copy of the cactus in its pot, with its foot at z = 0. _count: keep only the most important splats (0 = all)
/// _light: from the file with fewer splats
function demo_pot(_count = 0, _light = false)
{
    var _c = _light && !demo_small() ? splat_load("splat_demo/cactus_small.spz") : splat_cloud_copy(global.sp_scan), _low = -9;
    for (var _i = 0; _i < 360; _i += 30)
    {
        var _h = splat_cloud_raycast(_c, 0.05 + 0.62 * dcos(_i), 0.1 + 0.62 * dsin(_i), 0.5, 0, 0, -1, 60, 0.5);
        if (_h != undefined) _low = max(_low, _h.z);
    }
    if (_low < -1) _low = -0.05;
    splat_cloud_crop_box(_c, -5, -5, _low + 0.015, 5, 5, 5, true);
    splat_cloud_transform(_c, matrix_build(-0.05, -0.1, -_low, 0, 0, 0, 1, 1, 1));
    if (_count > 0) splat_cloud_reduce(_c, _count);
    return _c;
}
/// Only the plant, without pot and stones, its foot at z = 0
function demo_plant(_count = 0, _light = false)
{
    var _c = demo_pot(0, _light);
    for (var _i = 0; _i < 3; _i++)
    {
        splat_cloud_crop_box(_c, -0.44, -0.44, 1.13, 0.44, 0.44, 5, true);
        splat_cloud_transform(_c, matrix_build(0, 0, 0, 0, 0, 30, 1, 1, 1));
    }
    splat_cloud_transform(_c, matrix_build(0, 0, -1.13, 0, 0, 0, 1, 1, 1));
    if (_count > 0) splat_cloud_reduce(_c, _count);
    return _c;
}
/// A value that follows a list of [second, value], softly
function demo_keys(_t, _list)
{
    var _n = array_length(_list);
    if (_t <= _list[0][0]) return _list[0][1];
    for (var _i = 1; _i < _n; _i++)
    {
        if (_t < _list[_i][0]) return lerp(_list[_i - 1][1], _list[_i][1], smooth((_t - _list[_i - 1][0]) / (_list[_i][0] - _list[_i - 1][0])));
    }
    return _list[_n - 1][1];
}
/// What all scenes share: a page waits for the scan, then begin() runs once. _film: a planned film
function DemoScene(_mood, _film) constructor
{
    title = "";
    film = _film;
    less = !_film && demo_light();   // fewer splats
    time = 0;
    opened = current_time;
    speed = [];
    begun = false;
    help = true;
    hint = "";
    stage = new DemoStage(_mood);
    stage.wait = film;
    clouds_ = [];                // clouds and views to free at the end
    shapes = [];
    yaw = 0;                     // what the player turned the camera by
    rise = 0;
    mx = 0;
    my = 0;
    demo_load();
    static own = function(_cloud) { array_push(clouds_, _cloud); return _cloud; };
    static shape = function(_buffer) { array_push(shapes, _buffer); return _buffer; };
    static step = function(_seconds)
    {
        if (!begun)
        {
            if (global.sp_scan <= 0) return;
            begin_();
            begun = true;
            return;
        }
        if (film == false)
        {
            var _x = device_mouse_x_to_gui(0), _y = device_mouse_y_to_gui(0);
            if (mouse_check_button_pressed(mb_left))
            {
                mx = _x;
                my = _y;
            }
            if (mouse_check_button(mb_left) && _y > 70)
            {
                yaw += (_x - mx) * 0.25;
                rise = clamp(rise + (_y - my) * 0.004, -0.5, 1.5);
            }
            mx = _x;
            my = _y;
            yaw += (keyboard_check(vk_right) - keyboard_check(vk_left)) * 60 * _seconds;
            if (keyboard_check_pressed(ord("H"))) help = !help;
        }
        time += _seconds;
        if (time > 1 && array_length(speed) < 5000) array_push(speed, delta_time / 1000);
        stage.time = time;
        move(_seconds);
    };
    static scene = function()
    {
        if (begun && time > 0) stage.draw(self);
    };
    static draw = function()
    {
        if (!begun) demo_text(DEMO_W / 2, 330, global.sp_scan == -2 ? "The scan could not be loaded" : "Loading the scan...", DEMO_TEXT, 32, fa_center);
        if (!begun || film) return;
        buttons();
        if (help && hint != "") demo_text(20, DEMO_H - 34, hint, #d5dcea, 20);
        if (help) demo_text(DEMO_W - 16, DEMO_H - 34, "Scan: 3D SCAN STUDIO iris (CC0)", #d5dcea, 20, fa_right);
    };
    static buttons = function() {};
    static free_more = function() {};
    static clean = function()
    {
        free_more();
        for (var _i = 0; _i < array_length(clouds_); _i++)
        {
            if (is_struct(clouds_[_i])) clouds_[_i].destroy();
            else splat_cloud_destroy(clouds_[_i]);
        }
        for (var _i = 0; _i < array_length(shapes); _i++) vertex_delete_buffer(shapes[_i]);
        stage.destroy();
    };
}
