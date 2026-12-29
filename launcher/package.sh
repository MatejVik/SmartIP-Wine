#!/bin/bash
# Build the launcher from source without reading the local Wine installation.
set -euo pipefail
umask 077
cd "$(dirname "$0")"
if [[ $# != 1 || $1 != /* ]]; then
    echo "Usage: package.sh /absolute/path/to/new-output-directory" >&2
    exit 2
fi
out="$1"
mkdir "$out"
out="$(cd "$out" && pwd -P)"
version="$(plutil -extract CFBundleShortVersionString raw Info.plist)"
stem="SmartIP-Launcher-$version-macOS-x86_64"
stage="$(mktemp -d "$out/build.XXXXXXXX")"
export TMPDIR="$stage/"
mkdir "$stage/image"
app="$stage/image/Smart IP Manager.app"
./build.sh --release "$app"
codesign --verify --deep --strict "$app"
test "$(lipo -archs "$app/Contents/MacOS/SmartIPLauncher")" = x86_64
cp ReadMe.txt "$stage/image/Read Me.txt"
cp ../LICENSE.md "$stage/image/LICENSE.txt"
cp "$app/Contents/Resources/Sparkle-LICENSE.txt" "$stage/image/"
cmp "$app/Contents/Resources/LICENSE.txt" "$stage/image/LICENSE.txt"
# Mounted images may belong to a different user. Grant read and traversal access.
chmod -R a+rX "$stage/image"
hdiutil create -quiet -fs HFS+ -format UDZO -volname "Smart IP Launcher $version" \
    -srcfolder "$stage/image" "$out/$stem.dmg"
hdiutil verify -quiet "$out/$stem.dmg"
cd "$out"
shasum -a 256 "$stem.dmg" | tee "$stem.dmg.sha256"
