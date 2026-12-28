// GMSplat: loading, saving, and SplatView, which draws a cloud. Every function: docs/GUIDE.md

/// @desc Loads a scan now. Returns the cloud, or a negative SplatError
/// @param {String} _path .ply, compressed .ply, .splat or .spz. In a browser an included file, after it was loaded: use splat_load_async there
/// @returns {Real}
function splat_load(_path, _format = SplatFormat.Auto)
{
    if (!file_exists(_path)) return SplatError.InvalidData;
    var _b = buffer_load(_path);
    if (_b < 0) return SplatError.InvalidData;
    var _cloud = splat_load_buffer(_b, 0, -1, _format);
    buffer_delete(_b);
    return _cloud;
}

/// @desc Loads a scan from a buffer: a file that was downloaded, or splats that you made (32 bytes for each, SplatFormat.Splat)
/// @returns {Real}
function splat_load_buffer(_buffer, _offset = 0, _size = -1, _format = SplatFormat.Auto)
{
    return __splat_cloud_load(_buffer, _offset, _size, _format);
}

/// @desc Loads a scan in the background. The game goes on meanwhile (in a browser it stops for a moment)
/// @param {Function} _callback function(cloud or a negative SplatError, message)
/// @returns {Bool} true: the callback will come
function splat_load_async(_path, _callback, _format = SplatFormat.Auto)
{
    if (os_browser == browser_not_a_browser)
    {
        if (!file_exists(_path)) return false;
        var _b = buffer_load(_path);
        if (_b < 0) return false;
        var _ok = __splat_cloud_load_async(_b, 0, -1, _format, _callback) == SplatError.Ok;
        buffer_delete(_b);
        return _ok;
    }
    // browsers get the file from the server first
    var _job = { buffer: buffer_create(1, buffer_grow, 1), callback: _callback, format: _format, request: -1, timer: -1 };
    _job.request = buffer_load_async(_job.buffer, _path, 0, -1);
    if (_job.request < 0)
    {
        buffer_delete(_job.buffer);
        return false;
    }
    array_push(__splat_web_jobs(), _job);
    return true;
}

/// @desc Browsers only: call it in the Async - Save/Load event of one object, for splat_load_async
function splat_async_event()
{
    var _jobs = __splat_web_jobs();
    for (var _i = array_length(_jobs) - 1; _i >= 0; _i--)
    {
        var _j = _jobs[_i];
        if (_j.request != async_load[? "id"]) continue;
        array_delete(_jobs, _i, 1);
        if (async_load[? "status"] && buffer_get_size(_j.buffer) > 1)
        {
            if (__splat_cloud_load_async(_j.buffer, 0, -1, _j.format, _j.callback) != SplatError.Ok) _j.callback(splat_last_error_code(), splat_last_error());
        }
        else _j.callback(SplatError.InvalidData, "the file could not be loaded");
        buffer_delete(_j.buffer);
    }
}
/// @ignore
function __splat_web_jobs()
{
    static _jobs = [];
    return _jobs;
}

/// @desc Saves a cloud: .spz (small) or .splat. Browsers can only save .splat
/// @returns {Real} SplatError
function splat_save(_cloud, _path, _format = SplatFormat.Auto, _level = 12)
{
    if (_format == SplatFormat.Auto) _format = string_lower(filename_ext(_path)) == ".splat" ? SplatFormat.Splat : SplatFormat.Spz;
    var _b = splat_save_buffer(_cloud, _format, _level);
    if (_b < 0) return splat_last_error_code();
    buffer_save(_b, _path);
    buffer_delete(_b);
    return SplatError.Ok;
}
/// @desc The same into a new buffer. Returns -1 when it is not possible
function splat_save_buffer(_cloud, _format = SplatFormat.Spz, _level = 12)
{
    var _size = __splat_hold_file(_cloud, _format, _level);
    if (_size < 0) return -1;
    var _b = buffer_create(_size, buffer_fixed, 1);
    __splat_held_read(_b, 0);
    if (os_browser == browser_not_a_browser) buffer_set_used_size(_b, _size);
    return _b;
}

/// @ignore the triangles of 65,536 splats: which corner, and which splat
function __splat_triangles()
{
    static _buffer = undefined;
    if (_buffer != undefined) return _buffer;
    static _format = undefined; // statics are set before anything else of the function runs
    vertex_format_begin();
    vertex_format_add_position_3d();
    _format = vertex_format_end(); // must live as long as it is drawn
    _buffer = vertex_create_buffer_ext(SPLAT_PART * 36);
    vertex_begin(_buffer, _format);
    for (var _i = 0; _i < SPLAT_PART; _i++)
    {
        // around a circle of radius 1
        vertex_position_3d(_buffer, -1.7320508, -1, _i);
        vertex_position_3d(_buffer, 1.7320508, -1, _i);
        vertex_position_3d(_buffer, 0, 2, _i);
    }
    vertex_end(_buffer);
    vertex_freeze(_buffer);
    return _buffer;
}
#macro SPLAT_PART 65536

