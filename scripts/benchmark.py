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
for line in args.log.read_text(errors="replace").splitlines():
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
