#!/bin/bash
# Use the same verified upstream distribution for builds and release tooling.
set -euo pipefail
umask 077
dest="${1:?Pass a new absolute directory for Sparkle}"
[[ "$dest" == /* ]]
mkdir "$dest"
version=2.11.1
digest=d1ab0b72bb04127d1bc3c530a65521a69399149c772d18937e4b5a18a73ade98
archive="$dest/Sparkle-$version.tar.xz"
if [[ -n ${SPARKLE_ARCHIVE:-} ]]; then
    cp "$SPARKLE_ARCHIVE" "$archive"
else
    curl -q --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
        --retry 2 --max-time 120 "https://github.com/sparkle-project/Sparkle/releases/download/$version/Sparkle-$version.tar.xz" -o "$archive"
fi
test "$(shasum -a 256 "$archive" | cut -d' ' -f1)" = "$digest" || {
    echo "Sparkle archive checksum mismatch" >&2
    exit 1
}
tar -xf "$archive" -C "$dest" Sparkle.framework LICENSE bin
codesign --verify --deep --strict "$dest/Sparkle.framework"
