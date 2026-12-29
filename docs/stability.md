# Connection status and device visibility

## Reproducing the issue in version 1.0.43 on 29 December 2026

We checked three things separately. First, could we reach each speaker over Ethernet and see its Bonjour advertisement? Second, what status did the Genelec client report? Third, did the device list appear in the window? Success at one layer does not verify the others.

### Earlier observations

| Local time on the Mac | Observation |
| --- | --- |
| 11:23:15–16 | Both speakers went through Offline → Initializing → Online. The event monitor reported an unknown device ten times in the same session. No concurrent network measurements were available. |
| 11:48:52 | Both devices were Online in a later session. |
| 11:49:26–27 | The log shows Bonjour discovery stopping and restarting twice before the devices reinitialized. Manager reported both devices as Online again within one second. The Bonjour entries themselves have no timestamps. |
| 11:51:38–43 | A new run using macOS launcher 1.1. Two distinct devices were Online five seconds after logging began. |

### Network interfaces and the application window

Native Bonjour reported two `_smart_ip._tcp` services on interface 20, both on port 9000. In the same Wine prefix, both `wine ipconfig /all` and `wine wmic nicconfig get IPAddress,IPEnabled` showed the IPv4 addresses of the USB Ethernet and Wi-Fi interfaces. The application configuration specifies a 60 s mDNS query interval. AppConfig.txt contains no manually selected network adapter.

