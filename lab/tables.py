#!/usr/bin/env python3
"""Markdown tables for one or more result folders.

Usage: lab/tables.py <results_dir> [<results_dir> ...] [--codes]
  results_dir = experiments/<exp>/results/<batch>

Prints an area x arm table, then every failing run, then (with --codes) which jac error and warning
codes each arm hit and in how many runs.

Turns: a run cut off by the agent timeout has no turn count. Its tool calls before the cutoff are a
lower bound, so the average is printed as "54+" when any run timed out. Never count it as 0.
Silent fails: check and run were fine but hidden tests failed. These are the runs to read by hand;
they are either real wrong answers, a jac bug, or a grader bug.
"""
import glob, gzip, json, os, re, sys
from collections import defaultdict

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def area_of(r):
    if r.get("area"):
        return r["area"]
    t = r["task"]
    if "both" in t or t.startswith("explore-x-"):
        return "mixed"
    if "graph" in t or t.startswith("explore-g-"):
        return "graph"
    return "byllm"


def load(dirs):
    rows = []
    for d in dirs:
        for f in sorted(glob.glob(os.path.join(d, "*", "result.json"))):
            try:
                r = json.load(open(f))
                r["_dir"] = os.path.dirname(f)
                rows.append(r)
            except ValueError:
                print(f"unreadable: {f}", file=sys.stderr)
    return rows


def skill_words(arm):
    path = os.path.join(LAB, "arms", f"{arm}.arm")
    if not os.path.exists(path):
        return 0
    words = 0
    for line in open(path):
        line = line.strip()
        if line and not line.startswith("#"):
            for f in glob.glob(os.path.join(LAB, line, "**", "*.md"), recursive=True):
                words += len(open(f).read().split())
    return words


def turns_cell(rs):
    done = [r["turns"] for r in rs if r.get("turns") is not None]
    cut = [r for r in rs if r.get("turns") is None]
    if not cut:
        return f"{sum(done) / len(rs):.1f}"
    low = sum(done) + sum(r.get("tool_calls") or 0 for r in cut)
    return f"{low / len(rs):.1f}+ ({len(cut)} timed out)"


def peak_context(r):
    """Largest prompt the model saw in one turn (input + cache read + cache write), from the transcript."""
    path = os.path.join(r.get("_dir", ""), "transcript.jsonl.gz")
    if not os.path.exists(path):
        return None
    peak = 0
    for line in gzip.open(path, "rt"):
        try:
            m = json.loads(line)
        except ValueError:
            continue
        msg = m.get("message") if m.get("type") == "assistant" else None
        u = msg.get("usage") if isinstance(msg, dict) else None
        if u:
            peak = max(peak, u.get("input_tokens", 0) + u.get("cache_read_input_tokens", 0)
                       + u.get("cache_creation_input_tokens", 0))
    return peak


def total_tokens(r):
    return sum(r.get(k) or 0 for k in ("input_tokens", "output_tokens", "cache_read_tokens", "cache_write_tokens"))


def silent(r):
    return not r.get("pass") and r.get("check_ok") and r.get("run_ok") and r.get("tests_total", 0) > 0


def main(args):
    codes = "--codes" in args
    dirs = [a for a in args if a != "--codes"]
    rows = load(dirs)
    by = defaultdict(list)
    for r in rows:
        by[(area_of(r), r["arm"])].append(r)

    print("| Area | Arm | Runs | Pass | Tests passed | Turns/run | Cost/run | Failed checks/run | Silent fails | Skill words |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    for (a, arm), rs in sorted(by.items()):
        n = len(rs)
        tp = sum(r.get("tests_passed", 0) for r in rs)
        tt = sum(r.get("tests_total", 0) for r in rs)
        cost = sum(r.get("cost_usd") or 0 for r in rs) / n
        cost_s = f"${cost:.2f}" + ("+" if any(r.get("cost_usd") is None for r in rs) else "")
        fc = sum(((r.get("stumbles") or {}).get("failed") or {}).get("check", 0) for r in rs) / n
        print(f"| {a} | {arm} | {n} | {sum(1 for r in rs if r.get('pass'))}/{n} | {tp}/{tt} "
              f"| {turns_cell(rs)} | {cost_s} | {fc:.1f} | {sum(1 for r in rs if silent(r))} | {skill_words(arm):,} |")

    # Tokens: total (what is billed, independent of price), peak context (how full the window got),
    # output (what the agent wrote, rewrites included). Means per run.
    print("\nTokens per run:\n")
    print("| Area | Arm | Total tokens | Peak context | Output tokens |")
    print("|---|---|---|---|---|")
    for (a, arm), rs in sorted(by.items()):
        n = len(rs)
        peaks = [p for p in (peak_context(r) for r in rs) if p is not None]
        peak_s = f"{sum(peaks) / len(peaks) / 1e3:.0f}k" if peaks else "n/a"
        print(f"| {a} | {arm} | {sum(total_tokens(r) for r in rs) / n / 1e6:.1f}M | {peak_s} "
              f"| {sum(r.get('output_tokens') or 0 for r in rs) / n / 1e3:.0f}k |")

    # Per level, when task names carry one (<area>-L2-03-<topic>): turns/run, pass in brackets.
    levels = defaultdict(list)
    for r in rows:
        m = re.search(r"-L(\d)-", r["task"])
        if m:
            levels[(f"L{m.group(1)}", r["arm"])].append(r)
    if levels:
        arms = sorted({arm for _, arm in levels})
        print("\nPer level, turns/run (pass):\n")
        print("| Level | " + " | ".join(arms) + " |")
        print("|---|" + "---|" * len(arms))
        for lv in sorted({lv for lv, _ in levels}):
            cells = []
            for arm in arms:
                rs = levels.get((lv, arm), [])
                cells.append(f"{turns_cell(rs)} ({sum(1 for r in rs if r.get('pass'))}/{len(rs)})" if rs else "")
            print(f"| {lv} | " + " | ".join(cells) + " |")

    fails =[r for r in rows if not r.get("pass")]
    if fails:
        print("\nFailing runs:")
        for r in sorted(fails, key=lambda r: (r["task"], r["arm"], r["run"])):
            why = ("timed out, " if r.get("agent_timed_out") or r.get("turns") is None else "") + \
                  f"check_ok={r.get('check_ok')} run_ok={r.get('run_ok')} tests {r.get('tests_passed')}/{r.get('tests_total')}"
            tag = " SILENT" if silent(r) else ""
            print(f"- {r['task']} {r['arm']} r{r['run']}{tag}: {why} failed={r.get('failed_tests')}")

    if not codes:
        return
    for area in sorted({a for a, _ in by}):
        arms = sorted({arm for a, arm in by if a == area})
        hits, msgs = defaultdict(lambda: defaultdict(int)), {}
        for arm in arms:
            for r in by[(area, arm)]:
                s = r.get("stumbles") or {}
                for c in list(s.get("error_codes") or {}) + list(s.get("warning_codes") or {}):
                    hits[c][arm] += 1
                if s.get("crashes"):
                    hits["CRASH"][arm] += 1
                for m in s.get("messages") or []:
                    msgs.setdefault(m["code"], m["msg"])
        print(f"\n## {area}: jac codes by number of runs that hit them\n")
        print("| Code | " + " | ".join(arms) + " | First message |")
        print("|---|" + "---|" * len(arms) + "---|")
        for c, per in sorted(hits.items(), key=lambda kv: -sum(kv[1].values())):
            m = msgs.get(c, "").replace("|", "\\|")[:120]
            print(f"| {c} | " + " | ".join(str(per.get(a, 0)) for a in arms) + f" | {m} |")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1:])
