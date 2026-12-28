#!/bin/bash
# From the laptop: copy to the Windows PC, build the DLL there and run the self-test. bash tools/windows/sp_all.sh [nobuild]
cd "$(dirname "$0")/../.."; W='C:\gmx\gmsplat'; q() { grep -v "WARNING: conn\|vulnerable\|upgraded"; }
GM_WIN_WORK='C:\gmx' bash tools/windows/sync_to_windowspc.sh 2>&1 | q
P='powershell -NoProfile -ExecutionPolicy Bypass'
if [ "$1" != nobuild ]; then ssh -o BatchMode=yes windowspc "$P -File $W\\GMSplat\\tools\\windows\\sp_build.ps1 -Root $W\\GMSplat" 2>&1 | q | grep -i "error\|warning\|\.dll\|built" | head -30; fi
ssh -o BatchMode=yes windowspc "$P -File $W\\GMSplat\\tools\\windows\\sp_task.ps1 -Root $W\\GMSplat -Work $W\\work" 2>&1 | q | tail -${LINES_OUT:-70}
