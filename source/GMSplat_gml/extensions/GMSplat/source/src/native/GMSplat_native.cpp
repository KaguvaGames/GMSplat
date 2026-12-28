// GMSplat extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMSplat_native.h"

#include "cloud.h"
#include "web.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstring>
#include <deque>
#include <functional>
#include <map>
#include <memory>
#include <new>
#include <optional>
#include <stdexcept>

#if !defined(__EMSCRIPTEN__)
#include <condition_variable>
#include <mutex>
#include <thread>
#endif
#if defined(_WIN32)
#include <d3d11.h>
#endif

using namespace gmsplat;
using gm::wire::GMBuffer;
using gm::wire::GMFunction;

#define GMSPLAT_VERSION "1.0.0"

namespace
{

using CloudPtr = std::shared_ptr<Cloud>;

// Only the game's thread touches these
int gErrorCode = Ok;
std::string gError;
std::map<double, CloudPtr> gClouds;
double gNext = 1;
std::vector<unsigned char> gHeld;

int bad(int code, std::string message)
{
    gErrorCode = code;
    gError = std::move(message);
    return code;
}
int bad(const Fail& f) { return bad(f.code, f.message); }
int good(int value = Ok)
{
    gErrorCode = Ok;
    gError.clear();
    return value;
}
double good(double value)
{
    good();
    return value;
}

// Runs f; memory that runs out becomes an error
template <typename F> double careful(F&& f)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        return static_cast<double>(f());
    }
    catch (const std::bad_alloc&)
    {
        return bad(OutOfMemory, "not enough memory");
    }
    catch (const std::length_error&)
    {
        return bad(OutOfMemory, "not enough memory");
    }
#else
    return static_cast<double>(f());
#endif
}

// ---------------------------------------------------------------------------------------------------------------------
// Work in the background: one thread that loads, one that sorts, so that a scan that loads does not stop the picture
// ---------------------------------------------------------------------------------------------------------------------

class Worker
{
public:
    ~Worker() { stop(); }
#if defined(__EMSCRIPTEN__) // no threads: now
    void add(std::function<void()> job) { job(); }
    void stop() {}
#else
    void add(std::function<void()> job)
    {
        const std::lock_guard<std::mutex> lock(mutex_);
        jobs_.push_back(std::move(job));
        if (!thread_.joinable())
        {
            quit_ = false;
            thread_ = std::thread([this] { run(); });
        }
        wake_.notify_one();
    }
    // Finishes the job it is doing and forgets the others
    void stop()
    {
        {
            const std::lock_guard<std::mutex> lock(mutex_);
            quit_ = true;
            jobs_.clear();
        }
        wake_.notify_one();
        if (thread_.joinable())
            thread_.join();
    }

private:
    void run()
    {
        for (;;)
        {
            std::function<void()> job;
            {
                std::unique_lock<std::mutex> lock(mutex_);
                wake_.wait(lock, [this] { return quit_ || !jobs_.empty(); });
                if (quit_)
                    return;
                job = std::move(jobs_.front());
                jobs_.pop_front();
            }
            job();
        }
    }
    std::mutex mutex_;
    std::condition_variable wake_;
    std::deque<std::function<void()>> jobs_;
    std::thread thread_;
    bool quit_ = false;
#endif
};

struct Loaded
{
    CloudPtr cloud;
    double id = 0;
};
struct Shelf // finished loads wait here for the game's thread
{
#if !defined(__EMSCRIPTEN__)
    std::mutex mutex;
#endif
    std::deque<Loaded> ready;
};

struct Sorter
{
    enum State
    {
        Idle,
        Running,
        Done
    };
    std::atomic<int> state{Idle};
    std::shared_ptr<const Cloud> cloud; // a copy is made when the game changes it meanwhile
    View view;
    std::vector<std::uint32_t> order;
    bool failed = false;
#if !defined(__EMSCRIPTEN__)
    std::mutex mutex;
    std::condition_variable finished;
#endif
};
using SorterPtr = std::shared_ptr<Sorter>;

Shelf gShelf;
std::map<double, SorterPtr> gSorters;
std::atomic<bool> gStop{false};
Worker gLoader, gSortThread; // last: they stop before what they use goes

