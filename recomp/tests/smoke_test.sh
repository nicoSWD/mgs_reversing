#!/bin/sh
# Plays the opening and the title menus headless and checks how many pixels are lit in four frames. The game is
# deterministic, so the numbers only change when the game, the recompiler or the runtime changes behaviour.
# No game frames are stored in this repository, only these counts.
#   tests/smoke_test.sh [path/to/disc1.cue]
set -eu
cd "$(dirname "$0")/.."
cue="${1:-assets/image/disc.cue}"
prog=./mgs-recomp
[ -x "$prog" ] || { echo "build first: ./build.sh"; exit 1; }
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
# START (menu), CIRCLE (new game), CIRCLE (difficulty), LEFT + CIRCLE (answer the memory card prompt with YES)
press="START@13500+10,CIRCLE@14200+10,CIRCLE@15000+10,LEFT@16000+10,CIRCLE@16300+10"
got=$($prog --cue "$cue" --headless --turbo --frames 25000 --press "$press" \
      --screenshot 2000,7000,13000,24500 "$out/s" 2>&1 \
      | sed -n 's/.*screenshot .*(320x240, \([0-9]*\) lit pixels).*/\1/p' | tr '\n' ' ')
want="49266 45087 36901 70497 "
echo "lit pixels at frames 2000 7000 13000 24500: $got"
if [ "$got" = "$want" ]; then echo "ok"; else echo "FAIL: expected $want"; exit 1; fi
