#!/bin/bash
# Stage a separate copy of the installed Manager. Leave the original directory unchanged.
set -euo pipefail
umask 077
drive="$HOME/Library/Application Support/SmartIP-Wine/Prefix/drive_c"
src="$drive/Program Files (x86)/Genelec/SmartIP"
target="$drive/SmartIP-Display"
if [[ -e "$target" || -L "$target" ]]; then
    echo "The directory $target already exists. To update, move it to a backup location first." >&2
    exit 1
fi
test -f "$src/SmartIP.exe"
test ! -e "$src/dxgi.dll"
candidate="$(mktemp -d "$drive/SmartIP-candidate.XXXXXXXX")"
"$(dirname "$0")/build.sh" "$candidate"
cp -p "$src/SmartIP.exe" "$src"/*.dll "$candidate/"
cmp "$src/SmartIP.exe" "$candidate/SmartIP.exe"
mv -n "$candidate" "$target"
test ! -e "$candidate"
echo "Staged the runtime copy in $target"
