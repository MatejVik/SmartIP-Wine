#!/usr/bin/env python3
"""Summarize local watch.py output without displaying network identifiers."""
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
    parser.error("The measurement is missing its initial begin event.")
target = events[0]["seconds"]
print("Started", events[0]["time"], "· Planned duration", target, "s")
complete = events[-1]["kind"] == "end" and events[-1]["elapsed"] >= target
print("Measurement complete" if complete else "Measurement incomplete")
for speaker in ("A","B"):
    samples = [e for e in events if e["kind"] == "ping" and e["speaker"] == speaker]
    unique = {e["seq"]: e["ms"] for e in samples}
    print(speaker, len(unique), "unique replies,", len(samples)-len(unique),"duplicates")
    if unique:
        print("  RTT [ms] min / median / mean / max", " / ".join(
              f"{op(unique.values()):.3f}" for op in (min, statistics.median, statistics.mean, max)))
    exits = [e["exit"] for e in events if e["kind"] == "process-end" and e["source"] == speaker]
    if complete and exits == [0]:
        print("  Missing replies",len(set(range(target))-set(unique)))
    else:
        print("  Cannot verify the total number of packets sent.")
print("Native Bonjour", dict(Counter(e["action"] for e in events if e["kind"] == "bonjour")))
print("Event counts", dict(Counter(e["kind"] for e in events)))
print("Online → Offline transitions during the session", sum(e["kind"] == "state" and e["previous"] == "Online"
                                           and e["current"] == "Offline" for e in events))
for e in events:
    if e["kind"] == "state":
        print(e["time"], "device",e["device"],e["previous"] or "new session","→",e["current"])
    elif e["kind"] in ("browse-start","browse-stop","log-reset","closing","connect-error","timeout"):
        print(e["time"],e["kind"])