The [Smart IP Manager manual, pages 18–20](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=18) mentions manual selection. The [release notes for version 1.0.39](https://www.genelec.com/-/news/genelec-smart-ip-manager-software-updated-to-version-1.0.39) describe automatic discovery across all detected interfaces.

After several minutes, a visual check confirmed that the top of the window still read “Uninitialized…” and the device tree contained only “root”. In this run, the log reported “Online” even though the window failed to display the speakers. Activating the window did not resolve the issue. The screenshots remain on the Mac.

### Settings → Audio network in 1.0.43

We verified this dialog on 29 December 2026 after the display fix in launcher 1.2. The user opened **Settings → Audio network**. We visually confirmed three fields in the **Network** window, labeled **System user**, **System password**, and **Monitoring port**, plus a **Continue** button. The dialog has no **Network interface** field. We saw no empty drop-down list or partially rendered row. The monitoring port determines where the application receives events. It does not select a network adapter.

[Genelec's announcement for version 1.0.39](https://www.genelec.com/-/news/genelec-smart-ip-manager-software-updated-to-version-1.0.39) describes automatic scanning of all detected interfaces without requiring manual selection. Genelec does not explicitly mention removing the field. The [June 2026 manual, section 5.2, page 20](https://assets.ctfassets.net/4zjnzn055a4v/HudzI5IcGBkjZI1jW3EnY/28e3c8e2f9db538280770bbb5f52aee5/Smart_IP_Manager_Operating_Manual_6-2026.pdf#page=20) also describes a Network interface selector. That detail differs from what we observed in version 1.0.43.

Both USB Ethernet and Wi-Fi were active with the dialog open. Native Bonjour found the same two speakers again on en20. The `route -n get` command also returned en20 for both management addresses. Manager had a live connection to Bonjour, and the last recorded status of both devices was Online. AppConfig.txt was byte-for-byte identical to the copy taken before the rendering fix. The screenshot and configuration file remain outside Git.

The layout is consistent with automatic discovery and gives no indication of a Wine defect. Manager can find both speakers without a manual interface selector in this dialog. We did not compare the same version running on native Windows. We needed no changes to the application, login settings, monitoring port, routing, or speakers.

### Reproducing the diagnostics

1. On the Mac, use `dns-sd -B _smart_ip._tcp local.`, `dns-sd -L`, and `dns-sd -G v4` to find the two current management addresses. Verify that both use the same network interface. Do not use the Dante addresses.
2. Start Manager. From the repository root, run the command below with the verified interface and two addresses in local shell variables. Save the output outside the repository.
3. Compare the timing of `browse-stop`, `browse-start`, and `state` events and native Bonjour notifications with the timing of ICMP replies. The monitoring script timestamps events as it reads them. Timing accuracy depends on scheduling and when log entries are written. The device numbers in the log and the letter labels in the ICMP test are assigned independently.

```bash
umask 077
python3 -B scripts/watch.py "$NIC" "$IP_A" "$IP_B" --seconds 360 > "$TMPDIR/smartip-monitor.jsonl"
```

The script pings only the two specified addresses on the directly connected network. It sends an ICMP request to each speaker every second using the appropriate source address, monitors Bonjour announcements on the selected interface, and reads new log entries. The test establishes reachability at each sample time. It cannot rule out brief interruptions between samples or failures of the HTTP service itself.

Run `python3 -B scripts/report.py "$TMPDIR/smartip-monitor.jsonl"` to generate a summary. The script also checks that both measurement processes exited and distinguishes the initial Offline state in a new session from a transition to Offline after the device was Online.

## Verification after the display fix

The [rendering change](display.md) made the device list visible in the test run and again when we launched the installed app bundle directly from the user's Applications folder. Both devices initially showed Online. Later, the same column showed Update available. No manual interface selection was necessary. The automation process lacked the macOS Accessibility permission needed to select menu items. We could not verify the interface drop-down list during this test.

### Controlled application restart and transition to Offline

We kept the independent network measurements running while deliberately switching from the test instance to launcher 1.2. A normal shutdown request using `taskkill` without `/F` left the window open. After checking that no project or dialog was open, we sent the test process the TERM signal. For routine use, prefer **File → Exit**.

- At 12:07:50.96, Manager started a new log and began Bonjour discovery.
- Between 12:07:51.16 and 12:07:53.68, the event monitor reported an unknown speaker 17 times. In this test, all these messages appeared before discovery of both speakers was complete.
- At 12:07:53.99, we observed the initial Offline and Initializing states for both devices. At 12:07:54.09, we read both Online entries from the log. The difference of approximately 100 ms corresponds to one sampling interval of the log reader. The exact duration of the transition is unknown.
- Native Bonjour reported no service removal during the transition, and both speakers responded to ICMP. At 12:07:39.59, we observed two slower responses of about 79 ms between application runs. This spike occurred outside the initialization period.

These observations confirm that the log can show Offline while Manager refreshes the list at startup even when the device is reachable. We track the initial transition at startup separately from a transition from Online to Offline in the same session. The two discovery restarts are a strong clue for the earlier event at 11:49. The 11:23 event lacks a time-aligned network trace. The available evidence cannot establish whether a cable was disconnected, a device restarted, or the user took any specific action.

## Reachability of both devices

The start times below are local to the Mac. Some measurement windows overlapped, so we do not combine their durations or packet counts into a single continuous run. A and B stand in for network identifiers.

| Start | Duration | A, B – replies | A, B – mean RTT (ms) | A, B – maximum RTT (ms) | Observation |
| --- | --- | --- | --- | --- | --- |
| 11:51:23 | 6 min | 360/360, 360/360 | 0.530 / 0.630 | 18.814 / 44.682 | 0% packet loss, no Bonjour service removal. The window still showed Uninitialized. |
| 11:54:51 | 4 min | 240/240, 240/240 | 0.435 / 0.404 | 0.703 / 0.762 | Switched to a test run with Direct2D disabled. No gaps in replies. |
| 12:04:14 | 5 min | 298, 298 | 0.732 / 0.700 | 78.971 / 79.035 | Deliberate application restart with launcher 1.2. Both sequences ran from 0 to 297 without gaps. No service removal. |
| 12:08:26 | 3 min | 179, 179 | 0.496 / 0.477 | 0.934 / 0.973 | Launcher 1.2 without a restart. Both devices stayed Online. No Bonjour service removal. |
| 12:09:49 | 90 s | 90/90, 90/90 | 0.535 / 0.464 | 1.062 / 0.950 | Separate check that both measurement processes completed. No packet loss or Offline state. |

In the five-minute and three-minute tests, the first version of the script stopped when its timer expired, before both ping commands had finished. There were no gaps in the sequence numbers we collected. Without a summary of packets sent, we cannot count the missing final samples as either losses or successful replies. The revised `watch.py` allows a limited grace period for both commands to finish. We verified 90/90 replies from each speaker with this version.

## Manual refresh in the same session

The user selected **File → Query/refresh devices** in the running instance of Manager 1.0.43 and confirmed that both speakers were visible afterward. Launcher 1.2 had started this session at 12:07:50. The entire log contains a single application start. We recorded the following sequence immediately after the refresh.

| Observation | Speaker A | Speaker B |
| --- | --- | --- |
| Status before refresh | Online | Online |
| Speaker not found in event monitor during refresh | 7 messages | 7 messages |
| 12:11:53 | Offline → Initializing → Online | Offline → Initializing → Online |
| Status after refresh | Online | Online |

We checked both device identifiers and addresses in the local log. All fourteen messages referred to this pair exclusively. Every status change during the manual refresh had the same timestamp to the second. The session contained no `Could not connect` error or process restart. Unlike the 11:49 session, the log for this click showed no stop and restart of the Bonjour browser. A refresh can therefore occur without restarting Bonjour.

**Limitations.** The independent measurement ended at 12:11:26, approximately 27 seconds before the recorded manual refresh. We have no concurrent ping or native Bonjour monitoring data for that specific action. Independent monitoring was running during the earlier controlled application restart. The three-minute window without manual intervention showed no transitions from Online to Offline.

**Conclusion.** A manual refresh within the same session reproduced the brief Offline state on both devices. The sequence is consistent with the client rebuilding the list and reinitializing its entries. This is also a likely explanation for the event at 11:23:15, when the same event monitor messages appeared and Manager reported both speakers as Online again at the same time. The exact cause of the 11:23 event remains unverified. A brief Offline status during a refresh is insufficient evidence of an interruption to the network link or audio. These measurements do not establish long-term stability, audio quality, Dante stream stability, or PTP performance.
