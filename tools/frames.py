#!/usr/bin/env python3
"""Summarises frame_probe.m logs: frames.py LABEL-1.csv [LABEL-2.csv ...]

One row per label and marked state, pooling every run of that label.
GPU ms is the time the GPU worked on a frame: its end minus the later of its start and the previous
frame's end, so frames queued behind each other are not counted twice.
"""
import csv, os, statistics as st, sys
from collections import defaultdict

def q(v, p): v = sorted(v); return v[min(len(v) - 1, int(p * len(v)))]

pool = defaultdict(lambda: dict(gap=[], gpu=[], fps=[], bad=0))
order = []
for path in sys.argv[1:]:
    label = os.path.basename(path).rsplit("-", 1)[0]
    rows = list(csv.DictReader(open(path)))
    marks = [(float(r["start"]), r["end"]) for r in rows if r["kind"] == "mark"]
    shown = sorted(float(r["start"]) for r in rows if r["kind"] == "shown" and float(r["start"]) >= 0)
    gpu = sorted((float(r["start"]), float(r["end"]), r["status"]) for r in rows if r["kind"] == "gpu")
    for (a, name), (b, _) in zip(marks, marks[1:]):
        if name == "-": continue
        key = (name, label)
        if key not in order: order.append(key)
        s = [t for t in shown if a <= t < b]
        d = pool[key]
        d["gap"] += [(y - x) * 1000 for x, y in zip(s, s[1:])]
        d["fps"].append((len(s) - 1) / (s[-1] - s[0]) if len(s) > 1 else 0)
        for prev, cur in zip(gpu, gpu[1:]):
            if a <= cur[0] < b:
                d["gpu"].append((cur[1] - max(cur[0], prev[1])) * 1000)
                d["bad"] += cur[2] != "4"
print(f"{'state':10}{'build':12}{'runs':>5}{'fps median (range)':>24}{'frame ms p50':>14}{'p99':>8}{'max':>8}{'late':>7}{'GPU ms p50':>12}{'p95':>8}{'errors':>8}")
for name, label in sorted(order, key=lambda k: [n for n, _ in order].index(k[0])):
    d = pool[(name, label)]
    if not d["gap"]: print(f"{name:10}{label:12}{len(d['fps']):>5}{'no frames shown':>24}"); continue
    late = sum(g > 25 for g in d["gap"]) / len(d["gap"])
    fps = f"{st.median(d['fps']):.1f} ({min(d['fps']):.1f}-{max(d['fps']):.1f})"
    print(f"{name:10}{label:12}{len(d['fps']):>5}{fps:>24}{q(d['gap'],.5):>14.1f}{q(d['gap'],.99):>8.1f}{max(d['gap']):>8.1f}{late:>7.1%}{q(d['gpu'],.5):>12.2f}{q(d['gpu'],.95):>8.2f}{d['bad']:>8}")
