cmake_minimum_required(VERSION 3.24)
project(mgs-recomp C CXX)

if(NOT CMAKE_BUILD_TYPE)
    set(CMAKE_BUILD_TYPE Release)
endif()

# The recompiler and the runtime live in psx-recomp. This port is pinned to a release; to work on both at once,
# configure with -DFETCHCONTENT_SOURCE_DIR_PSXRECOMP=/path/to/psx-recomp
include(FetchContent)
FetchContent_Declare(psxrecomp
    GIT_REPOSITORY https://github.com/nicoSWD/psx-recomp.git
    GIT_TAG        v0.1.0)
FetchContent_MakeAvailable(psxrecomp)

# Your own copy of disc 1 (Metal Gear Solid: Integral, SLPM-86247). No game data is part of this repository.
set(MGS_DISC ${CMAKE_SOURCE_DIR}/assets/image/disc.cue CACHE FILEPATH "disc 1 image (.cue + .bin)")

psx_add_game(
    NAME             mgs-recomp
    DISC             ${MGS_DISC}
    DISC_EXE         "MGS\\SLPM_862.47"
    HOOKS            ${CMAKE_SOURCE_DIR}/game/hooks.py
    SOURCES          ${CMAKE_SOURCE_DIR}/game/game.cpp
    OUTPUT_DIRECTORY ${CMAKE_SOURCE_DIR})
