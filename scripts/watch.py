#!/usr/bin/env python3
"""Monitor two previously discovered Genelec speakers simultaneously on macOS without changing their configuration."""
import argparse
import getpass
import ipaddress
import json
from pathlib import Path
import re
import selectors
import socket
import subprocess
import time
from datetime import datetime

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("interface", help="Network interface on which both services were advertised")
parser.add_argument("speakers", nargs=2, type=ipaddress.IPv4Address, help="Verified management addresses from the _smart_ip._tcp service")
parser.add_argument("--seconds", type=int, default=360, choices=range(10,3601), metavar="10..3600")
args = parser.parse_args()
iface = socket.if_nametoindex(args.interface)
config = subprocess.check_output(["/sbin/ifconfig", args.interface], text=True)
ranges = []
for ip, mask in re.findall(r"\binet ([\d.]+) netmask (0x[0-9a-f]+)", config):
    subnet = ipaddress.IPv4Interface(f"{ip}/{ipaddress.IPv4Address(int(mask,16))}")
    if all(addr in subnet.network and addr not in
           (subnet.network.broadcast_address,subnet.network.network_address,subnet.ip)
           and not addr.is_loopback and not addr.is_multicast for addr in args.speakers):
        ranges.append(subnet)
if len(ranges) != 1 or len(set(args.speakers)) != 2:
    parser.error("Specify two distinct device addresses on a subnet directly connected to the selected interface.")
folder = Path.home() / "Library/Application Support/SmartIP-Wine/Prefix/drive_c/users"
log = folder / getpass.getuser() / "AppData/Roaming/SmartIP/log.txt"
if not log.is_file():
    parser.error("Start Smart IP Manager first.")
start = time.monotonic()
children = {}
events = selectors.DefaultSelector()
known = {}
last = {}
metadata = log.stat()
offset = metadata.st_size
remaining = b""

def report(kind, **values):
    print(json.dumps(dict(time=datetime.now().isoformat(timespec="milliseconds"),
                          elapsed=round(time.monotonic()-start,3), kind=kind, **values)), flush=True)

def parse_app(line, historical=False):
    found = re.search(r"([a-fA-F0-9:-]{12,17}) Connection status: (\w+)", line)
    if found:
        device = known.setdefault(found[1], len(known)+1)
        previous = last.get(device)
        last[device] = found[2]
        if not historical:
            report("state", device=device, previous=previous, current=found[2])
    if not historical:
        for needle, event in (("Starting Bonjour browser","browse-start"),
                              ("Stopping Bonjour browser","browse-stop"),
                              ("Could not connect: ","connect-error"),
                              ("Speaker not found in event monitor","event-unknown"),
                              ("Shutting down...","closing")):
            if needle in line:
                report(event)

def app_changes():
    global metadata, offset, remaining
    try:
        current = log.stat()
        if current.st_ino != metadata.st_ino or current.st_size < offset:
            report("log-reset")
            offset, remaining = 0,b""
            last.clear()
        metadata = current
        if current.st_size > offset:
            with log.open("rb") as stream:
                stream.seek(offset)
                data = remaining + stream.read()
                offset = stream.tell()
            *lines, remaining = data.split(b"\n")
            for line in lines:
                parse_app(line.decode("utf8","replace"))
    except FileNotFoundError:
        pass

def spawn(label, cmd):
    child = subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,bufsize=0)
    children[label] = child
    events.register(child.stdout,selectors.EVENT_READ,label)

def digest(label, line):
    if label == "mdns":
        fields = line.split()
        if len(fields) >= 5 and fields[1] in ("Add","Rmv") and fields[3] == str(iface):
            report("bonjour", action=fields[1])
    else:
        reply = re.search(r"icmp_seq=(\d+).*?time[=<]([\d.]+)",line)
        if reply:
            report("ping", speaker=label, seq=int(reply[1]), ms=float(reply[2]))
        elif "timeout" in line.lower():
            report("timeout",speaker=label)

# Device numbers in the log are independent of the order of the ICMP target addresses.
for line in log.read_bytes()[:offset].decode("utf8","replace").splitlines():
    parse_app(line,True)
report("begin",previous_states=last,seconds=args.seconds)
try:
    spawn("mdns",["/usr/bin/dns-sd","-B","_smart_ip._tcp","local."])
    for label,addr in zip(("A","B"),args.speakers):
        spawn(label,["/sbin/ping","-n","-i","1","-c",str(args.seconds),"-W","800",
                     "-S",str(ranges[0].ip),str(addr)])
    buffers = dict.fromkeys(children,b"")
    # macOS may schedule individual pings a few milliseconds late.
    # Allow extra time after the target duration to collect the requested number of samples.
    ping_running = {"A","B"}
    deadline = args.seconds + min(60, max(5, args.seconds * 0.02))
    while time.monotonic() - start < deadline:
        if time.monotonic() - start >= args.seconds and not ping_running:
            break
        app_changes()
        for key,_ in events.select(0.1):
            chunk = key.fileobj.read(4096)
            if not chunk:
                events.unregister(key.fileobj)
                ping_running.discard(key.data)
                report("process-end",source=key.data,exit=children[key.data].wait())
                continue
            *lines,buffers[key.data] = (buffers[key.data]+chunk).split(b"\n")
            for line in lines:
                digest(key.data,line.decode("utf8","replace"))
    app_changes()
finally:
    for child in children.values():
        if child.poll() is None:
            child.terminate()
        child.wait()
    report("end",last_states=last)
