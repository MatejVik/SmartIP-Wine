# Installation on an Intel Mac

## Required files

| File | SHA-256 |
| --- | --- |
| SmartIPSetup_1.0.43.exe | `c9f5226937147aa1c46ae57220c0f64926d0e431b26951f568927b73e01a41ea` |
| wine-stable-11.0_1-macos-x64.tar.xz | `b50dc50ec7f41d58b115a6b685d4d1315ba3c797bd3aa0f49213f2703cb82388` |

We calculated the EXE hash from the local copy. [Genelec's product page](https://www.genelec.com/smart-ip-manager) lists the version. The installer contains a Genelec Oy certificate, and the Authenticode digest matches the file contents. We did not fully validate the chain of trust or check the certificate's revocation status.

The Wine archive comes from [release 11.0_1](https://github.com/Gcenx/macOS_Wine_builds/releases/tag/11.0_1). Its hash matches both GitHub Releases and the [Homebrew catalog](https://formulae.brew.sh/api/cask/wine-stable.json). Homebrew lists `fails_gatekeeper_check` and an older filename ending in `-osx64.tar.xz`. We use the release archive ending in `-macos-x64.tar.xz` directly and leave Gatekeeper settings unchanged.

## Directory layout

Under `~/Library/Application Support/SmartIP-Wine/`, `Runtime` contains the extracted Wine distribution, `Prefix` holds the Windows environment, and `Logs` stores local diagnostics. A dedicated Wine prefix isolates the Windows configuration. Wine processes run with the permissions of the current macOS user.

## Reproducing the installation

These steps apply to a fresh installation on an Intel Mac running the same version of macOS, with GStreamer already installed. Run the shell blocks in sequence in the same shell. Building the launcher requires Apple's developer tools. The diagnostic scripts use Python 3.

1. Obtain the original installer from Genelec and the Wine archive from the release linked above. Verify both checksums. The paths below assume both files are in Downloads. For the initial verification, we kept the Wine archive in a temporary working directory outside Git.
2. Start a fresh shell. The commands below check that the installation directory does not already exist before creating it.

```bash
set -eu
umask 077
root="$HOME/Library/Application Support/SmartIP-Wine"
archive="$HOME/Downloads/wine-stable-11.0_1-macos-x64.tar.xz"
exe="$HOME/Downloads/SmartIPSetup_1.0.43.exe"
test "$(shasum -a 256 "$archive" | cut -d' ' -f1)" = b50dc50ec7f41d58b115a6b685d4d1315ba3c797bd3aa0f49213f2703cb82388
test "$(shasum -a 256 "$exe" | cut -d' ' -f1)" = c9f5226937147aa1c46ae57220c0f64926d0e431b26951f568927b73e01a41ea
test ! -e "$root"
mkdir -m 700 "$root" "$root/Logs" "$root/Runtime"
tar -xf "$archive" -C "$root/Runtime"
export WINEPREFIX="$root/Prefix" WINEARCH=win64 WINEDEBUG=fixme-all
export WINEDLLOVERRIDES='winemenubuilder.exe,mscoree,mshtml=d'
export PATH="$root/Runtime/Wine Stable.app/Contents/Resources/wine/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export MVK_CONFIG_LOG_LEVEL=0
wine --version
wine wineboot -i > "$root/Logs/wineboot.log" 2>&1
wine cmd /c ver
```

3. In the new prefix, separate the standard Windows user folders from their macOS counterparts. Wine then uses its own project directories and can start without access to the user's personal Documents folder. The default `Z:` mapping still allows file access subject to the user's permissions and macOS privacy settings. We disable automatic creation of macOS shortcuts in this prefix and use neither Mono nor Gecko.

```bash
desk="$WINEPREFIX/drive_c/users/$USER/Desktop"
if [ "$(readlink "$desk")" = "$HOME/Desktop" ]; then
  mv "$desk" "$root/OriginalDesktopLink"
  mkdir -m 700 "$desk"
fi
u="$WINEPREFIX/drive_c/users/$USER"
mkdir -p "$root/OriginalLinks"
for folder in Documents Downloads Music Pictures Videos; do
  target="$HOME/$folder"
  if [ "$folder" = Videos ]; then target="$HOME/Movies"; fi
  if [ -L "$u/$folder" ] && [ "$(readlink "$u/$folder")" = "$target" ]; then
    test ! -e "$root/OriginalLinks/$folder"
    mv "$u/$folder" "$root/OriginalLinks/$folder"
    mkdir -m 700 "$u/$folder"
  fi
done
```

4. Run the original installer. Installing the software constitutes acceptance of the vendors' licenses, including the Genelec license bundled with the EXE. The interactive installer lets you review the terms.

```bash
wine "$exe" /NORESTART '/LOG=C:\smartip-install.log'
wine sc.exe query 'Bonjour Service'
```

For the local installation, we also used `/VERYSILENT /SUPPRESSMSGBOXES /SP- /NOICONS /MERGETASKS=!desktopicon` and redirected the output to `Logs/setup.log`. The installer invoked `msiexec.exe` to install the bundled `Bonjour64.msi`. Check `Prefix/drive_c/smartip-install.log` to verify that Inno Setup completed successfully and that MSI returned exit code 0. The service runs inside Wine. The macOS Bonjour service remains unchanged.

5. With Wine running in this prefix, you can extract the icon from the local Start menu shortcut. The extracted file is a PNG, even though the first attempt used the `.icns` extension. The build script converts it to ICNS. If the Genelec icon is unavailable, the script uses the Wine icon.

```bash
lnk="$WINEPREFIX/drive_c/ProgramData/Microsoft/Windows/Start Menu/Programs/Genelec/SmartIP/Smart IP Manager.lnk"
if [ -f "$lnk" ]; then
  XDG_DATA_HOME="$root/MenuData" XDG_CONFIG_HOME="$root/MenuConfig" \
    WINEDLLOVERRIDES='mscoree,mshtml=d' wine winemenubuilder.exe -t "$lnk" 'C:\SmartIP-icon.png'
fi
```

6. Quit Manager. From the repository root, set `CXX` and run `./display/stage.sh` to prepare the [display fix and runtime copy](display.md). Then run `./launcher/build.sh` to build the launcher. The script checks the installation, builds a local app bundle, and applies an ad hoc signature. It refuses to overwrite an existing launcher. To choose another destination, pass an absolute path for the new `.app` bundle as the first argument. The launcher resolves the installation path relative to the user's home directory and requires a working runtime and prefix.

## Installing the English launcher

Version 1.3.0 (build 6) adds About and [signed updates](updates.md) and includes an offline copy of the [SmartIP-Wine Community License 1.0](../LICENSE.md). If you already have the working Wine installation and display fix, skip steps 1–6 above. For a new installation, complete the setup through `./display/stage.sh` in step 6 before using the disk image. You can skip the icon extraction in step 5 and the local launcher build when using the DMG.

1. Download the [DMG and its SHA-256 file](https://github.com/MatejVik/SmartIP-Wine/releases/tag/v1.3.0) to the same folder. Check that the digest in the checksum file matches the release notes. In that folder, run `shasum -a 256 -c SmartIP-Launcher-1.3.0-macOS-x86_64.dmg.sha256` and check for `OK`.
2. Save your work, choose **File → Exit** in Manager and wait for the **Smart IP** menu to disappear. In Finder, open `~/Applications` and move any existing `Smart IP Manager.app` to a backup location outside that folder.
3. Open the image, copy **Smart IP Manager.app** into `~/Applications`, eject the image and open the installed copy. Check the speaker list and the **Smart IP** menu. To roll back, quit Manager and replace the launcher with the backup. Leave the prefix and projects in place.

The image uses the project's speaker icon. A local build uses the icon from the installation. Both variants have an ad hoc signature. Apple has not notarized the app, so macOS may block a downloaded copy. You can build the launcher locally from the tagged source using `./launcher/build.sh`.

To package the release from source on macOS, run `./launcher/package.sh "$HOME/Downloads/SmartIP-Launcher-1.3.0"` from the repository root with Apple's developer tools installed. The output directory must be new. The script builds a fresh launcher without reading the Wine installation, checks that the app and image contain identical copies of the license, creates a compressed read-only DMG, verifies the image and writes its SHA-256 file. The separate [release signing step](updates.md#publishing-a-release) generates the signed `appcast.xml` that accompanies the DMG and checksum. The build directory stays local.

Both builds download Sparkle 2.11.1 from its official GitHub release and check the pinned SHA-256 digest before extraction. For an offline build, set `SPARKLE_ARCHIVE` to the absolute path of the original `Sparkle-2.11.1.tar.xz` archive. The same check applies.

## Using the launcher

`launcher/main.swift` starts Wine as a child process. The **Smart IP** menu in the macOS menu bar remains available even if the Windows application window stops responding. The launcher exits when its child process ends. It does not install a login item.

**Open Projects Folder** opens the Documents folder in the prefix. The default location for working data is `Prefix/drive_c/users/<username>/Documents/Genelec`. Before moving projects, verify their actual location and back them up.

**License…** opens the full project terms in a read-only window. Closing the window leaves Manager running. You can also read `LICENSE.txt` on the disk image or in the app bundle under `Contents/Resources` without launching Manager.

**Quit Smart IP Manager…** runs `taskkill /IM SmartIP.exe` without `/F` in this specific prefix. If the process is still running after eight seconds, a confirmation dialog appears with **Keep Running** selected by default. Only if you explicitly choose **Force Quit** does the launcher send `SIGTERM` to its own child process. It never stops all Wine instances. Forcing the app to quit may discard unsaved changes.

## Diagnostics

- In Finder, choose **Go → Go to Folder**, enter `~/Applications`, and open **Smart IP Manager**. macOS manages local network permissions. Manager needs access to the same network as the speakers.
- Compare the output of `dns-sd -B _smart_ip._tcp local.` with what Manager shows. Press Ctrl+C to stop the command. A single service instance can appear on multiple interfaces.
- From the repository root, run `python3 -B scripts/status.py`. The script reads the latest session in the log and checks for a live connection to the Bonjour service on local TCP port 5354. An **Online** result reflects the last device state recorded in the log. A live socket connection to the service alone does not establish that the speaker is reachable.
- The application log at `Prefix/drive_c/users/<username>/AppData/Roaming/SmartIP/log.txt` contains device identifiers. Each launch from Finder overwrites the Wine output in `Logs/launcher.log`. Keep logs out of the repository.
- On first launch with both Wi-Fi and Ethernet active, allow up to two minutes. If a device remains Offline, check routing with `route -n get <speaker-IP>` and source addresses with `lsof -nP -iTCP:9000`. Verify the actual ports advertised through Bonjour. Both devices advertised port 9000 in this test.

## Rollback

Quit Manager. Move both the launcher at `~/Applications/Smart IP Manager.app` and the entire `~/Library/Application Support/SmartIP-Wine` directory to a backup location. Keep separate copies of your projects and saved configurations outside the prefix as well. To restore the installation, return both items to their original locations. This procedure requires no system service removal or changes to Boot Camp.
