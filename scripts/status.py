#!/usr/bin/env python3
"""Anonymní shrnutí posledního startu Smart IP Manageru. Žádné dotazy na zařízení."""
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
    sys.exit("Chybí log Manageru. Spusť aplikaci alespoň jednou.")
text = log.read_text(encoding="utf-8-sig", errors="replace")
_, start, run = text.rpartition("Starting Smart IP (version: ")
if not start:
    sys.exit("V logu chybí začátek relace.")
version = re.match(r"[\d.]+", run)
print("Poslední zaznamenané spuštění", version.group() if version else "?")
print("Bonjour browser spuštěn:", "[mDNS] Starting Bonjour browser" in run)
print("Připojení k multicastu:", "joinMulticast: true" in run)
print("Neúspěšné požadavky (Could not connect):", run.count("Could not connect: "))
print("Neznámý reproduktor v monitoru událostí:", run.count("Speaker not found in event monitor:"))
print("Zahájeno řádné ukončení:", "Shutting down..." in run and "Stopping Bonjour browser" in run)
offline_after_online = 0
states = {}
for key, status in re.findall(r"([0-9A-Fa-f:-]{12,17}) Connection status: (\w+)", run):
    if states.get(key.lower()) == "Online" and status == "Offline":
        offline_after_online += 1
    states[key.lower()] = status
print("Přechody Online → Offline:", offline_after_online)
print("Počet unikátních zařízení:", len(states))
print("Naposledy zaznamenané stavy:", dict(Counter(states.values())))
# Na macOS lsof zkracuje název procesu. Kontrolujeme i pracovní adresář této instance.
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
print("Živé spojení této instance se službou Bonjour:", connected)
if not connected:
    print("Stav zařízení v logu může být historický.")
