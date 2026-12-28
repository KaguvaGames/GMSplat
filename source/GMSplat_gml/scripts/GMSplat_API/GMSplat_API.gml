// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum SplatError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BufferTooSmall = -4,
    InvalidData = -5,
    DamagedData = -6,
    NotPossible = -7,
    Busy = -8,
    TooLarge = -9
}

enum SplatFormat
{
    Auto = 0,
    Ply = 1,
    Splat = 2,
    Spz = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.SplatInfo}
 */
function SplatInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 60736399;

    self.count = undefined;
    self.format = undefined;
    self.degree = undefined;
    self.version = undefined;
    self.bounds = undefined;
    self.focus = undefined;

}

/**
 * @returns {Struct.SplatHit}
 */
function SplatHit() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1845580716;

    self.distance = undefined;
    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.colour = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __SplatInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SplatInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SplatInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: count, type: Float64
        if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
        buffer_write(_buffer, buffer_f64, self.count);

        // field: format, type: Float64
        if (!is_numeric(self.format)) show_error($"{_where} :: self.format expected number", true);
        buffer_write(_buffer, buffer_f64, self.format);

        // field: degree, type: Float64
        if (!is_numeric(self.degree)) show_error($"{_where} :: self.degree expected number", true);
        buffer_write(_buffer, buffer_f64, self.degree);

        // field: version, type: Float64
        if (!is_numeric(self.version)) show_error($"{_where} :: self.version expected number", true);
        buffer_write(_buffer, buffer_f64, self.version);

        // field: bounds, type: Float64[]
        if (!is_array(self.bounds)) show_error($"{_where} :: self.bounds expected array", true);
        var __length__ = array_length(self.bounds);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.bounds[_i])) show_error($"{_where} :: self.bounds[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds[_i]);
        }

        // field: focus, type: Float64[]
        if (!is_array(self.focus)) show_error($"{_where} :: self.focus expected array", true);
        var __length__ = array_length(self.focus);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.focus[_i])) show_error($"{_where} :: self.focus[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.focus[_i]);
        }

    }
}

/**
 * @func __SplatInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SplatInfo}
 * @ignore
 */
function __SplatInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SplatInfo();
    with (_inst)
    {
        // field: count, type: Float64
        self.count = buffer_read(_buffer, buffer_f64);

        // field: format, type: Float64
        self.format = buffer_read(_buffer, buffer_f64);

        // field: degree, type: Float64
        self.degree = buffer_read(_buffer, buffer_f64);

        // field: version, type: Float64
        self.version = buffer_read(_buffer, buffer_f64);

        // field: bounds, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.bounds = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.bounds[_i] = buffer_read(_buffer, buffer_f64);
        }

        // field: focus, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.focus = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.focus[_i] = buffer_read(_buffer, buffer_f64);
        }

    }

    return _inst;
}

/**
 * @func __SplatHit_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SplatHit} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SplatHit_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: colour, type: Float64
        if (!is_numeric(self.colour)) show_error($"{_where} :: self.colour expected number", true);
        buffer_write(_buffer, buffer_f64, self.colour);

    }
}

/**
 * @func __SplatHit_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SplatHit}
 * @ignore
 */
