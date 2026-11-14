# mgs-recomp

**Metal Gear Solid: Integral (disc 1) as a native program**, with no emulator. The game's main executable is
statically recompiled to C with [psx-recomp](https://github.com/nicoSWD/psx-recomp) and linked against its runtime;
everything else is read from your own copy of the disc.

![status](https://img.shields.io/badge/status-playable-brightgreen) ![platform](https://img.shields.io/badge/tested%20on-macOS%20arm64-lightgrey) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

This repository holds only the game-specific part (about 20 lines of glue). **No game data is included.**

## What works

The Konami logo, the opening cinematic (3D scenes, the red and green night-vision looks, subtitles, sound), the
title screen and menus, and a new game into the first area, at 60 fps with sound. A 300,000 frame run with random
button presses finished without a crash or a hang.

Input: keyboard or any gamepad. A PS5 DualSense is detected and mapped as a PlayStation pad; the game sees a
DualShock, so the sticks and vibration pass through once the game switches to analog mode.

**Not done:** memory cards (the game says "no card", so no saving), save states, discs 2 and 3, reverb,
Linux (the runtime is built on Linux in CI, this port is not tested there), and everything past the first area is
untested.

## Build and run

You need your own copy of **disc 1 of Metal Gear Solid: Integral (Japan, SLPM-86247)**, as a raw 2352-byte sector
`.bin` with a `.cue` (the usual dump format). Tools: CMake 3.24+, Ninja, a C/C++ compiler, Python 3 and network
access once (the recompiler and SDL3 are fetched).

```sh
mkdir -p assets/image
cp /path/to/disc1.bin assets/image/disc.bin
printf 'FILE "disc.bin" BINARY\n  TRACK 01 MODE2/2352\n    INDEX 01 00:00:00\n' > assets/image/disc.cue
./build.sh
./mgs-recomp
```

The build extracts `MGS\SLPM_862.47` from the disc, recompiles it (about 20 s) and compiles the result (about 40 s
on Apple Silicon). The program refuses to run if the disc's executable is not the one the code was generated from.

### Controls

| | Keyboard | Gamepad |
|---|---|---|
| D-pad | arrows | d-pad (left stick too, in digital mode) |
| Cross / circle / square / triangle | Z / X / A / S | the same buttons |
| L1 / R1, L2 / R2 | Q / W, E / R | shoulders, triggers |
| START / SELECT | Enter / Backspace | Options / Create or touchpad |
| Turbo, quit | Tab, Esc | |

In the menus: START on the title screen, circle to confirm. The memory card prompt defaults to NO; press left and
then circle to continue without a card.

## Development

`./mgs-recomp --help` lists the options (`--turbo --headless --frames N --screenshot ... --press START@700+8 ...`).
[psx-recomp's debugging guide](https://github.com/nicoSWD/psx-recomp/blob/main/docs/DEBUGGING.md) explains the
logging and tracing tools.

`tests/smoke_test.sh` plays the opening and the menus headless and compares four pixel counts, so a change that
alters the game's behaviour shows up. To develop the framework and the port together:

```sh
PSXRECOMP_DIR=/path/to/psx-recomp ./build.sh
```

What is specific to this game, in `game/`:

* `hooks.py`: the executable's `SetConf` (libapi) is replaced by the runtime's, because the runtime owns the kernel
  tables in guest RAM.
* `game.cpp`: the window title, the executable's path on the disc, and the same replacement for when that code is
  reached through the interpreter.

Things learned along the way that are worth knowing if something looks wrong: the sound driver uses the SPU's IRQ
address as a clock and the opening demo is slaved to it; the game's `libpad` probes for a DualShock and loops if the
controller does not answer like one; the red bars in the opening are the game's own night-vision overlay.

## Related

* [psx-recomp](https://github.com/nicoSWD/psx-recomp): the recompiler and runtime.
* [mgs_reversing](https://github.com/FoxdieTeam/mgs_reversing): the decompilation project this port draws its
  symbols from. The executable recompiled here is byte-identical to what that project builds.

## Legal

MIT licensed. Not affiliated with or endorsed by Konami or Sony. You must own the game; the generated code is
derived from your copy, so do not distribute it. Developed with AI assistance (Claude Code).