void collect()
{
#if !defined(__EMSCRIPTEN__)
    const std::lock_guard<std::mutex> lock(gShelf.mutex);
#endif
    for (Loaded& l : gShelf.ready)
        gClouds[l.id] = std::move(l.cloud);
    gShelf.ready.clear();
}

void sortNow(Sorter& s)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        sortCloud(*s.cloud, s.view, s.order);
    }
    catch (const std::exception&)
    {
        s.order.clear();
        s.failed = true;
    }
#else
    sortCloud(*s.cloud, s.view, s.order);
#endif
#if !defined(__EMSCRIPTEN__)
    const std::lock_guard<std::mutex> lock(s.mutex);
#endif
    s.state = Sorter::Done;
#if !defined(__EMSCRIPTEN__)
    s.finished.notify_all();
#endif
}

// ---------------------------------------------------------------------------------------------------------------------
// Arguments
// ---------------------------------------------------------------------------------------------------------------------

int whole(double v) { return v >= -2147483647.0 && v <= 2147483647.0 ? static_cast<int>(v) : -2147483647; }

CloudPtr* cloudOf(double v)
{
    collect();
    const auto it = gClouds.find(v);
    if (it != gClouds.end())
        return &it->second;
    bad(InvalidHandle, "no such cloud");
    return nullptr;
}
// For functions that change it: a sort in the background keeps the old one
Cloud* changeableOf(double v)
{
    CloudPtr* c = cloudOf(v);
    if (!c)
        return nullptr;
    if (c->use_count() > 1)
        *c = std::make_shared<Cloud>(**c);
    return c->get();
}
double keep(Cloud&& c)
{
    const double id = gNext++;
    gClouds[id] = std::make_shared<Cloud>(std::move(c));
    return good(id);
}

struct Range
{
    unsigned char* p = nullptr;
    std::size_t n = 0;
};
// `size` bytes of a buffer from `offset`; size < 0 = to its end
bool rangeOf(const GMBuffer& b, double offset, double size, Range& r)
{
    const auto total = static_cast<double>(b.length());
    if (!(offset >= 0) || offset > total || size != size)
        return bad(InvalidArgument, "the offset is outside the buffer") == Ok;
    const double n = size < 0 ? total - offset : size;
    if (n > total - offset)
        return bad(BufferTooSmall, "the buffer is too small: it has " + std::to_string(static_cast<std::uint64_t>(b.length())) + " bytes") == Ok;
    r.p = reinterpret_cast<unsigned char*>(const_cast<std::byte*>(reinterpret_cast<const std::byte*>(b.data()))) + static_cast<std::size_t>(offset);
    r.n = static_cast<std::size_t>(n);
    return true;
}
bool formatOk(double v, bool writing)
{
    if (writing ? v == Splat || v == Spz : v == Auto || v == Ply || v == Splat || v == Spz)
        return true;
    return bad(InvalidArgument, writing ? "a cloud can be saved as SplatFormat.Splat or SplatFormat.Spz" : "the format must be a SplatFormat") == Ok;
}
bool numbers(std::initializer_list<double> v)
{
    for (const double x : v)
        if (!std::isfinite(x))
            return bad(InvalidArgument, "an argument is no number") == Ok;
    return true;
}

} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------

std::string splat_get_version() { return "GMSplat " GMSPLAT_VERSION; }
bool splat_is_ready() { return true; }
std::int32_t splat_last_error_code() { return gErrorCode; }
std::string splat_last_error() { return gError; }
std::int32_t splat_get_cloud_count()
{
    collect();
    return static_cast<std::int32_t>(gClouds.size());
}
void splat_shutdown()
{
    gStop = true;
    gLoader.stop();
    gSortThread.stop();
    gStop = false;
    collect();
    gClouds.clear();
    gSorters.clear();
    gHeld = {};
    good();
}

// ---------------------------------------------------------------------------------------------------------------------
// Clouds
// ---------------------------------------------------------------------------------------------------------------------