function __SplatHit_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SplatHit();
    with (_inst)
    {
        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: colour, type: Float64
        self.colour = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function splat_get_version (no wrapper is required)


// Skipping function splat_is_ready (no wrapper is required)


// Skipping function splat_last_error_code (no wrapper is required)


// Skipping function splat_last_error (no wrapper is required)


// Skipping function splat_get_cloud_count (no wrapper is required)


// Skipping function splat_shutdown (no wrapper is required)


// Skipping function splat_cloud_exists (no wrapper is required)


// Skipping function splat_cloud_destroy (no wrapper is required)


// Skipping function splat_cloud_copy (no wrapper is required)


/**
 * @param {Real} _cloud
 * @returns {Struct.SplatInfo}
 */
function splat_cloud_get_info(_cloud)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __splat_cloud_get_info(_cloud, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __SplatInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function splat_cloud_get_size (no wrapper is required)


/**
 * @param {Real} _cloud
 * @param {Array[Real]} _matrix
 * @returns {Real}
 */
function splat_cloud_transform(_cloud, _matrix)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _cloud, type: Float64
    if (!is_numeric(_cloud)) show_error($"{_GMFUNCTION_} :: _cloud expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _cloud);

    // param: _matrix, type: Float64[]
    if (!is_array(_matrix)) show_error($"{_GMFUNCTION_} :: _matrix expected array", true);
    var __length__ = array_length(_matrix);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_matrix[_i])) show_error($"{_GMFUNCTION_} :: _matrix[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _matrix[_i]);
    }

    var __return_value__ = __splat_cloud_transform(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function splat_cloud_crop_box (no wrapper is required)


// Skipping function splat_cloud_crop_ball (no wrapper is required)


// Skipping function splat_cloud_remove_faint (no wrapper is required)


// Skipping function splat_cloud_reduce (no wrapper is required)


// Skipping function splat_cloud_append (no wrapper is required)


/**
 * @param {Real} _cloud
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _distance
 * @param {Real} _solid
 * @returns {Struct.SplatHit}
 */
function splat_cloud_raycast(_cloud, _x, _y, _z, _dx, _dy, _dz, _distance, _solid)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _cloud, type: Float64
    if (!is_numeric(_cloud)) show_error($"{_GMFUNCTION_} :: _cloud expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _cloud);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _distance, type: Float64
    if (!is_numeric(_distance)) show_error($"{_GMFUNCTION_} :: _distance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _distance);

    // param: _solid, type: Float64
    if (!is_numeric(_solid)) show_error($"{_GMFUNCTION_} :: _solid expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _solid);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __splat_cloud_raycast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __SplatHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _format
 * @returns {Real}
 */
function __splat_cloud_load(_buffer, _offset, _size, _format)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    __GMSplat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____splat_cloud_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _format
 * @param {Function} _callback
 * @returns {Real}
 */
function __splat_cloud_load_async(_buffer, _offset, _size, _format, _callback)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSplat_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _format, type: Float64
    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _format);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    __GMSplat_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____splat_cloud_load_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __splat_hold_file (no wrapper is required)


/**
 * @param {Id.Buffer} _destination
 * @param {Real} _offset
 * @returns {Real}
 */
function __splat_held_read(_destination, _offset)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMSplat_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____splat_held_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _cloud
 * @param {Real} _most
 * @returns {Array[Real]}
 */
function __splat_texture_info(_cloud, _most)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = ____splat_texture_info(_cloud, _most, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = buffer_read(__ret_buffer__, buffer_f64);
    }
    return __result__;
}

/**
 * @param {Real} _cloud
 * @param {Real} _width
 * @param {Real} _height
 * @param {Id.Buffer} _destination
 * @returns {Real}
 */
function __splat_texture_write(_cloud, _width, _height, _destination)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _cloud, type: Float64
    if (!is_numeric(_cloud)) show_error($"{_GMFUNCTION_} :: _cloud expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _cloud);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    __GMSplat_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____splat_texture_write(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _sorter
 * @param {Real} _cloud
 * @param {Array[Real]} _view
 * @returns {Real}
 */
function __splat_sort_start(_sorter, _cloud, _view)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _sorter, type: Float64
    if (!is_numeric(_sorter)) show_error($"{_GMFUNCTION_} :: _sorter expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _sorter);

    // param: _cloud, type: Float64
    if (!is_numeric(_cloud)) show_error($"{_GMFUNCTION_} :: _cloud expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _cloud);

    // param: _view, type: Float64[]
    if (!is_array(_view)) show_error($"{_GMFUNCTION_} :: _view expected array", true);
    var __length__ = array_length(_view);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_view[_i])) show_error($"{_GMFUNCTION_} :: _view[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _view[_i]);
    }

    var __return_value__ = ____splat_sort_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _sorter
 * @param {Bool} _wait
 * @param {Id.Buffer} _destination
 * @returns {Real}
 */
function __splat_sort_take(_sorter, _wait, _destination)
{
    var __available__ = __GMSplat_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _sorter, type: Float64
    if (!is_numeric(_sorter)) show_error($"{_GMFUNCTION_} :: _sorter expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _sorter);

    // param: _wait, type: Bool
    if (!is_bool(_wait)) show_error($"{_GMFUNCTION_} :: _wait expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _wait);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    __GMSplat_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____splat_sort_take(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __splat_sort_free (no wrapper is required)


// Skipping function __splat_share_textures (no wrapper is required)


/// @ignore
function __GMSplat_get_decoders()
{
    static __decoders__ = [
        __SplatInfo_decode,
        __SplatHit_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMSplat_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMSplat_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMSplat_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMSplat_is_available()
{
    static __available__ = extension_exists("GMSplat");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export SplatError, SplatFormat, SplatInfo, SplatHit, splat_cloud_get_info, splat_cloud_transform, splat_cloud_raycast, __splat_cloud_load, __splat_cloud_load_async, __splat_held_read, __splat_texture_info, __splat_texture_write, __splat_sort_start, __splat_sort_take
