# Verification on the Mac

## Initial state on 29 December 2026

- MacBookPro15,1, Intel Core i9-8950HK, macOS 15.7.9 (24G830). GStreamer 1.26.6 was already installed.
- Homebrew still had metadata for Wine 7.0. No Wine executable was on PATH or in the usual Applications folder.
- We found an older installation of Smart IP Manager 1.0.34 on the Boot Camp volume. We neither launched nor updated it.
- The downloaded 1.0.43 package contains a 32-bit Inno Setup installer, a 64-bit application, and Bonjour64.msi. The application uses mDNS to discover services of type `_smart_ip._tcp`.
- The checksum of the downloaded Wine archive matched the expected value.

## Installation and first run

| Check | Result | Observation |
| --- | --- | --- |
| Wine and prefix | VERIFIED | wine-11.0, win64, cmd reported Windows 10.0.19045 |
| Installation | VERIFIED | Inno Setup 6.2.2 completed the installation. Bonjour64.msi returned 0. |
| Genelec | VERIFIED | SmartIP.exe is an x86-64 executable. The running application logged its version as 1.0.43. |
| Bonjour service | VERIFIED | RUNNING. The application connected to mDNSResponder.exe over the loopback interface on TCP port 5354. |
| Native mDNS | VERIFIED | Two distinct Smart IP services on the AX88179A USB Ethernet adapter, both on port 9000 |
| Discovery under Wine | VERIFIED | The application joined the multicast group and both devices appeared in the Manager log. |
| Initial connection | FAILED | Two connection attempts using the Wi-Fi source address remained in SYN_SENT. WinINet reported error 12029. |
| Automatic retry | VERIFIED | Manager reported both devices as Online and logged events for each. |
| Changes to the speakers | NOT TESTED | We issued no commands to change profiles, levels, delays, firmware, or network settings during this test. |

All times are local to the Mac. The application first launched at 11:03:21 and discovered both devices at 11:03:28. The initial connection failed at 11:04:43. Both devices were Online at 11:04:46. This report omits MAC addresses, device names, and IP addresses.

A follow-up check showed that macOS routed traffic for both link-local addresses over Ethernet. Unauthenticated `GET /device/info` requests reached both devices with automatic interface selection and with Ethernet selected explicitly. The HTTP 401 response established that the service was reachable. It did not establish that the client had retrieved the device status. Manager itself logged the Online status. We could not determine why the client initially used the Wi-Fi source address. We made no manual changes to macOS settings, interface order, or the routing table.

On the first run, Wine issued warnings about hostname resolution, disabled winemenubuilder, and a missing COM class. Prefix initialization also reported OLE errors and missing USB and Bluetooth entries. Both devices connected despite these messages. The application logged `Clip detected` and `profile changed` events immediately after connecting. These entries alone do not establish when the events occurred or whether the signal was clipping at the time of the check.

## Fixes after the first launch

- The user confirmed that the window was visible. The first instance continued running after a close request, and the user could not close it either. After checking the PID and working directory, we stopped the test process with the TERM signal. The cause of the unresponsive window remained unclear.
- When started from macOS, the first launcher version waited for access to the Documents folder. The system TCC log showed a request for `DocumentsFolder`, and the process was waiting in `getxattr`. This launch ended before Manager initialized. We saved the original symlinks from the prefix and replaced them with dedicated Windows folders. We left macOS permissions unchanged.
- Version 1.1 added a custom macOS menu and a separate launcher process that monitors the application's lifecycle. The previous launcher is stored as `Launcher-1.0.backup` in the local `SmartIP-Wine` folder.

## Relaunch with launcher 1.1

The new session log started at 11:21:37. Both devices were Online at 11:21:42. The log contained no `Could not connect` messages. We verified multicast group membership and a live connection on port 5354. The process tree confirmed that the app in the user's Applications folder had launched SmartIP.exe. The log showed no further wait for Documents access. Wine also reported that Kerberos was unavailable. We observed no effect on connectivity to these two devices.

The macOS UI automation tool could not read the contents of the Wine window. The network findings are based on Manager and system logs.

## Verification results

The user confirmed that the **File** menu worked and that choosing **Exit** closed the window. The log recorded `Shutting down...` and `Stopping Bonjour browser`. A process check confirmed that Manager, the native launcher, wineserver, and mDNSResponder.exe had all exited. Port 5354 was free. Apple system services remained active. We did not test the **Force Quit** option in the launcher 1.1 menu.

The second session contained ten `Speaker not found in event monitor` entries. At 11:23:15, Manager reported both devices as Offline and began reinitializing them. At 11:23:16, it reported both as Online again. We could not establish what triggered this refresh. The test confirmed that discovery, connection, and shutdown worked. Long-term stability remained unverified.

