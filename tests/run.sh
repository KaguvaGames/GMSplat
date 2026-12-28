#!/bin/bash
# Compiles and runs the tests of the C++ core on Linux or macOS. SAN=1: with the address and undefined behaviour sanitizers
set -e
cd "$(dirname "$0")/.."; ROOT=$PWD
S=$ROOT/source/GMSplat_gml/extensions/GMSplat/source; O=${OUT:-/tmp/gmsplat_core}; mkdir -p "$O"; cd "$O"
F="-O2 ${SAN:+-g -fsanitize=address,undefined -fno-sanitize-recover=all}"
[ -f lib.done$SAN ] || { rm -f *.o; for f in $S/third_party/zstd/{common,compress,decompress}/*.c; do cc $F -w -DZSTD_DISABLE_ASM=1 -DXXH_NAMESPACE=gmsp_ZSTD_ -include $S/third_party/gmsplat_names.h -I$S/third_party/zstd -c $f & done; wait; touch lib.done$SAN; }
c++ -std=c++17 $F -Wall -Wextra -ffp-contract=off -I$S/third_party -I$S/third_party/zstd -I$S/src/core $S/src/core/*.cpp $ROOT/tests/core.cpp *.o -o core
./core "$@"
