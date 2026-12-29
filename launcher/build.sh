#!/bin/bash
# A local build checks this Mac's installation. A release build uses only project files.
set -euo pipefail
umask 077
cd "$(dirname "$0")"
release=false
if [[ ${1:-} == --release ]]; then
    [[ $# == 2 && $2 == /*.app ]] || { echo "Usage: build.sh --release /path/to/Launcher.app" >&2; exit 2; }
    release=true
    shift
fi
target="${1:-$HOME/Applications/Smart IP Manager.app}"
root="$HOME/Library/Application Support/SmartIP-Wine"
source_icon="$root/Prefix/drive_c/SmartIP-icon.png"
if [[ -e "$target" || -L "$target" ]]; then
    echo "The target app already exists at $target" >&2
    exit 1
fi
if [[ $release == false ]]; then
    test -x "$root/Runtime/Wine Stable.app/Contents/Resources/wine/bin/wine"
    test -f "$root/Prefix/drive_c/Program Files (x86)/Genelec/SmartIP/SmartIP.exe"
    test -f "$root/Prefix/drive_c/SmartIP-Display/dxgi.dll"
    cmp "$root/Prefix/drive_c/Program Files (x86)/Genelec/SmartIP/SmartIP.exe" "$root/Prefix/drive_c/SmartIP-Display/SmartIP.exe"
fi
tmp="$(mktemp -d "${TMPDIR:-/tmp}/smartip-launcher.XXXXXXXX")"
bundle="$tmp/Smart IP Manager.app"
mkdir -p "$bundle/Contents/"{MacOS,Resources,Frameworks}
./sparkle.sh "$tmp/vendor"
ditto "$tmp/vendor/Sparkle.framework" "$bundle/Contents/Frameworks/Sparkle.framework"
cp "$tmp/vendor/LICENSE" "$bundle/Contents/Resources/Sparkle-LICENSE.txt"
/usr/bin/plutil -lint Info.plist
cp Info.plist "$bundle/Contents/"
cp ../LICENSE.md "$bundle/Contents/Resources/LICENSE.txt"
/usr/bin/swiftc -O -target x86_64-apple-macosx12.0 -F "$tmp/vendor" -framework Sparkle \
    -Xlinker -rpath -Xlinker '@executable_path/../Frameworks' \
    main.swift LicenseWindow.swift AboutWindow.swift Updates.swift -o "$bundle/Contents/MacOS/SmartIPLauncher"
icon="$bundle/Contents/Resources/SmartIP.icns"
if [[ $release == true ]]; then
    source_icon="$tmp/project.png"
    /usr/bin/swift release-icon.swift "$source_icon"
fi
if [[ -f "$source_icon" ]]; then
    mkdir "$tmp/SmartIP.iconset"
    for size in 16 32 128 256 512; do
        sips -z "$size" "$size" "$source_icon" --out "$tmp/SmartIP.iconset/icon_${size}x${size}.png" >/dev/null
        sips -z "$((2*size))" "$((2*size))" "$source_icon" --out "$tmp/SmartIP.iconset/icon_${size}x${size}@2x.png" >/dev/null
    done
    iconutil -c icns "$tmp/SmartIP.iconset" -o "$icon"
elif [[ $release == false ]]; then
    cp "$root/Runtime/Wine Stable.app/Contents/Resources/winehq.icns" "$icon"
else
    echo "Missing project icon" >&2
    exit 1
fi
codesign --sign - "$bundle"
codesign --verify --deep --strict "$bundle"
cmp ../LICENSE.md "$bundle/Contents/Resources/LICENSE.txt"
mkdir -p "$(dirname "$target")"
mv -n "$bundle" "$target"
test ! -e "$bundle"
echo "Created $target"
