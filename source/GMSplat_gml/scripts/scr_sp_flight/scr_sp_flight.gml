// A small plane among giants: the scan, ten metres high, in a desert made of triangles. Models fly behind the scans and in front of them

function DemoFlightPage(_film = false) : DemoScene(Mood.Desert, _film) constructor
{
    hint = os_type == os_android || os_type == os_ios ? "Drag to look around" : "Arrow keys or the mouse: look around, UP and DOWN: fly faster or slower, H hides this";
    giants = [];
    balloons = [];
    way = 0;                     // how far along its way the plane is, in degrees
    pace = 1;
    views = [];
    plane = undefined;

    /// The plane's way: a loop through the giants
    static spot = function(_a)
    {
        var _r = 24 + 5.5 * dsin(_a * 3 + 40) + 2.5 * dsin(_a * 5);
        return [_r * dcos(_a), _r * dsin(_a), 3.9 + 0.9 * dsin(_a * 4 + 60)];
    };
    static ground = function(_x, _y)
    {
        var _a = dsin(_x * 9 + 25 * dsin(_y * 5)), _b = dsin(_y * 13 - _x * 6 + 60), _ridge = 1 - abs(dsin(_x * 5.2 + _y * 7.9 + 20 * dsin(_x * 4)));
        return 0.45 * _a + 0.35 * _b + 1.5 * _ridge * _ridge - 0.6;
    };
    static begin_ = function()
    {
        // the giants: near the way the full scan (on computers), the others with fewer splats
        var _plant = own(demo_plant()), _few = own(demo_plant(0, true)), _dark = own(splat_cloud_copy(_few));
        splat_cloud_reduce(_dark, less ? 6000 : 22000);
        if (!film) // the films use every splat, the page what a player's computer can draw in time
        {
            splat_cloud_reduce(_few, less ? 15000 : 40000);
            if (!less) splat_cloud_reduce(_plant, 110000);
        }
        for (var _i = 0; _i < (film ? 40 : 30); _i++)
        {
            var _a = _i * 360 / 20 + (_i >= 20 ? 9 : 0), _p = spot(_a), _q = spot(_a + 1), _d = demo_unit([_q[0] - _p[0], _q[1] - _p[1], 0]);
            var _side = (_i mod 2 == 0 ? 1 : -1) * (_i < 20 ? 3.4 + 1.2 * demo_dice(_i) : 8 + 9 * demo_dice(_i + 40)), _size = _i < 20 ? 6.5 + 3.5 * demo_dice(_i + 80) : 7 + 7 * demo_dice(_i + 120);
            var _x = _p[0] - _d[1] * _side, _y = _p[1] + _d[0] * _side, _wide = _size * 0.42;
            // none in the plane's way
            var _free = true;
            for (var _k = 0; _k < 120; _k++)
            {
                var _w = spot(_k * 3);
                if (point_distance(_x, _y, _w[0], _w[1]) < _wide + 0.95) _free = false;
            }
            for (var _k = 0; _k < array_length(giants); _k++) if (point_distance(_x, _y, giants[_k].x, giants[_k].y) < _wide + giants[_k].wide * 0.8) _free = false;
            if (!_free) continue;
            var _z = ground(_x, _y) - 0.05 * _size;
            array_push(giants, { x: _x, y: _y, z: _z, far: 0, wide: _wide, m: matrix_build(_x, _y, _z, 4 * dsin(_i * 77), 4 * dcos(_i * 51), _i * 83, _size, _size, _size * (0.95 + 0.35 * demo_dice(_i + 160))), views: own(new DemoCloud(_i < 20 && !less ? _plant : _few, _dark)) });
        }
        sand = shape(make_sand());
        make_plane();
        var _tones = [[ #e8473c, #fff1dc], [ #2f9fb8, #ffe9c2], [ #f2a33a, #7b3f8c], [ #fff1dc, #d9436b], [ #3e6fc4, #ffd25e]];
        for (var _i = 0; _i < 9; _i++)
        {
            var _a = _i * 40 + 12, _r = _i mod 3 == 0 ? 10 : 33 + 7 * demo_dice(_i + 5);
            array_push(balloons, { x: _r * dcos(_a), y: _r * dsin(_a), z: 6.5 + 7 * demo_dice(_i + 9), size: 1.5 + 0.7 * demo_dice(_i + 19), model: shape(make_balloon(_tones[_i mod 5])), phase: _i * 77 });
        }
        stage.sun = demo_unit([-0.80, 0.42, 0.36]);
        stage.sun_tone = [1.25, 0.86, 0.52];
        stage.mirror = 0;
        stage.floor_ = false;
        stage.haze = 0.0085;
        stage.shade_pixels = less ? 2048 : 4096;
        stage.shade_soft = 0.8;
        stage.glow = 0.55;
        stage.glow_from = 0.72;
        stage.gain = 1.08;
        way = 20;
    };
    static make_sand = function()
    {
        var _n = 150, _step = 1.1, _high = [], _s = new DemoShape(), _half = _n * _step / 2;
        for (var _i = 0; _i <= _n; _i++)
        {
            var _line = [];
            for (var _j = 0; _j <= _n; _j++) array_push(_line, ground(_i * _step - _half, _j * _step - _half));
            array_push(_high, _line);
        }
        static _corners = [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]];
        for (var _i = 0; _i < _n; _i++) for (var _j = 0; _j < _n; _j++) for (var _k = 0; _k < 6; _k++)
        {
            var _a = _i + _corners[_k][0], _b = _j + _corners[_k][1];
            var _dx = _high[min(_a + 1, _n)][_b] - _high[max(_a - 1, 0)][_b], _dy = _high[_a][min(_b + 1, _n)] - _high[_a][max(_b - 1, 0)];
            _s.corner([_a * _step - _half, _b * _step - _half, _high[_a][_b]], demo_unit([-_dx, -_dy, 2 * _step]), #e0a268, 0);
        }
        return _s.finish();
    };
    static make_balloon = function(_tones)
    {
        var _s = new DemoShape(), _line = [], _stripes = [];
        for (var _i = 0; _i <= 20; _i++)
        {
            var _t = _i / 20;
            array_push(_line, [max(0.16 * (1 - _t) + 1.02 * power(dsin(180 * power(_t, 1.25) * 0.5 + 90 * _t * 0.0), 1) * sqrt(max(1 - power(_t, 5), 0)), 0.0001), _t * 2.25]);
        }
        for (var _i = 0; _i < 16; _i++) array_push(_stripes, _tones[_i mod 2]);
        _s.spin(_line, _stripes, 0.18, matrix_build_identity(), 48);
        _s.block(-0.16, -0.16, -0.85, 0.16, 0.16, -0.58, #7a4a2a, 0.05);
        _s.block(-0.18, -0.18, -0.60, 0.18, 0.18, -0.55, #a8713f, 0.05);
        for (var _i = 0; _i < 4; _i++)
        {
            var _x = (_i mod 2 == 0 ? -1 : 1) * 0.15, _y = (_i div 2 == 0 ? -1 : 1) * 0.15;
            _s.block(_x - 0.01, _y - 0.01, -0.57, _x + 0.01, _y + 0.01, 0.08, #3a2a20, 0.05);
        }
        return _s.finish();
    };
    /// A small biplane: y is ahead, z up
    static make_plane = function()
    {
        var _red = #e23b2e, _cream = #fff0d8, _dark = #2b2a30, _s = new DemoShape(), _lie = matrix_build(0, 0, 0, -90, 0, 0, 1, 1, 1);
        _s.spin([[0.001, -1.05], [0.05, -1.0], [0.10, -0.6], [0.17, -0.1], [0.20, 0.3], [0.19, 0.55], [0.16, 0.66], [0.001, 0.70]], _red, 0.55, _lie, 28);
        _s.spin([[0.195, 0.36], [0.205, 0.40], [0.205, 0.52], [0.195, 0.56]], _cream, 0.5, _lie, 28);
        for (var _i = 0; _i < 2; _i++)
        {
            var _z = _i == 0 ? -0.10 : 0.34, _w = _i == 0 ? 1.05 : 1.2;
            _s.ball(0, 0.22, _z, _w, 0.21, 0.022, _cream, 0.35, 32);
            _s.ball(-_w * 0.74, 0.22, _z, _w * 0.262, 0.16, 0.026, _red, 0.35, 24);
            _s.ball(_w * 0.74, 0.22, _z, _w * 0.262, 0.16, 0.026, _red, 0.35, 24);
        }
        for (var _i = -1; _i <= 1; _i += 2)
        {
            _s.block(_i * 0.66 - 0.012, 0.10, -0.10, _i * 0.66 + 0.012, 0.13, 0.34, _dark, 0.3);
            _s.block(_i * 0.66 - 0.012, 0.31, -0.10, _i * 0.66 + 0.012, 0.34, 0.34, _dark, 0.3);
            _s.block(_i * 0.13 - 0.01, 0.20, 0.10, _i * 0.13 + 0.01, 0.23, 0.34, _dark, 0.3);
            _s.spin([[0.001, -0.03], [0.09, -0.025], [0.1, 0], [0.09, 0.025], [0.001, 0.03]], _dark, 0.2, matrix_build(_i * 0.20, 0.36, -0.34, 0, 90, 0, 1, 1, 1), 20);
            _s.block(_i * 0.17 - 0.012, 0.33, -0.34, _i * 0.17 + 0.012, 0.38, -0.12, _dark, 0.3);
        }
        _s.ball(0, -0.92, 0.06, 0.42, 0.13, 0.016, _cream, 0.35);
        _s.ball(0, -0.94, 0.20, 0.016, 0.14, 0.20, _red, 0.35);
        // the pilot
        _s.ball(0, -0.02, 0.20, 0.085, 0.085, 0.095, #7a4a2a, 0.3);
        _s.ball(0, 0.045, 0.215, 0.07, 0.04, 0.03, #9fe3ff, 0.9);
        _s.ball(0.03, -0.20, 0.17, 0.035, 0.17, 0.025, #ffd25e, 0.05);
        _s.ball(0, 0.72, 0, 0.05, 0.07, 0.05, _cream, 0.6);
        plane = shape(_s.finish());
        var _p = new DemoShape();
        _p.ball(0, 0, 0, 0.44, 0.012, 0.035, #4a3020, 0.4);
        blades = shape(_p.finish());
    };
    static move = function(_seconds)
    {
        if (!film) pace = clamp(pace + (keyboard_check(vk_up) - keyboard_check(vk_down)) * _seconds, 0.3, 2.5);
        // the same speed everywhere on the way: about 7.5 of these metres a second
        var _a = spot(way), _b = spot(way + 0.5), _long = point_distance_3d(_a[0], _a[1], _a[2], _b[0], _b[1], _b[2]);
        way += 0.5 * 7.5 * pace * _seconds / max(_long, 0.01);
        var _p = spot(way), _q = spot(way + 2), _o = spot(way - 2);
        _p[2] += max(ground(_p[0], _p[1]), 0) * 0.6;
        _q[2] += max(ground(_q[0], _q[1]), 0) * 0.6;
        var _d = demo_unit([_q[0] - _p[0], _q[1] - _p[1], _q[2] - _p[2]]), _e = demo_unit([_p[0] - _o[0], _p[1] - _o[1], 0]);
        var _turn = _e[0] * _d[1] - _e[1] * _d[0], _bank = clamp(-_turn * 620, -52, 52) + 5 * dsin(time * 90); // leans into the turn
        var _r = demo_unit(demo_cross(_d, [0, 0, 1])), _u = demo_cross(_r, _d), _c = dcos(_bank), _s = dsin(_bank);
        var _r2 = [_r[0] * _c - _u[0] * _s, _r[1] * _c - _u[1] * _s, _r[2] * _c - _u[2] * _s], _u2 = [_u[0] * _c + _r[0] * _s, _u[1] * _c + _r[1] * _s, _u[2] * _c + _r[2] * _s];
        at = demo_matrix(_p[0], _p[1], _p[2], _r2, _d, _u2, 0.62);
        // the camera follows, a little late and above
        var _h = way - 7.2 - yaw * 0.0, _k = spot(_h), _look = spot(way + 5);
        _k[2] += max(ground(_k[0], _k[1]), 0) * 0.6 + 0.75;
        var _cx = _k[0] - _p[0], _cy = _k[1] - _p[1], _turned = yaw + (film ? 20 * dsin(time * 26 - 20) : 0);
        var _ex = _p[0] + _cx * dcos(_turned) - _cy * dsin(_turned), _ey = _p[1] + _cx * dsin(_turned) + _cy * dcos(_turned), _mix = 0.35 * max(0, dcos(_turned));
        stage.look(_ex, _ey, max(_k[2] + rise * 2, ground(_ex, _ey) + 0.5), lerp(_p[0], _look[0], _mix), lerp(_p[1], _look[1], _mix), lerp(_p[2], _look[2], _mix) + 0.35, 58, _bank * 0.16);
        stage.shade_x = _p[0] + _d[0] * 14;
        stage.shade_y = _p[1] + _d[1] * 14;
        stage.shade_z = 2;
        stage.shade_size = 62;
    };
    static solids = function(_s)
    {
        _s.body(sand, matrix_build_identity(), c_white, 0, true);
        _s.body(plane, at);
        _s.body(blades, matrix_multiply(matrix_build(0, 0.74, 0, 0, time * 1900, 0, 1, 1, 1), at));
        _s.body(blades, matrix_multiply(matrix_build(0, 0.74, 0, 0, time * 1900 + 90, 0, 1, 1, 1), at));
        for (var _i = 0; _i < array_length(balloons); _i++)
        {
            var _b = balloons[_i];
            _s.body(_b.model, matrix_build(_b.x, _b.y, _b.z + 0.5 * dsin(time * 30 + _b.phase), 2 * dsin(time * 40 + _b.phase), 0, time * 6 + _b.phase, _b.size, _b.size, _b.size));
        }
    };
    static clouds = function(_s)
    {
        _s.far_first(giants);
        var _d = demo_unit([_s.tx - _s.ex, _s.ty - _s.ey, 0]);
        for (var _i = 0; _i < array_length(giants); _i++)
        {
            // each scan that is drawn is sorted again: leave out what the camera or the shadow can't see
            var _o = giants[_i], _x = _o.x - _s.ex, _y = _o.y - _s.ey, _ahead = _x * _d[0] + _y * _d[1], _side = abs(_x * _d[1] - _y * _d[0]);
            if (!film && _s.pass == Pass.Main && (_ahead < -_o.wide || _side > _ahead * 1.1 + _o.wide * 2.5)) continue;
            if (!film && _s.pass == Pass.Shadow && point_distance(_o.x, _o.y, _s.shade_x, _s.shade_y) > _s.shade_size * 0.62) continue;
            _s.cloud(_o.views, _o.m, #ffe6c8);
        }
    };
}
