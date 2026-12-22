#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export ZIG_GLOBAL_CACHE_DIR="$PWD/tools/cache"
export ZIG_LOCAL_CACHE_DIR="$PWD/tools/local"
"${ZIG:-tools/compiler/ziglang/zig}" cc -target x86_64-windows-gnu -shared -std=c++17 -nostdlib++ -fno-exceptions -fno-rtti -O2 -g0 -Wall -Wextra native/activity.cpp -o project/native/activity.dll -luser32 -lcomctl32 -ladvapi32 -lole32 -lshell32 -lapi-ms-win-core-winrt-l1-1-0 -lapi-ms-win-core-winrt-string-l1-1-0
