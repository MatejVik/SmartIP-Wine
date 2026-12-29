#!/bin/bash
# Připravit samostatnou kopii již nainstalovaného Manageru. Původní adresář se nemění.
set -euo pipefail
umask 077
drive="$HOME/Library/Application Support/SmartIP-Wine/Prefix/drive_c"
src="$drive/Program Files (x86)/Genelec/SmartIP"
target="$drive/SmartIP-Display"
if [[ -e "$target" || -L "$target" ]]; then
    echo "Složka už existuje. Při aktualizaci ji nejprve přesuň do zálohy: $target" >&2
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
echo "Připraveno: $target"
