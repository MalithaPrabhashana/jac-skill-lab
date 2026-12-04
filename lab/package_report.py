#!/usr/bin/env python3
"""Report for lab/package_test.py: per setup, the score, every check, which skills were opened,
and whether differences between setups are bigger than chance (permutation test).

Usage: python3 lab/package_report.py <experiment> --task <task_path> --setup A=<arm> ...
Writes experiments/<experiment>/REPORT.md (printed) and report.json, which the dashboard draws as
the experiment's result page together with FINDINGS.md (first paragraph = headline, "## N. title"
sections = what we learned).
"""
import argparse, glob, json, os, re, statistics, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from decide import apply_depends, decide, perm_p, read_depends  # noqa: E402

LAB = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Check groups for tasks we know; other tasks get per-check rows only.
GROUPS = {
    "forge-streaming-exam": [("Streaming: answer shown, saved, listed, reopened", [3, 5, 6, 7]),
                             ("Login: logged out, signup, second user, password", [1, 2, 8, 9]),
                             ("Stop keeps partial words", [4])],
}


def load(exp, batch, deps=None):
    """deps: the task's judge/depends; an item counts only if the items it depends on passed."""
    out = []
    for p in sorted(glob.glob(os.path.join(LAB, "experiments", exp, "results", batch, "*", "result.json"))):
        r = json.load(open(p))
        j = r.get("judge") or {}
        items = {int(it["id"]): it.get("verdict") == "pass" for it in j.get("items", []) if str(it.get("id", "")).isdigit()}
        if deps:
            items = apply_depends(items, deps)
            j = dict(j, passed=sum(items.values()))
        out.append({"run": r.get("run"), "passed": j.get("passed") or 0, "total": j.get("total") or 0,
                    "dir": os.path.basename(os.path.dirname(p)), "model": r.get("model") or "",
                    "student_cost": float(r.get("cost_usd") or 0), "judge_cost": float(j.get("cost_usd") or 0),
                    "evidence": {int(it["id"]): str(it.get("evidence") or "") for it in j.get("items", []) if str(it.get("id", "")).isdigit()},
                    "served": j.get("served"), "build_ok": j.get("build_ok"), "items": items,
                    "opened": [s for s in (r.get("skills_loaded") or []) if str(s).startswith("jac")],
                    "cost": float(r.get("cost_usd") or 0) + float(j.get("cost_usd") or 0),
                    "turns": r.get("turns") or r.get("tool_calls") or 0, "timed_out": r.get("agent_timed_out")})
    return out


def frac(r):
    return r["passed"] / r["total"] if r["total"] else 0.0


