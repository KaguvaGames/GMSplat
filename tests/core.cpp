// The C++ alone: bash tests/run.sh   (extra files to read as arguments)
#include "cloud.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iterator>
#include <random>
using namespace gmsplat;
static int passed = 0, failed = 0;
static void check(bool ok, const char* what) { ok ? passed++ : failed++; if (!ok) std::printf("FAILED %s\n", what); }
static double now() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
// the 6 numbers of a splat's shape
static void shape(const Cloud& c, std::size_t i, double* o)
{
    const Quat q = c.turn[i];
    const double x = q.x, y = q.y, z = q.z, w = q.w;
    const double r[3][3] = {{1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)}, {2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)}, {2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)}};
    int k = 0;
    for (int a = 0; a < 3; a++) for (int b = a; b < 3; b++) { o[k] = 0; for (int e = 0; e < 3; e++) o[k] += r[a][e] * r[b][e] * std::exp(2 * double(c.size[i * 3 + size_t(e)])); k++; }
}
static double differ(const Cloud& a, const Cloud& b, double& place, int& colour)
{
    double worst = 0; place = 0; colour = 0;
    for (std::size_t i = 0; i < a.count(); i++)
    {
        double x[6], y[6]; shape(a, i, x); shape(b, i, y);
        const double big = std::max(x[0], std::max(x[3], x[5]));
        for (int k = 0; k < 6; k++) worst = std::max(worst, std::fabs(x[k] - y[k]) / big);
        for (std::size_t k = 0; k < 3; k++) place = std::max(place, double(std::fabs(a.position[i * 3 + k] - b.position[i * 3 + k])));
        for (int k = 0; k < 32; k += 8) colour = std::max(colour, std::abs(int((a.colour[i] >> k) & 255) - int((b.colour[i] >> k) & 255)));
    }
    return worst;
}
int main(int argc, char** argv)
{
    std::mt19937 rng(7);
    const auto rnd = [&](float a, float b) { return a + (b - a) * float(rng() % 100001) / 100000; };
    Cloud c; c.resize(5000);
    for (std::size_t i = 0; i < 5000; i++)
    {
        for (std::size_t a = 0; a < 3; a++) { c.position[i * 3 + a] = rnd(-10, 10); c.size[i * 3 + a] = rnd(-5, 0); }
        Quat q{rnd(-1, 1), rnd(-1, 1), rnd(-1, 1), rnd(-1, 1)}; const float l = std::sqrt(q.w * q.w + q.x * q.x + q.y * q.y + q.z * q.z);
        c.turn[i] = {q.w / l, q.x / l, q.y / l, q.z / l}; c.colour[i] = std::uint32_t(rng());
    }
    c.changed();
    Fail f; std::vector<unsigned char> file; double place; int colour;
    for (int format : {int(Splat), int(Spz)})
    {
        check(writeCloud(c, format, 9, file, f), "write"); Cloud d;
        check(readCloud(file.data(), file.size(), Auto, d, f) && d.count() == 5000 && d.format == format, "read back");
        const double s = differ(c, d, place, colour);
        std::printf("format %d: %zu bytes, shape %.4f, place %.6f, colour %d\n", format, file.size(), s, place, colour);
        check(s < 0.12 && place < 0.0003 && colour <= 2, "the same splats");
        int crashes = 0; // damaged files: an answer, never a crash
        for (int k = 0; k < 400; k++) { auto bad = file; for (int j = 0; j < 4; j++) bad[rng() % std::min<std::size_t>(bad.size(), j < 2 ? 112 : bad.size())] = (unsigned char)(rng()); if (k % 3 == 0) bad.resize(rng() % bad.size()); std::vector<unsigned char> exact(bad.begin(), bad.end()); Cloud e; Fail g; readCloud(exact.data(), exact.size(), Auto, e, g) ? 0 : crashes++; }
        check(crashes > 0, "damaged files are refused");
    }
    {   // a .ply as training programs write it; and the turn of the file's axes: y down -> z up
        std::string h = "ply\nformat binary_little_endian 1.0\nelement vertex 2\n";
        for (const char* n : {"x","y","z","nx","ny","nz","f_dc_0","f_dc_1","f_dc_2","opacity","scale_0","scale_1","scale_2","rot_0","rot_1","rot_2","rot_3"}) h += std::string("property float ") + n + "\n";
        h += "end_header\n"; std::vector<unsigned char> p(h.begin(), h.end());
        for (int i = 0; i < 2; i++) for (float v : {1.F, 2.F, 3.F, 0.F, 0.F, 0.F, 0.F, 1.F, -1.F, 0.F, -1.F, -2.F, -3.F, 2.F, 0.F, 0.F, 0.F}) { unsigned char b[4]; std::memcpy(b, &v, 4); p.insert(p.end(), b, b + 4); }
        Cloud d; check(readCloud(p.data(), p.size(), Auto, d, f) && d.count() == 2 && d.format == Ply, "ply");
        check(d.position[0] == 1 && d.position[1] == 3 && d.position[2] == -2, "ply: z up");
        double s[6]; shape(d, 0, s); check(std::fabs(s[0] - std::exp(-2.0)) < 1e-4 && std::fabs(s[3] - std::exp(-6.0)) < 1e-4 && std::fabs(s[5] - std::exp(-4.0)) < 1e-4, "ply: shapes turn too");
        check((d.colour[0] >> 24) == 128 && (d.colour[0] & 255) == 128, "ply: colour");
        for (int k = 0; k < 600; k++) { auto bad = p; for (int j = 0; j < 3; j++) bad[rng() % h.size()] = (unsigned char)(32 + rng() % 90); std::vector<unsigned char> e(bad.begin(), bad.end() - (k % 5)); Cloud x; Fail g; readCloud(e.data(), e.size(), Ply, x, g); }
    }
    {   // turns, mirrors: applied to splats or to their shapes must be the same
        for (int mirror = 0; mirror < 2; mirror++)
        {
            Cloud d = c; const double a = 0.7, s = 2, k = mirror ? -1 : 1; const double m[16] = {s * std::cos(a), s * std::sin(a), 0, 0, -s * std::sin(a) * k, s * std::cos(a) * k, 0, 0, 0, 0, s, 0, 5, 6, 7, 1};
            check(transformCloud(d, m, f), "transform"); double worst = 0;
            for (std::size_t i = 0; i < 500; i++) { double x[6], y[6]; shape(c, i, x); shape(d, i, y); const double t[3][3] = {{x[0], x[1], x[2]}, {x[1], x[3], x[4]}, {x[2], x[4], x[5]}}; int q = 0;
                for (int u = 0; u < 3; u++) for (int v = u; v < 3; v++) { double w = 0; for (int g = 0; g < 3; g++) for (int h = 0; h < 3; h++) w += m[g * 4 + u] * t[g][h] * m[h * 4 + v]; worst = std::max(worst, std::fabs(w - y[q]) / (std::fabs(y[0]) + y[3] + y[5])); q++; } }
            std::printf("transform %d: %.7f\n", mirror, worst); check(worst < 1e-4, "shapes after a transform");
        }
        const double m[16] = {1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1}; Cloud d = c; check(!transformCloud(d, m, f) && f.code == InvalidArgument, "uneven scale is refused"); f = {};
    }
    {   Cloud d = c; const float low[3] = {-5, -5, -5}, high[3] = {5, 5, 5}; const auto a = cropBox(d, low, high, true); Cloud e = c; const auto b = cropBox(e, low, high, false); check(a + b == 5000 && d.count() + e.count() == 5000, "crop");
        appendCloud(d, e); check(d.count() == 5000, "append"); check(reduceTo(d, 1000) == 4000 && d.count() == 1000, "reduce"); check(removeFaint(d, 256) == 1000 && d.count() == 0, "faint"); d.measure(); std::vector<std::uint32_t> o; sortCloud(d, View{}, o); check(o.empty(), "empty"); }
    {   View v; v.cull = false; v.depth[1] = 1; std::vector<std::uint32_t> o; sortCloud(c, v, o); bool ok = o.size() == 5000; for (std::size_t i = 1; i < o.size(); i++) ok &= c.position[o[i - 1] * 3 + 1] >= c.position[o[i] * 3 + 1] - 0.00001F; check(ok, "order"); auto s = o; std::sort(s.begin(), s.end()); ok = true; for (std::size_t i = 0; i < s.size(); i++) ok &= s[i] == i; check(ok, "everyone once"); }
    {   int w, h; textureSize(885516, 4096, w, h); std::printf("texture %d x %d\n", w, h); check(w == 4080 && h == 1086, "texture size"); textureSize(5000000, 4096, w, h); check(w == 0, "too large"); textureSize(5000000, 16384, w, h); check(w == 8160, "large"); textureSize(1, 2048, w, h); check(w == 2040 && h == 1, "small"); }
    {   Cloud w; w.resize(400); for (std::size_t i = 0; i < 400; i++) { w.position[i * 3] = float(i % 20); w.position[i * 3 + 1] = float(i / 20); w.position[i * 3 + 2] = 3; w.size[i * 3] = w.size[i * 3 + 1] = 0; w.size[i * 3 + 2] = -5; w.colour[i] = 0xFF00FF00U; } w.changed();
        const double from[3] = {10, 10, 10}, down[3] = {0, 0, -2}, up[3] = {0, 0, 1}; const Hit h = castRay(w, from, down, 100, 0.5); check(std::fabs(h.distance - 7) < 0.01, "ray"); check(castRay(w, from, up, 100, 0.5).distance < 0 && castRay(w, from, down, 6, 0.5).distance < 0, "ray that misses"); }
    for (int i = 1; i < argc; i++)
    {
        std::ifstream in(argv[i], std::ios::binary); std::vector<unsigned char> b((std::istreambuf_iterator<char>(in)), {}); Cloud d; double t = now(); const bool ok = readCloud(b.data(), b.size(), Auto, d, f); t = now() - t; check(ok, argv[i]);
        if (!ok) { std::printf("%s\n", f.message.c_str()); continue; }
        d.measure(); std::printf("%s: %zu splats, format %d, degree %d, read in %.0f ms; box %.1f %.1f %.1f to %.1f %.1f %.1f, middle %.2f %.2f %.2f, radius %.2f\n", argv[i], d.count(), d.format, d.degree, t, d.low[0], d.low[1], d.low[2], d.high[0], d.high[1], d.high[2], d.focus[0], d.focus[1], d.focus[2], d.focus[3]);
        View v; v.cull = false; v.depth[0] = 0.6F; v.depth[1] = 0.8F; std::vector<std::uint32_t> o; t = now(); for (int k = 0; k < 10; k++) sortCloud(d, v, o); std::printf("  sort %.1f ms", (now() - t) / 10);
        const double from[3] = {d.focus[0], d.focus[1], d.focus[2] + d.focus[3]}, down[3] = {0, 0, -1}; t = now(); Hit h = castRay(d, from, down, 1000, 0.5); std::printf(", first ray %.0f ms", now() - t); t = now(); for (int k = 0; k < 1000; k++) h = castRay(d, from, down, 1000, 0.5); std::printf(", then %.4f ms (hit %.2f)", (now() - t) / 1000, h.distance);
        int w, x; textureSize(d.count(), 4096, w, x); if (w) { std::vector<unsigned char> tex(size_t(w) * size_t(x) * 4); t = now(); writeTexture(d, w, x, tex.data()); std::printf(", texture %.0f ms", now() - t); }
        t = now(); writeCloud(d, Spz, 12, file, f); std::printf(", .spz %.1f MB in %.0f ms\n", double(file.size()) / 1e6, now() - t);
    }
    std::printf("%d passed, %d failed\n", passed, failed);
    return failed != 0;
}
