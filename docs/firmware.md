# Genelec 44x0 firmware for two 4430 speakers

## Results of the update under Wine on 29 December 2026

**Both Genelec 4430 speakers are running firmware `44x0-1.5.2-202608130829`, build `be2ab9`, and both updates have been confirmed.** We used Smart IP Manager 1.0.43 on macOS 15.7.9 with Wine 11.0 and launcher 1.2. Manager handled both the upload and confirmation. We used the public API only to read status information.

| Update order | Original version | Upload started | Upload finished, Offline | Online with Confirm prompt | Time from upload completion to Online |
| --- | --- | --- | --- | --- | --- |
| First speaker | 1.3.6 | 13:04:48 | 13:04:51 | 13:05:29 | 38 s |
| Second speaker | 1.4.5 | 13:11:57 | 13:12:00 | 13:12:42 | 42 s |

Timestamps in Manager’s local log have one-second resolution. The time between status changes in the application does not establish the exact duration of the audio interruption. We uploaded the firmware once per speaker. We updated the second speaker only after verifying the first update and receiving separate authorization. During each update, the other speaker remained Online in the log.

### Procedure and verification

1. Before each upload, we checked the model, firmware version, device identity, and full PoE power on the **Info** tab. A helper running under Wine controlled only the Manager window. Before clicking **Update** and again before clicking **Confirm**, it checked the current selection against the image of the tab we had just reviewed and verified the device’s network identity.
2. After each speaker rebooted automatically, we verified its identity, firmware version 1.5.2, and Active power state. We then clicked **Confirm** in Manager and verified that the prompt disappeared. When we relaunched Manager after the first update, it offered an update only for the second speaker.
3. After the second confirmation, we closed Manager. Both speakers returned HTTP 200 for reads of `device/info`, `device/pwr`, and `events` through the public API. Both reported the same `fwId` and build, an `ACTIVE` power state, and full power. The responses omitted the `confirmFwUpdate` field. Its absence alone would have been insufficient to verify confirmation.
4. In a new session, both speakers were Online at 13:13:46. At 13:13:54, Manager logged `Firmware is up to date.` for each speaker. The window showed no further update or confirmation prompts.

### Transient errors and test limitations

While the first speaker was coming back online, Manager received no response to three requests for device information. It logged the final attempt at 13:05:28 as an Error. One second later, it logged Online and one warning about a failed event read. After confirmation, the window still showed Error even though the speaker was responding to queries, including requests for operating data. Restarting Manager alone cleared the message. The cause of the event read failure remains undetermined. We did not upload the firmware again in response to the message.

During the upload to the second speaker, Manager reported five CPU load warnings ranging from 97% to 99%. Both speakers reported 65% during the final API check. The connection errors and CPU load warnings did not recur in the new session.

We did not initiate another speaker reboot after confirmation. We did not test audio, Dante streams, or operation after disconnecting PoE. We left the Dante receiver firmware unchanged. Screenshots, logs, device identifiers, and the one-off tools for controlling the window stayed out of Git.

## Baseline and pre-update assessment

The following assessment records the situation before either upload. When testing the native macOS approach, we downloaded the package to the Mac only. We performed no direct writes through the API.

Smart IP Manager 1.0.43 logged the same update offer twice for both speakers in a single session. Both rows showed **Update available**, and the zone displayed **Profile 0**. Both Bonjour services identified the 4430 model series.

| Row at the time of verification | Model | Running firmware reported by the device | Version offered by Manager |
| --- | --- | --- | --- |
| Top | 4430 | `44x0-1.4.5-202412161040` | `44x0-1.5.2-202608130829` |
| Bottom | 4430 | `44x0-1.3.6-202302200900` | `44x0-1.5.2-202608130829` |

Row order can change after device discovery. Before taking action, identify the speaker using **Info → Software**. We did not verify which speaker was on the left or right in the room. These versions refer to the Smart IP control firmware. The Dante receiver firmware is managed separately.

