#!/usr/bin/env python3
"""Souhrn lokálního výstupu watch.py bez síťových identifikátorů."""
import argparse
from collections import Counter
import json
from pathlib import Path
import statistics

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("measurement", type=Path)
args = parser.parse_args()
events = [json.loads(line) for line in args.measurement.read_text().splitlines() if line.strip()]
if not events or events[0]["kind"] != "begin":
    parser.error("Chybí úvod měření.")
target = events[0]["seconds"]
print("Začátek", events[0]["time"], "plán", target, "s")
complete = events[-1]["kind"] == "end" and events[-1]["elapsed"] >= target
print("Dokončeno" if complete else "Neúplné měření")
for speaker in ("A","B"):
    samples = [e for e in events if e["kind"] == "ping" and e["speaker"] == speaker]
    unique = {e["seq"]: e["ms"] for e in samples}
    print(speaker, len(unique), "jedinečných odpovědí,", len(samples)-len(unique),"duplicit")
    if unique:
        print("  RTT [ms] min / medián / průměr / max", " / ".join(
              f"{op(unique.values()):.3f}" for op in (min, statistics.median, statistics.mean, max)))
    exits = [e["exit"] for e in events if e["kind"] == "process-end" and e["source"] == speaker]
    if complete and exits == [0]:
        print("  Chybějících odpovědí",len(set(range(target))-set(unique)))
    else:
        print("  Úplný počet odeslaných paketů nelze zaručit.")
print("Nativní Bonjour", dict(Counter(e["action"] for e in events if e["kind"] == "bonjour")))
print("Počty událostí", dict(Counter(e["kind"] for e in events)))
print("Online → Offline během relace", sum(e["kind"] == "state" and e["previous"] == "Online"
                                           and e["current"] == "Offline" for e in events))
for e in events:
    if e["kind"] == "state":
        print(e["time"], "zařízení",e["device"],e["previous"] or "nová relace","→",e["current"])
    elif e["kind"] in ("browse-start","browse-stop","log-reset","closing","connect-error","timeout"):
        print(e["time"],e["kind"])
