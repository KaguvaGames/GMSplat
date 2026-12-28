// A smaller file from a scan: scan_tool in out.spz [most splats]      (built by tools/mac/scan_tool.sh)
#include "cloud.h"
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iterator>
int main(int n, char** a)
{
    using namespace gmsplat;
    if (n < 3) return 1;
    std::ifstream in(a[1], std::ios::binary);
    std::vector<unsigned char> b((std::istreambuf_iterator<char>(in)), {}), o;
    Cloud c; Fail f;
    if (!readCloud(b.data(), b.size(), Auto, c, f)) { std::puts(f.message.c_str()); return 1; }
    if (n > 3) reduceTo(c, std::size_t(std::atoll(a[3])));
    if (!writeCloud(c, Spz, 19, o, f)) return 1;
    std::ofstream(a[2], std::ios::binary).write(reinterpret_cast<const char*>(o.data()), std::streamsize(o.size()));
    std::printf("%zu splats, %zu bytes\n", c.count(), o.size());
}
