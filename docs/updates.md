# Updating Smart IP Launcher

## For operators

Version 1.3.0 (build 6) is the first launcher with [Sparkle](https://sparkle-project.org/documentation/). To upgrade from 1.2.2 or earlier, follow the [one-time DMG installation](installation.md#installing-the-english-launcher). Keep a copy of the working launcher before upgrading. The DMG requires the existing SmartIP-Wine environment.

Open **Smart IP** in the macOS menu bar while Manager is running.

- **About Smart IP Launcher** shows the launcher version and build, Smart IP Manager, Wine Stable, the DXGI display fix and macOS. The tested Manager binary reports 1.0.43 at startup even though its Windows file metadata says 1.0.37. About identifies the tested executable and DXGI library by SHA-256. It shows a short fingerprint for unknown builds and indicates missing files. The DXGI version refers to the project fix introduced with launcher 1.2.
- **Check for Updates…** starts an immediate check. This also works when scheduled checks are off.
- **Check Daily for Updates** toggles automatic checks. The default interval is 86,400 seconds while the launcher is running. A scheduled update adds a dot to the menu bar item and changes the manual command to **Update Available…**. Open it to review the update.
- When you are ready, choose the install option in Sparkle. After the download, approve installation and relaunch. If Manager is still running, save your work and choose **File → Exit** in Manager when convenient. The launcher waits for its Wine child to finish before proceeding with the requested relaunch.

Only the launcher bundle is updated. The release uses the project's icon, so the first update of a local build can replace its locally extracted icon. Projects, the Wine runtime and prefix, the Genelec installation, DXGI library and speaker firmware remain separate. For recovery, close Manager and restore the backed-up app in `~/Applications`. For an update of Genelec's software, see [Updates and rollback](display.md#updates-and-rollback).

## Network and signing

Sparkle requests the [latest release feed](https://github.com/MatejVik/SmartIP-Wine/releases/latest/download/appcast.xml) over HTTPS. GitHub and its download service receive ordinary network request metadata, such as the source IP address and user agent. Sparkle system profiling is disabled. The launcher adds no device identifiers, speaker addresses, log data or audio settings to the request. Turn off daily checks to check only on demand.

The app requires an EdDSA-signed feed bound to its bundle identifier. It verifies the archive signature before extraction. Silent installation is disabled. The app itself uses an ad hoc macOS signature and has not been notarized by Apple. The Sparkle signature authenticates updates. For the first install, obtain the DMG from the [official release](https://github.com/MatejVik/SmartIP-Wine/releases/latest), check its SHA-256 or build from reviewed source.

## Verifying downloaded files offline

Download the DMG and `appcast.xml` for the same version to one directory. From a trusted checkout of that version, run `swift launcher/VerifyRelease.swift "$OUT"` with `OUT` set to that directory. The tool uses the public key from the checkout and Apple's CryptoKit. It checks the signed XML, bundle identifier, build, version, download URL, file size and DMG signature. It never requests Keychain access.

## Publishing a release

1. Increase both version fields in `launcher/Info.plist`. The numeric build must strictly increase. Update the versioned download links, installation instructions and disk image readme. Prepare a short Markdown release summary outside Git.
2. On the release Mac, use the commands below from the repository root. Choose a new absolute output directory. Review the package before signing. The build scripts pin the [upstream distribution](https://github.com/sparkle-project/Sparkle/releases/tag/2.11.1) and include its license in the app and DMG.
3. The signing step uses the project-specific Sparkle key in the macOS login Keychain. It verifies that the public key matches `SUPublicEDKey` and signs the DMG and feed. Keep a secure backup of the signing key outside Git. Without it, existing clients may need a manual upgrade. Never put the private key in source, shell arguments, CI logs or release assets.

```bash
./launcher/package.sh "$OUT"
./launcher/sign-release.sh "$OUT" "$NOTES_MD"
swift launcher/VerifyRelease.swift "$OUT"
```

4. Verify the app signature and bundled licenses on the mounted read-only DMG. Exercise update discovery and installation on an isolated test app before publishing. Retain the previous known-good build for rollback.
5. Create a GitHub Release targeting the tested commit, tagged `v<version>`. Attach the versioned DMG, its `.dmg.sha256` file and the exact signed `appcast.xml`. Keep the feed filename stable. Editing the XML after signing invalidates the signature. Promote to latest only with all three assets present.
6. Download the assets without authentication. Compare the bytes with the originals and verify that Sparkle accepts the public feed and identifies the expected build. Keep work files, test applications and signing material out of the release.
