#!/bin/bash
set -euo pipefail
umask 077
cd "$(dirname "$0")"
out="${1:?Zadej absolutní cestu k výstupní složce mimo repozitář}"
[[ "$out" == /* ]]
mkdir -p "$out"
"${CXX:-x86_64-w64-mingw32-clang++}" -std=c++17 -Wall -Wextra -Werror -O2 -shared -static \
    -fno-rtti -fno-exceptions -Wl,--no-insert-timestamp -o "$out/dxgi.dll" timing.cpp timing.def -luser32
