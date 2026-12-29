#!/bin/bash
set -euo pipefail
umask 077
cd "$(dirname "$0")"
out="${1:?Provide an absolute path to an output directory outside the repository}"
[[ "$out" == /* ]]
mkdir -p "$out"
"${CXX:-x86_64-w64-mingw32-clang++}" -std=c++17 -Wall -Wextra -Werror -O2 -shared -static \
    -fno-rtti -fno-exceptions -Wl,--no-insert-timestamp -o "$out/dxgi.dll" timing.cpp timing.def -luser32