bool splat_cloud_exists(double cloud)
{
    collect();
    return gClouds.count(cloud) != 0;
}
std::int32_t splat_cloud_destroy(double cloud)
{
    if (!cloudOf(cloud))
        return gErrorCode;
    gClouds.erase(cloud);
    return good();
}
double splat_cloud_copy(double cloud)
{
    CloudPtr* c = cloudOf(cloud);
    if (!c)
        return gErrorCode;
    return careful([&] { return keep(Cloud(**c)); });
}
std::optional<gm_structs::SplatInfo> splat_cloud_get_info(double cloud)
{
    CloudPtr* p = cloudOf(cloud);
    if (!p)
        return std::nullopt;
    const Cloud& c = **p;
    c.measure();
    gm_structs::SplatInfo o;
    o.count = static_cast<double>(c.count());
    o.format = c.format;
    o.degree = c.degree;
    o.version = c.version;
    o.bounds = {c.low[0], c.low[1], c.low[2], c.high[0], c.high[1], c.high[2]};
    o.focus = {c.focus[0], c.focus[1], c.focus[2], c.focus[3]};
    good();
    return o;
}
double splat_cloud_get_size(double cloud)
{
    CloudPtr* c = cloudOf(cloud);
    return c ? good(static_cast<double>((*c)->count())) : gErrorCode;
}

std::int32_t splat_cloud_transform(double cloud, const std::vector<double>& matrix)
{
    if (!cloudOf(cloud))
        return gErrorCode;
    if (matrix.size() != 16)
        return bad(InvalidArgument, "a matrix has 16 numbers: make it with matrix_build");
    return static_cast<std::int32_t>(careful([&] {
        Fail f;
        return transformCloud(*changeableOf(cloud), matrix.data(), f) ? good() : bad(f);
    }));
}
double splat_cloud_crop_box(double cloud, double x1, double y1, double z1, double x2, double y2, double z2, bool inside)
{
    if (!cloudOf(cloud) || !numbers({x1, y1, z1, x2, y2, z2}))
        return gErrorCode;
    const float low[3] = {static_cast<float>(std::min(x1, x2)), static_cast<float>(std::min(y1, y2)), static_cast<float>(std::min(z1, z2))};
    const float high[3] = {static_cast<float>(std::max(x1, x2)), static_cast<float>(std::max(y1, y2)), static_cast<float>(std::max(z1, z2))};
    return careful([&] { return good(static_cast<double>(cropBox(*changeableOf(cloud), low, high, inside))); });
}
double splat_cloud_crop_ball(double cloud, double x, double y, double z, double radius, bool inside)
{
    if (!cloudOf(cloud) || !numbers({x, y, z, radius}))
        return gErrorCode;
    if (radius < 0)
        return bad(InvalidArgument, "the radius must be 0 or more");
    const float middle[3] = {static_cast<float>(x), static_cast<float>(y), static_cast<float>(z)};
    return careful([&] { return good(static_cast<double>(cropBall(*changeableOf(cloud), middle, static_cast<float>(radius), inside))); });
}
double splat_cloud_remove_faint(double cloud, double alpha)
{
    if (!cloudOf(cloud))
        return gErrorCode;
    if (!(alpha >= 0 && alpha <= 1))
        return bad(InvalidArgument, "alpha must be 0 to 1");
    return careful([&] { return good(static_cast<double>(removeFaint(*changeableOf(cloud), static_cast<int>(std::ceil(alpha * 255))))); });
}
double splat_cloud_reduce(double cloud, double count)
{
    if (!cloudOf(cloud))
        return gErrorCode;
    if (!(count >= 1))
        return bad(InvalidArgument, "at least 1 splat must stay");
    return careful([&] { return good(static_cast<double>(reduceTo(*changeableOf(cloud), static_cast<std::size_t>(std::min(count, 1e9))))); });
}
std::int32_t splat_cloud_append(double cloud, double other)
{
    CloudPtr* o = cloudOf(other);
    if (!o || !cloudOf(cloud))
        return gErrorCode;
    const CloudPtr from = *o; // when it is the same one, changeableOf makes a copy
    if (from->count() + (*cloudOf(cloud))->count() > kMostSplats)
        return bad(TooLarge, "a cloud can have at most 16,777,216 splats");
    return static_cast<std::int32_t>(careful([&] {
        appendCloud(*changeableOf(cloud), *from);
        return good();
    }));
}
std::optional<gm_structs::SplatHit> splat_cloud_raycast(double cloud, double x, double y, double z, double dx, double dy, double dz, double distance, double solid)
{
    CloudPtr* c = cloudOf(cloud);
    if (!c || !numbers({x, y, z, dx, dy, dz}))
        return std::nullopt;
    if (!(distance > 0) || !(solid > 0 && solid < 1) || (dx == 0 && dy == 0 && dz == 0))
    {
        bad(InvalidArgument, "the ray needs a direction and a distance above 0, and solid must be between 0 and 1");
        return std::nullopt;
    }
    Hit h;
    const double from[3] = {x, y, z}, direction[3] = {dx, dy, dz};
    if (careful([&] {
            h = castRay(**c, from, direction, distance, solid);
            return good();
        }) != Ok || h.distance < 0)
        return std::nullopt;
    const double length = std::sqrt(dx * dx + dy * dy + dz * dz);
    gm_structs::SplatHit o;
    o.distance = h.distance;
    o.x = x + dx / length * h.distance;
    o.y = y + dy / length * h.distance;
    o.z = z + dz / length * h.distance;
    o.colour = h.colour & 0xFFFFFF;
    return o;
}

