#!/bin/sh
# Build the native game from a disc image you own:  ./build.sh [path/to/disc1.cue]
# Needs python3, cmake, ninja, a C/C++ compiler and network access once (the recompiler and SDL3 are fetched).
set -eu
cd "$(dirname "$0")"
cue="${1:-assets/image/disc.cue}"
[ -f "$cue" ] || { echo "disc image not found: $cue (put Metal Gear Solid Integral disc 1 there, see README)"; exit 1; }
cmake -S . -B build -G Ninja -DMGS_DISC="$(cd "$(dirname "$cue")" && pwd)/$(basename "$cue")" ${PSXRECOMP_DIR:+-DFETCHCONTENT_SOURCE_DIR_PSXRECOMP="$PSXRECOMP_DIR"}
cmake --build build
echo "built ./mgs-recomp"
