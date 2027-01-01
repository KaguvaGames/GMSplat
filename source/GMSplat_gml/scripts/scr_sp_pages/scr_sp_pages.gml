// The demo's pages: the cactus, and the self-test

/// _film: 0 = the player flies, otherwise a planned flight. _take: "wave", "spines" or "marbles": only that part of it, for a film
function DemoScanPage(_film = 0, _take = "") constructor
{
    title = "";
    film = _film;
    take = _take;
    most = _take == "marbles" ? 150 : 40; // marbles
    time = 0;
    view = undefined;
    balls = [];
    dropped = 0;
    opened = current_time;
    speed = [];           // milliseconds of each frame
    flying = false;       // the player has taken over
    help = true;
    ex = 0;
    ey = 0;
    ez = 0;
    yaw = 0;
    pitch = -8;
    mx = 0;
    my = 0;
    wave = 0;
    cloud = -1;
    pots = [];
    demo_load();

    static start = function()
    {
        // the pot without the block it stood on for the photos, and its foot at z = 0
        cloud = splat_cloud_copy(global.sp_scan);
        var _low = -9;
        for (var _i = 0; _i < 360; _i += 30) _low = max(_low, floor_at(0.05 + 0.62 * dcos(_i), 0.1 + 0.62 * dsin(_i), 0.5) ?? -9);
        if (_low < -1) _low = -0.2;
        splat_cloud_crop_box(cloud, -5, -5, _low + 0.015, 5, 5, 5, true);
        splat_cloud_transform(cloud, matrix_build(-0.05, -0.1, -_low, 0, 0, 0, 1, 1, 1));
        pots = [[0, 0, 0.62]];
        if (!demo_small())
        {
            // more of them behind it, all in one cloud: so they are sorted together
            var _small = splat_load("splat_demo/cactus_small.spz");
            splat_cloud_crop_box(_small, -5, -5, _low + 0.015, 5, 5, 5, true);
            splat_cloud_transform(_small, matrix_build(-0.05, -0.1, -_low, 0, 0, 0, 1, 1, 1));
            for (var _i = 0; _i < 7; _i++)
            {
                var _one = splat_cloud_copy(_small), _a = _i * 51 + 20, _far = 2.6 + 1.3 * (_i mod 2) + 0.3 * (_i mod 3), _size = 0.62 + 0.17 * ((_i * 3) mod 4);
                splat_cloud_transform(_one, matrix_build(_far * dcos(_a), _far * dsin(_a), 0, 0, 0, _i * 97, _size, _size, _size));
                splat_cloud_append(cloud, _one);
                splat_cloud_destroy(_one);
                array_push(pots, [_far * dcos(_a), _far * dsin(_a), 0.62 * _size]);
            }
            splat_cloud_destroy(_small);
        }
        view = new SplatView(cloud);
        view.wait = film > 0;
        view.reveal_z = 0;
        view.reveal_width = 1.2;
        view.reveal_color = #ffcf87;
        time = 0;
        wave = 0;
        balls = [];
    };
    static floor_at = function(_x, _y, _z)
    {
        var _h = splat_cloud_raycast(global.sp_scan, _x, _y, _z, 0, 0, -1, 60, 0.5);
        return _h == undefined ? undefined : _h.z;
    };
    static drop = function(_x, _y, _z, _vx = 0, _vy = 0, _vz = 0)
    {
        static _colors = [ #ff5a4d, #ffc23d, #4dc3ff, #7ee081, #f2f2f2, #c58bff];
        if (array_length(balls) >= most) array_delete(balls, 0, 1);
        var _n = dropped++;
        array_push(balls, { x: _x, y: _y, z: _z, vx: _vx, vy: _vy, vz: _vz, r: 0.055 + 0.012 * (_n * 3 mod 4), color: _colors[_n mod 6], asleep: false, since: 0, ox: _x, oy: _y, oz: _z });
    };
    /// Balls bounce on the scan itself: a ray along their way, and where it hits, rays beside it tell how the surface leans
    static move_balls = function(_dt)
    {
        for (var _i = array_length(balls) - 1; _i >= 0; _i--)
        {
            var _b = balls[_i];
            if (_b.asleep) continue;
            // one that hardly moved in half a second sleeps
            _b.since += _dt;
            if (_b.since > 0.5)
            {
                _b.asleep = point_distance_3d(_b.x, _b.y, _b.z, _b.ox, _b.oy, _b.oz) < 0.03;
                _b.since = 0;
                _b.ox = _b.x;
                _b.oy = _b.y;
                _b.oz = _b.z;
            }
            // marbles push each other away
            for (var _j = array_length(balls) - 1; _j >= 0; _j--)
            {
                var _o = balls[_j], _r = _b.r + _o.r;
                if (_j == _i || abs(_o.x - _b.x) > _r || abs(_o.y - _b.y) > _r || abs(_o.z - _b.z) > _r) continue;
                var _d = point_distance_3d(_b.x, _b.y, _b.z, _o.x, _o.y, _o.z);
                if (_d >= _r || _d < 0.0001) continue;
                var _px = (_b.x - _o.x) / _d, _py = (_b.y - _o.y) / _d, _pz = (_b.z - _o.z) / _d, _in = (_b.vx - _o.vx) * _px + (_b.vy - _o.vy) * _py + (_b.vz - _o.vz) * _pz;
                _b.x += _px * (_r - _d);
                _b.y += _py * (_r - _d);
                _b.z += _pz * (_r - _d);
                if (_in >= 0) continue;
                var _half = _o.asleep ? 1.3 : 0.75; // how much of the push this one takes
                _b.vx -= _px * _in * _half;
                _b.vy -= _py * _in * _half;
                _b.vz -= _pz * _in * _half;
                if (_o.asleep) continue;
                _o.vx += _px * _in * _half;
                _o.vy += _py * _in * _half;
                _o.vz += _pz * _in * _half;
            }
            _b.vz -= 9.8 * _dt;
            var _speed = point_distance_3d(0, 0, 0, _b.vx, _b.vy, _b.vz), _step = _speed * _dt;
            if (_speed < 0.001) continue;
            var _dx = _b.vx / _speed, _dy = _b.vy / _speed, _dz = _b.vz / _speed;
            var _h = splat_cloud_raycast(cloud, _b.x, _b.y, _b.z, _dx, _dy, _dz, _step + _b.r, 0.6);
            if (_h == undefined)
            {
                _b.x += _b.vx * _dt;
                _b.y += _b.vy * _dt;
                _b.z += _b.vz * _dt;
                if (_b.z < _b.r) // the table
                {
                    _b.z = _b.r;
                    _b.vz = _b.vz < -0.4 ? -_b.vz * 0.5 : 0;
                    var _roll = 1 - min(1, 0.9 * _dt);
                    _b.vx *= _roll;
                    _b.vy *= _roll;
                }
                continue;
            }
            var _n = lean(_h, _dx, _dy, _dz), _into = _b.vx * _n[0] + _b.vy * _n[1] + _b.vz * _n[2];
            _b.x = _h.x + _n[0] * _b.r;
            _b.y = _h.y + _n[1] * _b.r;
            _b.z = _h.z + _n[2] * _b.r;
            if (_into < 0)
            {
                var _bounce = 1 + (_into < -0.8 ? 0.55 : 0);
                _b.vx = (_b.vx - _n[0] * _into * _bounce) * 0.96;
                _b.vy = (_b.vy - _n[1] * _into * _bounce) * 0.96;
                _b.vz = (_b.vz - _n[2] * _into * _bounce) * 0.96;
            }
        }
    };
    /// Which way the surface looks where a ray hit it
    static lean = function(_h, _dx, _dy, _dz)
    {
        // two directions across the ray
        var _ax = abs(_dz) < 0.9 ? -_dy : 1, _ay = abs(_dz) < 0.9 ? _dx : 0, _az = 0, _l = point_distance(0, 0, _ax, _ay);
        _ax /= _l;
        _ay /= _l;
        var _bx = _dy * _az - _dz * _ay, _by = _dz * _ax - _dx * _az, _bz = _dx * _ay - _dy * _ax, _e = 0.03, _p = [];
        for (var _i = 0; _i < 3; _i++)
        {
            var _u = _e * dcos(_i * 120), _v = _e * dsin(_i * 120);
            var _q = splat_cloud_raycast(cloud, _h.x + _ax * _u + _bx * _v - _dx * 0.12, _h.y + _ay * _u + _by * _v - _dy * 0.12, _h.z + _az * _u + _bz * _v - _dz * 0.12, _dx, _dy, _dz, 0.24, 0.6);
            if (_q == undefined) return [-_dx, -_dy, -_dz];
            array_push(_p, _q);
        }
        var _ux = _p[1].x - _p[0].x, _uy = _p[1].y - _p[0].y, _uz = _p[1].z - _p[0].z, _vx = _p[2].x - _p[0].x, _vy = _p[2].y - _p[0].y, _vz = _p[2].z - _p[0].z;
        var _nx = _uy * _vz - _uz * _vy, _ny = _uz * _vx - _ux * _vz, _nz = _ux * _vy - _uy * _vx, _n = point_distance_3d(0, 0, 0, _nx, _ny, _nz);
        if (_n < 0.000001) return [-_dx, -_dy, -_dz];
        if (_nx * _dx + _ny * _dy + _nz * _dz > 0) _n = -_n;
        return [_nx / _n, _ny / _n, _nz / _n];
    };

    static step = function(_seconds)
    {
        if (view == undefined)
        {
            if (global.sp_scan > 0) start();
            return;
        }
        time += _seconds;
        if (time > 2 && array_length(speed) < 5000) array_push(speed, delta_time / 1000);
        wave += _seconds;
        view.reveal_radius = wave < 5 ? power(wave / 5, 1.5) * 9 : -1;
        var _was = floor((time - _seconds) * 7), _now = floor(time * 7);
        if (!flying)
        {
            // around it, down to the spines, and back
            var _near = clamp((dsin(time * 14.4 - 100) + 0.35) * 1.1, 0, 1);
            _near = _near * _near * (3 - 2 * _near);
            var _a = -90 + time * 15, _far = lerp(3.3, 0.95, _near), _tz = lerp(0.85, 1.5, _near);
            ex = dcos(_a) * _far;
            ey = dsin(_a) * _far;
            ez = lerp(1.5, 1.85, _near);
            yaw = _a + 180;
            pitch = darctan2(_tz - ez, _far);
            if (take == "" && time > 4.5 && time < 20 && _was != _now) drop(((_now * 37) mod 40) / 40 - 0.5, ((_now * 53) mod 40) / 40 - 0.5, 3 + (_now mod 3) * 0.2);
        }
        if (take != "") film_take(_was != _now);
        if (film == 0) control(_seconds);
        move_balls(_seconds);
    };
    /// Parts of the film
    static film_take = function(_tick)
    {
        var _a = 0, _far = 3, _tz = 1, _go = smooth(time / 9);
        switch (take)
        {
            case "wave":
                if (time < 0.05) wave = 1.0;
                _a = -112 + time * 7;
                _far = lerp(3.2, 4.2, _go);
                ez = lerp(1.35, 2.3, _go);
                _tz = lerp(0.95, 0.80, _go);
                break;
            case "spines":
                wave = 9;
                _a = -140 + time * 10;
                _far = lerp(0.86, 0.60, smooth(time / 7));
                ez = lerp(1.25, 1.92, _go);
                _tz = lerp(1.30, 1.62, _go);
                break;
            case "marbles":
                wave = 9;
                _a = -75 - time * 6;
                _far = lerp(2.5, 2.0, _go);
                ez = lerp(2.5, 2.15, _go);
                _tz = lerp(1.25, 1.15, _go);
                repeat (floor(time * 17) - floor((time - 1 / 60) * 17))
                {
                    if (time > 8) break;
                    drop((demo_dice(dropped) - 0.5) * 1.1, (demo_dice(dropped + 500) - 0.5) * 1.1, 3.1 + 0.5 * demo_dice(dropped + 900), 0, 0, -1.5);
                }
                break;
        }
        ex = dcos(_a) * _far;
        ey = dsin(_a) * _far;
        yaw = _a + 180;
        pitch = darctan2(_tz - ez, _far);
    };
    static control = function(_seconds)
    {
        var _x = device_mouse_x_to_gui(0), _y = device_mouse_y_to_gui(0);
        if (mouse_check_button_pressed(mb_left))
        {
            mx = _x;
            my = _y;
        }
        if (mouse_check_button(mb_left) && _y > 70 && (abs(_x - mx) > 0 || abs(_y - my) > 0))
        {
            flying = true;
            yaw += (_x - mx) * 0.2;
            pitch = clamp(pitch + (_y - my) * 0.2, -85, 85);
            mx = _x;
            my = _y;
        }
        var _go = (keyboard_check(ord("W")) || keyboard_check(vk_up)) - (keyboard_check(ord("S")) || keyboard_check(vk_down)), _side = (keyboard_check(ord("D")) || keyboard_check(vk_right)) - (keyboard_check(ord("A")) || keyboard_check(vk_left));
        var _rise = keyboard_check(ord("E")) - keyboard_check(ord("Q")), _v = (keyboard_check(vk_shift) ? 3 : 1) * _seconds;
        if (_go != 0 || _side != 0 || _rise != 0) flying = true;
        ex += (dcos(yaw) * dcos(pitch) * _go + dsin(yaw) * _side) * _v;
        ey += (dsin(yaw) * dcos(pitch) * _go - dcos(yaw) * _side) * _v;
        ez += (dsin(pitch) * _go + _rise) * _v;
        if (keyboard_check_pressed(vk_space)) throw_ball();
        if (keyboard_check_pressed(ord("R"))) wave = 0;
        if (keyboard_check_pressed(ord("H"))) help = !help;
        if (keyboard_check_pressed(ord("O"))) flying = false;
        if (keyboard_check_pressed(ord("1"))) view.size = 0.15;
        if (keyboard_check_pressed(ord("2"))) view.size = 0.5;
        if (keyboard_check_pressed(ord("3"))) view.size = 1;
    };
    static throw_ball = function()
    {
        var _c = dcos(pitch) * 4;
        drop(ex + dcos(yaw) * 0.3, ey + dsin(yaw) * 0.3, ez - 0.1, dcos(yaw) * _c, dsin(yaw) * _c, dsin(pitch) * 4 + 1);
    };

    static scene = function()
    {
        if (view == undefined) return;
        static _camera = camera_create();
        gpu_push_state();
        var _old = [matrix_get(matrix_view), matrix_get(matrix_projection)], _w = surface_get_width(application_surface), _h = surface_get_height(application_surface);
        camera_set_view_mat(_camera, matrix_build_lookat(ex, ey, ez, ex + dcos(yaw) * dcos(pitch), ey + dsin(yaw) * dcos(pitch), ez + dsin(pitch), 0, 0, 1));
        camera_set_proj_mat(_camera, matrix_build_projection_perspective_fov(-45, _w / _h, 0.02, 200));
        camera_apply(_camera);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        // first the solid things, then the scan
        static _room_eye = shader_get_uniform(shd_sp_room, "u_eye"), _room_shadow = shader_get_uniform(shd_sp_room, "u_shadow");
        var _dark = array_create(96, 0), _k = 0, _wide = view.reveal_radius < 0 ? 99 : view.reveal_radius;
        for (var _i = 0; _i < array_length(pots); _i++)
        {
            var _p = pots[_i];
            _dark[_k] = _p[0];
            _dark[_k + 1] = _p[1];
            _dark[_k + 2] = _p[2];
            _dark[_k + 3] = 0.85 * clamp(_wide - point_distance(0, 0, _p[0], _p[1]), 0, 1);
            _k += 4;
        }
        for (var _i = array_length(balls) - 1; _i >= 0 && _k < 96; _i--)
        {
            var _p = balls[_i];
            _dark[_k] = _p.x;
            _dark[_k + 1] = _p.y;
            _dark[_k + 2] = _p.r * 1.2 + _p.z * 0.15;
            _dark[_k + 3] = 0.8 * clamp(1 - _p.z / 0.8, 0, 1);
            _k += 4;
        }
        gpu_set_zwriteenable(false);
        shader_set(shd_sp_room);
        shader_set_uniform_f(_room_eye, ex, ey, ez);
        shader_set_uniform_f_array(_room_shadow, _dark);
        matrix_set(matrix_world, matrix_build(ex, ey, ez, 0, 0, 0, 100, 100, 100));
        vertex_submit(demo_ball(), pr_trianglelist, -1);
        shader_reset();
        gpu_set_zwriteenable(true);
        static _color = shader_get_uniform(shd_sp_ball, "u_colour"), _eye = shader_get_uniform(shd_sp_ball, "u_eye");
        shader_set(shd_sp_ball);
        shader_set_uniform_f(_eye, ex, ey, ez);
        for (var _i = 0; _i < array_length(balls); _i++)
        {
            var _b = balls[_i];
            matrix_set(matrix_world, matrix_build(_b.x, _b.y, _b.z, 0, 0, 0, _b.r, _b.r, _b.r));
            shader_set_uniform_f(_color, color_get_red(_b.color) / 255, color_get_green(_b.color) / 255, color_get_blue(_b.color) / 255);
            vertex_submit(demo_ball(), pr_trianglelist, -1);
        }
        shader_reset();
        matrix_set(matrix_world, matrix_build_identity());
        view.draw();
        matrix_set(matrix_view, _old[0]);
        matrix_set(matrix_projection, _old[1]);
        gpu_pop_state();
    };
    static draw = function()
    {
        if (view == undefined)
        {
            demo_text(DEMO_W / 2, 330, global.sp_scan == -2 ? "The scan could not be loaded" : "Loading the scan...", DEMO_TEXT, 32, fa_center);
            return;
        }
        if (film > 0) return;
        if (demo_button(DEMO_W - 190, 8, 178, 50, "Throw a ball")) throw_ball();
        if (demo_button(DEMO_W - 380, 8, 178, 50, "Appear again")) wave = 0;
        if (demo_button(DEMO_W - 510, 8, 118, 50, view.size < 1 ? "Splats" : "Dots")) view.size = view.size < 1 ? 1 : 0.15;
        if (!help) return;
        demo_text(20, DEMO_H - 62, $"{demo_count(view.drawn)} of {demo_count(splat_cloud_get_size(cloud))} splats, {fps} frames a second", c_white, 22);
        demo_text(20, DEMO_H - 34, os_type == os_android || os_type == os_ios ? "Drag to look around" : "Drag to look, W A S D Q E to fly, SPACE throws a ball, O flies by itself, H hides this", #d5dcea, 20);
        demo_text(DEMO_W - 16, DEMO_H - 34, "Scan: 3D SCAN STUDIO iris (CC0)", #d5dcea, 20, fa_right);
    };
    static clean = function()
    {
        if (view == undefined) return;
        view.destroy();
        splat_cloud_destroy(cloud);
    };
}

function DemoTestsPage() constructor
{
    title = "Self-test";
    if (!variable_global_exists("sp_state") || global.sp_state.done) sp_tests_start();
    static step = function(_seconds) {};
    static scene = function() { sp_tests_step(); }; // some parts draw
    static draw = function()
    {
        var _t = global.sp_state, _n = array_length(_t.lines), _first = max(0, _n - 25);
        demo_round(24, 72, 1232, 590, DEMO_PANEL, 18);
        draw_set_font(fnt_sp_mono);
        for (var _i = _first; _i < _n; _i++)
        {
            var _bad = string_pos("FAILED", _t.lines[_i]) > 0, _c = _bad ? DEMO_BAD : (string_char_at(_t.lines[_i], 1) == " " ? DEMO_SOFT : DEMO_TEXT);
            draw_text_transformed_color(44, 80 + (_i - _first) * 23, string_copy(_t.lines[_i], 1, 120), 0.7, 0.7, 0, _c, _c, _c, _c, 1);
        }
        demo_text(DEMO_W / 2, 670, _t.done ? (_t.failed == 0 ? $"All {_t.passed} checks passed" : $"{_t.failed} of {_t.passed + _t.failed} checks failed") : $"{_t.part}... {_t.passed} checks passed so far", _t.failed > 0 ? DEMO_BAD : (_t.done ? DEMO_GOOD : DEMO_SOFT), 28, fa_center);
    };
    static clean = function() {};
}
