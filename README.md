# Genelec Smart IP Manager on macOS with Wine

This project documents how to run Genelec Smart IP Manager 1.0.43 on an Intel Mac without rebooting into Windows. It covers the local installation and tests of speaker discovery and status reporting. Genelec lists [Windows 10 and 11](https://support.genelec.com/hc/en-us/articles/360013237019-How-can-I-control-the-system) as supported operating systems.

## English launcher for Intel Macs

[Download launcher 1.3.0 for macOS (DMG)](https://github.com/MatejVik/SmartIP-Wine/releases/download/v1.3.0/SmartIP-Launcher-1.3.0-macOS-x86_64.dmg) · [Release notes and SHA-256](https://github.com/MatejVik/SmartIP-Wine/releases/tag/v1.3.0)

The disk image contains the English menu bar launcher, installation instructions and the project license. It requires the [local Wine environment, Smart IP Manager and display fix](docs/installation.md). The launcher targets Intel Macs running macOS 12 or later and was tested on macOS 15.7.9. It has an ad hoc signature and is not notarized. See [Installing the English launcher](docs/installation.md#installing-the-english-launcher) for upgrade and rollback instructions.

**Upgrading from 1.2.2 or earlier?** Install 1.3.0 from the DMG once. Earlier launchers have no built-in updater. Keep your existing Wine environment and projects in place.

## About and updates

In the macOS menu bar, open **Smart IP → About Smart IP Launcher** to see the launcher version and build, Smart IP Manager, Wine Stable, the DXGI display fix and macOS.

- **Check for Updates…** checks for a newer launcher immediately.
- **Check Daily for Updates** is on by default. You can turn it off. A dot next to **Smart IP** and the **Update Available…** menu item indicate a new version without interrupting work.
- Review the release and approve installation when convenient. Save your work and choose **File → Exit** in Manager when prompted. The launcher can then finish installing and restart.

Updates use [Sparkle](https://sparkle-project.org/) and a signed feed on GitHub. Only the launcher bundle is replaced. Wine, Genelec software, the display library and speaker firmware have independent update procedures. See [Update checks, privacy and release verification](docs/updates.md).

## License

**Free for professional use · Source available · No resale**

The [SmartIP-Wine Community License 1.0](LICENSE.md) covers the original launcher, display library, scripts, artwork and documentation. You may use the tools on paid jobs, including concerts, recording sessions and AV installations. You can charge a client for calibrating speakers with SmartIP-Wine.

- You may share original or modified copies free of charge. Include the license, preserve attribution, identify your changes, label unofficial builds and distribute your changes under the same terms.
- You need separate written permission to sell or rent the software, charge for access, include it in a paid bundle, or charge specifically for installing, configuring, maintaining, supporting or customizing SmartIP-Wine.

Read the full terms in **Smart IP → License…** on the macOS menu bar or in `LICENSE.txt` on the disk image. Genelec Smart IP Manager, firmware, Wine and other third-party materials remain under their own terms. The disk image and launcher include the upstream Sparkle license in `Sparkle-LICENSE.txt`. SmartIP-Wine is an independent project by [MatejVik](https://github.com/MatejVik).

## Starting the app on this Mac

In Finder, choose **Go → Go to Folder** (⇧⌘G), enter `~/Applications`, and open **Smart IP Manager.app**. You can start the app without Terminal. While it runs, the **Smart IP** menu in the macOS menu bar provides access to About, update checks, projects, license terms and quit controls.

**Launcher 1.2** fixes the blank window that showed only `Uninitialized… / root`. We tested it on macOS 15.7.9 with Wine 11.0. At startup, Manager displayed **Found 2 devices** and listed both speakers as **Online** in the **Default** zone.

**On 29 December 2026, we updated two Genelec 4430 speakers to firmware 1.5.2 through Wine, one at a time.** One was running 1.3.6 and the other 1.4.5. Each speaker rebooted automatically, and we confirmed the update after it came back online. We verified the version through each speaker’s API. A fresh Manager session showed both speakers online and reported that their firmware was up to date. The [firmware update log](docs/firmware.md) also covers the temporary **Error** status on the first speaker. These results apply to the two speakers and the setup we tested.

Manager scans network interfaces automatically. In the version we tested (1.0.43), [Settings → Audio network](docs/stability.md#settings--audio-network-in-1043) contains the credentials and monitoring port. There is no manual network adapter selection in this dialog. Both Wi-Fi and USB Ethernet were active on the test Mac. Manager reached both speakers over Ethernet without manual switching.

The right pane waits for you to select a speaker. Click a speaker’s name in the list on the left to see its details. We did not test volume control, audio profiles, configuration changes, or audio streaming.

We reproduced a brief **Offline** status on both speakers by choosing **File → Query/refresh devices**. Both entries returned to **Online** within the same second. If a speaker stays offline after a refresh, follow the procedure in the stability report to check network connectivity independently.

- [Display fix, build instructions, and rollback](docs/display.md)
- [Connection stability measurements and the brief Offline status](docs/stability.md)
- [44x0 firmware 1.5.2, release notes, and risks of updating through Wine](docs/firmware.md)

## Quitting the app

Use **File → Exit** in Manager first. If the window stops responding, choose **Smart IP → Quit Smart IP Manager…** in the macOS menu bar. After eight seconds, the launcher may offer to force quit. Check for open dialogs and unsaved changes first. **Keep Running** preserves the session. **Force Quit** terminates only the process started by this launcher and may discard unsaved work.

## Scope

- Wine runs from a dedicated installation in the user’s Library folder with its own 64-bit Windows environment (Wine prefix). The Boot Camp installation and other Wine prefixes remain separate.
- The original [Genelec installer](https://www.genelec.com/smart-ip-manager) is unmodified. This repository contains no binaries from Genelec, Apple, or Wine.
- Verification covers application startup, the Bonjour service, device discovery, and reading device status. Each step has its own result.
- Git tracks procedures, source code for the helper tools, and measurement summaries. Logs, device identifiers, network addresses, and private files stay on the Mac.

[Installation and checksums](docs/installation.md) · [Verification log](docs/verification.md)
