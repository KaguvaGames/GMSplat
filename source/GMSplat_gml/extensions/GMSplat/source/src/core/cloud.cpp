// What happens to clouds after loading: changes, measures, rays, textures, sorting
#include "cloud.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>

namespace gmsplat
{

void Cloud::resize(std::size_t n)
{
    position.resize(n * 3);
    size.resize(n * 3);
    turn.resize(n);
    colour.resize(n);
}
void Cloud::changed()
{
    version++;
    measured = false;
    tree.reset();
}

namespace
{

float middleOf(std::vector<float>& v, double part)
{
    if (v.empty())
        return 0;
    const auto at = static_cast<std::ptrdiff_t>(static_cast<double>(v.size() - 1) * part);
    std::nth_element(v.begin(), v.begin() + at, v.end());
    return v[static_cast<std::size_t>(at)];
}

template <typename Keep> std::size_t filter(Cloud& c, Keep&& keep)
{
    const std::size_t n = c.count();
    std::size_t k = 0;
    for (std::size_t i = 0; i < n; i++)
    {
        if (!keep(i))
            continue;
        if (k != i)
        {
            for (std::size_t a = 0; a < 3; a++)
            {
                c.position[k * 3 + a] = c.position[i * 3 + a];
                c.size[k * 3 + a] = c.size[i * 3 + a];
            }
            c.turn[k] = c.turn[i];
            c.colour[k] = c.colour[i];
        }
        k++;
    }
    if (k != n)
    {
        c.resize(k);
        c.changed();
    }
    return n - k;
}

Quat multiply(const Quat& a, const Quat& b)
{
    return {a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z, a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
            a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x, a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w};
}
void axesOf(const Quat& q, float* r) // columns: where the splat's own x, y and z point
{
    const float x = q.x, y = q.y, z = q.z, w = q.w;
    r[0] = 1 - 2 * (y * y + z * z);
    r[1] = 2 * (x * y + z * w);
    r[2] = 2 * (x * z - y * w);
    r[3] = 2 * (x * y - z * w);
    r[4] = 1 - 2 * (x * x + z * z);
    r[5] = 2 * (y * z + x * w);
    r[6] = 2 * (x * z + y * w);
    r[7] = 2 * (y * z - x * w);
    r[8] = 1 - 2 * (x * x + y * y);
}
Quat quatOf(const double* r) // r: columns, a pure turn
{
    double w, x, y, z;
    const double t = r[0] + r[4] + r[8];
    if (t > 0)
    {
        const double s = std::sqrt(t + 1) * 2;
        w = s / 4;
        x = (r[5] - r[7]) / s;
        y = (r[6] - r[2]) / s;
        z = (r[1] - r[3]) / s;
    }
    else if (r[0] > r[4] && r[0] > r[8])
    {
        const double s = std::sqrt(1 + r[0] - r[4] - r[8]) * 2;
        w = (r[5] - r[7]) / s;
        x = s / 4;
        y = (r[3] + r[1]) / s;
        z = (r[6] + r[2]) / s;
    }
    else if (r[4] > r[8])
    {
        const double s = std::sqrt(1 + r[4] - r[0] - r[8]) * 2;
        w = (r[6] - r[2]) / s;
        x = (r[3] + r[1]) / s;
        y = s / 4;
        z = (r[7] + r[5]) / s;
    }
    else
    {
        const double s = std::sqrt(1 + r[8] - r[0] - r[4]) * 2;
        w = (r[1] - r[3]) / s;
        x = (r[6] + r[2]) / s;
        y = (r[7] + r[5]) / s;
        z = s / 4;
    }
    return {static_cast<float>(w), static_cast<float>(x), static_cast<float>(y), static_cast<float>(z)};
}

} // namespace

void Cloud::measure() const
{
    if (measured)
        return;
    measured = true;
    const std::size_t n = count();
    for (int a = 0; a < 3; a++)
        low[a] = high[a] = 0;
    focus[0] = focus[1] = focus[2] = focus[3] = 0;
    sizeLow = sizeHigh = 0;
    if (n == 0)
        return;
    sizeLow = sizeHigh = size[0];
    for (std::size_t a = 0; a < 3; a++)
        low[a] = high[a] = position[a];
    for (std::size_t i = 0; i < n; i++)
        for (std::size_t a = 0; a < 3; a++)
        {
            low[a] = std::min(low[a], position[i * 3 + a]);
            high[a] = std::max(high[a], position[i * 3 + a]);
            sizeLow = std::min(sizeLow, size[i * 3 + a]);
            sizeHigh = std::max(sizeHigh, size[i * 3 + a]);
        }
    const std::size_t step = n / 100000 + 1; // enough of them for a middle
    std::vector<float> v;
    v.reserve(n / step + 1);
    for (std::size_t a = 0; a < 3; a++)
    {
        v.clear();
        for (std::size_t i = 0; i < n; i += step)
            v.push_back(position[i * 3 + a]);
        focus[a] = middleOf(v, 0.5);
    }
    v.clear();
    for (std::size_t i = 0; i < n; i += step)
    {
        const float x = position[i * 3] - focus[0], y = position[i * 3 + 1] - focus[1], z = position[i * 3 + 2] - focus[2];
        v.push_back(std::sqrt(x * x + y * y + z * z));
    }
    focus[3] = middleOf(v, 0.9);
}

bool transformCloud(Cloud& c, const double* m, Fail& f)
{
    for (int i = 0; i < 16; i++)
        if (!std::isfinite(m[i]))
            return f.set(InvalidArgument, "the matrix has a number that is none");
    double r[9], len[3];
    for (int a = 0; a < 3; a++)
    {
        len[a] = std::sqrt(m[a * 4] * m[a * 4] + m[a * 4 + 1] * m[a * 4 + 1] + m[a * 4 + 2] * m[a * 4 + 2]);
        if (!(len[a] > 1e-9))
            return f.set(InvalidArgument, "the matrix makes everything flat");
        for (int b = 0; b < 3; b++)
            r[a * 3 + b] = m[a * 4 + b] / len[a];
    }
    const double s = (len[0] + len[1] + len[2]) / 3;
    const auto dot = [&](int a, int b) { return std::fabs(r[a * 3] * r[b * 3] + r[a * 3 + 1] * r[b * 3 + 1] + r[a * 3 + 2] * r[b * 3 + 2]); };
    if (std::fabs(len[0] - s) > s * 0.001 || std::fabs(len[1] - s) > s * 0.001 || std::fabs(len[2] - s) > s * 0.001 || dot(0, 1) > 0.001 || dot(0, 2) > 0.001 || dot(1, 2) > 0.001)
        return f.set(InvalidArgument, "a cloud can only be scaled the same along all axes");
    const double det = r[0] * (r[4] * r[8] - r[5] * r[7]) - r[1] * (r[3] * r[8] - r[5] * r[6]) + r[2] * (r[3] * r[7] - r[4] * r[6]);
    // A splat looks the same from both ends, so a mirror is a turn of its axes with all signs changed
    if (det < 0)
        for (double& v : r)
            v = -v;
    const Quat q = quatOf(r);
    const auto grow = static_cast<float>(std::log(s));
    const std::size_t n = c.count();
    for (std::size_t i = 0; i < n; i++)
    {
        float* p = &c.position[i * 3];
        const double x = p[0], y = p[1], z = p[2];
        for (int a = 0; a < 3; a++)
            p[a] = static_cast<float>(x * m[a] + y * m[4 + a] + z * m[8 + a] + m[12 + a]);
        for (std::size_t a = 0; a < 3; a++)
            c.size[i * 3 + a] += grow;
        c.turn[i] = multiply(q, c.turn[i]);
    }
    c.changed();
    return true;
}

std::size_t cropBox(Cloud& c, const float* low, const float* high, bool inside)
{
    return filter(c, [&](std::size_t i) {
        const float* p = &c.position[i * 3];
        return (p[0] >= low[0] && p[1] >= low[1] && p[2] >= low[2] && p[0] <= high[0] && p[1] <= high[1] && p[2] <= high[2]) == inside;
    });
}
std::size_t cropBall(Cloud& c, const float* m, float radius, bool inside)
{
    return filter(c, [&](std::size_t i) {
        const float x = c.position[i * 3] - m[0], y = c.position[i * 3 + 1] - m[1], z = c.position[i * 3 + 2] - m[2];
        return (x * x + y * y + z * z <= radius * radius) == inside;
    });
}
std::size_t removeFaint(Cloud& c, int least)
{
    return filter(c, [&](std::size_t i) { return static_cast<int>(c.colour[i] >> 24) >= least; });
}
std::size_t reduceTo(Cloud& c, std::size_t most)
{
    const std::size_t n = c.count();
    if (n <= most)
        return 0;
    // What a splat adds to the picture: how solid it is, times the area of its two longest axes
    std::vector<float> worth(n);
    for (std::size_t i = 0; i < n; i++)
    {
        const float a = c.size[i * 3], b = c.size[i * 3 + 1], d = c.size[i * 3 + 2];
        worth[i] = std::log(static_cast<float>(c.colour[i] >> 24) + 0.5F) + a + b + d - std::min(a, std::min(b, d));
    }
    std::vector<std::uint32_t> order(n);
    for (std::size_t i = 0; i < n; i++)
        order[i] = static_cast<std::uint32_t>(i);
    const auto better = [&](std::uint32_t a, std::uint32_t b) { return worth[a] != worth[b] ? worth[a] > worth[b] : a < b; };
    std::nth_element(order.begin(), order.begin() + static_cast<std::ptrdiff_t>(most), order.end(), better);
    std::vector<bool> keep(n);
    for (std::size_t i = 0; i < most; i++)
        keep[order[i]] = true;
    return filter(c, [&](std::size_t i) { return static_cast<bool>(keep[i]); });
}
void appendCloud(Cloud& c, const Cloud& o)
{
    const std::size_t n = o.count(), at = c.count(); // `o` may be `c`
    c.resize(at + n);
    std::copy_n(o.position.begin(), n * 3, c.position.begin() + static_cast<std::ptrdiff_t>(at * 3));
    std::copy_n(o.size.begin(), n * 3, c.size.begin() + static_cast<std::ptrdiff_t>(at * 3));
    std::copy_n(o.turn.begin(), n, c.turn.begin() + static_cast<std::ptrdiff_t>(at));
    std::copy_n(o.colour.begin(), n, c.colour.begin() + static_cast<std::ptrdiff_t>(at));
    c.changed();
}

// ----------------------------------------------------------------------------------------------------------------- rays

namespace
{

constexpr float kReach = 2.5F; // standard deviations: beyond them a splat stops less than 5 % of its middle

void buildTree(const Cloud& c, Tree& t)
{
    const std::size_t n = c.count();
    t.order.resize(n);
    std::vector<float> reach(n);
    for (std::size_t i = 0; i < n; i++)
    {
        t.order[i] = static_cast<std::uint32_t>(i);
        reach[i] = kReach * std::exp(std::max(c.size[i * 3], std::max(c.size[i * 3 + 1], c.size[i * 3 + 2])));
    }
    struct Part
    {
        std::uint32_t node, first, count;
    };
    std::vector<Part> open;
    t.nodes.clear();
    t.nodes.emplace_back();
    open.push_back({0, 0, static_cast<std::uint32_t>(n)});
    while (!open.empty())
    {
        const Part p = open.back();
        open.pop_back();
        Tree::Node node;
        float mid[3][2];
        for (int a = 0; a < 3; a++)
        {
            node.low[a] = mid[a][0] = std::numeric_limits<float>::max();
            node.high[a] = mid[a][1] = -std::numeric_limits<float>::max();
        }
        for (std::uint32_t k = p.first; k < p.first + p.count; k++)
        {
            const std::uint32_t i = t.order[k];
            for (int a = 0; a < 3; a++)
            {
                const float v = c.position[i * std::size_t{3} + static_cast<std::size_t>(a)];
                node.low[a] = std::min(node.low[a], v - reach[i]);
                node.high[a] = std::max(node.high[a], v + reach[i]);
                mid[a][0] = std::min(mid[a][0], v);
                mid[a][1] = std::max(mid[a][1], v);
            }
        }
        int axis = 0;
        for (int a = 1; a < 3; a++)
            if (mid[a][1] - mid[a][0] > mid[axis][1] - mid[axis][0])
                axis = a;
        node.first = p.first;
        node.count = p.count;
        if (p.count > 8 && mid[axis][1] > mid[axis][0])
        {
            const std::uint32_t half = p.count / 2;
            const auto b = t.order.begin() + static_cast<std::ptrdiff_t>(p.first);
            std::nth_element(b, b + static_cast<std::ptrdiff_t>(half), b + static_cast<std::ptrdiff_t>(p.count), [&](std::uint32_t x, std::uint32_t y) {
                return c.position[x * std::size_t{3} + static_cast<std::size_t>(axis)] < c.position[y * std::size_t{3} + static_cast<std::size_t>(axis)];
            });
            node.first = static_cast<std::uint32_t>(t.nodes.size());
            node.count = 0;
            t.nodes.emplace_back();
            t.nodes.emplace_back();
            open.push_back({node.first, p.first, half});
            open.push_back({node.first + 1, p.first + half, p.count - half});
        }
        t.nodes[p.node] = node;
    }
}

} // namespace

Hit castRay(const Cloud& c, const double* from, const double* direction, double most, double solid)
{
    Hit out;
    const double length = std::sqrt(direction[0] * direction[0] + direction[1] * direction[1] + direction[2] * direction[2]);
    if (c.count() == 0 || !(length > 0) || !(most > 0))
        return out;
    if (!c.tree)
    {
        c.tree = std::make_shared<Tree>();
        buildTree(c, *c.tree);
    }
    double d[3], inverse[3];
    for (int a = 0; a < 3; a++)
    {
        d[a] = direction[a] / length;
        inverse[a] = 1 / (std::fabs(d[a]) < 1e-12 ? 1e-12 : d[a]);
    }
    struct Met
    {
        double at, stops;
        std::uint32_t i;
    };
    std::vector<Met> met;
    std::vector<std::uint32_t> open{0};
    while (!open.empty())
    {
        const Tree::Node& node = c.tree->nodes[open.back()];
        open.pop_back();
        double near = 0, far = most;
        for (int a = 0; a < 3; a++)
        {
            const double x = (node.low[a] - from[a]) * inverse[a], y = (node.high[a] - from[a]) * inverse[a];
            near = std::max(near, std::min(x, y));
            far = std::min(far, std::max(x, y));
        }
        if (near > far)
            continue;
        if (node.count == 0)
        {
            open.push_back(node.first);
            open.push_back(node.first + 1);
            continue;
        }
        for (std::uint32_t k = node.first; k < node.first + node.count; k++)
        {
            const std::size_t i = c.tree->order[k];
            float r[9];
            axesOf(c.turn[i], r);
            // in the splat's own space it is a ball of size 1: the place of the ray nearest to its middle
            double o[3], e[3], oe = 0, ee = 0;
            for (std::size_t a = 0; a < 3; a++)
            {
                const double s = std::exp(-static_cast<double>(c.size[i * 3 + a]));
                o[a] = e[a] = 0;
                for (std::size_t b = 0; b < 3; b++)
                {
                    o[a] += (from[b] - static_cast<double>(c.position[i * 3 + b])) * static_cast<double>(r[a * 3 + b]) * s;
                    e[a] += d[b] * static_cast<double>(r[a * 3 + b]) * s;
                }
                oe += o[a] * e[a];
                ee += e[a] * e[a];
            }
            const double at = -oe / ee;
            if (!(at >= 0 && at <= most))
                continue;
            double q = 0;
            for (int a = 0; a < 3; a++)
                q += (o[a] + e[a] * at) * (o[a] + e[a] * at);
            if (q > static_cast<double>(kReach * kReach))
                continue;
            met.push_back({at, static_cast<double>(c.colour[i] >> 24) / 255 * std::exp(-q / 2), static_cast<std::uint32_t>(i)});
        }
    }
    std::sort(met.begin(), met.end(), [](const Met& a, const Met& b) { return a.at != b.at ? a.at < b.at : a.i < b.i; });
    double left = 1;
    for (const Met& m : met)
    {
        left *= 1 - m.stops;
        if (1 - left >= solid)
        {
            out.distance = m.at;
            out.colour = c.colour[m.i];
            break;
        }
    }
    return out;
}

// ------------------------------------------------------------------------------------------------------------- texture

void textureSize(std::size_t count, int most, int& w, int& h)
{
    w = h = 0;
    for (const int width : {2040, 4080, 8160})
    {
        const std::size_t rows = (std::max<std::size_t>(count, 1) + static_cast<std::size_t>(width / 5) - 1) / static_cast<std::size_t>(width / 5);
        if (width > most || rows > static_cast<std::size_t>(most))
            continue;
        if (width < 8160 && rows > static_cast<std::size_t>(width) && width * 2 <= most)
            continue; // nearer to a square
        w = width;
        h = static_cast<int>(rows);
        return;
    }
}

bool writeTexture(const Cloud& c, int w, int h, unsigned char* out)
{
    c.measure();
    const std::size_t n = c.count(), across = static_cast<std::size_t>(w / 5);
    if (w < 5 || n > across * static_cast<std::size_t>(h))
        return false;
    std::memset(out, 0, static_cast<std::size_t>(w) * static_cast<std::size_t>(h) * 4);
    double scale[3];
    for (int a = 0; a < 3; a++)
        scale[a] = c.high[a] > c.low[a] ? 16777215.0 / (static_cast<double>(c.high[a]) - static_cast<double>(c.low[a])) : 0;
    const float range = c.sizeHigh > c.sizeLow ? 255.0F / (c.sizeHigh - c.sizeLow) : 0;
    for (std::size_t i = 0; i < n; i++)
    {
        unsigned char* p = out + ((i / across) * static_cast<std::size_t>(w) + (i % across) * 5) * 4;
        for (std::size_t a = 0; a < 3; a++)
        {
            const auto v = static_cast<std::uint32_t>((static_cast<double>(c.position[i * 3 + a]) - static_cast<double>(c.low[a])) * scale[a] + 0.5);
            p[a * 4] = static_cast<unsigned char>(v);
            p[a * 4 + 1] = static_cast<unsigned char>(v >> 8);
            p[a * 4 + 2] = static_cast<unsigned char>(v >> 16);
            p[a * 4 + 3] = static_cast<unsigned char>((c.size[i * 3 + a] - c.sizeLow) * range + 0.5F);
        }
        const Quat& q = c.turn[i];
        const float v[4] = {q.x, q.y, q.z, q.w};
        for (int a = 0; a < 4; a++)
            p[12 + a] = static_cast<unsigned char>(std::min(255.0F, std::max(0.0F, v[a] * 127.0F + 128.0F)));
        for (int a = 0; a < 4; a++)
            p[16 + a] = static_cast<unsigned char>(c.colour[i] >> (a * 8));
    }
    return true;
}

// ------------------------------------------------------------------------------------------------------------- sorting

void sortCloud(const Cloud& c, const View& v, std::vector<std::uint32_t>& out)
{
    const std::size_t n = c.count();
    out.clear();
    if (n == 0)
        return;
    std::vector<float> depth;
    depth.reserve(n);
    out.reserve(n);
    const float* m = v.clip;
    // how much a length grows on its way to clip space
    const float gx = std::sqrt(m[0] * m[0] + m[4] * m[4] + m[8] * m[8]), gy = std::sqrt(m[1] * m[1] + m[5] * m[5] + m[9] * m[9]);
    const float gw = std::sqrt(m[3] * m[3] + m[7] * m[7] + m[11] * m[11]);
    float low = std::numeric_limits<float>::max(), high = -low;
    for (std::size_t i = 0; i < n; i++)
    {
        const float x = c.position[i * 3], y = c.position[i * 3 + 1], z = c.position[i * 3 + 2];
        if (v.cull)
        {
            const float w = x * m[3] + y * m[7] + z * m[11] + m[15];
            const float r = 3 * v.margin * std::exp(std::max(c.size[i * 3], std::max(c.size[i * 3 + 1], c.size[i * 3 + 2])));
            if (w <= 0)
                continue;
            const float edge = w * 1.1F + r * gw; // a little more: the camera moves on while this runs
            if (std::fabs(x * m[0] + y * m[4] + z * m[8] + m[12]) > edge + r * gx || std::fabs(x * m[1] + y * m[5] + z * m[9] + m[13]) > edge + r * gy)
                continue;
        }
        const float d = x * v.depth[0] + y * v.depth[1] + z * v.depth[2] + v.depth[3];
        low = std::min(low, d);
        high = std::max(high, d);
        depth.push_back(d);
        out.push_back(static_cast<std::uint32_t>(i));
    }
    const std::size_t k = out.size();
    if (k < 2 || !(high > low))
        return;
    // two rounds of 11 bits, the farthest first
    constexpr std::uint32_t kBits = 11, kSlots = 1U << kBits;
    const double scale = static_cast<double>((1U << (kBits * 2)) - 1) / (static_cast<double>(high) - static_cast<double>(low));
    std::vector<std::uint32_t> key(k), otherKey(k), other(k);
    std::vector<std::uint32_t> first(kSlots + 1), second(kSlots + 1);
    for (std::size_t i = 0; i < k; i++)
    {
        key[i] = static_cast<std::uint32_t>((static_cast<double>(high) - static_cast<double>(depth[i])) * scale);
        first[(key[i] & (kSlots - 1)) + 1]++;
        second[(key[i] >> kBits) + 1]++;
    }
    for (std::uint32_t i = 0; i < kSlots; i++)
    {
        first[i + 1] += first[i];
        second[i + 1] += second[i];
    }
    for (std::size_t i = 0; i < k; i++)
    {
        const std::uint32_t at = first[key[i] & (kSlots - 1)]++;
        otherKey[at] = key[i];
        other[at] = out[i];
    }
    for (std::size_t i = 0; i < k; i++)
        out[second[otherKey[i] >> kBits]++] = other[i];
}

} // namespace gmsplat