Manager also created a local firmware file in the isolated Documents folder. We did not initiate a device update during this test. The Genelec folder created in the user's personal Documents folder on the first attempt contained only a cache and an empty temporary file. After checking its origin and contents, we moved it to `~/Library/Application Support/SmartIP-Wine/FirstRun-Genelec`.

## English launcher 1.2.1 and disk image

On 29 December 2026 we verified that Manager was closed and saved the Czech launcher as `~/Library/Application Support/SmartIP-Wine/Launcher-1.2-cs.backup`. We installed the English launcher (build 4) in `~/Applications` and opened it at 15:10:10 local time. We checked the process tree and confirmed that its child ran from `SmartIP-Display`. The Wine prefix and speaker settings were left in place.

At 15:10:19, both devices entered the initial Offline and Initializing states. Manager logged both as Online at 15:10:20 and reported current firmware for each at 15:10:28. A visual check at 15:10:53 showed **Found 2 devices** and two separate **Online** rows in the **Default** zone. At 15:13:18 the same session still had a live Bonjour connection, no failed connection requests and no transitions from Online to Offline. We did not test audio during this check.

We verified the compressed DMG, mounted it read-only and checked the app signature and file list. It contained only the app and `Read Me.txt`. The project icon replaces the locally extracted icon in the release build. After removing the ad hoc signatures from disposable copies, the two launcher executables matched byte for byte. We ran the locally built launcher and did not open a second Manager instance from the disk image.

## Community license in launcher 1.2.2

On 29 December 2026 we built launcher 1.2.2 (build 5) for Intel Macs. We verified the ad hoc signatures and mounted the DMG read-only. The [project license](../LICENSE.md), the disk image's `LICENSE.txt` and the signed resource at `Contents/Resources/LICENSE.txt` in both apps matched byte for byte. The executable files also matched after removing signatures from test copies.

An isolated AppKit test exercised the **License…** menu action without launching Wine. It checked the displayed text against the full file, verified that the text was selectable and read-only, scrolled to the last paragraph, resized the window and reopened it after closing. The license window reads the bundled text without network access.

We saved launcher 1.2.1 as `~/Library/Application Support/SmartIP-Wine/Launcher-1.2.1.backup` and installed 1.2.2 without restarting the active launcher or Manager. We verified the installed bundle and the backup. The running session retained its original menu. The new menu takes effect on the next launch. We did not repeat the network, firmware or audio tests for this release.

## Launcher 1.3.0 and Sparkle

We tested build 6 on an Intel Mac running macOS 15.7.9 on 29 December 2026.

| Check | Result | Observation |
| --- | --- | --- |
| About | PASSED | AppKit rendered the light and dark views with build 6, Manager 1.0.43, Wine Stable 11.0_1, the 1.2 display fix and macOS 15.7.9. Missing and unfamiliar binaries produced distinct fallback labels. |
| Update preferences | PASSED | Sparkle reported a daily interval of 86,400 seconds. Toggling scheduled checks off and on worked. Silent installation was disabled. We triggered the background check directly instead of waiting a day. |
| Isolated upgrade | PASSED | A disposable app used the launcher's update controller and Sparkle 2.11.1, a separate bundle identifier, a temporary key and a loopback feed. A quiet menu reminder appeared. The test accepted the update, downloaded and extracted the DMG, and confirmed the restart. Sparkle waited for simulated Manager exit, replaced test build 6 with test build 7 and relaunched it. The new bundle passed signature verification. |
| Signed production feed | PASSED | A separate Sparkle probe loaded the signed release XML over loopback, verified the signature and identified 1.3.0 as current. It rejected a modified copy. An independent offline check also rejected a modified DMG and a modified feed. |
| Distribution | PASSED | The mounted read-only DMG passed verification. Both app signatures and licenses were checked. The embedded framework matched the pinned upstream distribution. The local and packaged executables matched after removing signatures from test copies. |
| Installed launcher | PASSED | The previous Manager session shut down normally. We backed up launcher 1.2.2, opened the installed 1.3.0, confirmed Sparkle was loaded, and verified the Manager child process, multicast membership and connection to Bonjour. |
| Speaker connectivity | UNVERIFIED | Both entries were already Offline in the previous session. The previously used USB Ethernet interface was absent, native Bonjour found no Smart IP advertisements during a five-second check, and the fresh Manager window showed zero devices. |
| Audio and firmware | NOT TESTED | The update tests issued no audio configuration or firmware commands. |

The isolated upgrade used a test payload. The older released launchers have no updater. Install 1.3.0 manually to start receiving signed [launcher updates](updates.md).
