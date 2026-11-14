// Metal Gear Solid: Integral (disc 1, SLPM-86247): the game-specific glue.
#include "psxrecomp.h"

static void setconf(Cpu* c) {
    bios_setconf(c);
    c->r[2] = 0;
}

const char* psx_game_name() { return "Metal Gear Solid: Integral (recomp)"; }

const char* game_exe_path() { return "cdrom:\\MGS\\SLPM_862.47;1"; }

void game_init(Cpu*) {
    rt_override(0x800997BC, setconf);  // also when that code is interpreted rather than recompiled
}
