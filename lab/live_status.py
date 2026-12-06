#!/usr/bin/env python3
"""Live status of a package test for the dashboard: the "Running now" block of experiments/NOW.md and
the experiment's FINDINGS.md (and report.json via lab/package_report.py), from the runs finished so far.

Each question compares two setups on the test's area items after judge/depends, with lab/decide.py,
exactly as the forge does. A question is written NAME>NAME with a label, e.g. "Q1 replication=B>A".

Usage: python3 lab/live_status.py <experiment> --task <task_path> --setup A=<arm> ... \
           --question "Q1 replication=B>A" ... [--title "H1: ..."] [--every 120]
--print shows the block without writing anything. With --every, repeats until the experiment's package_test.py process is gone, then writes once more.
"""
import argparse, glob, json, os, re, subprocess, sys, time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from decide import apply_depends, decide, read_depends, read_requires, uses_feature  # noqa: E402

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NOW = os.path.join(LAB, "experiments", "NOW.md")
START, END = "<!-- live -->", "<!-- /live -->"


def area_scores(exp, name, area, deps, req=()):
    """Per finished run of setup `name`: (area fraction, fully working, judge gave no items, other items fraction)."""
    out = []
    for p in sorted(glob.glob(os.path.join(LAB, "experiments", exp, "results", name, "*", "result.json"))):
        r = json.load(open(p))
        j = r.get("judge") or {}
        items = {int(i["id"]): i.get("verdict") == "pass" for i in j.get("items", []) if str(i.get("id", "")).isdigit()}
        if not items:  # the judge returned no items: scored 0, as the forge does, and counted as a judge fault
            out.append((0.0, False, True, 0.0))
            continue
        full = bool(j.get("total")) and j.get("passed") == j.get("total")
        items = apply_depends(items, deps)
        other = [i for i in items if i not in area]
        a = sum(1 for i in area if items.get(i)) / len(area) if area else sum(items.values()) / len(items)
        out.append((a if uses_feature(r, req) else 0.0, full, False,  # D19: area counts only with the Jac feature
                    sum(1 for i in other if items.get(i)) / len(other) if area and other else None))
    return out


def running(exp):
    """Runs started but not finished, from the package test's log."""
    try:
        lines = open(os.path.join(LAB, "experiments", exp, "logs", "package_test.log")).read().splitlines()
    except OSError:
        return []
    heads = [i for i, l in enumerate(lines) if " package test: " in l]
    lines = lines[heads[-1]:] if heads else lines  # only the latest start counts (earlier ones were stopped)
    started, done = [], set()
    for l in lines:
        m = re.search(r" (start|done)\s+(\S+) (r\d+)", l)
        if m:
            key = f"{m.group(2)} {m.group(3)}".rstrip(":")
            if m.group(1) == "done":
                done.add(key)
            elif key not in started:  # a log that also gets package_test's stdout has each line twice
                started.append(key)
    return [k for k in started if k not in done]


def spent(exp):
    t = 0.0
    for p in glob.glob(os.path.join(LAB, "experiments", exp, "results", "*", "*", "result.json")):
        r = json.load(open(p))
        t += float(r.get("cost_usd") or 0) + float((r.get("judge") or {}).get("cost_usd") or 0)
    return t


def build(a):
    task = os.path.join(LAB, a.task)
    try:
        area = [int(x) for x in open(os.path.join(task, "judge", "area_items")).read().split()]
    except (OSError, ValueError):
        area = []
    deps = read_depends(task)
    setups = [s.split("=", 1) for s in a.setup]
    sc = {n: area_scores(a.experiment, n, area, deps, read_requires(task)) for n, _ in setups}
    done = sum(len(v) for v in sc.values())
    live = running(a.experiment)
    pct = lambda v: f"{int(v * 100 + 0.5)}%"
    mean = lambda xs: sum(xs) / len(xs) if xs else None
    rows = ["| Setup | What it is | Runs done | Area checks | Apps fully working | Judge gave no result |", "|---|---|---|---|---|---|"]
    for n, arm in setups:
        xs = sc[n]
        m = mean([x[0] for x in xs])
        rows.append(f"| {n} | `{arm}` | {len(xs)} of {a.runs} | {pct(m) if m is not None else '-'} | "
                    f"{sum(1 for x in xs if x[1])} of {len(xs)} | {sum(1 for x in xs if x[2])} |")
    qs = []
    for q in a.question:
        label, pair = q.split("=", 1)
        y, x = pair.split(">")
        xs, ys = [r[0] for r in sc[x]], [r[0] for r in sc[y]]
        gx, gy = [r[3] for r in sc[x] if r[3] is not None], [r[3] for r in sc[y] if r[3] is not None]
        if len(xs) >= 2 and len(ys) >= 2:  # the guard on the other items applies as in the forge's final
            dv = decide(xs, ys, sum(1 for r in sc[x] if r[1]), sum(1 for r in sc[y] if r[1]), names=(x, y),
                        guard_x=gx or None, guard_y=gy or None)
            final = len(xs) >= a.runs and len(ys) >= a.runs
            qs.append(f"- **{label}** ({y} vs {x}): {'' if final else 'so far, not final: '}{dv['verdict']}. {dv['reason']}")
        else:
            qs.append(f"- **{label}** ({y} vs {x}): waiting for runs")
    total = a.runs * len(setups)
    state = "finished" if done >= total and not live else f"{done} of {total} runs done, {len(live)} running ({', '.join(live) or 'none'})"
    head = f"{a.title}: {state}, ${spent(a.experiment):.2f} spent. Updated {time.strftime('%H:%M')}."
    body = "\n".join([head, "", *rows, "", "Pre-registered questions (area checks after depends, lab/decide.py):", "", *qs])
    return head, body


def write(a):
    head, body = build(a)
    block = f"{START}\n### Running now\n\n[{a.experiment}](#/exp/{a.experiment})\n\n{body}\n{END}"
    text = open(NOW).read() if os.path.exists(NOW) else f"## Now\n\n{START}\n{END}\n"
    text = re.sub(re.escape(START) + r".*?" + re.escape(END), lambda _: block, text, flags=re.S) if START in text else block + "\n\n" + text
    open(NOW, "w").write(text)
    open(os.path.join(LAB, "experiments", a.experiment, "FINDINGS.md"), "w").write(
        f"# {a.title}\n\n{head}\n\n" + "\n".join(body.split("\n")[2:]) + "\n")
    subprocess.run([sys.executable, "lab/package_report.py", a.experiment, "--task", a.task] + sum([["--setup", s] for s in a.setup], []),
                   cwd=LAB, capture_output=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("experiment")
    ap.add_argument("--task", required=True)
    ap.add_argument("--setup", action="append", required=True)
    ap.add_argument("--question", action="append", default=[])
    ap.add_argument("--title", default="")
    ap.add_argument("--runs", type=int, default=8)
    ap.add_argument("--every", type=int, default=0)
    ap.add_argument("--print", action="store_true", help="print the block and write nothing (for checks)")
    a = ap.parse_args()
    a.title = a.title or a.experiment
    if a.print:
        print(build(a)[1])
        return
    while True:
        write(a)
        if not a.every:
            return
        alive = subprocess.run(["pgrep", "-f", f"package_test.py {a.experiment}"], capture_output=True).returncode == 0
        if not alive:
            write(a)
            return
        time.sleep(a.every)


if __name__ == "__main__":
    main()
