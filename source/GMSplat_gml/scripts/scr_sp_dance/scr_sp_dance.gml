// One scan, many dancers (94 in the film and on fast computers, 26 on phones, in browsers and on Intel graphics): each is a SplatView with its own world matrix, which also stretches and squashes it. The eyes are triangles

function DemoDancePage(_film = false) : DemoScene(Mood.Party, _film) constructor
{
    hint = os_type == os_android || os_type == os_ios ? "Drag to look around" : "SPACE: everybody jumps, drag to look around, H hides this";
    dancers = [];
    jump = -9;
    eye = -1;
    pupil = -1;

    static begin_ = function()
    {
        var _full = own(demo_pot()), _mid = own(demo_pot(0, true)), _few = own(splat_cloud_copy(_mid)), _dark = own(splat_cloud_copy(_mid));
        splat_cloud_reduce(_few, 70000);
        splat_cloud_reduce(_dark, 4000);
        if (!film && !less) // the films use more splats than the page
        {
            splat_cloud_reduce(_full, 150000);
            splat_cloud_reduce(_mid, 30000);
            splat_cloud_reduce(_few, 15000);
        }
        if (less)
        {
            splat_cloud_reduce(_full, 50000);
            splat_cloud_reduce(_mid, 20000);
            splat_cloud_reduce(_few, 12000);
            splat_cloud_reduce(_dark, 2000);
        }
        eye = shape(new DemoShape().ball(0, 0, 0, 1, 1, 1, #fbfaf4, 0.75).finish());
        pupil = shape(new DemoShape().ball(0, 0, 0, 1, 1, 1, #0a0a10, 0.95).finish());
        lid = shape(new DemoShape().ball(0, 0, 0, 1, 1, 1, #6d8a3c, 0.1).finish());
        var _rows = less ? 3 : 11;
        for (var _j = 0; _j < _rows; _j++) for (var _i = 0; _i < 9; _i++)
        {
            var _x = (_i - 4) * 2.0 + (_j mod 2 == 0 ? 0 : 1.0), _y = _j * 1.85, _id = array_length(dancers);
            if (_j mod 2 == 1 && _i == 8) continue;
            var _hero = _j == 0 && _i == 4;
            array_push(dancers, { x: _x, y: _y, z: 0, far: 0, row: _j, side: _i - 4, size: _hero ? 1.12 : 0.86 + 0.24 * demo_dice(_id + 3), face: 0, tall: 1, tilt: 0, turn: demo_dice(_id + 33) * 14 - 7, wink: demo_dice(_id + 63) * 4, m: matrix_build_identity(),
                views: own(new DemoCloud(_hero ? _full : (_j < 4 ? _mid : _few), _dark)) });
        }
        // where the front of the plant is, for the eyes
        var _h = splat_cloud_raycast(_mid, 0, -3, 1.60, 0, 1, 0, 6, 0.5);
        front = min(-0.34, _h == undefined ? -0.36 : _h.y);
        stage.sun = demo_unit([0.35, -0.55, 0.9]);
        stage.sun_tone = [0.95, 0.80, 0.90];
        stage.mirror = film ? 0.22 : 0; // each view sorts and sends its splats again, so the page has one view of each dancer, the film three
        stage.shade_x = 0;
        stage.shade_y = 8;
        stage.shade_size = 30;
        stage.shade_pixels = 2048;
        stage.shade_soft = 1.2;
        stage.glow = 0.8;
        stage.glow_from = 0.42;
        stage.gain = 1.12;
    };
    static move = function(_seconds)
    {
        if (!film && keyboard_check_pressed(vk_space)) jump = time;
        var _beat = time * 2.1, _n = floor(_beat), _in = _beat - _n; // 126 beats a minute
        stage.beat = [_n, _in, 1, 0];
        for (var _i = 0; _i < array_length(dancers); _i++)
        {
            var _d = dancers[_i], _late = _d.row * 0.05 + abs(_d.side) * 0.03, _b = _beat - _late + 8, _f = frac(_b), _k = floor(_b);
            // up in the beat, flat as it lands
            var _hop = 4 * _f * (1 - _f), _land = exp(-9 * _f) + 0.6 * exp(-14 * (1 - _f));
            _d.z = _hop * 0.30;
            _d.tall = 1 - 0.20 * _land + 0.10 * _hop;
            _d.tilt = 11 * dsin(_b * 180);
            // every eight beats a turn, one row after the other
            var _eight = frac(_b / 8) * 8, _spin = smooth((_eight - 6) / 1.6) * 360;
            _d.face = _spin + _d.turn;
            var _wave = (film ? time - 6.3 : time - jump) - _d.row * 0.11;
            if (_wave > 0 && _wave < 0.9)
            {
                _d.z += 4 * (_wave / 0.9) * (1 - _wave / 0.9) * 1.5;
                _d.tall += 0.12;
            }
            var _wide = _d.size / sqrt(_d.tall);
            _d.m = matrix_build(_d.x, _d.y, _d.z, 0, _d.tilt, _d.face, _wide, _wide, _d.size * _d.tall);
        }
        // close to the first one, then back and up: all of them
        var _t = film ? smooth((time - 1.0) / 5.2) : 1, _a = -90 + yaw + (film ? lerp(16, -10, _t) + time * 0.8 : 6 * dsin(time * 12)), _far = lerp(2.5, 9.6, _t), _cz = lerp(1.75, 5.2, _t) + rise * 3;
        stage.look(dcos(_a) * _far, lerp(0, 4.5, _t) + dsin(_a) * _far * lerp(1, 1.12, _t), _cz, 0, lerp(0, 5.2, _t), lerp(1.45, 0.9, _t), 46);
        stage.blur = lerp(0.0, 0.55, _t);
        stage.sharp = 0.52;
        var _touch = [];
        for (var _i = 0; _i < min(16, array_length(dancers)); _i++) array_push(_touch, [dancers[_i].x, dancers[_i].y, 0.66, 0.7 * (1 - min(dancers[_i].z * 1.6, 1))]);
        stage.touch = _touch;
    };
    static solids = function(_s)
    {
        if (_s.pass == Pass.Shadow) return;
        for (var _i = 0; _i < array_length(dancers); _i++)
        {
            var _d = dancers[_i], _shut = frac((time + _d.wink) / 2.7) < 0.05 ? 0.12 : 1;
            for (var _k = -1; _k <= 1; _k += 2)
            {
                // ahead is -y
                _s.body(eye, matrix_multiply(matrix_build(_k * 0.135, front + 0.010, 1.60, 0, 0, _k * 14, 0.115, 0.095, 0.125 * _shut), _d.m), c_white, 0.28);
                _s.body(pupil, matrix_multiply(matrix_build(_k * 0.118 , front - 0.073, 1.605, 0, 0, _k * 10, 0.055, 0.026, 0.068 * _shut), _d.m));
            }
        }
    };
    static clouds = function(_s)
    {
        if (_s.pass == Pass.Shadow && !film) return; // the dark spots on the floor are enough
        _s.far_first(dancers);
        for (var _i = 0; _i < array_length(dancers); _i++) _s.cloud(dancers[_i].views, dancers[_i].m);
    };
    static buttons = function()
    {
        if (demo_button(DEMO_W - 190, 8, 178, 50, "Jump!")) jump = time;
    };
}
