#!/bin/bash
# Copies the repo (with extgen's generated CMake files, without build outputs) from this laptop to the Windows PC
# ($GM_WIN_WORK\gmsplat\GMSplat, GM_WIN_WORK being C:\gmwork unless set). Run tools/mac/pull_generated.sh first after an extgen run.
set -e
WORK="${GM_WIN_WORK:-C:\\gmwork}"   # work folder on the Windows PC
cd "$(dirname "$0")/../../.."
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude=.git GMSplat \
  | ssh windowspc "cd /d $WORK\\gmsplat && tar xf -"
