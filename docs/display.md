# Fixing the empty device list in Smart IP Manager 1.0.43

## Symptoms and controlled test

On an Intel Mac with both Wi-Fi and USB Ethernet active, the window still showed **Uninitialized…** and only **root** in the left pane several minutes after launch. The log from the same instance reported two distinct devices as Online. A screenshot of the window matters here because device discovery can succeed even when the window fails to repaint.

| Configuration tested under Wine 11.0 | Observation |
| --- | --- |
| Standard DXGI and Direct2D | Uninitialized and root in the window, two Online states in the log |
| Standard DXGI with Direct2D disabled | Same symptoms. Wine diagnostics identified `dxgi_output_WaitForVBlank` as a stub when the application called it. |
| Standalone wait implementation on the `WINEPATH` search path or in the working directory | The loader could not find DXGI and returned error `c0000135`. We discarded this approach. |
| Software rendering with a local DXGI library alongside an unchanged runtime copy of `SmartIP.exe` | **Found 2 devices**, the **Default** zone expanded, and two separate rows showing **Online** |

The last two runs in which the process started successfully used the same hardware, network, prefix, and saved configuration. We made no changes to speaker settings. There was no need to connect a monitor or change the network.

## How the fix works

In the [Wine 11.0 source](https://github.com/wine-mirror/wine/blob/wine-11.0/dlls/dxgi/output.c#L337-L347), `WaitForVBlank` returns `E_NOTIMPL`. [Wine bug 56799](https://list.winehq.org/hyperkitty/list/wine-bugs@list.winehq.org/thread/JCBRA5FGEUAHOI6O3FULJJGXJ4WMGBOB/) describes a similar repaint issue. A diagnostic run with `WINEDEBUG=fixme-all,fixme+dxgi,warn+dxgi,warn+timer` confirmed that the Manager process calls this function.

[display/timing.cpp](../display/timing.cpp) implements a small subset of the public DXGI interfaces for software rendering. It enumerates the actual monitors reported by Win32 and provides a periodic 16 ms wait that returns `S_OK`. Actual wait times depend on the scheduler. This mechanism neither synchronizes with display hardware nor controls audio timing. The library provides no general-purpose 3D renderer, swap chain, or color management. Do not install it system-wide or use it with other applications.

The launcher sets `d2d1=d;dxgi=n` in `WINEDLLOVERRIDES` for this process only. The original installation, Wine system libraries, and macOS remain unchanged. The runtime copy and the library reside together in `Prefix/drive_c/SmartIP-Display`. At startup, the launcher compares the copy of `SmartIP.exe` with the original and prompts you to refresh the copy if they differ.

## Reproducing the test

On the Mac, we used the portable [LLVM-MinGW 20261215](https://github.com/mstorsjo/llvm-mingw/releases/tag/20261215) distribution from `llvm-mingw-20261215-ucrt-macos-universal.tar.xz`. We verified its SHA-256 hash against the release. The hash was `b4351e7d29b9b0a706802a29e9006b0c617e06608d8d781d521d463c783bf46c`. Keep the compiler, compiled DLL, EXE copies, and network device details out of Git.

Run the commands below from the repository root in a separate shell. Set `CXX` to the absolute path of the compiler. This test requires an existing Wine prefix.

```bash
set -eu
export CXX="/path/to/llvm-mingw/bin/x86_64-w64-mingw32-clang++"
root="$HOME/Library/Application Support/SmartIP-Wine"
testdir="$(mktemp -d "${TMPDIR:-/tmp}/smartip-check.XXXXXXXX")"
./display/build.sh "$testdir"
"$CXX" -std=c++17 -Wall -Wextra -Werror -O2 -static display/test.cpp -o "$testdir/check.exe" -ldxgi -luser32
(
    cd "$testdir"
    export WINEPREFIX="$root/Prefix" WINEARCH=win64 WINEDEBUG=fixme-all
    export WINEDLLOVERRIDES='winemenubuilder.exe,mscoree,mshtml=d;d2d1=d;dxgi=n'
    export PATH="$root/Runtime/Wine Stable.app/Contents/Resources/wine/bin:/usr/bin:/bin:/usr/sbin:/sbin"
    wine ./check.exe
)
```

Two independent builds produced the same DLL SHA-256 hash, `c956587e2d667345e21edde864f5ccc7fa2bb32dc6dddd4132a3bddca1dac289`. The test compared the display bounds reported by DXGI and Win32, verified that enumeration terminated correctly, and measured 186 ms for ten waits on a single monitor. The exit code was 0. The test does not communicate with the speakers.

For a fresh installation, let the original Genelec installer finish, quit Manager, and run `./display/stage.sh` followed by `./launcher/build.sh`. Both scripts refuse to overwrite an existing destination. Skip these steps on a Mac where the fix is already in place.

## Updates and rollback

Before making changes, quit Manager using **File → Exit**, back up your projects, and move both the `SmartIP-Display` folder and the launcher to a versioned backup. Use only the original installer to update the vendor application. Then stage the runtime copy again with matching library versions and check the new version's compatibility by inspecting the window. The test results here apply only to version 1.0.43.

To roll back on this Mac, quit Manager, move launcher 1.2 to a backup location, and copy `~/Library/Application Support/SmartIP-Wine/Launcher-1.1.backup` back to `~/Applications/Smart IP Manager.app`. Version 1.1 runs the original installation with standard DXGI, which also brings back the empty window issue.

## Verifying the installed app bundle

Launcher 1.2 passed the `codesign --verify --strict` signature check. After launching it from the user's Applications folder, we verified that `SmartIP.exe` ran as a child of the launcher and used the DXGI library from `SmartIP-Display`. The window showed two Online rows. A later visual check showed both rows still visible with an update available. We left the launcher running.

We reran `stage.sh` in a separate working directory. The resulting DLL matched the deployed library byte for byte, and the EXE copy matched the original EXE byte for byte. Overwrite protection prevented both a second run of `stage.sh` with the same destination and an attempt to build a launcher at an existing path.
