#!/bin/bash
# Build only the launcher. Smart IP Manager and the Wine runtime must already be installed.
set -euo pipefail
umask 077
cd "$(dirname "$0")"
target="${1:-$HOME/Applications/Smart IP Manager.app}"
root="$HOME/Library/Application Support/SmartIP-Wine"
source_icon="$root/Prefix/drive_c/SmartIP-icon.png"
if [[ -e "$target" || -L "$target" ]]; then
    echo "The target app already exists at $target" >&2
    exit 1
fi
test -x "$root/Runtime/Wine Stable.app/Contents/Resources/wine/bin/wine"
test -f "$root/Prefix/drive_c/Program Files (x86)/Genelec/SmartIP/SmartIP.exe"
test -f "$root/Prefix/drive_c/SmartIP-Display/dxgi.dll"
cmp "$root/Prefix/drive_c/Program Files (x86)/Genelec/SmartIP/SmartIP.exe" "$root/Prefix/drive_c/SmartIP-Display/SmartIP.exe"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/smartip-launcher.XXXXXXXX")"
bundle="$tmp/Smart IP Manager.app"
mkdir -p "$bundle/Contents/"{MacOS,Resources}
/usr/bin/plutil -lint Info.plist
cp Info.plist "$bundle/Contents/"
/usr/bin/swiftc -O -target x86_64-apple-macosx12.0 main.swift -o "$bundle/Contents/MacOS/SmartIPLauncher"
icon="$bundle/Contents/Resources/SmartIP.icns"
if [[ -f "$source_icon" ]]; then
    mkdir "$tmp/SmartIP.iconset"
    for size in 16 32 128 256 512; do
        sips -z "$size" "$size" "$source_icon" --out "$tmp/SmartIP.iconset/icon_${size}x${size}.png" >/dev/null
        sips -z "$((2*size))" "$((2*size))" "$source_icon" --out "$tmp/SmartIP.iconset/icon_${size}x${size}@2x.png" >/dev/null
    done
    iconutil -c icns "$tmp/SmartIP.iconset" -o "$icon"
else
    cp "$root/Runtime/Wine Stable.app/Contents/Resources/winehq.icns" "$icon"
fi
codesign --sign - "$bundle"
codesign --verify --strict "$bundle"
mkdir -p "$(dirname "$target")"
mv -n "$bundle" "$target"
test ! -e "$bundle"
echo "Created $target"