def pct(v):
    return f"{int(v * 100 + 0.5)}%"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("experiment")
    ap.add_argument("--task", required=True)
    ap.add_argument("--setup", action="append", required=True)
    a = ap.parse_args()
    setups = [s.split("=", 1) for s in a.setup]
    task = os.path.basename(a.task.rstrip("/"))
    deps = read_depends(os.path.join(LAB, a.task))
    data = {name: load(a.experiment, name, deps) for name, _ in setups}
    checks = [re.sub(r"^\d+\.\s*", "", c.strip()) for c in open(os.path.join(LAB, a.task, "judge", "checklist.md"))
              if re.match(r"\s*\d+\.\s", c)]
    L = [f"# Package test {a.experiment}", ""]
    L.append(f"Task: `{a.task}`. Each run is one student building the app from the user's request, then a judge using it in a browser.")
    L.append("")
    L.append("| Setup | Arm | Runs | Checks passed | Apps fully working | App served | Mean cost |")
    L.append("|---|---|---|---|---|---|---|")
    for name, arm in setups:
        rs = data[name]
        if not rs:
            L.append(f"| {name} | `{arm}` | 0 | - | - | - | - |")
            continue
        fr = [frac(r) for r in rs]
        sd = statistics.pstdev(fr) if len(fr) > 1 else 0
        L.append(f"| {name} | `{arm}` | {len(rs)} | {pct(statistics.mean(fr))} (sd {pct(sd)}) | "
                 f"{sum(1 for r in rs if r['total'] and r['passed'] == r['total'])} of {len(rs)} | "
                 f"{sum(1 for r in rs if r['served'])} of {len(rs)} | ${statistics.mean([r['cost'] for r in rs]):.2f} |")
    L.append("")
    L.append("Differences (permutation test on checks passed per app; p below 0.05 is unlikely to be chance):")
    L.append("")
    names = [n for n, _ in setups]
    for i in range(len(names)):
        for k in range(i + 1, len(names)):
            x, y = [frac(r) for r in data[names[i]]], [frac(r) for r in data[names[k]]]
            if x and y:
                d = statistics.mean(y) - statistics.mean(x)
                full = lambda n: sum(1 for r in data[n] if r["total"] and r["passed"] == r["total"])
                dv = decide(x, y, full(names[i]), full(names[k]), names=(names[i], names[k]))
                L.append(f"- {names[k]} vs {names[i]}: {'+' if d >= 0 else ''}{int(round(d * 100))} points, p = {perm_p(x, y):.3f}; "
                         f"rule (lab/decide.py): {dv['verdict']}, {dv['reason']}")
    L.append("")
    # A test with judge/area_items: a skill is judged on those items, the rest are a guard (forge D4).
    try:
        area = [int(t) for t in open(os.path.join(LAB, a.task, "judge", "area_items")).read().split()]
    except (OSError, ValueError):
        area = []
    if area:
        part = lambda r, inside: [v for c, v in r["items"].items() if (c in area) == inside]
        fr2 = lambda vs: sum(vs) / len(vs) if vs else 0.0
        L.append(f"Area items {area} (what a skill for this area is judged on; the other items are a guard):")
        L.append("")
        for n in names:
            if data[n]:
                L.append(f"- {n}: area items {pct(statistics.mean([fr2(part(r, True)) for r in data[n]]))}, "
                         f"other items {pct(statistics.mean([fr2(part(r, False)) for r in data[n]]))}")
        for k in range(1, len(names)):
            x, y = [fr2(part(r, True)) for r in data[names[0]]], [fr2(part(r, True)) for r in data[names[k]]]
            if x and y:
                gx, gy = [fr2(part(r, False)) for r in data[names[0]]], [fr2(part(r, False)) for r in data[names[k]]]
                full = lambda n: sum(1 for r in data[n] if r["total"] and r["passed"] == r["total"])
                dv = decide(x, y, full(names[0]), full(names[k]), names=(names[0], names[k]), guard_x=gx, guard_y=gy)
                L.append(f"- rule on area items, {names[k]} vs {names[0]}: {dv['verdict']}, {dv['reason']}")
        L.append("")
    groups = GROUPS.get(task, [])
    if groups:
        L.append("By kind of check (passes out of possible):")
        L.append("")
        L.append("| Checks | " + " | ".join(names) + " |")
        L.append("|---|" + "---|" * len(names))
        for label, ids in groups:
            row = [label]
            for n in names:
                rs = data[n]
                got = sum(1 for r in rs for c in ids if r["items"].get(c))
                row.append(f"{got} of {len(rs) * len(ids)}")
            L.append("| " + " | ".join(row) + " |")
        L.append("")
    L.append("Every check (apps that passed it; A = area item, 'needs' = counts only if those items passed):")
    L.append("")
    L.append("| # | Check | " + " | ".join(names) + " |")
    L.append("|---|---|" + "---|" * len(names))
    for c, text in enumerate(checks, 1):
        tag = ("A " if c in area else "") + (f"(needs {' '.join(map(str, deps[c]))}) " if c in deps else "")
        L.append(f"| {c} | {tag}{text[:90]} | " + " | ".join(f"{sum(1 for r in data[n] if r['items'].get(c))}/{len(data[n])}" for n in names) + " |")
    L.append("")
    L.append("Skills opened (apps that opened each skill):")
    L.append("")
    allsk = sorted({s for n in names for r in data[n] for s in r["opened"]})
    L.append("| Skill | " + " | ".join(names) + " |")
    L.append("|---|" + "---|" * len(names))
    for s in allsk:
        L.append(f"| {s} | " + " | ".join(f"{sum(1 for r in data[n] if s in r['opened'])}/{len(data[n])}" for n in names) + " |")
    L.append("")
    # Does opening the login skill go with better login checks? Pooled over every setup.
    login = dict(groups).get("Login: logged out, signup, second user, password") if groups else None
    if login:
        def lscore(rs):
            return f"{pct(statistics.mean([sum(1 for c in login if r['items'].get(c)) / len(login) for r in rs]))} over {len(rs)} apps" if rs else "no apps"
        pooled = [r for n in names for r in data[n]]
        L.append("Login checks, by whether the student opened `jac-webapp-auth-pages` (all setups pooled): "
                 f"opened {lscore([r for r in pooled if 'jac-webapp-auth-pages' in r['opened']])}, "
                 f"not opened {lscore([r for r in pooled if 'jac-webapp-auth-pages' not in r['opened']])}. "
                 "Setup C has the text preloaded, so for C 'not opened' still means it was read.")
        L.append("")
    L.append("Per run:")
    L.append("")
    L.append("| Setup | Run | Checks | Served | Timed out | Opened | Cost |")
    L.append("|---|---|---|---|---|---|---|")
    for n in names:
        for r in data[n]:
            L.append(f"| {n} | {r['run']} | {r['passed']}/{r['total']} | {r['served']} | {r['timed_out']} | {', '.join(r['opened']) or '-'} | ${r['cost']:.2f} |")
    L.append("")
    tot = sum(r["cost"] for n in names for r in data[n])
    L.append(f"Total spend (students and judges): ${tot:.2f}.")
    text = "\n".join(L) + "\n"
    with open(os.path.join(LAB, "experiments", a.experiment, "REPORT.md"), "w") as f:
        f.write(text)
    write_json(a, setups, task, data, checks, groups, tot)
    print(text)


