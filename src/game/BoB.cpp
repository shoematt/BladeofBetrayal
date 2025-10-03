// BoB.cpp : Legacy entry point file
//
// This file contained the original Palm OS/TapWave/Windows CE entry points.
// For iOS, the entry point is now in iOS/main.m and iOS/GameBridge.mm
//
// This file is kept for build compatibility but contains no active code.

#include "../engine/Graphics/HPTGraphics.h"
#include "Game.h"

// Global pointer kept for compatibility with other source files
Game* game_class = nullptr;
char path[256] = {0};
