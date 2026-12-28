#!/bin/bash
# After sp_run_mac.sh: the demo's film as pictures, 30 for each second, into <work folder>/show. In the desktop session.
WORK="${1:-/tmp/gmx_gmsplat}"; DATA="$WORK/bin/game.ios"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
SHOW="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/show"; rm -rf "$SHOW" "$WORK/show"
open -n --env GMSPLAT_SHOW=1 ${LOOK:+--env GMSPLAT_LOOK="$LOOK"} -a "$RT/mac/YoYo Runner.app" --args -game "$DATA"
sleep 3; while pgrep -f "game $DATA" > /dev/null; do sleep 1; done
mv "$SHOW" "$WORK/show"; ls "$WORK/show" | wc -l
