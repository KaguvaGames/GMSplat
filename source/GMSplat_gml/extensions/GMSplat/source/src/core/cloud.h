// GMSplat: clouds of Gaussian splats. Files, changes, sorting, rays, and the pictures for the shader. No GameMaker in here.
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

namespace gmsplat
{

enum Code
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

enum Format
{
    Auto = 0,
    Ply = 1,
    Splat = 2,
    Spz = 3
};

struct Fail
{
    int code = Ok;
    std::string message;
    bool set(int c, std::string m)
    {
        code = c;
        message = std::move(m);
        return false;
    }
};

constexpr std::size_t kMostSplats = std::size_t{1} << 24; // their numbers go through 3 bytes of a texture

struct Quat
{
    float w = 1, x = 0, y = 0, z = 0;
};

// The outer boxes of groups of splats, for rays
struct Tree
{
    struct Node
    {
        float low[3], high[3];
        std::uint32_t first = 0, count = 0; // count 0: `first` is the first of two children
    };
    std::vector<Node> nodes;
    std::vector<std::uint32_t> order;
};

struct Cloud
{
    std::vector<float> position; // 3 for each splat
    std::vector<float> size;     // 3 for each: natural logarithms of the standard deviations
    std::vector<Quat> turn;
    std::vector<std::uint32_t> colour; // red in the lowest byte, then green, blue, and how solid it is
    int format = Auto;                 // of the file it came from
    int degree = 0;                    // of its spherical harmonics (they are not kept)
    std::uint32_t version = 0;         // counts the changes

    std::size_t count() const { return colour.size(); }
    void resize(std::size_t n);
    void changed();

    // measured when first asked for, by the game's thread
    void measure() const;
    mutable bool measured = false;
    mutable float low[3]{}, high[3]{}; // of the centres
    mutable float focus[4]{};          // the middle of the densest part, and how far 90 of 100 splats reach from it
    mutable float sizeLow = 0, sizeHigh = 0;
    mutable std::shared_ptr<Tree> tree;
};

bool readCloud(const unsigned char* p, std::size_t n, int format, Cloud& c, Fail& f, const std::atomic<bool>* stop = nullptr);
bool writeCloud(const Cloud& c, int format, int level, std::vector<unsigned char>& out, Fail& f);
bool inflateGzip(const unsigned char* p, std::size_t n, std::size_t most, std::vector<unsigned char>& out, Fail& f);

// m: GameMaker's matrix (row vectors, 16 numbers). Turns, moves, mirrors, and one scale for all axes
bool transformCloud(Cloud& c, const double* m, Fail& f);
std::size_t cropBox(Cloud& c, const float* low, const float* high, bool inside);
std::size_t cropBall(Cloud& c, const float* middle, float radius, bool inside);
std::size_t removeFaint(Cloud& c, int least);
std::size_t reduceTo(Cloud& c, std::size_t most);
void appendCloud(Cloud& c, const Cloud& other);

struct Hit
{
    double distance = -1;
    std::uint32_t colour = 0;
};
// The first place where the ray has met `solid` (0 to 1) of what stops light
Hit castRay(const Cloud& c, const double* from, const double* direction, double most, double solid);

// The texture: 5 pixels for each splat (tools and shader: docs/HANDOFF.md)
void textureSize(std::size_t count, int most, int& w, int& h);
bool writeTexture(const Cloud& c, int w, int h, unsigned char* out);

struct View
{
    float depth[4]{}; // depth = x*a + y*b + z*c + d, larger is farther
    float clip[16]{}; // world * view * projection, row vectors
    float margin = 1; // how much larger the splats are drawn
    bool cull = true;
};
// The numbers of the visible splats, the farthest first
void sortCloud(const Cloud& c, const View& v, std::vector<std::uint32_t>& out);

} // namespace gmsplat
