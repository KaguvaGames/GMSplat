// Fur: splats that were never photographed. Every hair is three long thin splats, written into a buffer and given to splat_load_buffer

/// Writes splats in the .splat format, 32 bytes each
function DemoHair() constructor
{
    buffer = buffer_create(1024 * 1024, buffer_grow, 1);
    count = 0;
    /// A splat at a place, long along d (a unit vector)
    static put = function(_x, _y, _z, _dx, _dy, _dz, _long, _thick, _r, _g, _b, _a)
    {
        // the file's axes: x, down, away. The turn brings x to d
        var _w = 1 + _dx, _qy = -_dy, _qz = -_dz, _l = sqrt(_w * _w + _qy * _qy + _qz * _qz);
        if (_l < 0.001)
        {
            _w = 0;
            _qy = 1;
            _qz = 0;
            _l = 1;
        }
        buffer_write(buffer, buffer_f32, _x);
        buffer_write(buffer, buffer_f32, -_z);
        buffer_write(buffer, buffer_f32, _y);
        buffer_write(buffer, buffer_f32, _long);
        buffer_write(buffer, buffer_f32, _thick);
        buffer_write(buffer, buffer_f32, _thick);
        buffer_write(buffer, buffer_u8, clamp(_r, 0, 255));
        buffer_write(buffer, buffer_u8, clamp(_g, 0, 255));
        buffer_write(buffer, buffer_u8, clamp(_b, 0, 255));
        buffer_write(buffer, buffer_u8, clamp(_a, 0, 255));
        buffer_write(buffer, buffer_u8, min(255, round(_w / _l * 128 + 128)));
        buffer_write(buffer, buffer_u8, 128);
        buffer_write(buffer, buffer_u8, clamp(round(_qy / _l * 128 + 128), 0, 255));
        buffer_write(buffer, buffer_u8, clamp(round(_qz / _l * 128 + 128), 0, 255));
        count++;
    };
    /// Fur on an ellipsoid around 0, 0, 0. _bald: directions without hair, each [x, y, z, size]
    static coat = function(_rx, _ry, _rz, _hairs, _long, _bald, _sun)
    {
        for (var _i = 0; _i < _hairs; _i++)
        {
            // evenly around a ball
            var _nz = 1 - 2 * (_i + 0.5) / _hairs, _a = _i * 137.50776 + random(3), _flat = sqrt(max(0, 1 - _nz * _nz)), _nx = _flat * dcos(_a), _ny = _flat * dsin(_a);
            var _free = true;
            for (var _k = 0; _k < array_length(_bald); _k++)
            {
                var _o = _bald[_k];
                if (point_distance_3d(_nx, _ny, _nz, _o[0], _o[1], _o[2]) < _o[3]) _free = false;
            }
            var _x = _nx * _rx, _y = _ny * _ry, _z = _nz * _rz;
            var _ux = _nx / _rx, _uy = _ny / _ry, _uz = _nz / _rz, _l = point_distance_3d(0, 0, 0, _ux, _uy, _uz);
            _ux /= _l;
            _uy /= _l;
            _uz /= _l;
            // light from the sun, soft, and darker below
            var _lit = 0.42 + 0.72 * power(max(0, (_ux * _sun[0] + _uy * _sun[1] + _uz * _sun[2]) * 0.5 + 0.5), 1.5);
            _lit *= 0.80 + 0.20 * smooth(_uz + 1);
            if (_i mod 5 == 0) put(_x * 0.985, _y * 0.985, _z * 0.985, _nx, _ny, _nz, 0.014, 0.022, 58 * _lit, 24 * _lit, 92 * _lit, 250);
            if (!_free) continue;
            // tufts: hairs near each other lean the same way
            var _t1 = dsin(_nx * 620 + 110 * dsin(_nz * 410)), _t2 = dsin(_ny * 560 + 130 * dsin(_nx * 380 + 60)), _own = random_range(0.72, 1.22);
            var _dx = _ux * 0.80 + 0.34 * _t1 + random_range(-0.20, 0.20), _dy = _uy * 0.80 + 0.34 * _t2 + random_range(-0.20, 0.20), _dz = _uz * 0.80 - 0.42 + random_range(-0.20, 0.20);
            var _tone = random_range(0.84, 1.14), _belly = smooth((-_ny - 0.55) * 2.6) * smooth((0.30 - _nz) * 2.5), _thick = 0.0034;
            for (var _s = 0; _s < 3; _s++)
            {
                _l = point_distance_3d(0, 0, 0, _dx, _dy, _dz);
                _dx /= _l;
                _dy /= _l;
                _dz /= _l;
                var _part = _long * _own / 3, _m = (_s + 0.5) / 3, _li = _lit * _tone * (0.62 + 0.50 * _m);
                var _r = lerp(lerp(92, 176, _m), lerp(214, 255, _m), _belly), _g = lerp(lerp(44, 116, _m), lerp(150, 224, _m), _belly), _b = lerp(lerp(168, 244, _m), lerp(190, 232, _m), _belly);
                put(_x + _dx * _part * 0.5, _y + _dy * _part * 0.5, _z + _dz * _part * 0.5, _dx, _dy, _dz, _part * 0.42, _thick, _r * _li, _g * _li, _b * _li, 246 - _s * 34);
                _x += _dx * _part;
                _y += _dy * _part;
                _z += _dz * _part;
                _dz -= 0.26; // hair hangs
                _thick *= 0.78;
            }
        }
    };
    static finish = function()
    {
        var _c = splat_load_buffer(buffer, 0, count * 32, SplatFormat.Splat);
        buffer_delete(buffer);
        return _c;
    };
}