// ---------------------------------------------------------------------------------------------------------------------
// For GMSplat_Tools
// ---------------------------------------------------------------------------------------------------------------------

double __splat_cloud_load(GMBuffer buffer, double offset, double size, double format)
{
    Range r;
    if (!formatOk(format, false) || !rangeOf(buffer, offset, size, r))
        return gErrorCode;
    webReading(r.p, r.n);
    return careful([&]() -> double {
        Cloud c;
        Fail f;
        return readCloud(r.p, r.n, whole(format), c, f) ? keep(std::move(c)) : bad(f);
    });
}
std::int32_t __splat_cloud_load_async(GMBuffer buffer, double offset, double size, double format, const GMFunction& callback)
{
    Range r;
    if (!formatOk(format, false) || !rangeOf(buffer, offset, size, r))
        return gErrorCode;
    webReading(r.p, r.n);
    return static_cast<std::int32_t>(careful([&] {
        const auto data = std::make_shared<std::vector<unsigned char>>(r.p, r.p + r.n);
        const double id = gNext++;
        const int kind = whole(format);
        gLoader.add([data, id, kind, callback] {
            Loaded l{std::make_shared<Cloud>(), id};
            Fail f;
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
            try
            {
                readCloud(data->data(), data->size(), kind, *l.cloud, f, &gStop);
                if (f.code == Ok)
                    l.cloud->measure();
            }
            catch (const std::exception&)
            {
                f.set(OutOfMemory, "not enough memory");
            }
#else
            readCloud(data->data(), data->size(), kind, *l.cloud, f, &gStop);
#endif
            if (f.code == Ok)
            {
#if !defined(__EMSCRIPTEN__)
                const std::lock_guard<std::mutex> lock(gShelf.mutex);
#endif
                gShelf.ready.push_back(std::move(l));
            }
            callback.call(f.code == Ok ? id : static_cast<double>(f.code), f.message);
        });
        return good();
    }));
}

double __splat_hold_file(double cloud, double format, double level)
{
    CloudPtr* c = cloudOf(cloud);
    if (!c || !formatOk(format, true))
        return gErrorCode;
    if (!(level >= 1 && level <= 19))
        return bad(InvalidArgument, "the level must be 1 to 19");
    return careful([&]() -> double {
        Fail f;
        return writeCloud(**c, whole(format), whole(level), gHeld, f) ? good(static_cast<double>(gHeld.size())) : bad(f);
    });
}
std::int32_t __splat_held_read(GMBuffer destination, double offset)
{
    Range r;
    if (!rangeOf(destination, offset, static_cast<double>(gHeld.size()), r))
        return gErrorCode;
    std::memcpy(r.p, gHeld.data(), gHeld.size());
    webWritten(r.p, gHeld.size());
    gHeld = {};
    return good();
}

