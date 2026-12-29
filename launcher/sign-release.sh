#!/bin/bash
# Maintainer step. Use only a reviewed DMG built from this checkout.
set -euo pipefail
umask 077
cd "$(dirname "$0")"
if [[ $# != 2 || $1 != /* || $2 != /*.md ]]; then
    echo "Usage: sign-release.sh /absolute/package-directory /absolute/release-notes.md" >&2
    exit 2
fi
out="$1"
version="$(plutil -extract CFBundleShortVersionString raw Info.plist)"
build="$(plutil -extract CFBundleVersion raw Info.plist)"
account="$(plutil -extract CFBundleIdentifier raw Info.plist)"
stem="SmartIP-Launcher-$version-macOS-x86_64"
test -s "$2"
test ! -e "$out/appcast.xml"
(cd "$out" && shasum -a 256 -c "$stem.dmg.sha256")
stage="$(mktemp -d "$out/sign.XXXXXXXX")"
./sparkle.sh "$stage/vendor"
bin="$stage/vendor/bin"
test "$("$bin/generate_keys" --account "$account" -p)" = "$(plutil -extract SUPublicEDKey raw Info.plist)"
mkdir "$stage/feed"
cp "$out/$stem.dmg" "$stage/feed/"
cp "$2" "$stage/feed/$stem.md"
base="https://github.com/MatejVik/SmartIP-Wine/releases"
"$bin/generate_appcast" --account "$account" --maximum-deltas 0 --embed-release-notes \
    --download-url-prefix "$base/download/v$version/" --link "$base/tag/v$version" "$stage/feed"
feed="$stage/feed/appcast.xml"
"$bin/sign_update" --account "$account" --verify "$feed"
signature="$(python3 - "$feed" "$account" "$build" "$version" "$base/download/v$version/$stem.dmg" <<'PY'
import sys, xml.etree.ElementTree as ET
path, account, build, version, url = sys.argv[1:]
channel = ET.parse(path).find('channel')
assert channel.findtext('{*}bundleIdentifier') == account
item, = channel.findall('item')
assert item.findtext('{*}version') == build and item.findtext('{*}shortVersionString') == version
asset = item.find('enclosure')
assert asset.get('url') == url
print(next(v for k, v in asset.attrib.items() if k.endswith('}edSignature')))
PY
)"
"$bin/sign_update" --account "$account" --verify "$out/$stem.dmg" "$signature"
cp -n "$feed" "$out/appcast.xml"
