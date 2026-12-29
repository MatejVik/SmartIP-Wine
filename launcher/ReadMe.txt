Smart IP Manager  |  English launcher for Intel Macs
====================================================

This is an independent launcher for a SmartIP-Wine installation.
It requires an Intel Mac running macOS 12 or later. We tested on macOS 15.7.9.

Before installing
-----------------
The launcher uses the existing Wine runtime, Windows environment and display
fix in ~/Library/Application Support/SmartIP-Wine. The image does not include
Wine, Genelec software, the display library, firmware, or your settings.

For a new installation, follow the instructions in the repository first.
Once you have run display/stage.sh, use this app in place of building the
launcher from source.

https://github.com/MatejVik/SmartIP-Wine/blob/v1.3.0/docs/installation.md

About and launcher updates
--------------------------
Open Smart IP > About Smart IP Launcher to see the installed components.
Version 1.3.0 is the first version with Sparkle. Install it manually once.
After that, choose Check for Updates… or leave Check Daily for Updates on.
Daily checks contact GitHub while the launcher is running. An available
update adds a dot to the Smart IP menu. Click Update Available… to review it.

Installation requires your approval. Save your work and use File > Exit in
Manager when ready to complete the update. The launcher can then restart.
This only updates the launcher. Wine, Manager, the DXGI fix and speaker
firmware are managed separately. See Sparkle-LICENSE.txt for Sparkle's terms.

SmartIP-Wine Community License 1.0
----------------------------------
You can use this tool on paid audio jobs and share it free of charge under
the license terms. Resale, paid bundles and charging for SmartIP-Wine
installation, support or customization require separate written permission.
Keep the license and attribution with each copy. Identify modified builds
and share your changes under the same terms when you distribute them.

Read LICENSE.txt on this disk image or choose Smart IP > License… from the
macOS menu bar while the launcher is running. Genelec software, firmware,
Wine and other third-party materials have their own terms.

Installing or replacing the launcher
------------------------------------
1. Save your work and choose File > Exit in Smart IP Manager. Wait for the
   Smart IP menu to disappear from the macOS menu bar.
2. In Finder, choose Go > Go to Folder and enter ~/Applications. If you have
   an earlier Smart IP Manager.app, move it to a backup location first.
3. Drag Smart IP Manager.app from the disk image into that folder. Eject
   the disk image, then launch the copy in ~/Applications.
4. Check the device list in the Default zone. The Smart IP menu in the menu
   bar lets you open the projects folder or request a normal shutdown.

The app has a local ad hoc signature and is not notarized by Apple. macOS
may block a downloaded copy. Check the SHA-256 checksum against the release
page. You can also build from the tagged source using launcher/build.sh.

To roll back, quit Manager and replace the launcher with your backup.
Keep the Wine environment and your projects in place.
