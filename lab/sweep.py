#!/usr/bin/env python3
"""Release sweep: after a Jac release or a package change, build every listed test a few times with
today's package and flag the areas whose score dropped against the last sweep.

A sweep is a screen, not a verdict. With 3 runs a test it cannot prove anything (one app ranges
from 0 to 100% of checks on the same setup), so a flagged area gets a real comparison afterwards:
lab/package_test.py with 8 runs a side, judged by lab/decide.py.

Usage:
    python3 lab/sweep.py <experiment> --arm new-all-v3-preload [--tests sweep/tests.txt]
                         [--runs 3] [--par 2] [--cap 40] [--baseline <earlier sweep experiment>]

Tests: one test folder per line in --tests (default: every practice test a forge run accepted
through its gate that has judge/area_items). A test with judge/area_items is scored on those items, after judge/depends;
others on the whole checklist. Writes experiments/<experiment>/SWEEP.md and sweep.json.
"""
import argparse, glob, json, os, statistics, subprocess, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from decide import apply_depends, read_depends, read_requires, uses_feature  # noqa: E402

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DROP = 0.20  # a fall of 20 points or more on 3 runs is worth a real comparison


def default_tests():
    """Practice tests a forge run accepted through its gate (state.json), that list area items.
    A test folder alone is not enough: rejected tests stay on disk (2026-12-06: three did)."""
    out = set()
    for st in glob.glob(os.path.join(LAB, "experiments", "*", "forge", "state.json")):
        d = json.load(open(st)).get("data", {})
        out |= {t for t in (d.get("practice") or {}).values() if t}
        for tasks in (d.get("practice_all") or {}).values():
            out |= set(tasks)
    return sorted(t for t in out if os.path.exists(os.path.join(LAB, t, "judge", "area_items")))


def score_test(exp, test):
    """Per-run scores for one test's batch: area items (after depends) if the test lists them."""
    name = os.path.basename(test)
    tdir = os.path.join(LAB, test)
    try:
        area = [int(t) for t in open(os.path.join(tdir, "judge", "area_items")).read().split()]
    except (OSError, ValueError):
        area = []
    deps = read_depends(tdir)
    req = read_requires(tdir)
    out = []
    for p in sorted(glob.glob(os.path.join(LAB, "experiments", exp, "results", name, "*", "result.json"))):
        r = json.load(open(p))
        j = r.get("judge") or {}
        items = {int(it["id"]): it.get("verdict") == "pass" for it in j.get("items", []) if str(it.get("id", "")).isdigit()}
        items = apply_depends(items, deps)
        ids = area or sorted(items) or [0]
        out.append(sum(1 for i in ids if items.get(i)) / len(ids) if not area or uses_feature(r, req) else 0.0)
    return {"test": test, "scored_on": "area items" if area else "whole checklist", "runs": len(out),
            "mean": round(statistics.mean(out), 3) if out else None, "scores": [round(x, 3) for x in out]}


def compare(now, before):
    """Rows of (test, before, now, flag). flag: 'drop' (look again), 'new' (no baseline), ''."""
    rows = []
    old = {r["test"]: r for r in (before or [])}
    for r in now:
        b = old.get(r["test"])
        if r["mean"] is None:
            rows.append((r["test"], b and b["mean"], None, "no runs"))
        elif not b or b["mean"] is None:
            rows.append((r["test"], None, r["mean"], "new"))
        else:
            rows.append((r["test"], b["mean"], r["mean"], "drop" if b["mean"] - r["mean"] >= DROP else ""))
    return rows


def write(exp, arm, rows, results):
    pct = lambda v: "-" if v is None else f"{int(v * 100 + 0.5)}%"
    L = [f"# Release sweep {exp}", "", f"Package `{arm}`, {results[0]['runs'] if results else 0} runs a test. "
         "A screen, not a verdict: a flagged drop needs `lab/package_test.py` with 8 runs a side.", "", "## Result", "",
         "| Test | Scored on | Before | Now | |", "|---|---|---|---|---|"]
    on = {r["test"]: r["scored_on"] for r in results}
    for t, b, n, flag in rows:
        L.append(f"| {t} | {on.get(t, '')} | {pct(b)} | {pct(n)} | {'**drop: compare properly**' if flag == 'drop' else flag} |")
    drops = [t for t, _, _, f in rows if f == "drop"]
    L += ["", f"{len(drops)} area(s) to look at again." if drops else "No area dropped by 20 points or more."]
    open(os.path.join(LAB, "experiments", exp, "SWEEP.md"), "w").write("\n".join(L) + "\n")
    json.dump({"arm": arm, "results": results, "drops": drops}, open(os.path.join(LAB, "experiments", exp, "sweep.json"), "w"), indent=1)
    return drops


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("experiment")
    ap.add_argument("--arm", required=True)
    ap.add_argument("--tests", default=None)
    ap.add_argument("--runs", type=int, default=3)
    ap.add_argument("--par", type=int, default=2)
    ap.add_argument("--cap", type=float, default=40.0)
    ap.add_argument("--baseline", default=None, help="an earlier sweep experiment to compare with")
    ap.add_argument("--report-only", action="store_true", help="do not run, only score what is there")
    a = ap.parse_args()
    tests = [l.strip() for l in open(a.tests) if l.strip() and not l.startswith("#")] if a.tests else default_tests()
    os.makedirs(os.path.join(LAB, "experiments", a.experiment), exist_ok=True)
    if not a.report_only:
        for t in tests:  # package_test is resumable and keeps the experiment's total spend under --cap
            subprocess.run([sys.executable, "lab/package_test.py", a.experiment, "--task", t, "--setup",
                            f"{os.path.basename(t)}={a.arm}", "--runs", str(a.runs), "--par", str(a.par),
                            "--cap", str(a.cap)], cwd=LAB)
        for f in ("report.json", "REPORT.md"):  # package_test leaves the last test's report; the sweep's is SWEEP.md
            src = os.path.join(LAB, "experiments", a.experiment, f)
            if os.path.exists(src):
                os.makedirs(os.path.join(LAB, "experiments", a.experiment, "logs"), exist_ok=True)
                os.replace(src, os.path.join(LAB, "experiments", a.experiment, "logs", "last-package-" + f))
    results = [score_test(a.experiment, t) for t in tests]
    before = None
    if a.baseline:
        bp = os.path.join(LAB, "experiments", a.baseline, "sweep.json")
        before = json.load(open(bp))["results"] if os.path.exists(bp) else None
    drops = write(a.experiment, a.arm, compare(results, before), results)
    print(open(os.path.join(LAB, "experiments", a.experiment, "SWEEP.md")).read())
    sys.exit(1 if drops else 0)


if __name__ == "__main__":
    main()