/// matrix_build, with every angle the other way round: counter-clockwise as seen from the end of its axis
function demo_turned(_x, _y, _z, _rx, _ry, _rz, _sx, _sy, _sz) { return matrix_build(_x, _y, _z, -_rx, -_ry, -_rz, _sx, _sy, _sz); }

function DemoFurPage(_film = false) : DemoScene(Mood.Morning, _film) constructor
{
    hint = os_type == os_android || os_type == os_ios ? "Drag to look around" : "SPACE: tickle it, drag to look around, H hides this";
    tickle = -9;
    px = -0.62; py = -0.10;
    limbs = [];
    hairs = 0;

    static begin_ = function()
    {
        var _old = random_get_seed(), _few = less, _sun = demo_unit([-0.42, -0.62, 0.72]);
        random_set_seed(7);
        pot_cloud = own(demo_pot(_few ? 60000 : (film ? 0 : 250000)));
        pot = own(new DemoCloud(pot_cloud, own(demo_pot(30000, true))));
        var _h = new DemoHair();
        _h.coat(0.44, 0.40, 0.47, _few ? 30000 : (film ? 120000 : 75000), 0.145, [[-0.36, -0.86, 0.36, 0.30], [0.36, -0.86, 0.36, 0.30], [0, -0.985, -0.03, 0.17]], _sun);
        var _body = own(_h.finish());
        hairs = splat_cloud_get_size(_body);
        body = own(new DemoCloud(_body, _few ? _body : own(demo_fewer(_body, 30000))));
        _h = new DemoHair();
        _h.coat(0.105, 0.105, 0.20, _few ? 5000 : (film ? 15000 : 10000), 0.085, [], _sun);
        var _limb = own(_h.finish());
        // arms, feet, ears: where they are on the body
        for (var _i = 0; _i < 6; _i++) array_push(limbs, { x: 0, y: 0, z: 0, far: 0, m: matrix_build_identity(), views: own(new DemoCloud(_limb)) });
        var _s = new DemoShape();
        eye = shape(_s.ball(0, 0, 0, 1, 1, 1, #fffdf6, 0.8, 32).finish());
        _s = new DemoShape();
        _s.ball(0, 0, 0, 1, 0.5, 1, #2c9c8f, 0.75, 32);
        _s.ball(0, -0.20, 0, 0.62, 0.40, 0.62, #07070c, 0.95, 32);
        iris = shape(_s.finish());
        _s = new DemoShape();
        _s.ball(0, 0, 0, 1, 1, 1, #ffffff, 0, 16);
        spark = shape(_s.finish());
        _s = new DemoShape();
        mouth = shape(_s.ball(0, 0, 0, 1, 1, 1, #4a1230, 0.5).finish());
        _s = new DemoShape();
        tooth = shape(_s.ball(0, 0, 0, 1, 1, 1, #fffaf0, 0.6).finish());
        random_set_seed(_old);
        stage.sun = _sun;
        stage.sun_tone = [0.86, 0.78, 0.66];
        stage.mirror = 0.10;
        stage.shade_size = 5.5;
        stage.shade_z = 0.6;
        stage.shade_soft = 1.6;
        stage.glow = 0.25;
        stage.glow_from = 0.8;
        stage.gain = 1.12;
    };
    static move = function(_seconds)
    {
        if (!film && keyboard_check_pressed(vk_space)) tickle = time;
        var _t = film ? time : 2 + 0.5 * dsin(time * 40), _hop = 0, _squash = 1, _x = -0.60, _face = 30, _lean = 0, _puff = 0, _arm = 0, _reach = 0, _open = 1, _gx = 0.3, _gz = 0, _wide = 0;
        if (film)
        {
            // in with two hops, a look, a careful finger, ouch, and friends
            _x = demo_keys(_t, [[0, -2.25], [0.55, -1.45], [0.65, -1.45], [1.2, -0.66], [4.1, -0.62], [4.55, -0.98], [6.6, -0.98], [7.5, -0.70]]);
            var _h1 = clamp(_t / 0.55, 0, 1), _h2 = clamp((_t - 0.65) / 0.55, 0, 1), _h3 = clamp((_t - 4.02) / 0.62, 0, 1);
            _hop = 4 * _h1 * (1 - _h1) * 0.34 + 4 * _h2 * (1 - _h2) * 0.34 + 4 * _h3 * (1 - _h3) * 0.62;
            _squash = 1 + 0.10 * clamp(_hop * 5, 0, 1) - 0.22 * (exp(-sqr((_t - 0.60) / 0.07)) + exp(-sqr((_t - 1.27) / 0.08)) + exp(-sqr((_t - 4.72) / 0.09))) - 0.10 * exp(-sqr((_t - 3.95) / 0.07)) + 0.05 * exp(-sqr((_t - 1.5) / 0.1));
            _face = demo_keys(_t, [[0, 62], [1.3, 60], [1.8, 8], [2.2, 8], [2.6, 62], [4.1, 60], [4.3, 30], [5.0, 20], [5.6, 20], [6.2, 52], [7.6, 56], [8.3, 40]]);
            _lean = demo_keys(_t, [[2.5, 0], [3.5, 15], [3.95, 17], [4.1, -12], [4.7, 0], [6.7, 0], [7.6, 12], [8.4, 9]]);
            _reach = demo_keys(_t, [[2.7, 0], [3.6, 1], [3.98, 1.08], [4.08, 0]]);
            _wide = demo_keys(_t, [[4.0, 0], [4.15, 1], [4.8, 0.3], [5.5, 0], [6.8, 0], [7.6, 0.9]]);
            _puff = demo_keys(_t, [[4.0, 0], [4.12, 1], [5.0, 0.9], [6.3, 0]]);
            _open = demo_keys(_t, [[2.0, 1], [2.08, 0.1], [2.16, 1], [3.98, 1], [4.06, 1.28], [5.0, 1.2], [5.5, 1], [7.7, 1], [7.78, 0.1], [7.86, 0.86], [9.4, 0.86]]);
            _gx = demo_keys(_t, [[1.2, 0.4], [1.8, 0], [2.3, 0], [2.6, 0.5], [6, 0.3], [8, 0.3], [8.8, 0]]);
            if (_t > 4.75 && _t < 5.7) _face += 9 * dsin(_t * 2300) * (1 - smooth((_t - 4.75) / 0.95)); // shakes itself
        }
        else
        {
            var _k = time - tickle;
            _face = 14 + 30 * dsin(time * 35);
            _gx = clamp((device_mouse_x_to_gui(0) / DEMO_W - 0.35) * 1.6, -0.8, 0.8);
            _gz = clamp((0.45 - device_mouse_y_to_gui(0) / DEMO_H) * 1.4, -0.6, 0.6);
            _open = frac(time / 3.1) < 0.045 ? 0.1 : 1;
            if (_k < 2)
            {
                var _j = clamp(_k / 0.6, 0, 1);
                _hop = 4 * _j * (1 - _j) * 0.5;
                _squash = 1 + 0.1 * clamp(_hop * 5, 0, 1) - 0.22 * exp(-sqr((_k - 0.68) / 0.08));
                _puff = demo_keys(_k, [[0, 0], [0.1, 1], [1, 0.8], [2, 0]]);
                _wide = demo_keys(_k, [[0, 0], [0.12, 1], [0.8, 0]]);
                _open = 1.25;
            }
        }
        var _breath = 1 + 0.012 * dsin(time * 170), _side = (1 + 0.10 * _puff) / sqrt(_squash);
        puff = _puff;
        // the body leans from its feet
        frame = matrix_multiply(demo_turned(0, 0, 0, _lean, 0, 0, _side, _side, _squash * (1 + 0.06 * _puff) * _breath), demo_turned(_x, py, _hop, 0, 0, _face, 1, 1, 1));
        body_m = matrix_multiply(demo_turned(0, 0, 0.60, 0, 0, 0, 1, 1, 1), frame);
        var _walk = clamp(_hop * 6, 0, 1), _idle = 8 * dsin(time * 130);
        var _poses = [
            demo_turned(-0.43, -0.10, 0.52, -20 - 70 * _wide, 18 + 72 * _wide + _idle * 0.3, 0, 1, 1, 1),
            demo_turned(0.43, -0.10 - 0.16 * _reach, 0.52 + 0.30 * _reach, -20 + 128 * _reach - 70 * _wide, -18 - 72 * _wide + 30 * _reach - _idle * 0.3, 0, 1, 1, 1 + 0.45 * _reach),
            demo_turned(-0.20, -0.10, 0.13 - 0.05 * _walk, 68 - 50 * _walk, 0, 0, 1.15, 1.15, 0.95),
            demo_turned(0.20, -0.10, 0.13 - 0.05 * _walk, 68 - 50 * _walk, 0, 0, 1.15, 1.15, 0.95),
            demo_turned(-0.24, 0.02, 1.12, 8 - 20 * _walk, -22 - 12 * _walk + _idle * 0.5 - 20 * _puff, 0, 0.9, 0.7, 1.15),
            demo_turned(0.24, 0.02, 1.12, 8 - 20 * _walk, 22 + 12 * _walk - _idle * 0.5 + 20 * _puff, 0, 0.9, 0.7, 1.15)
        ];
        for (var _i = 0; _i < 6; _i++)
        {
            var _l = limbs[_i];
            _l.m = matrix_multiply(_poses[_i], frame);
            _l.x = _l.m[12];
            _l.y = _l.m[13];
            _l.z = _l.m[14];
        }
        open = _open;
        gaze_x = _gx;
        gaze_z = _gz;
        shout = clamp(_wide * (_puff > 0.2 ? 1 : 0.15), 0, 1);
        var _a = -90 + yaw + (film ? lerp(-9, 9, smooth(time / 10)) : 0), _far = (film ? demo_keys(_t, [[0, 3.9], [2.4, 3.5], [3.9, 2.75], [4.3, 3.35], [6.5, 3.3], [9, 2.6]]) : 3.3);
        stage.look(dcos(_a) * _far, dsin(_a) * _far, 1.25 + rise, film ? demo_keys(_t, [[0, -0.3], [1.5, 0.02], [9, 0.0]]) : 0, 0, film ? demo_keys(_t, [[0, 0.80], [4.1, 0.84], [9, 0.80]]) : 0.80, 42);
        stage.touch = [[0.74, 0.12, 0.64, 0.62], [_x, py, 0.42, 0.62 * (1 - clamp(_hop * 2.4, 0, 0.9))]];
    };
    static solids = function(_s)
    {
        if (_s.pass == Pass.Shadow) return;
        for (var _k = -1; _k <= 1; _k += 2)
        {
            var _e = matrix_multiply(demo_turned(_k * 0.155, -0.355, 0.775, 0, 0, _k * 9, 0.128, 0.115, 0.142 * open), frame);
            _s.body(eye, _e);
            _s.body(iris, matrix_multiply(demo_turned(gaze_x * 0.34 - _k * 0.06, -0.80, gaze_z * 0.34, 0, 0, gaze_x * 24, 0.50, 0.46, 0.50), _e));
            _s.body(spark, matrix_multiply(demo_turned(gaze_x * 0.34 + 0.10, -1.14, gaze_z * 0.34 + 0.26, 0, 0, 0, 0.11, 0.06, 0.11), _e), c_white, 1);
        }
        _s.body(mouth, matrix_multiply(demo_turned(0, -0.405, 0.575, 12, 0, 0, 0.052 + 0.03 * shout, 0.035, 0.016 + 0.062 * shout), frame));
        _s.body(tooth, matrix_multiply(demo_turned(0.022, -0.432, 0.588 + 0.045 * shout, 0, 0, 0, 0.013, 0.012, 0.016), frame));
    };
    static clouds = function(_s)
    {
        // what stands farther away first: the cactus, the creature's parts, or the other way round
        var _pot_far = point_distance(0.74, 0.12, _s.ex, _s.ey), _own_far = point_distance(frame[12], frame[13], _s.ex, _s.ey), _hair = 1 + 0.30 * puff;
        if (_pot_far >= _own_far) _s.cloud(pot, matrix_build(0.74, 0.12, 0, 0, 0, 25, 0.86, 0.86, 0.86), #fff6ea);
        _s.far_first(limbs);
        var _done = false, _far = point_distance_3d(body_m[12], body_m[13], body_m[14], _s.ex, _s.ey, _s.ez);
        for (var _i = 0; _i < 6; _i++)
        {
            if (!_done && limbs[_i].far < _far)
            {
                _s.cloud(body, body_m, c_white, 1, _hair);
                _done = true;
            }
            _s.cloud(limbs[_i].views, limbs[_i].m, c_white, 1, _hair);
        }
        if (!_done) _s.cloud(body, body_m, c_white, 1, _hair);
        if (_pot_far < _own_far) _s.cloud(pot, matrix_build(0.74, 0.12, 0, 0, 0, 25, 0.86, 0.86, 0.86), #fff6ea);
    };
    static buttons = function()
    {
        if (demo_button(DEMO_W - 190, 8, 178, 50, "Tickle")) tickle = time;
        if (help) demo_text(20, DEMO_H - 62, $"The fur: {demo_count(hairs)} splats, made in code while the page opened", c_white, 20);
    };
}
function demo_fewer(_cloud, _count)
{
    var _c = splat_cloud_copy(_cloud);
    splat_cloud_reduce(_c, _count);
    return _c;
}
