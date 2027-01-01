// The scan cut into pieces while the game runs: splat_cloud_copy and splat_cloud_crop_box, and one SplatView for each piece

/// _slices: false = cubes that fly apart, true = slices that turn
function DemoCutPage(_slices, _film = false) : DemoScene(Mood.Studio, _film) constructor
{
    hint = os_type == os_android || os_type == os_ios ? "Drag to look around" : "SPACE: again, S: cubes or slices, drag to look around, H hides this";
    slices = _slices;
    pieces = [];
    round_ = 0;                  // seconds since the ball hit
    iron = -1;

    static begin_ = function()
    {
        iron = shape(new DemoShape().ball(0, 0, 0, 1, 1, 1, #b9c4cf, 0.95, 32).finish());
        cut();
        round_ = film ? (slices ? -0.1 : -0.12) : -1.2;
    };
    static cut = function()
    {
        for (var _i = 0; _i < array_length(pieces); _i++)
        {
            pieces[_i].views.destroy();
            splat_cloud_destroy(pieces[_i].cloud);
        }
        pieces = [];
        var _all = demo_pot(), _n = slices ? 1 : 5, _up = slices ? 11 : 7, _high = 2.12 / _up, _wide = slices ? 2.4 : 0.33;
        for (var _k = 0; _k < _up; _k++)
        {
            var _slab = splat_cloud_copy(_all);
            splat_cloud_crop_box(_slab, -5, -5, _k == 0 ? -1 : _k * _high, 5, 5, _k == _up - 1 ? 5 : (_k + 1) * _high, true);
            for (var _j = 0; _j < _n * _n; _j++)
            {
                var _cx = ((_j mod _n) - (_n - 1) / 2) * _wide, _cy = ((_j div _n) - (_n - 1) / 2) * _wide, _half = _wide / 2;
                var _one = splat_cloud_copy(_slab);
                splat_cloud_crop_box(_one, _cx - _half, _cy - _half, -9, _cx + _half, _cy + _half, 9, true);
                if (splat_cloud_get_size(_one) < 150)
                {
                    splat_cloud_destroy(_one);
                    continue;
                }
                // each piece turns around its own middle
                var _hx = _cx, _hy = _cy, _hz = (_k + 0.5) * _high, _id = array_length(pieces);
                splat_cloud_transform(_one, matrix_build(-_hx, -_hy, -_hz, 0, 0, 0, 1, 1, 1));
                var _out = point_distance(0, 0, _hx, _hy), _a = _out < 0.05 ? demo_dice(_id) * 360 : point_direction(0, 0, _hx, -_hy);
                array_push(pieces, {
                    cloud: _one, views: new DemoCloud(_one), hx: _hx, hy: _hy, hz: _hz, x: _hx, y: _hy, z: _hz, far: 0, level: _k,
                    dx: dcos(_a) * (0.55 + 1.0 * demo_dice(_id + 50)) + 0.75, dy: dsin(_a) * (0.55 + 1.0 * demo_dice(_id + 90)) - 0.15, dz: (_hz - 0.8) * 0.62 + 0.55 * demo_dice(_id + 130),
                    ax: demo_dice(_id + 170) * 2 - 1, ay: demo_dice(_id + 210) * 2 - 1, az: demo_dice(_id + 250) * 2 - 1,
                    wait: _k * 0.20 + demo_dice(_id + 290) * 0.35, m: matrix_build_identity()
                });
            }
            splat_cloud_destroy(_slab);
        }
        splat_cloud_destroy(_all);
    };
    static move = function(_seconds)
    {
        if (!film)
        {
            if (keyboard_check_pressed(vk_space)) round_ = -0.35;
            if (keyboard_check_pressed(ord("S"))) swap();
        }
        round_ += _seconds;
        if (round_ > (slices ? 11 : 9.5)) round_ = slices ? -0.5 : -1;
        var _t = round_;
        for (var _i = array_length(pieces) - 1; _i >= 0; _i--)
        {
            var _p = pieces[_i];
            if (slices)
            {
                // up like a tower, every slice turns its own way, and back with a click
                var _k = _p.level, _open = smooth((_t - 0.2 - _k * 0.05) / 1.1) * (1 - overshoot((_t - 7.6 - _k * 0.10) / 0.55));
                var _turn = smooth((_t - 0.9) / 6.9) * (_k mod 2 == 0 ? 360 : -360) * (1 + _k mod 3);
                var _sway = _open * 0.16 * dsin(_t * 110 + _k * 38);
                _p.x = _sway;
                _p.y = _open * 0.16 * dcos(_t * 110 + _k * 38);
                _p.z = _p.hz + _open * _k * 0.115;
                _p.m = matrix_build(_p.x, _p.y, _p.z, _open * 7 * dsin(_t * 130 + _k * 50), 0, _turn, 1, 1, 1);
                continue;
            }
            if (_t <= 0)
            {
                _p.x = _p.hx;
                _p.y = _p.hy;
                _p.z = _p.hz;
                _p.m = matrix_build(_p.hx, _p.hy, _p.hz, 0, 0, 0, 1, 1, 1);
                continue;
            }
            // out fast, hang in the air, and home again from below to above
            var _away = (1 - exp(-3.4 * _t)) * 1.0 + 0.05 * _t, _home = (_t - 4.1 - _p.wait) / 0.75, _back = smooth(_home), _still = 1 - overshoot(_home);
            var _lift = max(0.14 - _p.hz - _p.dz * _away, 0), _spin = (1 - exp(-1.8 * _t)) * 62 + _t * 11;
            var _curl = _back * (1 - _back) * 2.2;
            _p.x = _p.hx + _p.dx * _away * _still - _p.dy * _curl;
            _p.y = _p.hy + _p.dy * _away * _still + _p.dx * _curl;
            _p.z = _p.hz + (_p.dz * _away + _lift) * _still + _curl * 0.3;
            var _left = 1 - _back;
            _p.m = matrix_build(_p.x, _p.y, _p.z, _p.ax * _spin * _left, _p.ay * _spin * _left, _p.az * _spin * _left, 1, 1, 1);
        }
        var _a = -96 + yaw + (slices ? _t * 6 : _t * 5), _far = slices ? lerp(3.4, 4.35, smooth(_t / 1.5) * (1 - smooth((_t - 7.6) / 1.5))) : 4.5 - 1.0 * smooth((_t - 4) / 4), _open_ = slices ? smooth((_t - 0.2) / 1.4) * (1 - smooth((_t - 7.6) / 1.5)) : 0;
        stage.look(dcos(_a) * _far, dsin(_a) * _far, (slices ? 2.1 + 0.5 * _open_ : 1.5) + rise, 0, 0, slices ? 1.05 + 0.55 * _open_ : 1.15, 44);
        stage.shade_size = 7;
        stage.shade_z = 0.8;
        stage.shade_soft = 2;
        stage.mirror = 0.34;
        stage.touch = [[0, 0, 0.72, 0.75 * (slices ? 1 : 1 - smooth(_t * 5) * (1 - smooth((_t - 4.6) / 1)))]];
    };
    static solids = function(_s)
    {
        // the ball that hits it
        if (slices || round_ > 1.2 || round_ < -1) return;
        _s.body(iron, matrix_build(round_ * 7.5, -round_ * 1.2, 1.05 + round_ * 0.3, 0, 0, 0, 0.17, 0.17, 0.17));
    };
    static clouds = function(_s)
    {
        _s.far_first(pieces);
        for (var _i = 0; _i < array_length(pieces); _i++) _s.cloud(pieces[_i].views, pieces[_i].m);
    };
    static swap = function()
    {
        slices = !slices;
        cut();
        round_ = -0.5;
    };
    static buttons = function()
    {
        if (demo_button(DEMO_W - 190, 8, 178, 50, "Again")) round_ = -0.35;
        if (demo_button(DEMO_W - 380, 8, 178, 50, slices ? "Cubes" : "Slices")) swap();
    };
    static free_more = function()
    {
        for (var _i = 0; _i < array_length(pieces); _i++)
        {
            pieces[_i].views.destroy();
            splat_cloud_destroy(pieces[_i].cloud);
        }
    };
}
