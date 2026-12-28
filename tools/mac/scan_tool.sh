#!/bin/bash
# On the Mac, after tests/run.sh: bash tools/mac/scan_tool.sh in.spz out.spz 300000
R="$(cd "$(dirname "$0")/../.." && pwd)"; S=$R/source/GMSplat_gml/extensions/GMSplat/source; O=/tmp/gmsplat_core
c++ -std=c++17 -O2 -I$S/third_party -I$S/third_party/zstd -I$S/src/core $S/src/core/*.cpp $R/tools/scan_tool.cpp $O/*.o -o $O/scan_tool && $O/scan_tool "$@"
