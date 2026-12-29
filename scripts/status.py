#!/usr/bin/env python3
"""Summarize the last Smart IP Manager session without identifying or querying any devices."""
from collections import Counter
from pathlib import Path
import getpass
import re
import subprocess
import sys

home = Path.home()
root = home / "Library/Application Support/SmartIP-Wine"
folder = root / "Prefix/drive_c/users" / getpass.getuser() / "AppData/Roaming/SmartIP"
log = folder / "log.txt"
if not log.is_file():
    sys.exit("Smart IP Manager log not found. Run the app at least once.")
text = log.read_text(encoding="utf-8-sig", errors="replace")
_, start, run = text.rpartition("Starting Smart IP (version: ")
if not start:
    sys.exit("The log has no session start marker.")
version = re.match(r"[\d.]+", run)
print("Smart IP Manager version at last recorded startup", version.group() if version else "?")
print("Bonjour browser started:", "[mDNS] Starting Bonjour browser" in run)
print("Joined the multicast group:", "joinMulticast: true" in run)
print("Failed requests (Could not connect):", run.count("Could not connect: "))
print("Unknown speaker reports in the event monitor:", run.count("Speaker not found in event monitor:"))
print("Graceful shutdown initiated:", "Shutting down..." in run and "Stopping Bonjour browser" in run)
offline_after_online = 0
states = {}
for key, status in re.findall(r"([0-9A-Fa-f:-]{12,17}) Connection status: (\w+)", run):
    if states.get(key.lower()) == "Online" and status == "Offline":
        offline_after_online += 1
    states[key.lower()] = status
print("Online → Offline transitions:", offline_after_online)
print("Unique devices:", len(states))
print("Last recorded device states:", dict(Counter(states.values())))
# On macOS, lsof truncates process names. Also check the working directory of this instance.
lookup = subprocess.run(["/usr/sbin/lsof", "-nP", "-iTCP:5354", "-sTCP:ESTABLISHED",
                         "-Fpcn"], text=True, capture_output=True)
app_dirs = (root / "Prefix/drive_c/Program Files (x86)/Genelec/SmartIP",
            root / "Prefix/drive_c/SmartIP-Display")
connected = False
for segment in re.split(r"(?m)^p", lookup.stdout)[1:]:
    pid, *lines = segment.splitlines()
    if not pid.isdigit() or not any(s.lower().startswith("csmartip") for s in lines):
        continue
    cwd = subprocess.run(["/usr/sbin/lsof", "-a", "-p", pid, "-d", "cwd", "-Fn"],
                         text=True, capture_output=True)
    if any("n" + str(d) in cwd.stdout.splitlines() for d in app_dirs):
        connected = True
print("This instance has a live connection to the Bonjour service:", connected)
if not connected:
    print("The device states in the log may be out of date.")
