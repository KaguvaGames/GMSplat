#!/bin/bash
# After sp_run_mac.sh: a scene of the demo as pictures, 60 for each second, into <work folder>/show. In the desktop session.
# SCENE: cubes, slices, flight, dance, fur, scan, spines, marbles or wave. SECONDS_: how long (10). STILLS="1,2.5": only these
WORK="${1:-/tmp/gmx_gmsplat}"; DATA="$WORK/bin/game.ios"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
SHOW="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/splat_show"; rm -rf "$SHOW" "$WORK/show"
open -n --env GMSPLAT_SHOW="${SCENE:-scan}" --env GMSPLAT_SECONDS="${SECONDS_:-10}" ${STILLS:+--env GMSPLAT_STILLS="$STILLS"} ${LOOK:+--env GMSPLAT_LOOK="$LOOK"} -a "$RT/mac/YoYo Runner.app" --args -game "$DATA"
sleep 3; while pgrep -f "game $DATA" > /dev/null; do sleep 1; done
mv "$SHOW" "$WORK/show"; ls "$WORK/show" | wc -l