/// @desc Draws a cloud. Keep one for each scan, call draw() in a Draw event with your 3D camera set, and destroy() at the end.
/// It uses the current view, projection and world matrices, and hides behind what was drawn before with gpu_set_zwriteenable(true)
/// @param {Real} _cloud
function SplatView(_cloud) constructor
{
    cloud = _cloud;
    size = 1;                    // how large each splat is drawn: small values show dots
    tint = c_white;
    alpha = 1;
    reveal_radius = -1;          // 0 and more: only what is inside this ball is there, for a scan that appears. -1: everything
    reveal_x = 0;
    reveal_y = 0;
    reveal_z = 0;
    reveal_width = 1;
    reveal_color = c_white;
    wait = false;                // true: every picture waits for its own sort. For videos
    cull = true;                 // leaves out what is not in the view. false when several cameras draw it
    drawn = 0;                   // how many splats the last draw() drew
    error = "";
    __sorter = -1;
    __version = -1;
    __data = -1;                 // buffers and surfaces of the textures
    __data_surface = -1;
    __order = -1;
    __order_surface = -1;
    __fresh = false;
    __info = [];
    __key = [];
    __sorting = false;
    __count = 0;

    /// @desc Call it when the world, the view and the projection are set. Returns false when there is nothing to draw (yet)
    static draw = function()
    {
        drawn = 0;
        if (!splat_is_ready() || !__prepare()) return false;
        __sort();
        if (__count == 0) return false;

        static _u = undefined;
        if (_u == undefined)
        {
            _u = {};
            var _names = ["sizes", "low", "range", "scale", "view", "reveal", "reveal_edge", "tint"];
            for (var _i = 0; _i < array_length(_names); _i++) _u[$ "u_" + _names[_i]] = shader_get_uniform(shd_splat, "u_" + _names[_i]);
            _u.u_splats = shader_get_sampler_index(shd_splat, "u_splats");
            _u.u_order = shader_get_sampler_index(shd_splat, "u_order");
        }
        var _target = surface_get_target(), _w = window_get_width(), _h = window_get_height();
        if (_target >= 0 && surface_exists(_target))
        {
            _w = surface_get_width(_target);
            _h = surface_get_height(_target);
        }
        var _view = view_enabled && view_current >= 0 && view_visible[view_current];
        if (_view)
        {
            _w = view_wport[view_current];
            _h = view_hport[view_current];
        }

        gpu_push_state();
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        gpu_set_zwriteenable(false);
        gpu_set_cullmode(cull_noculling);
        gpu_set_alphatestenable(false);
        shader_set(shd_splat);
        gpu_set_tex_filter_ext(_u.u_splats, false);
        gpu_set_tex_filter_ext(_u.u_order, false);
        gpu_set_tex_repeat_ext(_u.u_splats, false);
        gpu_set_tex_repeat_ext(_u.u_order, false);
        texture_set_stage(_u.u_splats, surface_get_texture(__data_surface));
        texture_set_stage(_u.u_order, surface_get_texture(__order_surface));
        shader_set_uniform_f(_u.u_sizes, __info[0] / 5, 1 / __info[0], 1 / __info[1], 1 / surface_get_height(__order_surface));
        shader_set_uniform_f(_u.u_low, __info[2], __info[3], __info[4]);
        shader_set_uniform_f(_u.u_range, __info[5], __info[6], __info[7]);
        shader_set_uniform_f(_u.u_view, _w, _h, 0.15, 1024);
        shader_set_uniform_f(_u.u_reveal, reveal_x, reveal_y, reveal_z, reveal_radius);
        shader_set_uniform_f(_u.u_reveal_edge, max(reveal_width, 0.0001), color_get_red(reveal_color) / 255, color_get_green(reveal_color) / 255, color_get_blue(reveal_color) / 255);
        shader_set_uniform_f(_u.u_tint, color_get_red(tint) / 255, color_get_green(tint) / 255, color_get_blue(tint) / 255, alpha);

        var _triangles = __splat_triangles();
        if (os_type == os_windows && os_browser == browser_not_a_browser)
        {
            // Direct3D: GameMaker sets textures for the pixel shader when it draws. One splat of nothing, then ours can hand them on
            shader_set_uniform_f(_u.u_scale, __info[8], __info[9], 0, 0);
            vertex_submit_ext(_triangles, pr_trianglelist, -1, 0, 3);
            __splat_share_textures(__context(), 8);
        }
        for (var _at = 0; _at < __count; _at += SPLAT_PART)
        {
            shader_set_uniform_f(_u.u_scale, __info[8], __info[9], size, _at);
            vertex_submit_ext(_triangles, pr_trianglelist, -1, 0, min(SPLAT_PART, __count - _at) * 3);
        }
        shader_reset();
        gpu_pop_state();
        drawn = __count;
        return true;
    };

    /// @desc Frees the textures. The cloud stays: splat_cloud_destroy
    static destroy = function()
    {
        if (__data >= 0) buffer_delete(__data);
        if (__order >= 0) buffer_delete(__order);
        if (surface_exists(__data_surface)) surface_free(__data_surface);
        if (surface_exists(__order_surface)) surface_free(__order_surface);
        __data = -1;
        __order = -1;
        __data_surface = -1;
        __order_surface = -1;
        __version = -1;
        __count = 0;
        __sorting = false;
        if (__sorter >= 0) __splat_sort_free(__sorter);
        __sorter = -1;
    };

    /// @ignore
    static __context = function()
    {
        static _context = undefined;
        if (_context == undefined)
        {
            var _m = os_get_info();
            _context = real(int64(_m[? "video_d3d11_context"]));
            ds_map_destroy(_m);
        }
        return _context;
    };

    /// @ignore textures for the cloud as it is now
    static __prepare = function()
    {
        var _i = splat_cloud_get_info(cloud);
        if (_i == undefined)
        {
            error = splat_last_error();
            return false;
        }
        if (_i.count == 0) return false;
        if (_i.version != __version)
        {
            destroy();
            __info = __splat_texture_info(cloud, __most());
            if (array_length(__info) == 0)
            {
                error = splat_last_error();
                return false;
            }
            __version = _i.version;
            __data = buffer_create(__info[0] * __info[1] * 4, buffer_fixed, 1);
            __splat_texture_write(cloud, __info[0], __info[1], __data);
            __order = buffer_create(2048 * ceil(_i.count / 2048) * 4, buffer_fixed, 1);
            if (os_browser == browser_not_a_browser)
            {
                buffer_set_used_size(__data, buffer_get_size(__data));
                buffer_set_used_size(__order, buffer_get_size(__order));
            }
            __key = [];
        }
        // surfaces can be lost at any time
        if (!surface_exists(__data_surface))
        {
            var _depth = surface_get_depth_disable();
            surface_depth_disable(true);
            __data_surface = surface_create(__info[0], __info[1]);
            surface_depth_disable(_depth);
            buffer_set_surface(__data, __data_surface, 0);
        }
        if (!surface_exists(__order_surface))
        {
            var _depth = surface_get_depth_disable();
            surface_depth_disable(true);
            __order_surface = surface_create(2048, buffer_get_size(__order) div 8192);
            surface_depth_disable(_depth);
            __fresh = true;
        }
        error = "";
        return true;
    };
    /// @ignore the largest texture
    static __most = function()
    {
        if (os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios || os_type == os_tvos) return 4096;
        return 8192;
    };

    /// @ignore starts a new sort when the camera moved, and takes finished ones
    static __sort = function()
    {
        if (__sorting) __take(false);
        var _wv = matrix_multiply(matrix_get(matrix_world), matrix_get(matrix_view)), _m = matrix_multiply(_wv, matrix_get(matrix_projection));
        // farther: along the view's z, whichever way this projection looks
        var _p = matrix_get(matrix_projection), _way = (_p[11] != 0 ? _p[11] : _p[10]) < 0 ? -1 : 1;
        var _key = [_wv[2] * _way, _wv[6] * _way, _wv[10] * _way, _wv[14] * _way];
        array_copy(_key, 4, _m, 0, 16);
        array_push(_key, max(size, 0.01), cull);
        if (!__sorting && !__same(_key))
        {
            var _s = __splat_sort_start(__sorter, cloud, _key);
            if (_s > 0)
            {
                __sorter = _s;
                __key = _key;
                __sorting = true;
                // the first picture, and videos, wait
                if (wait || __count == 0 || os_browser != browser_not_a_browser) __take(true);
            }
        }
        if (__fresh && __count > 0) buffer_set_surface(__order, __order_surface, 0);
        __fresh = false;
    };
    /// @ignore
    static __same = function(_key)
    {
        if (array_length(__key) != array_length(_key)) return false;
        for (var _i = 0; _i < array_length(_key); _i++) if (_key[_i] != __key[_i]) return false;
        return true;
    };
    /// @ignore
    static __take = function(_wait)
    {
        var _n = __splat_sort_take(__sorter, _wait, __order);
        if (_n == -1) return;
        __sorting = false;
        if (_n < 0) return;
        __count = _n;
        __fresh = true;
    };
}
