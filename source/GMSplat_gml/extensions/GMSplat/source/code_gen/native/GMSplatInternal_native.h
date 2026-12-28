// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class SplatError : std::int32_t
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
    };

    enum class SplatFormat : std::int32_t
    {
        Auto = 0,
        Ply = 1,
        Splat = 2,
        Spz = 3
    };

}


namespace gm_structs
{
    struct SplatInfo;
    struct SplatHit;

    struct SplatInfo
    {
        double count;
        double format;
        double degree;
        double version;
        std::vector<double> bounds;
        std::vector<double> focus;
    };

    struct SplatHit
    {
        double distance;
        double x;
        double y;
        double z;
        double colour;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::SplatInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::SplatInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.format);
        gm::wire::codec::writeValue(_buf, obj.degree);
        gm::wire::codec::writeValue(_buf, obj.version);
        gm::wire::codec::writeValue(_buf, obj.bounds);
        gm::wire::codec::writeValue(_buf, obj.focus);
    }

    template<>
    inline gm_structs::SplatInfo readValue<gm_structs::SplatInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SplatInfo obj;
        obj.count = gm::wire::codec::readValue<double>(_buf);
        obj.format = gm::wire::codec::readValue<double>(_buf);
        obj.degree = gm::wire::codec::readValue<double>(_buf);
        obj.version = gm::wire::codec::readValue<double>(_buf);
        obj.bounds = gm::wire::codec::readVector<double>(_buf);
        obj.focus = gm::wire::codec::readVector<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SplatHit>(gm::byteio::IByteWriter& _buf, const gm_structs::SplatHit& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.colour);
    }

    template<>
    inline gm_structs::SplatHit readValue<gm_structs::SplatHit>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SplatHit obj;
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.colour = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::SplatInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::SplatHit>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

}

std::string splat_get_version();
bool splat_is_ready();
std::int32_t splat_last_error_code();
std::string splat_last_error();
std::int32_t splat_get_cloud_count();
void splat_shutdown();
bool splat_cloud_exists(double cloud);
std::int32_t splat_cloud_destroy(double cloud);
double splat_cloud_copy(double cloud);
std::optional<gm_structs::SplatInfo> splat_cloud_get_info(double cloud);
double splat_cloud_get_size(double cloud);
std::int32_t splat_cloud_transform(double cloud, const std::vector<double>& matrix);
double splat_cloud_crop_box(double cloud, double x1, double y1, double z1, double x2, double y2, double z2, bool inside);
double splat_cloud_crop_ball(double cloud, double x, double y, double z, double radius, bool inside);
double splat_cloud_remove_faint(double cloud, double alpha);
double splat_cloud_reduce(double cloud, double count);
std::int32_t splat_cloud_append(double cloud, double second);
std::optional<gm_structs::SplatHit> splat_cloud_raycast(double cloud, double x, double y, double z, double dx, double dy, double dz, double distance, double solid);
double __splat_cloud_load(gm::wire::GMBuffer buffer, double offset, double size, double format);
std::int32_t __splat_cloud_load_async(gm::wire::GMBuffer buffer, double offset, double size, double format, const gm::wire::GMFunction& callback);
double __splat_hold_file(double cloud, double format, double level);
std::int32_t __splat_held_read(gm::wire::GMBuffer destination, double offset);
std::vector<double> __splat_texture_info(double cloud, double most);
std::int32_t __splat_texture_write(double cloud, double width, double height, gm::wire::GMBuffer destination);
double __splat_sort_start(double sorter, double cloud, const std::vector<double>& view);
double __splat_sort_take(double sorter, bool wait, gm::wire::GMBuffer destination);
void __splat_sort_free(double sorter);
std::int32_t __splat_share_textures(double context, double slots);
