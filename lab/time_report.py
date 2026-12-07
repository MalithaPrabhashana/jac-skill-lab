#!/usr/bin/env python3
"""Where a forge run's time goes, from experiments/<experiment>/forge/events.jsonl.

    python3 lab/time_report.py <experiment> [<experiment> ...]

Per stage: wall-clock time (gaps while the forge was stopped are left out) and the busy time of each
kind of work inside it: the forge's own agents by role (test writer, adversary, reviewer, tuner...),
judge runs, and student runs. Busy time adds up parallel work, so it can exceed the wall time.
"""
import json, os, sys
from collections import defaultdict
from datetime import datetime

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def hm(sec):
    m = int(sec // 60)
    return f"{m // 60}h {m % 60:02d}m" if m >= 60 else f"{m}m"


def report(exp):
    ev = [json.loads(l) for l in open(os.path.join(LAB, "experiments", exp, "forge", "events.jsonl"))]
    t = lambda x: datetime.fromisoformat(x["t"]).timestamp()
    wall, busy, open_ = defaultdict(float), defaultdict(lambda: defaultdict(float)), {}
    stage, since = None, None
    for x in ev:
        if x["kind"] == "stage":
            if stage and since is not None:
                wall[stage] += t(x) - since
            stage, since = (x["name"], t(x)) if x["status"] == "running" else (None, None)
        elif x["kind"] == "forge" and x.get("status") in ("stopped", "paused", "done") and stage:
            wall[stage] += t(x) - since
            stage, since = None, None
        elif x["kind"] in ("agent", "run") and "id" in x:
            role = x.get("role", x["kind"])
            role = "student" if x["kind"] == "run" and role != "judge" else role
            key = (x["kind"], x["id"])
            if x.get("status") == "running":
                open_[key] = (t(x), stage)
            elif key in open_:
                s, st = open_.pop(key)
                busy[st or "?"][role] += t(x) - s
    order = [s for s in ("discover", "tests", "probe", "pick", "more_practice", "exam", "tune", "final", "report") if s in wall]
    total = sum(wall.values())
    L = [f"## {exp}: {hm(total)} of forge time", "", "| Stage | Wall time | Share | Busy time inside (parallel work adds up) |", "|---|---|---|---|"]
    for s in order:
        parts = ", ".join(f"{r} {hm(v)}" for r, v in sorted(busy[s].items(), key=lambda kv: -kv[1]) if v >= 60)
        L.append(f"| {s} | {hm(wall[s])} | {int(100 * wall[s] / total + 0.5) if total else 0}% | {parts or '-'} |")
    return "\n".join(L), total, wall, busy


def main():
    for exp in sys.argv[1:]:
        print(report(exp)[0] + "\n")


if __name__ == "__main__":
    main()