def arm_info(arm):
    """Skills in an arm (as 'skill (version)') and whether their text is preloaded."""
    skills, preload = [], False
    for line in open(os.path.join(LAB, "arms", arm + ".arm")):
        line = line.strip()
        if line == "@preload":
            preload = True
        elif line and not line.startswith("#") and not line.startswith("@"):
            parts = line.rstrip("/").split("/")
            skills.append(f"{parts[-1]} ({parts[-2]})" if len(parts) > 1 else parts[-1])
    return skills, preload


def write_json(a, setups, task, data, checks, groups, tot):
    """The same numbers as REPORT.md, for the dashboard (experiments/<exp>/report.json)."""
    names = [n for n, _ in setups]
    first = arm_info(setups[0][1])[0]
    out = {"task": a.task, "task_name": task, "total_cost": round(tot, 2), "checks": [], "groups": [], "setups": [], "diffs": [],
           "models": sorted({r["model"] for n in names for r in data[n] if r["model"]})}
    for name, arm in setups:
        rs, (skills, preload) = data[name], arm_info(arm)
        fr = [frac(r) for r in rs]
        out["setups"].append({
            "name": name, "arm": arm, "skills": skills, "preload": preload,
            "added": [s for s in skills if s not in first], "removed": [s for s in first if s not in skills],
            "runs": len(rs), "mean": round(statistics.mean(fr), 4) if fr else 0, "sd": round(statistics.pstdev(fr), 4) if len(fr) > 1 else 0,
            "full": sum(1 for r in rs if r["total"] and r["passed"] == r["total"]), "served": sum(1 for r in rs if r["served"]),
            "cost": round(statistics.mean([r["cost"] for r in rs]), 2) if rs else 0,
            "apps": [{"run": r["run"], "dir": r["dir"], "passed": r["passed"], "total": r["total"], "served": bool(r["served"]),
                      "items": [bool(r["items"].get(c)) for c in range(1, len(checks) + 1)],
                      "evidence": [r["evidence"].get(c, "") for c in range(1, len(checks) + 1)],
                      "opened": r["opened"], "cost": round(r["cost"], 2)} for r in rs]})
    for i in range(len(names)):
        for k in range(i + 1, len(names)):
            x, y = [frac(r) for r in data[names[i]]], [frac(r) for r in data[names[k]]]
            if x and y:
                full = lambda n: sum(1 for r in data[n] if r["total"] and r["passed"] == r["total"])
                dv = decide(x, y, full(names[i]), full(names[k]), names=(names[i], names[k]))
                out["diffs"].append({"a": names[k], "b": names[i], "points": int(round((statistics.mean(y) - statistics.mean(x)) * 100)),
                                     "p": round(perm_p(x, y), 3), "verdict": dv["verdict"], "rule": dv["reason"]})
    for c, t in enumerate(checks, 1):
        out["checks"].append({"id": c, "text": t, "passed": [sum(1 for r in data[n] if r["items"].get(c)) for n in names]})
    for label, ids in groups:
        out["groups"].append({"label": label, "ids": ids, "passed": [sum(1 for r in data[n] for c in ids if r["items"].get(c)) for n in names],
                              "possible": [len(data[n]) * len(ids) for n in names]})
    with open(os.path.join(LAB, "experiments", a.experiment, "report.json"), "w") as f:
        json.dump(out, f, indent=1)


if __name__ == "__main__":
    main()
