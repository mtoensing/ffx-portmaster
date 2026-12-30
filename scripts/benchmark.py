#!/usr/bin/env python3
"""Summarize one labeled scene from the upstream PERF lines in a local run log."""
import argparse
import re
import statistics
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("log", type=Path)
parser.add_argument("scene")
parser.add_argument("start_vbl", type=int)
parser.add_argument("end_vbl", type=int)
args = parser.parse_args()
samples = []
lines = args.log.read_text(errors="replace").splitlines()
for line in lines:
    match = re.search(r"PERF vbl=(\d+) fps=(\d+) speed=(\d+)% gpu=(\?|\d+%) cpu=(\d+)% ram=(\d+)MB", line)
    if match and args.start_vbl <= int(match[1]) < args.end_vbl:
        samples.append(match)
if not samples:
    parser.error("No PERF lines in the selected VBlank interval")
print(f"{args.scene} | {len(samples)} samples | VBL {args.start_vbl}–{args.end_vbl}")
for index, name, unit in [(2, "FPS", ""), (3, "PAL speed", "%"), (5, "CPU", "%")]:
    print(f"Mean {name} {statistics.mean(int(s[index]) for s in samples):.1f}{unit}")
gpu = [int(s[4][:-1]) for s in samples if s[4] != "?"]
if gpu:
    print(f"Mean GPU {statistics.mean(gpu):.1f}%")
print(f"Peak sampled RAM {max(int(s[6]) for s in samples)} MB")
fps = [int(s[2]) for s in samples]
speed = [int(s[3]) for s in samples]
print(f"FPS range {min(fps)}–{max(fps)}, 29–31 FPS {sum(29 <= f <= 31 for f in fps)}/{len(fps)}")
print(f"Below 28 FPS {sum(f < 28 for f in fps)}, below 98% PAL speed {sum(v < 98 for v in speed)}")
recovery = []
fallback = None
last_vbl = None
for line in lines:
    vbl = re.search(r"PERF vbl=(\d+)", line)
    if vbl:
        last_vbl = int(vbl[1])
    if last_vbl is None or not args.start_vbl <= last_vbl < args.end_vbl:
        continue
    if "ENGINE smoothness: 30 requested, step 0" in line:
        fallback = last_vbl
    elif "ENGINE smoothness: 30 requested, step 30" in line and fallback is not None:
        recovery.append((last_vbl - fallback) / 50)
        fallback = None
if recovery:
    print("Approximate 30 FPS recovery (PAL seconds) " + ", ".join(f"{s:.1f}" for s in recovery))
