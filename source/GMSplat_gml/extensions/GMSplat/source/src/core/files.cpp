// The files: .ply (as made by training programs, and SuperSplat's compressed kind), .splat, and .spz 1 to 4
#include "cloud.h"

#include "gmsplat_names.h"
#include <zstd.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>
#include <map>

namespace gmsplat
{
namespace
{

constexpr float kColour = 0.28209479177387814F; // of the first spherical harmonic
constexpr float kSpzColour = 0.15F;
constexpr float kHalfRoot = 0.70710678118654752F;

std::uint32_t u32(const unsigned char* p) { return p[0] | (p[1] << 8) | (p[2] << 16) | (static_cast<std::uint32_t>(p[3]) << 24); }
std::uint64_t u64(const unsigned char* p) { return u32(p) | (static_cast<std::uint64_t>(u32(p + 4)) << 32); }
float f32(const unsigned char* p)
{
    float v;
    std::memcpy(&v, p, 4);
    return v;
}
void put32(std::vector<unsigned char>& o, std::uint32_t v)
{
    for (int i = 0; i < 4; i++)
        o.push_back(static_cast<unsigned char>(v >> (i * 8)));
}
#if !defined(__EMSCRIPTEN__)
void put64(std::vector<unsigned char>& o, std::uint64_t v)
{
    put32(o, static_cast<std::uint32_t>(v));
    put32(o, static_cast<std::uint32_t>(v >> 32));
}
#endif
void putFloat(std::vector<unsigned char>& o, float v)
{
    std::uint32_t u;
    std::memcpy(&u, &v, 4);
    put32(o, u);
}
unsigned char byteOf(float v) { return static_cast<unsigned char>(v >= 255 ? 255 : (v > 0 ? static_cast<int>(v + 0.5F) : 0)); }
std::uint32_t colourOf(float r, float g, float b, float a)
{
    return byteOf(r * 255) | (static_cast<std::uint32_t>(byteOf(g * 255)) << 8) | (static_cast<std::uint32_t>(byteOf(b * 255)) << 16) | (static_cast<std::uint32_t>(byteOf(a * 255)) << 24);
}
float sigmoid(float v) { return 1 / (1 + std::exp(-v)); }

// Sets splat i. Refuses numbers that are none
bool setSplat(Cloud& c, std::size_t i, const float* p, const float* s, Quat q, std::uint32_t colour)
{
    const float l = std::sqrt(q.w * q.w + q.x * q.x + q.y * q.y + q.z * q.z);
    for (int a = 0; a < 3; a++)
        if (!std::isfinite(p[a]) || std::fabs(p[a]) > 1e9F || std::isnan(s[a]))
            return false;
    if (std::isfinite(l) && l > 1e-6F)
        q = {q.w / l, q.x / l, q.y / l, q.z / l};
    else
        q = {};
    for (std::size_t a = 0; a < 3; a++)
    {
        c.position[i * 3 + a] = p[a];
        c.size[i * 3 + a] = std::min(20.0F, std::max(-20.0F, s[a]));
    }
    c.turn[i] = q;
    c.colour[i] = colour;
    return true;
}

// Files have y down (ply, splat) or y up (spz). In GameMaker z goes up: a turn about x
void standUp(Cloud& c, bool yDown)
{
    const float s = yDown ? 1.0F : -1.0F;
    for (std::size_t i = 0; i < c.count(); i++)
    {
        float* p = &c.position[i * 3];
        const float y = p[1], z = p[2];
        p[1] = z * s;
        p[2] = -y * s;
        // (cos 45, -+sin 45, 0, 0) * q
        const Quat q = c.turn[i];
        const float k = -kHalfRoot * s;
        c.turn[i] = {kHalfRoot * q.w - k * q.x, kHalfRoot * q.x + k * q.w, kHalfRoot * q.y - k * q.z, kHalfRoot * q.z + k * q.y};
    }
}

bool countOk(double n, Fail& f)
{
    if (n > static_cast<double>(kMostSplats))
        return f.set(TooLarge, "the file has more than 16,777,216 splats");
    return true;
}

// ---------------------------------------------------------------------------------------------------------------- .splat

bool readSplat(const unsigned char* p, std::size_t n, Cloud& c, Fail& f)
{
    if (n == 0 || n % 32 != 0)
        return f.set(InvalidData, "a .splat file has 32 bytes for each splat: this one ends in the middle of a splat");
    const std::size_t count = n / 32;
    if (!countOk(static_cast<double>(count), f))
        return false;
    c.resize(count);
    std::size_t k = 0;
    for (std::size_t i = 0; i < count; i++, p += 32)
    {
        float at[3], s[3];
        for (int a = 0; a < 3; a++)
        {
            at[a] = f32(p + a * 4);
            s[a] = std::log(std::max(f32(p + 12 + a * 4), 1e-8F));
        }
        const auto turn = [&](int a) { return (static_cast<float>(p[28 + a]) - 128) / 128; };
        k += setSplat(c, k, at, s, {turn(0), turn(1), turn(2), turn(3)}, u32(p + 24)) ? 1 : 0;
    }
    if (k * 2 < count)
        return f.set(InvalidData, "this is no .splat file: most of its places are no numbers");
    c.resize(k);
    standUp(c, true);
    return true;
}

// ------------------------------------------------------------------------------------------------------------------ .ply

struct Property
{
    std::string name;
    int type = 0; // bytes, negative: signed, 14 and 18: float and double
    std::size_t at = 0;
};
struct Element
{
    std::string name;
    std::size_t count = 0, stride = 0;
    std::vector<Property> properties;
    int find(const char* n) const
    {
        for (std::size_t i = 0; i < properties.size(); i++)
            if (properties[i].name == n)
                return static_cast<int>(i);
        return -1;
    }
};
int plyType(const std::string& t)
{
    static const std::map<std::string, int> known = {{"char", -1}, {"int8", -1}, {"uchar", 1}, {"uint8", 1}, {"short", -2}, {"int16", -2}, {"ushort", 2}, {"uint16", 2},
                                                     {"int", -4}, {"int32", -4}, {"uint", 4}, {"uint32", 4}, {"float", 14}, {"float32", 14}, {"double", 18}, {"float64", 18}};
    const auto it = known.find(t);
    return it == known.end() ? 0 : it->second;
}
float plyValue(const unsigned char* row, const Property& q)
{
    const unsigned char* p = row + q.at;
    switch (q.type)
    {
    case 14: return f32(p);
    case 18:
    {
        double v;
        std::memcpy(&v, p, 8);
        return static_cast<float>(v);
    }
    case 1: return p[0];
    case -1: return static_cast<signed char>(p[0]);
    case 2: return static_cast<float>(p[0] | (p[1] << 8));
    case -2: return static_cast<std::int16_t>(p[0] | (p[1] << 8));
    case 4: return static_cast<float>(u32(p));
    default: return static_cast<float>(static_cast<std::int32_t>(u32(p)));
    }
}

bool readPacked(const unsigned char* chunks, const Element& e, const unsigned char* rows, const Element& v, Cloud& c, Fail& f)
{
    static const char* const kBounds[18] = {"min_x", "min_y", "min_z", "max_x", "max_y", "max_z", "min_scale_x", "min_scale_y", "min_scale_z", "max_scale_x", "max_scale_y", "max_scale_z",
                                            "min_r", "min_g", "min_b", "max_r", "max_g", "max_b"};
    int b[18];
    for (int i = 0; i < 18; i++)
    {
        b[i] = e.find(kBounds[i]);
        if (b[i] < 0 && i < 12)
            return f.set(InvalidData, std::string("the compressed .ply has no ") + kBounds[i]);
    }
    const bool tint = b[12] >= 0 && b[13] >= 0 && b[14] >= 0 && b[15] >= 0 && b[16] >= 0 && b[17] >= 0;
    static const char* const kPacked[4] = {"packed_position", "packed_rotation", "packed_scale", "packed_color"};
    std::size_t at[4];
    for (int i = 0; i < 4; i++)
    {
        const int k = v.find(kPacked[i]);
        if (k < 0 || std::abs(v.properties[static_cast<std::size_t>(k)].type) != 4)
            return f.set(InvalidData, std::string("the compressed .ply has no ") + kPacked[i]);
        at[i] = v.properties[static_cast<std::size_t>(k)].at;
    }
    if (e.count * 256 < v.count)
        return f.set(DamagedData, "the compressed .ply has too few chunks");
    std::size_t k = 0;
    float box[18]{};
    for (std::size_t i = 0; i < v.count; i++)
    {
        if (i % 256 == 0)
            for (int a = 0; a < (tint ? 18 : 12); a++)
                box[a] = plyValue(chunks + i / 256 * e.stride, e.properties[static_cast<std::size_t>(b[a])]);
        const unsigned char* row = rows + i * v.stride;
        const auto three = [&](std::uint32_t u, int low, float* o) { // 11, 10 and 11 bits
            const float t[3] = {static_cast<float>(u >> 21) / 2047, static_cast<float>((u >> 11) & 1023) / 1023, static_cast<float>(u & 2047) / 2047};
            for (int a = 0; a < 3; a++)
                o[a] = box[low + a] + (box[low + 3 + a] - box[low + a]) * t[a];
        };
        float p[3], s[3], q[4];
        three(u32(row + at[0]), 0, p);
        three(u32(row + at[2]), 6, s);
        const std::uint32_t r = u32(row + at[1]), t = u32(row + at[3]);
        const auto largest = static_cast<int>(r >> 30);
        float left = 1;
        for (int a = 0, shift = 20; a < 4; a++)
        {
            if (a == largest)
                continue;
            q[a] = (static_cast<float>((r >> shift) & 1023) / 1023 - 0.5F) / kHalfRoot;
            left -= q[a] * q[a];
            shift -= 10;
        }
        q[largest] = std::sqrt(std::max(0.0F, left));
        float rgb[3];
        for (int a = 0; a < 3; a++)
        {
            rgb[a] = static_cast<float>((t >> (24 - a * 8)) & 255) / 255;
            if (tint)
                rgb[a] = box[12 + a] + (box[15 + a] - box[12 + a]) * rgb[a];
        }
        k += setSplat(c, k, p, s, {q[0], q[1], q[2], q[3]}, colourOf(rgb[0], rgb[1], rgb[2], static_cast<float>(t & 255) / 255)) ? 1 : 0;
    }
    c.resize(k);
    return true;
}

bool readPly(const unsigned char* p, std::size_t n, Cloud& c, Fail& f, const std::atomic<bool>* stop)
{
    std::vector<Element> elements;
    std::size_t at = 0;
    bool binary = false, ended = false;
    while (at < n && at < (std::size_t{1} << 20))
    {
        const auto* e = static_cast<const unsigned char*>(std::memchr(p + at, '\n', n - at));
        if (!e)
            break;
        std::string line(reinterpret_cast<const char*>(p + at), static_cast<std::size_t>(e - (p + at)));
        at = static_cast<std::size_t>(e - p) + 1;
        std::vector<std::string> w;
        for (std::size_t i = 0; i < line.size();)
        {
            while (i < line.size() && (line[i] == ' ' || line[i] == '\r' || line[i] == '\t'))
                i++;
            std::size_t k = i;
            while (k < line.size() && line[k] != ' ' && line[k] != '\r' && line[k] != '\t')
                k++;
            if (k > i)
                w.push_back(line.substr(i, k - i));
            i = k;
        }
        if (w.empty())
            continue;
        if (w[0] == "end_header")
        {
            ended = true;
            break;
        }
        if (w[0] == "format")
            binary = w.size() > 1 && w[1] == "binary_little_endian";
        else if (w[0] == "element")
        {
            if (w.size() < 3 || w[2].empty() || w[2].size() > 12 || w[2].find_first_not_of("0123456789") != std::string::npos)
                return f.set(DamagedData, "the .ply has a line that can't be read: " + line.substr(0, 60));
            Element x;
            x.name = w[1];
            unsigned long long count = 0;
            for (const char d : w[2])
                count = count * 10 + static_cast<unsigned long long>(d - '0');
            if (!countOk(static_cast<double>(count), f))
                return false;
            x.count = static_cast<std::size_t>(count);
            elements.push_back(std::move(x));
        }
        else if (w[0] == "property")
        {
            const int t = w.size() == 3 ? plyType(w[1]) : 0;
            if (elements.empty() || t == 0)
                return f.set(InvalidData, "this .ply has lists or unknown types: it is a model of triangles, not a cloud of splats");
            Element& x = elements.back();
            x.properties.push_back({w[2], t, x.stride});
            x.stride += static_cast<std::size_t>(t > 4 ? t - 10 : std::abs(t));
        }
    }
    if (!ended)
        return f.set(DamagedData, "the .ply ends inside its header");
    if (!binary)
        return f.set(InvalidData, "only .ply files of the kind binary_little_endian can be read");
    const Element *chunk = nullptr, *vertex = nullptr;
    const unsigned char *chunks = nullptr, *rows = nullptr;
    for (const Element& e : elements)
    {
        const std::size_t bytes = e.count * e.stride; // at most 2^24 rows
        if (bytes > n - at)
        {
            if (e.name == "vertex" || e.name == "chunk")
                return f.set(DamagedData, "the .ply ends too early");
            break;
        }
        if (e.name == "vertex")
        {
            vertex = &e;
            rows = p + at;
        }
        if (e.name == "chunk")
        {
            chunk = &e;
            chunks = p + at;
        }
        at += bytes;
    }
    if (!vertex || vertex->count == 0)
        return f.set(InvalidData, "the .ply has no splats");
    const Element& v = *vertex;
    c.resize(v.count);
    if (chunk && v.find("packed_position") >= 0)
    {
        if (!readPacked(chunks, *chunk, rows, v, c, f))
            return false;
        standUp(c, true);
        return true;
    }
    static const char* const kNames[14] = {"x", "y", "z", "scale_0", "scale_1", "scale_2", "rot_0", "rot_1", "rot_2", "rot_3", "f_dc_0", "f_dc_1", "f_dc_2", "opacity"};
    const Property* q[14];
    for (int i = 0; i < 14; i++)
    {
        const int k = v.find(kNames[i]);
        if (k < 0)
            return f.set(InvalidData, std::string("the .ply has no ") + kNames[i] + ": it is no cloud of Gaussian splats");
        q[i] = &v.properties[static_cast<std::size_t>(k)];
    }
    int rest = 0;
    while (v.find(("f_rest_" + std::to_string(rest)).c_str()) >= 0)
        rest++;
    c.degree = rest >= 72 ? 4 : (rest >= 45 ? 3 : (rest >= 24 ? 2 : (rest >= 9 ? 1 : 0)));
    std::size_t k = 0;
    for (std::size_t i = 0; i < v.count; i++)
    {
        if (stop && (i & 65535) == 0 && *stop)
            return f.set(NotPossible, "stopped");
        float a[14];
        for (int j = 0; j < 14; j++)
            a[j] = plyValue(rows + i * v.stride, *q[j]);
        k += setSplat(c, k, a, a + 3, {a[6], a[7], a[8], a[9]}, colourOf(0.5F + kColour * a[10], 0.5F + kColour * a[11], 0.5F + kColour * a[12], sigmoid(a[13]))) ? 1 : 0;
    }
    c.resize(k);
    standUp(c, true);
    return true;
}

// ------------------------------------------------------------------------------------------------------------------ .spz

struct SpzParts
{
    std::uint32_t version = 0, count = 0;
    int degree = 0, fraction = 0;
    const unsigned char *position = nullptr, *solid = nullptr, *colour = nullptr, *size = nullptr, *turn = nullptr;
};

float half(const unsigned char* p)
{
    const int h = p[0] | (p[1] << 8), e = (h >> 10) & 31, m = h & 1023;
    const float v = e == 0 ? std::ldexp(static_cast<float>(m), -24) : (e == 31 ? std::numeric_limits<float>::quiet_NaN() : std::ldexp(static_cast<float>(m + 1024), e - 25));
    return h & 0x8000 ? -v : v;
}

void spzSplats(const SpzParts& s, Cloud& c)
{
    const float unit = 1.0F / static_cast<float>(1U << s.fraction);
    std::size_t k = 0;
    for (std::size_t i = 0; i < s.count; i++)
    {
        float p[3], z[3], q[4]{}; // q: x, y, z, w
        for (std::size_t a = 0; a < 3; a++)
        {
            if (s.version == 1)
                p[a] = half(s.position + i * 6 + a * 2);
            else
            {
                const unsigned char* b = s.position + i * 9 + a * 3;
                std::int32_t v = b[0] | (b[1] << 8) | (b[2] << 16);
                if (v & 0x800000)
                    v -= 0x1000000;
                p[a] = static_cast<float>(v) * unit;
            }
            z[a] = static_cast<float>(s.size[i * 3 + a]) / 16 - 10;
        }
        float left = 1;
        if (s.version >= 3)
        {
            std::uint32_t r = u32(s.turn + i * 4);
            const auto largest = static_cast<int>(r >> 30);
            for (int a = 3; a >= 0; a--)
            {
                if (a == largest)
                    continue;
                q[a] = kHalfRoot * static_cast<float>(r & 511) / 511;
                if (r & 512)
                    q[a] = -q[a];
                left -= q[a] * q[a];
                r >>= 10;
            }
            q[largest] = std::sqrt(std::max(0.0F, left));
        }
        else
        {
            for (std::size_t a = 0; a < 3; a++)
            {
                q[a] = static_cast<float>(s.turn[i * 3 + a]) / 127.5F - 1;
                left -= q[a] * q[a];
            }
            q[3] = std::sqrt(std::max(0.0F, left));
        }
        float rgb[3];
        for (std::size_t a = 0; a < 3; a++)
            rgb[a] = 0.5F + kColour * ((static_cast<float>(s.colour[i * 3 + a]) / 255 - 0.5F) / kSpzColour);
        k += setSplat(c, k, p, z, {q[3], q[0], q[1], q[2]}, colourOf(rgb[0], rgb[1], rgb[2], static_cast<float>(s.solid[i]) / 255)) ? 1 : 0;
    }
    c.resize(k);
    c.degree = s.degree;
}

bool spzHeader(SpzParts& s, Fail& f)
{
    if (s.version < 1 || s.version > 4)
        return f.set(InvalidData, "this .spz has version " + std::to_string(s.version) + ": 1 to 4 are known");
    if (s.count == 0)
        return f.set(InvalidData, "the .spz has no splats");
    if (s.fraction > 24 || s.degree > 4)
        return f.set(DamagedData, "the .spz has impossible numbers in its header");
    return countOk(s.count, f);
}

bool readSpz4(const unsigned char* p, std::size_t n, Cloud& c, Fail& f)
{
    if (n < 32)
        return f.set(DamagedData, "the .spz ends inside its header");
    SpzParts s;
    s.version = u32(p + 4);
    s.count = u32(p + 8);
    s.degree = p[12];
    s.fraction = p[13];
    const std::size_t streams = p[15], toc = u32(p + 16);
    if (!spzHeader(s, f))
        return false;
    if (s.version != 4 || streams < 5 || toc < 32 || toc > n || streams * 16 > n - toc)
        return f.set(DamagedData, "the .spz has impossible numbers in its header");
    const std::size_t each[5] = {9, 1, 3, 3, 4};
    std::vector<unsigned char> data[5];
    std::size_t at = toc + streams * 16;
    for (std::size_t i = 0; i < 5; i++) // the sixth, spherical harmonics, is not used
    {
        const std::uint64_t packed = u64(p + toc + i * 16), size = u64(p + toc + i * 16 + 8);
        if (size != each[i] * std::uint64_t{s.count} || packed > n - at)
            return f.set(DamagedData, "the .spz ends too early, or its table of contents is damaged");
        data[i].resize(static_cast<std::size_t>(size));
        const std::size_t got = ZSTD_decompress(data[i].data(), data[i].size(), p + at, static_cast<std::size_t>(packed));
        if (ZSTD_isError(got) || got != data[i].size())
            return f.set(DamagedData, "the .spz is damaged: it can't be unpacked");
        at += static_cast<std::size_t>(packed);
    }
    s.position = data[0].data();
    s.solid = data[1].data();
    s.colour = data[2].data();
    s.size = data[3].data();
    s.turn = data[4].data();
    c.resize(s.count);
    spzSplats(s, c);
    standUp(c, false);
    return true;
}

bool readSpz(const unsigned char* p, std::size_t n, Cloud& c, Fail& f)
{
    if (n >= 4 && u32(p) == 0x5053474EU)
        return readSpz4(p, n, c, f);
    std::vector<unsigned char> d;
    if (!inflateGzip(p, n, std::size_t{16} + kMostSplats * 92, d, f))
        return false;
    if (d.size() < 16 || u32(d.data()) != 0x5053474EU)
        return f.set(InvalidData, "this is no .spz file");
    SpzParts s;
    s.version = u32(d.data() + 4);
    s.count = u32(d.data() + 8);
    s.degree = d[12];
    s.fraction = d[13];
    if (!spzHeader(s, f))
        return false;
    const std::size_t count = s.count, place = s.version == 1 ? 6 : 9, turn = s.version >= 3 ? 4 : 3;
    if (d.size() - 16 < count * (place + 1 + 3 + 3 + turn))
        return f.set(DamagedData, "the .spz ends too early");
    s.position = d.data() + 16;
    s.solid = s.position + count * place;
    s.colour = s.solid + count;
    s.size = s.colour + count * 3;
    s.turn = s.size + count * 3;
    c.resize(count);
    spzSplats(s, c);
    standUp(c, false);
    return true;
}

} // namespace

// ----------------------------------------------------------------------------------------------------------------- gzip

namespace
{
struct Bits
{
    const unsigned char* p;
    std::size_t n, at = 0;
    std::uint32_t hold = 0;
    int have = 0;
    bool over = false;
    std::uint32_t take(int count)
    {
        while (have < count)
        {
            if (at >= n)
            {
                over = true;
                return 0;
            }
            hold |= static_cast<std::uint32_t>(p[at++]) << have;
            have += 8;
        }
        const std::uint32_t v = hold & ((1U << count) - 1);
        hold >>= count;
        have -= count;
        return v;
    }
};
struct Codes
{
    std::uint16_t count[16]{}, symbol[288]{};
    bool make(const unsigned char* length, int n)
    {
        std::memset(count, 0, sizeof count);
        for (int i = 0; i < n; i++)
            count[length[i]]++;
        count[0] = 0;
        int left = 1;
        std::uint16_t at[16]{};
        for (int i = 1; i < 16; i++)
        {
            left = left * 2 - count[i];
            if (left < 0)
                return false;
            if (i < 15)
                at[i + 1] = static_cast<std::uint16_t>(at[i] + count[i]);
        }
        for (int i = 0; i < n; i++)
            if (length[i])
                symbol[at[length[i]]++] = static_cast<std::uint16_t>(i);
        return true;
    }
    int read(Bits& b) const
    {
        int code = 0, first = 0, index = 0;
        for (int i = 1; i < 16; i++)
        {
            code |= static_cast<int>(b.take(1));
            if (b.over)
                return -1;
            const int k = count[i];
            if (code - k < first)
                return symbol[index + code - first];
            index += k;
            first = (first + k) << 1;
            code <<= 1;
        }
        return -1;
    }
};
} // namespace

bool inflateGzip(const unsigned char* p, std::size_t n, std::size_t most, std::vector<unsigned char>& out, Fail& f)
{
    const auto bad = [&] { return f.set(DamagedData, "the file is damaged: it can't be unpacked"); };
    if (n < 18 || p[0] != 0x1F || p[1] != 0x8B || p[2] != 8)
        return f.set(InvalidData, "this is no .spz file");
    std::size_t at = 10;
    if (p[3] & 4)
        at += 2 + static_cast<std::size_t>(p[10] | (p[11] << 8));
    for (const int flag : {8, 16}) // a name, a comment
        if (p[3] & flag)
        {
            while (at < n && p[at])
                at++;
            at++;
        }
    if (p[3] & 2)
        at += 2;
    if (at + 8 > n)
        return bad();
    static const std::uint16_t kLength[29] = {3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258};
    static const std::uint8_t kLengthMore[29] = {0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0};
    static const std::uint16_t kBack[30] = {1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577};
    static const std::uint8_t kBackMore[30] = {0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13};
    static const std::uint8_t kOrder[19] = {16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15};
    Bits b{p + at, n - at - 8};
    const std::size_t said = u32(p + n - 4);
    if (said > most)
        return f.set(TooLarge, "the file is too large");
    out.clear();
    out.reserve(std::min(said, n * 40));
    for (bool last = false; !last;)
    {
        last = b.take(1) != 0;
        const std::uint32_t kind = b.take(2);
        if (kind == 0)
        {
            b.hold = 0;
            b.have = 0;
            if (b.at + 4 > b.n)
                return bad();
            const std::size_t len = b.p[b.at] | static_cast<std::size_t>(b.p[b.at + 1] << 8), check = b.p[b.at + 2] | static_cast<std::size_t>(b.p[b.at + 3] << 8);
            b.at += 4;
            if ((len ^ 0xFFFF) != check || len > b.n - b.at || out.size() + len > most)
                return bad();
            out.insert(out.end(), b.p + b.at, b.p + b.at + len);
            b.at += len;
            continue;
        }
        if (kind == 3 || b.over)
            return bad();
        Codes symbols, backs;
        unsigned char length[320]{};
        if (kind == 1)
        {
            for (int i = 0; i < 288; i++)
                length[i] = static_cast<unsigned char>(i < 144 ? 8 : (i < 256 ? 9 : (i < 280 ? 7 : 8)));
            symbols.make(length, 288);
            std::fill_n(length, 30, static_cast<unsigned char>(5));
            backs.make(length, 30);
        }
        else
        {
            const int many = static_cast<int>(b.take(5)) + 257, dist = static_cast<int>(b.take(5)) + 1, codes = static_cast<int>(b.take(4)) + 4;
            if (many > 286 || dist > 30)
                return bad();
            for (int i = 0; i < codes; i++)
                length[kOrder[i]] = static_cast<unsigned char>(b.take(3));
            Codes lengths;
            if (!lengths.make(length, 19))
                return bad();
            std::memset(length, 0, sizeof length);
            for (int i = 0; i < many + dist;)
            {
                const int s = lengths.read(b);
                if (s < 0)
                    return bad();
                if (s < 16)
                {
                    length[i++] = static_cast<unsigned char>(s);
                    continue;
                }
                if (s == 16 && i == 0)
                    return bad();
                const unsigned char what = s == 16 ? length[i - 1] : static_cast<unsigned char>(0);
                int times = s == 16 ? 3 + static_cast<int>(b.take(2)) : (s == 17 ? 3 + static_cast<int>(b.take(3)) : 11 + static_cast<int>(b.take(7)));
                if (i + times > many + dist)
                    return bad();
                while (times--)
                    length[i++] = what;
            }
            if (!symbols.make(length, many) || !backs.make(length + many, dist))
                return bad();
        }
        for (;;)
        {
            const int s = symbols.read(b);
            if (s < 0 || s > 285 || b.over || out.size() > most)
                return bad();
            if (s == 256)
                break;
            if (s < 256)
            {
                out.push_back(static_cast<unsigned char>(s));
                continue;
            }
            const std::size_t len = kLength[s - 257] + b.take(kLengthMore[s - 257]);
            const int d = backs.read(b);
            if (d < 0 || d > 29)
                return bad();
            const std::size_t back = kBack[d] + b.take(kBackMore[d]);
            if (b.over || back > out.size())
                return bad();
            for (std::size_t i = 0; i < len; i++)
            {
                const unsigned char v = out[out.size() - back];
                out.push_back(v);
            }
        }
    }
    if (static_cast<std::uint32_t>(out.size()) != static_cast<std::uint32_t>(said))
        return bad();
    return true;
}

// ----------------------------------------------------------------------------------------------------------------- both

bool readCloud(const unsigned char* p, std::size_t n, int format, Cloud& c, Fail& f, const std::atomic<bool>* stop)
{
    if (format == Auto)
    {
        if (n >= 4 && std::memcmp(p, "ply", 3) == 0 && (p[3] == '\n' || p[3] == '\r'))
            format = Ply;
        else if (n >= 4 && (u32(p) == 0x5053474EU || (p[0] == 0x1F && p[1] == 0x8B)))
            format = Spz;
        else
            format = Splat;
    }
    c = Cloud{};
    const bool ok = format == Ply ? readPly(p, n, c, f, stop) : (format == Spz ? readSpz(p, n, c, f) : readSplat(p, n, c, f));
    if (!ok)
        return false;
    if (c.count() == 0)
        return f.set(InvalidData, "the file has no splats that can be used");
    c.format = format;
    c.changed();
    return true;
}

bool writeCloud(const Cloud& c, int format, int level, std::vector<unsigned char>& out, Fail& f)
{
    const std::size_t n = c.count();
    if (n == 0)
        return f.set(NotPossible, "a cloud without splats can't be saved");
    // back from z up to how the files stand
    const float s = format == Splat ? 1.0F : -1.0F, k = kHalfRoot * s;
    const auto place = [&](std::size_t i, float* o) {
        const float* p = &c.position[i * 3];
        o[0] = p[0];
        o[1] = -p[2] * s;
        o[2] = p[1] * s;
    };
    const auto turn = [&](std::size_t i) {
        const Quat q = c.turn[i];
        return Quat{kHalfRoot * q.w - k * q.x, kHalfRoot * q.x + k * q.w, kHalfRoot * q.y - k * q.z, kHalfRoot * q.z + k * q.y};
    };
    out.clear();
    if (format == Splat)
    {
        out.reserve(n * 32);
        for (std::size_t i = 0; i < n; i++)
        {
            float p[3];
            place(i, p);
            for (const float v : p)
                putFloat(out, v);
            for (std::size_t a = 0; a < 3; a++)
                putFloat(out, std::exp(c.size[i * 3 + a]));
            put32(out, c.colour[i]);
            const Quat q = turn(i);
            for (const float v : {q.w, q.x, q.y, q.z})
                out.push_back(byteOf(v * 128 + 128));
        }
        return true;
    }
#if defined(__EMSCRIPTEN__)
    (void)level;
    return f.set(NotPossible, "browsers can only save .splat");
#else
    // .spz 4. How fine the places can be: 24 bits for the farthest splat
    c.measure();
    float far = 0;
    for (int a = 0; a < 3; a++)
        far = std::max(far, std::max(std::fabs(c.low[a]), std::fabs(c.high[a])));
    int fraction = 12;
    while (fraction > 0 && far * static_cast<float>(1U << fraction) > 8388000)
        fraction--;
    if (far * static_cast<float>(1U << fraction) > 8388000)
        return f.set(NotPossible, "the cloud is too large for .spz: scale it down first");
    std::vector<unsigned char> data[5];
    const std::size_t each[5] = {9, 1, 3, 3, 4};
    for (int i = 0; i < 5; i++)
        data[i].reserve(n * each[i]);
    for (std::size_t i = 0; i < n; i++)
    {
        float p[3];
        place(i, p);
        for (const float v : p)
        {
            const auto w = static_cast<std::int32_t>(std::lround(v * static_cast<float>(1U << fraction)));
            for (int b = 0; b < 3; b++)
                data[0].push_back(static_cast<unsigned char>(static_cast<std::uint32_t>(w) >> (b * 8)));
        }
        const std::uint32_t t = c.colour[i];
        data[1].push_back(static_cast<unsigned char>(t >> 24));
        for (int a = 0; a < 3; a++)
            data[2].push_back(byteOf(((static_cast<float>((t >> (a * 8)) & 255) / 255 - 0.5F) / kColour * kSpzColour + 0.5F) * 255));
        for (std::size_t a = 0; a < 3; a++)
            data[3].push_back(byteOf((c.size[i * 3 + a] + 10) * 16));
        const Quat q = turn(i);
        const float v[4] = {q.x, q.y, q.z, q.w};
        int largest = 0;
        for (int a = 1; a < 4; a++)
            if (std::fabs(v[a]) > std::fabs(v[largest]))
                largest = a;
        auto r = static_cast<std::uint32_t>(largest);
        for (int a = 0; a < 4; a++)
            if (a != largest)
                r = (r << 10) | ((v[a] < 0) != (v[largest] < 0) ? 512U : 0U) | std::min(511U, static_cast<std::uint32_t>(511 * std::fabs(v[a]) / kHalfRoot + 0.5F));
        put32(data[4], r);
    }
    put32(out, 0x5053474EU);
    put32(out, 4);
    put32(out, static_cast<std::uint32_t>(n));
    out.push_back(0);
    out.push_back(static_cast<unsigned char>(fraction));
    out.push_back(0);
    out.push_back(5);
    put32(out, 32);
    out.resize(32);
    std::vector<unsigned char> packed[5];
    for (int i = 0; i < 5; i++)
    {
        packed[i].resize(ZSTD_compressBound(data[i].size()));
        const std::size_t got = ZSTD_compress(packed[i].data(), packed[i].size(), data[i].data(), data[i].size(), level);
        if (ZSTD_isError(got))
            return f.set(OutOfMemory, "the file could not be packed");
        packed[i].resize(got);
        put64(out, got);
        put64(out, data[i].size());
    }
    for (const auto& v : packed)
        out.insert(out.end(), v.begin(), v.end());
    return true;
#endif
}

} // namespace gmsplat
