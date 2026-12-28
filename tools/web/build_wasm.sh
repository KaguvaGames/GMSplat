#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMSplat.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMSplat/source/GMSplat_gml/extensions/GMSplat/source; O=/tmp/gmsplat_wasm; rm -rf $O; mkdir -p $O; cd $O
T=$S/third_party
INC="-I$T -I$T/zstd -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
F="-O2 -DNDEBUG -fno-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections -ffp-contract=off -ffile-prefix-map=$HOME/=/"
export INC F T
ls $T/zstd/common/*.c $T/zstd/decompress/*.c \
  | xargs -P 4 -I{} sh -c 'emcc $F -w -DZSTD_DISABLE_ASM=1 -DXXH_NAMESPACE=gmsp_ZSTD_ -include $T/gmsplat_names.h -I$T/zstd -c $1 -o lib_$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 -fno-rtti $F -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMSplatInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMSplat.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sMAXIMUM_MEMORY=2GB -sINITIAL_MEMORY=4MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMSplat.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmsplat_wasm/GMSplat.wasm _work/web/
ssh macmini 'rm -rf /tmp/gmsplat_wasm'
python tools/web/make_web.py _work/web/GMSplat.wasm
python tools/web/make_web.py --yy