At the time of the check, the [Genelec Cloud version list](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/fwversions.php?upgrade_id=10&versions_limit=16) for this device group matched the update offered in the log. The [Manager product page](https://www.genelec.com/smart-ip-manager) still listed 1.4.9 from September 2025. To evaluate the offered version, we used [Genelec’s release notes for the exact 1.5.2 build dated 13 August 2026](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.5.2-202608130829). For the initial comparison, we read only the text metadata. The catalog listed a [different build of 1.4.5](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.4.5-202411281053) from the one running on the speaker in the top row. The available release notes do not explain the exact difference between the two builds. The device’s own response takes precedence when identifying the running version.

### How we verified the running versions

We matched the addresses in both rows to the devices using the log, the local neighbor table, and the USB Ethernet interface. We verified that no other connection was active on the control port. [Page 9 of the API guide](https://applicationmarket.crestron.com/content/Help/Genelec/Smart_IP_API_Documentation.pdf#page=9) warns against using Manager and the API concurrently. Manager remained open with the Network dialog displayed. We suspended its process for 0.336 s and verified that it was suspended before each request. Genelec does not explicitly describe this method of keeping the two clients from communicating at the same time. For routine checks, we recommend using the Info tab directly or closing Manager before using the API.

Each speaker returned HTTP 200 to a single `GET /public/v1/device/info` request. We used the `fwId`, `model`, and `upgradeId` fields from the [response described on page 13 of the API guide](https://applicationmarket.crestron.com/content/Help/Genelec/Smart_IP_API_Documentation.pdf#page=13). Both speakers reported update group 10. After we resumed Manager, the Bonjour connection remained active and the log showed both speakers Online with no further transitions to Offline.

### Assessment for each speaker

- **Bottom row, 1.3.6.** We recommended scheduling an update. Since that release, Genelec had improved [the precision of stored filter coefficients, power-saving mode timing, and keep-alive connections](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.3.13-202311101136) and [DHCP at startup](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.3.19-202403071454). [Versions 1.4.0 through 1.4.2](https://glmcloud.genelec.com/GenelecCloud/Firmware/v1/releasenote.php?bundle_name=44x0-1.4.2-202408150941) added multicast control and subwoofer bass management, fixed a problem with TCP/IP connection establishment, and introduced recovery from a specific firmware update error. The first upgrade from 1.3.6 cannot rely on that newer recovery feature.
- **Top row, 1.4.5.** Bringing both speakers to the same version during the same maintenance window made sense. The benefit was smaller if there was no audible pop at startup with the network audio input active and no need to retain the last volume setting. The change to Profile 0 applied to both speakers.

We found no requirement for an intermediate version in the available procedure. The offer of 1.5.2 alone did not establish that a direct upgrade from older firmware would succeed. Before installation, check which version the current release of Smart IP Manager offers for each speaker and follow any instructions from Genelec.

## What the update can change

| Version | Changes relevant to the 44x0 series according to Genelec |
| --- | --- |
| 1.5.2 | The speaker restores the last volume setting after reboot, including when using Profile 0. Check the listening level before rebooting. |
| 1.5.0 | Added support for a new type of external QSPI flash memory and automatic detection at startup. The benefit depends on the installed hardware. |
| 1.4.9 | According to Genelec, the revised startup sequence may resolve an issue in 1.4.8 that could cause loud white noise after startup in some installations. |
| 1.4.8 | Fixed an occasional pop at startup with the AoIP input active. |
| 1.4.7 | Fixed an issue with joining a multicast group when using a static IP address. |
| 1.4.6 | Reduced the keep-alive connection timeout to one minute. |
| 1.4.2 and 1.4.1 | Earlier changes introduced recovery from a specific update error and improved the reliability of TCP/IP connection establishment. |

The relevance of earlier changes depends on each speaker’s starting version. Genelec lists no security fix or change to device discovery for 1.5.2. We observed a [brief Offline indication during a manual device list refresh](stability.md#manual-refresh-in-the-same-session) in Manager. There is no guarantee that the update will change this behavior.

## Updating directly from macOS through the API

**We performed no writes through the API.** From macOS, we could identify the running version, retrieve the update offer from Genelec Cloud, and download the matching package. We found no verified procedure for installing and confirming it without Smart IP Manager. We sent no test writes to either device during this check.

### Checking the package on the Mac

A native macOS client downloaded the file from Genelec Cloud over HTTPS. The server identified the file as `44x0-1.5.2-202608130829.bun`. The HTTP 200 response contained 406,396 bytes, exactly matching Content-Length. Both entries we read in the header matched the offered version and the device group.

| Field | Verified value |
| --- | --- |
| fwId | `44x0-1.5.2-202608130829` |
| upgradeId | `10` for the package and both speakers |
| build | `be2ab9` |
| Locally calculated SHA-256 | `f876de50edec5393fc09e3e5297448fa5eb83680c858912dde7c0d0ac9d3566a` |

The hash identifies the downloaded copy. We did not independently verify the manufacturer’s signature. The package remains outside the repository.

### Scope of the public API

- The [Genelec Smart IP API](https://www.genelec.com/smart-ip-api) supports control and monitoring. [Page 4 of the publicly available v1 guide, revision 0.8.4](https://applicationmarket.crestron.com/content/Help/Genelec/Smart_IP_API_Documentation.pdf#page=4) states that it applies to firmware 1.3.25 and later. The older speaker running 1.3.6 fell outside that scope, although it responded to the version query.
- [Page 13](https://applicationmarket.crestron.com/content/Help/Genelec/Smart_IP_API_Documentation.pdf#page=13) describes `confirmFwUpdate` as a field in a status response. The specification provides neither a procedure for uploading the package nor a command for confirming the update permanently. We found support for reading firmware information in the [public Crestron module](https://github.com/Specialelektronik/Genelec). We found no verified implementation of the complete upload procedure.
- The installed Manager 1.0.43 contains text strings referring to firmware uploads. Those strings alone do not establish the transfer format, success criteria, or confirmation procedure for both starting versions. [Genelec’s procedure](https://support.genelec.com/hc/en-us/articles/9465351235346-How-do-I-update-the-firmware-on-the-4400-series-using-Smart-IP-Manager) calls for checking the speaker after its automatic reboot and confirming the update in Manager. Without confirmation, the speaker reverts to the previous version on the next reboot.

A direct installation would require obtaining the upload and confirmation specification for the 4430 from Genelec, verifying the upgrade path from both starting versions to 1.5.2, and establishing how to handle an interrupted write. Updating the Dante receiver cannot substitute for this procedure.

## Why we recommended running Windows natively

Genelec [lists Windows 10 and 11](https://support.genelec.com/hc/en-us/articles/360013237019-How-can-I-control-the-system) for Smart IP Manager. We found no evidence that Genelec had validated firmware updates under Wine. On this Mac, device discovery, status queries, and update checks worked. The [connection tests](stability.md) did not cover firmware uploads, rediscovery of a rebooted speaker, or confirmation. The [local rendering fix](display.md) addresses window repainting.

[Genelec’s procedure for the 4400 series](https://support.genelec.com/hc/en-us/articles/9465351235346-How-do-I-update-the-firmware-on-the-4400-series-using-Smart-IP-Manager) describes an automatic reboot after the upload and a brief period when the speaker is unavailable. An orange icon when the speaker returns means that the new firmware is awaiting confirmation. Without confirmation, the speaker reverts to the previous firmware on its next reboot. This safeguard applies once the new firmware is running. Genelec makes no guarantee in this procedure that the speaker will recover from an interrupted write or a loss of power.

## Can you upload firmware under Wine and defer the reboot?

**At 13:00 we deferred the original request to upload without rebooting. We proceeded with the uploads only after receiving authorization to reboot.** According to the [Genelec manual, section 5.5.3.4, steps 2 through 4](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=35), the speaker reboots automatically when the upload finishes. We found no option in Smart IP Manager 1.0.43 to defer that reboot.

The **Confirm** button is used only after the speaker returns to the network. Skipping confirmation does not delay the first reboot. At 13:00 Manager showed two speakers Online and offered 1.5.2 for both. The session log showed that no upload had started at that point. The file prepared on the Mac had not been sent to either speaker.

## Recommendations for future updates

1. Schedule an audio outage. Using the current version of Smart IP Manager on a computer running Windows natively, record the original versions and settings for both speakers, including the profile, level, inputs, and audio routing. Verify that the offered version is still the same.
2. Ensure a reliable Ethernet connection, uninterrupted PoE, and a continuous power supply to the computer. Prevent the computer from going to sleep. Before rebooting, mute the audio source and check the last volume setting.
3. Update one speaker at a time. During the upload, do not close the application, refresh the device list, or disconnect the cable. When the speaker returns, verify the version, status, profile, and level, then test audio at low volume. Confirm the new version only after these checks pass. Then proceed to the second speaker.
4. If an error occurs, leave the second speaker unchanged. If the state of the write is unclear, do not force a reboot. Record the status and contact Genelec support.

The [Smart IP Manager manual, June 2026, sections 5.5.3.4 and 5.5.3.5](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=35) describes confirmation, the information on the Info tab, and separate management of the Dante receiver firmware.