std::vector<double> __splat_texture_info(double cloud, double most)
{
    CloudPtr* p = cloudOf(cloud);
    if (!p)
        return {};
    const Cloud& c = **p;
    int w = 0, h = 0;
    textureSize(c.count(), whole(most), w, h);
    if (w == 0)
    {
        bad(TooLarge, "the cloud has " + std::to_string(c.count()) + " splats, too many for the textures of this device: use splat_cloud_reduce");
        return {};
    }
    c.measure();
    good();
    const auto d = [](float v) { return static_cast<double>(v); };
    return {static_cast<double>(w), static_cast<double>(h), d(c.low[0]), d(c.low[1]), d(c.low[2]), d(c.high[0]) - d(c.low[0]), d(c.high[1]) - d(c.low[1]), d(c.high[2]) - d(c.low[2]), d(c.sizeLow), d(c.sizeHigh) - d(c.sizeLow)};
}
std::int32_t __splat_texture_write(double cloud, double width, double height, GMBuffer destination)
{
    CloudPtr* c = cloudOf(cloud);
    Range r;
    if (!c)
        return gErrorCode;
    if (!(width >= 5 && height >= 1 && width <= 16384 && height <= 16384))
        return bad(InvalidArgument, "impossible size of the texture");
    if (!rangeOf(destination, 0, width * height * 4, r))
        return gErrorCode;
    if (!writeTexture(**c, whole(width), whole(height), r.p))
        return bad(BufferTooSmall, "the texture is too small for the cloud");
    webWritten(r.p, r.n);
    return good();
}

double __splat_sort_start(double sorter, double cloud, const std::vector<double>& view)
{
    CloudPtr* c = cloudOf(cloud);
    if (!c)
        return gErrorCode;
    if (view.size() != 22)
        return bad(InvalidArgument, "the view needs 22 numbers");
    return careful([&]() -> double {
        double id = sorter;
        const auto it = gSorters.find(sorter);
        SorterPtr s;
        if (it == gSorters.end())
        {
            id = gNext++;
            s = gSorters[id] = std::make_shared<Sorter>();
        }
        else
            s = it->second;
        if (s->state != Sorter::Idle)
            return bad(Busy, "the last sort is not finished, or was not taken");
        for (std::size_t i = 0; i < 4; i++)
            s->view.depth[i] = static_cast<float>(view[i]);
        for (std::size_t i = 0; i < 16; i++)
            s->view.clip[i] = static_cast<float>(view[4 + i]);
        s->view.margin = static_cast<float>(view[20]);
        s->view.cull = view[21] != 0;
        s->cloud = *c;
        s->failed = false;
        s->state = Sorter::Running;
        gSortThread.add([s] { sortNow(*s); });
        return good(id);
    });
}
double __splat_sort_take(double sorter, bool wait, GMBuffer destination)
{
    const auto it = gSorters.find(sorter);
    if (it == gSorters.end() || it->second->state == Sorter::Idle)
        return good(-2.0);
    Sorter& s = *it->second;
#if !defined(__EMSCRIPTEN__)
    if (wait)
    {
        std::unique_lock<std::mutex> lock(s.mutex);
        s.finished.wait(lock, [&s] { return s.state == Sorter::Done; });
    }
#else
    (void)wait;
#endif
    if (s.state != Sorter::Done)
        return good(-1.0);
    s.cloud.reset();
    s.state = Sorter::Idle;
    if (s.failed)
        return bad(OutOfMemory, "not enough memory");
    const std::size_t bytes = s.order.size() * 4;
    Range r;
    if (!rangeOf(destination, 0, static_cast<double>(bytes), r))
        return gErrorCode;
    // the texture's fourth byte is not used: drawn textures without it can lose their colours on some devices
    for (std::uint32_t& v : s.order)
        v |= 0xFF000000U;
    if (bytes)
        std::memcpy(r.p, s.order.data(), bytes);
    webWritten(r.p, bytes);
    return good(static_cast<double>(s.order.size()));
}
void __splat_sort_free(double sorter) { gSorters.erase(sorter); }

std::int32_t __splat_share_textures(double context, double slots)
{
#if defined(_WIN32)
    auto* c = reinterpret_cast<ID3D11DeviceContext*>(static_cast<std::uintptr_t>(context));
    const auto n = static_cast<UINT>(slots >= 1 && slots <= 8 ? slots : 2);
    if (!c)
        return bad(InvalidArgument, "there is no Direct3D context");
    ID3D11ShaderResourceView* views[8]{};
    ID3D11SamplerState* samplers[8]{};
    c->PSGetShaderResources(0, n, views);
    c->PSGetSamplers(0, n, samplers);
    c->VSSetShaderResources(0, n, views);
    c->VSSetSamplers(0, n, samplers);
    std::int32_t found = 0;
    for (UINT i = 0; i < n; i++)
    {
        if (views[i])
        {
            found++;
            views[i]->Release();
        }
        if (samplers[i])
            samplers[i]->Release();
    }
    return good(found);
#else
    (void)context;
    (void)slots;
    return good(0);
#endif
}
