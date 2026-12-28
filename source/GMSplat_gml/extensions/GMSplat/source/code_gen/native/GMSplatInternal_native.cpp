// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMSplatInternal_native.h"
#include "GMSplatInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSplat_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSplat_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__splat_get_version()
{
    static std::string __result;
    __result = splat_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__splat_is_ready()
{
    auto&& __result = splat_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_last_error_code()
{
    auto&& __result = splat_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__splat_last_error()
{
    static std::string __result;
    __result = splat_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__splat_get_cloud_count()
{
    auto&& __result = splat_get_cloud_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_shutdown()
{
    splat_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__splat_cloud_exists(double cloud)
{
    auto&& __result = splat_cloud_exists(static_cast<double>(cloud));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_destroy(double cloud)
{
    auto&& __result = splat_cloud_destroy(static_cast<double>(cloud));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_copy(double cloud)
{
    auto&& __result = splat_cloud_copy(static_cast<double>(cloud));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_get_info(double cloud, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = splat_cloud_get_info(static_cast<double>(cloud));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct SplatInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__splat_cloud_get_size(double cloud)
{
    auto&& __result = splat_cloud_get_size(static_cast<double>(cloud));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_transform(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: cloud, type: Float64
    double cloud = gm::wire::codec::readValue<double>(__br);

    // field: matrix, type: Float64[]
    std::vector<double> matrix = gm::wire::codec::readVector<double>(__br);

    auto&& __result = splat_cloud_transform(cloud, matrix);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_crop_box(double cloud, double x1, double y1, double z1, double x2, double y2, double z2, double inside)
{
    auto&& __result = splat_cloud_crop_box(static_cast<double>(cloud), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<bool>(inside));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_crop_ball(double cloud, double x, double y, double z, double radius, double inside)
{
    auto&& __result = splat_cloud_crop_ball(static_cast<double>(cloud), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(radius), static_cast<bool>(inside));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_remove_faint(double cloud, double alpha)
{
    auto&& __result = splat_cloud_remove_faint(static_cast<double>(cloud), static_cast<double>(alpha));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_reduce(double cloud, double count)
{
    auto&& __result = splat_cloud_reduce(static_cast<double>(cloud), static_cast<double>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_append(double cloud, double second)
{
    auto&& __result = splat_cloud_append(static_cast<double>(cloud), static_cast<double>(second));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__splat_cloud_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: cloud, type: Float64
    double cloud = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: distance, type: Float64
    double distance = gm::wire::codec::readValue<double>(__br);

    // field: solid, type: Float64
    double solid = gm::wire::codec::readValue<double>(__br);

    auto&& __result = splat_cloud_raycast(cloud, x, y, z, dx, dy, dz, distance, solid);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct SplatHit>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____splat_cloud_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __splat_cloud_load(buffer, offset, size, format);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____splat_cloud_load_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: format, type: Float64
    double format = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = __splat_cloud_load_async(buffer, offset, size, format, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____splat_hold_file(double cloud, double format, double level)
{
    auto&& __result = __splat_hold_file(static_cast<double>(cloud), static_cast<double>(format), static_cast<double>(level));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____splat_held_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __splat_held_read(destination, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____splat_texture_info(double cloud, double most, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = __splat_texture_info(static_cast<double>(cloud), static_cast<double>(most));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: Float64[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____splat_texture_write(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: cloud, type: Float64
    double cloud = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __splat_texture_write(cloud, width, height, destination);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____splat_sort_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: sorter, type: Float64
    double sorter = gm::wire::codec::readValue<double>(__br);

    // field: cloud, type: Float64
    double cloud = gm::wire::codec::readValue<double>(__br);

    // field: view, type: Float64[]
    std::vector<double> view = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __splat_sort_start(sorter, cloud, view);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____splat_sort_take(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: sorter, type: Float64
    double sorter = gm::wire::codec::readValue<double>(__br);

    // field: wait, type: Bool
    bool wait = gm::wire::codec::readValue<bool>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __splat_sort_take(sorter, wait, destination);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____splat_sort_free(double sorter)
{
    __splat_sort_free(static_cast<double>(sorter));
    return 0;
}

GMEXPORT double __EXT_NATIVE____splat_share_textures(double context, double slots)
{
    auto&& __result = __splat_share_textures(static_cast<double>(context), static_cast<double>(slots));
    return static_cast<double>(__result);
}

