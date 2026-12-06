"""Reads a forge run (experiments/<exp>/forge/, written by lab/forge.py) into one view for the Forge page.

Sources: state.json (finished stages and their data), events.jsonl (everything as it happens),
decisions/*.json, REPORT.md. Nothing here writes, except the PAUSE and STOP files (forge_control).
"""

import json;
import gzip;
import from pathlib { Path }
import re;
import time;
import from models { ForgeNow, ForgeRun, ForgeLane, ForgeStage, ForgeEvent, ForgeDecision, ForgeVersion, ForgeView, SkillNode, SkillsView }
import from store { exp_dir, safe_name, read_text, LAB, RUNS }

glob STAGE_PLAIN: dict[str, str] = {"discover": "Find areas", "tests": "Write tests", "probe": "Try today's skills", "pick": "Pick the gap", "exam": "Write the exam", "tune": "Write the skill", "final": "Final exam", "report": "Report"};

glob STAGES: list[str] = ["discover", "tests", "probe", "pick", "exam", "tune", "final", "report"],
     BASE_ARM: str = "new-all-v3";

"""Where a run keeps an area's tests: pinned in state (2026-12-06), else the old shared folder."""
def area_rel(data: any, area: str) -> str {
    return (data.get("area_dirs") or {}).get(area) or f"areas/forge-{area}";
}

"""A practice test folder for an area: the run's own record first, else the old fixed name."""
def practice_rel(data: any, area: str) -> str {
    allp = (data.get("practice_all") or {}).get(area) or [];
    if len(allp) > 0 {
        return allp[0];
    }
    return (data.get("practice") or {}).get(area) or f"{area_rel(data, area)}/tuning/forge-{area}-practice";
}

"""A skill version's folder: per experiment since 2026-12-05, else the old shared one."""
def skill_md(data: any, exp: str, pick: str, ver: str) -> Path {
    v = (data.get("versions") or {}).get(ver) or {};
    if v.get("skill") {
        return Path(LAB) / str(v.get("skill")) / "SKILL.md";
    }
    new_p = Path(LAB) / area_rel(data, pick) / "skills" / exp / ver / f"jac-{pick}" / "SKILL.md";
    return new_p if new_p.exists() else Path(LAB) / area_rel(data, pick) / "skills" / ver / f"jac-{pick}" / "SKILL.md";
}

"""How many runs a batch really has (the final adds runs until the rule can decide)."""
def batch_size(exp: str, events: list[any], batch: str, planned: int) -> int {
    top = planned;
    for e in events {
        rid = str(e.get("id", ""));
        if e.get("kind") == "run" and e.get("role") == "student" and e.get("batch") == batch and "-r" in rid {
            top = max(top, int(rid.split("-r")[-1]));
        }
    }
    for p in (exp_dir(exp) / "results" / batch).glob("*__r*/result.json") {
        top = max(top, int(p.parent.name.split("__r")[-1]));
    }
    return top;
}

def forge_dir(exp: str) -> Path {
    return exp_dir(exp) / "forge";
}

def list_forge_names -> list[str] {
    base = Path(exp_dir("x")).parent;
    # Real forge runs only (they keep state.json), newest first by their last event (2026-12-06:
    # a test writer's self-check under "method-day-check" sorted above every dated run).
    runs = [(p.stat().st_mtime, p.parent.parent.name) for p in base.glob("*/forge/events.jsonl") if (p.parent / "state.json").exists()];
    return [r[1] for r in sorted(runs, reverse=True)];
}

def load_json(p: Path) -> any {
    try {
        return json.loads(p.read_text());
    } except Exception {
        return {};
    }
}

def load_events(exp: str) -> list[any] {
    out: list[any] = [];
    for line in read_text(forge_dir(exp) / "events.jsonl", 5000000).splitlines() {
        line = line.strip();
        if line {
            try {
                out.append(json.loads(line));
            } except Exception {
                continue;
            }
        }
    }
    return out;
}

"""One plain sentence per event for the feed, and its tone (good, bad, live, plain)."""
def describe(e: any) -> list[str] {
    k = e.get("kind", "");
    if k == "agent" {
        role = {"tests": "Test writer", "tuner": "Tuner", "discover": "Discover agent"}.get(e.get("role", ""), e.get("role", ""));
        if e.get("status") == "running" {
            return [f"{role} started ({e.get('area', '')})", "live"];
        }
        return [f"{role} finished ({e.get('area', '')}), ${e.get('cost', 0)}", "plain" if e.get("status") == "done" else "bad"];
    }
    if k == "run" {
        who = "Student" if e.get("role") == "student" else "Judge";
        if e.get("status") == "running" {
            return [f"{who} {e.get('id', '')} started", "live"];
        }
        if e.get("served") == False {
            return [f"{who} {e.get('id', '')}: app did not start", "bad"];
        }
        return [f"{who} {e.get('id', '')}: {e.get('score', '')}", "plain"];
    }
    if k == "gate" {
        return [f"Test check {e.get('id', '')}: {'passed' if e.get('ok') else 'failed'}", "good" if e.get("ok") else "bad"];
    }
    if k == "stage" {
        return [f"Stage {e.get('name', '')}: {e.get('status', '')}", "live" if e.get("status") == "running" else "good"];
    }
    if k == "decision" {
        return [f"Asked a person: {e.get('title', '')}", "plain"];
    }
    if k == "score" {
        return [f"Scored {e.get('batch', '')}: {e.get('full', '')}/{e.get('runs', '')} fully working, mean {e.get('mean', '')}", "good"];
    }
    if k == "pick" {
        return [f"Picked the biggest gap: {e.get('area', '')}", "good"];
    }
    if k == "skill" {
        return [f"Skill {e.get('version', '')} for {e.get('area', '')}: {e.get('words', '')} words, mean {e.get('mean', '')}", "good"];
    }
    if k == "discover" {
        return [f"Found {e.get('areas', '')} areas; probing {', '.join(e.get('probe', []))}", "good"];
    }
    if k == "forge" {
        return [f"Forge {e.get('status', '')}" + (f": {e.get('reason')}" if e.get("reason") else ""), "plain"];
    }
    return ["", "plain"];
}

def secs(t: str) -> int {
    try {
        hh = t[11:19].split(":");
        return int(hh[0]) * 3600 + int(hh[1]) * 60 + int(hh[2]);
    } except Exception {
        return 0;
    }
}

def took_text(a: str, b: str) -> str {
    d = secs(b) - secs(a);
    if d < 0 {
        d += 86400;
    }
    return f"{d // 60} min" if d >= 60 else f"{d} s";
}

"""Gate lines from lab/forge.py as plain reasons a person can read."""
def plain_reasons(lines: list[str]) -> str {
    out: list[str] = [];
    dead = False;
    for raw in lines {
        line = str(raw).strip();
        if line.startswith("reference:") {
            val = line.split(":")[1].strip();
            nums = val.split("/");
            if val in ["0/0", "None/None"] {
                dead = True;
                out.append("the working app did not start");
            } elif len(nums) == 2 and nums[0] != nums[1] {
                out.append(f"the working app passed only {nums[0]} of {nums[1]} checks");
            }
        } elif "NOT caught" in line and not dead {
            name = line.split(":")[0];
            got = line.split("fails [")[1].split("]")[0] if "fails [" in line else "";
            want = line.split("expected ")[1].split(",")[0] if "expected " in line else "";
            if got == "" {
                out.append("the broken app \"" + name + "\" passed every check, so it was not caught");
            } else {
                out.append("the broken app \"" + name + "\" failed check " + got + " instead of check " + want + ", the one it was built to break");
            }
        } elif line.startswith("fewer than") {
            out.append("fewer than two broken apps were written");
        }
    }
    return "; ".join(out) if len(out) > 0 else "passed";
}

"""Area and plain name of a judge run from its id: <area>-<practice|exam>-<n>-ref or -bad-<name>."""
def judge_name(rid: str) -> list[str] {
    m = re.match(r"(.+)-(practice|exam)-\d+-(ref|bad-(.+))$", rid);
    if not m {
        return ["", "Judge uses the app"];
    }
    which = "hidden exam" if m.group(2) == "exam" else "test";
    grp = "hidden exam" if m.group(2) == "exam" else m.group(1);
    if m.group(3) == "ref" {
        return [grp, f"Judge checks the working app of the {which}"];
    }
    return [grp, f"Judge checks a broken app ({m.group(4)})"];
}

"""The event log as an activity table, newest first: one row per piece of work (its start and finish
merged, with how long it took), and divider rows for restarts and stage changes."""
def activity(exp: str, events: list[any]) -> list[ForgeEvent] {
    resolved: list[str] = [];
    for p in (forge_dir(exp) / "decisions").glob("*.json") {
        dd = load_json(p);
        if dd.get("kind") == "tests" and dd.get("status") == "superseded" {
            resolved.append(str(dd.get("t", ""))[:16]);
        }
    }
    rows: list[ForgeEvent] = [];
    open_at: dict[str, int] = {};
    seen_decisions: list[str] = [];
    for e in events {
        k = e.get("kind", "");
        t = str(e.get("t", ""));
        hm = t[11:16];
        if k == "forge" {
            st = e.get("status", "");
            if st == "start" {
                # Work still open from before a restart was cut off.
                for (key, idx) in open_at.items() {
                    rows[idx].result = "interrupted";
                    rows[idx].tone = "bad";
                }
                open_at = {};
                rows.append(ForgeEvent(t=hm, kind="divider", text="Run started" if len(rows) == 0 else "Engine restarted (see the maintainer notes in the Report step)"));
            } elif st in ["stopped", "paused", "done"] {
                why = str(e.get("reason", ""));
                if "--until" in why {
                    why = "stopped on purpose after step 1, to check it";
                } elif "budget" in why {
                    why = "the budget was reached";
                } elif "STOP" in why {
                    why = "stopped by a person";
                }
                rows.append(ForgeEvent(t=hm, kind="divider", text=f"Engine {st}" + (f": {why}" if why else "")));
            }
        } elif k == "stage" and e.get("status") == "running" {
            rows.append(ForgeEvent(t=hm, kind="divider", text="Step: " + str(STAGE_PLAIN.get(str(e.get("name", "")), str(e.get("name", ""))))));
        } elif k == "agent" or k == "run" {
            key = k + ":" + str(e.get("id", ""));
            if e.get("status") == "running" {
                area = str(e.get("area", "")).replace("forge-", "");
                step = "";
                if k == "agent" {
                    step = {"tests": "Test writer writes the test", "tuner": "Tuner writes a skill version", "discover": "Discover agent maps Jac into areas"}.get(e.get("role", ""), "Agent works");
                    area = "" if area == "all" else area;
                } elif e.get("role") == "judge" {
                    jn = judge_name(str(e.get("id", "")));
                    area = jn[0];
                    step = jn[1];
                } else {
                    b = str(e.get("batch", ""));
                    phase = "final exam, today's skills" if b == "final-base" else ("final exam, new skill" if b == "final-best" else (("skill " + b.split("-")[-1]) if b.startswith("tune-") else "today's skills"));
                    step = "Student " + str(e.get("id", "")).split("-r")[-1] + " (" + phase + ") builds the app, then a judge uses it";
                    area = "final exam" if b.startswith("final-") else (area + " tuning" if b.startswith("tune-") else area);
                }
                open_at[key] = len(rows);
                rows.append(ForgeEvent(t=hm, area=area, text=step, result="running", tone="live", took=t));
            } elif key in open_at {
                r = rows[open_at.pop(key)];
                r.took = took_text(r.took, t);
                if k == "agent" {
                    r.result = "done" if e.get("status") == "done" else "failed";
                    r.tone = "plain" if e.get("status") == "done" else "bad";
                    r.cost = f"${float(e.get('cost') or 0):.2f}";
                } elif e.get("served") == False {
                    r.result = "app did not start";
                    r.tone = "bad";
                } elif e.get("role") == "student" {
                    r.result = ("app did not start" if str(e.get("score", "")) in ["0/0", ""] else (str(e.get("score", "")) + " checks passed")) + ", " + str(e.get("turns") or 0) + " turns";
                    if str(e.get("score", "")) in ["0/0", ""] {
                        r.tone = "bad";
                    }
                    jc = 0.0;
                    rn = str(e.get("id", "")).split("-r")[-1];
                    for rp in (exp_dir(exp) / "results" / str(e.get("batch", ""))).glob(f"*__r{rn}/result.json") {
                        jc = float((load_json(rp).get("judge") or {}).get("cost_usd") or 0);
                    }
                    r.cost = f"${float(e.get('cost') or 0) + jc:.2f}";
                    r.result = r.result + f" · student ${float(e.get('cost') or 0):.2f} + judge ${jc:.2f}";
                    r.tone = "plain";
                } else {
                    sc = str(e.get("score", "0/0")).split("/");
                    got = int(sc[0]);
                    total = int(sc[1]) if len(sc) > 1 else 0;
                    if "broken app" in r.text {
                        r.result = f"caught: failed {total - got} of {total} checks" if got < total else f"NOT caught: passed all {total} checks";
                        r.tone = "plain" if got < total else "bad";
                    } else {
                        r.result = f"passed {got} of {total} checks";
                        r.tone = "plain" if got == total else "bad";
                    }
                }
            }
        } elif k == "gate" {
            m = re.match(r"(.+)-(practice|exam)-\d+$", str(e.get("id", "")));
            area = ("hidden exam" if "-exam" in str(e.get("id", "")) else m.group(1)) if m else "";
            lines = e.get("detail") or [];
            why = plain_reasons([str(x) for x in lines]);
            infra = (not e.get("ok")) and ("reference: 0/0" in [str(x) for x in lines] or str(e.get("t", ""))[:16] in resolved);
            gid = str(e.get("id", ""));
            later = gid.split("-exam")[0] + "-exam" if "-exam" in gid else "";
            lost_after = bool(e.get("ok")) and later != "" and len([x for x in events if x.get("kind") == "gate" and str(x.get("id", "")).startswith(later) and str(x.get("t", "")) > str(e.get("t", ""))]) > 0;
            rows.append(ForgeEvent(t=hm, area=area, text=("Exam accepted, later lost in a restart and replaced" if lost_after else "Test accepted") if e.get("ok") else ("Test try lost to infrastructure" if infra else "Test rejected"),
                                   result="the judge passed the working app and caught every broken one" if e.get("ok") else ((("a broken app could not start, so it looked uncaught; the test itself was fine") if str(e.get("t", ""))[:16] in resolved else "the working app could not start, so nothing could be checked") if infra else why),
                                   tone="good" if e.get("ok") else ("plain" if infra else "bad")));
        } elif k == "decision" and str(e.get("id", "")) not in seen_decisions {
            seen_decisions.append(str(e.get("id", "")));
            rows.append(ForgeEvent(t=hm, text="Asked a person" if e.get("status") == "open" else "Noted for a person", result=str(e.get("title", "")), tone="plain"));
        } elif k == "discover" {
            rows.append(ForgeEvent(t=hm, text="Areas found", result=f"{e.get('areas', '')} areas; probing " + ", ".join(e.get("probe", [])), tone="good"));
        } elif k == "score" and e.get("batch") == "final" {
            rows.append(ForgeEvent(t=hm, area="final exam", text="Final exam scored",
                                   result=f"today's skills {pct(e.get('base_mean'))}, new skill {pct(e.get('best_mean'))} of checks; {e.get('base_full', 0)} and {e.get('best_full', 0)} of {e.get('best_runs', 0)} apps fully working",
                                   tone="plain"));
        } elif k == "score" {
            rows.append(ForgeEvent(t=hm, area=str(e.get("batch", "")).replace("probe-", ""), text="Area scored",
                                   result=f"{pct(e.get('mean'))} of checks passed, {e.get('full', '')} of {e.get('runs', '')} apps fully working", tone="plain"));
        } elif k == "pick" {
            rows.append(ForgeEvent(t=hm, area=str(e.get("area") or ""), text="Picked the biggest gap", tone="good"));
        } elif k == "skill" {
            rows.append(ForgeEvent(t=hm, area=str(e.get("area", "")), text=f"Skill {e.get('version', '')} scored",
                                   result=f"{pct(e.get('mean'))} of checks, {e.get('full', '')} of {e.get('runs', '')} apps work, {e.get('words', '')} words",
                                   tone="good" if e.get("full") == e.get("runs") else "plain"));
        }
    }
    last = time.strftime("%Y-%m-%dT%H:%M:%S");
    for (key, idx) in open_at.items() {
        rows[idx].took = took_text(rows[idx].took, last) + " so far";
    }
    for r in rows {
        if r.result == "interrupted" {
            r.took = "";
        }
    }
    rows.reverse();
    return rows[:400];
}

def runs_of(exp: str, events: list[any], batch: str, planned: int, task: str, arm: str) -> list[ForgeRun] {
    last: dict[str, any] = {};
    for e in events {
        if e.get("kind") == "run" and e.get("role") == "student" and e.get("batch") == batch {
            last[e.get("id", "")] = e;
        }
    }
    out: list[ForgeRun] = [];
    for i in range(1, planned + 1) {
        rid = f"{batch}-r{i}";
        e = last.get(rid);
        name = f"{task}__{arm}__r{i}";
        res_p = exp_dir(exp) / "results" / batch / name / "result.json";
        if not res_p.exists() {
            # runs from before the start event named its base arm: find the folder by run number
            hits = sorted((exp_dir(exp) / "results" / batch).glob(f"*__r{i}/result.json"));
            if len(hits) > 0 {
                res_p = hits[0];
                name = res_p.parent.name;
            }
        }
        if e is None and res_p.exists() {
            # a finished run with no event of its own (copied in from an earlier experiment, or resumed)
            res0 = load_json(res_p);
            j0 = res0.get("judge") or {};
            e = {"status": "done", "turns": res0.get("turns"), "cost": res0.get("cost_usd"), "score": f"{j0.get('passed', 0)}/{j0.get('total', 0)}"};
        }
        if e is None {
            out.append(ForgeRun(id=rid, status="queued", batch=batch, name=name));
            continue;
        }
        st = "running" if e.get("status") == "running" else ("done" if e.get("status") == "done" else "failed");
        r = ForgeRun(id=rid, status=st, batch=batch, name=name, turns=int(e.get("turns") or 0), cost=float(e.get("cost") or 0.0));
        if st == "running" {
            r.phase = "judging" if (Path(RUNS) / exp / batch / name / "judge").is_dir() else "building";
        } else {
            r.score = e.get("score", "");
            res = load_json(exp_dir(exp) / "results" / batch / name / "result.json");
            j = res.get("judge") or {};
            r.judge_cost = float(j.get("cost_usd") or 0.0);
            r.build_ok = "" if j.get("build_ok") is None else ("yes" if j.get("build_ok") else "no");
            if j.get("served") == False {
                r.checks = ["0|fail|The app did not start for the judge."];
            }
            items: list[dict[str, any]] = j.get("items") or [];
            for it in items {
                r.checks.append(f"{it.get('id', '')}|{it.get('verdict', '')}|{it.get('evidence', '')}");
            }
        }
        out.append(r);
    }
    return out;
}

"""The latest thing an agent did, from the end of its transcript: [plain description, minutes since]."""
def last_step(p: Path) -> list[any] {
    if not p.exists() {
        return ["", -1];
    }
    quiet = int((time.time() - p.stat().st_mtime) / 60);
    text = "";
    try {
        with open(p, "rb") as f {
            f.seek(max(0, p.stat().st_size - 120000));
            tail = f.read().decode("utf-8", "replace").splitlines();
        }
        for line in reversed(tail) {
            if '"tool_use"' not in line {
                continue;
            }
            try {
                rec = json.loads(line);
            } except Exception {
                continue;
            }
            for c in reversed((rec.get("message") or {}).get("content") or []) {
                if c.get("type") == "tool_use" {
                    inp = c.get("input") or {};
                    if inp.get("description") {
                        text = str(inp.get("description"));
                    } elif inp.get("file_path") {
                        text = {"Write": "writes ", "Edit": "edits ", "Read": "reads "}.get(c.get("name", ""), "") + str(inp.get("file_path")).split("/")[-1];
                    } elif inp.get("skill") {
                        text = "loads the skill " + str(inp.get("skill"));
                    } elif inp.get("command") {
                        text = str(inp.get("command")).strip().splitlines()[0][:90];
                    }
                    break;
                }
            }
            if text {
                break;
            }
        }
    } except Exception {
        text = "";
    }
    return [text[:140], quiet];
}

"""An agent's recent steps in plain words, oldest first, from the end of its transcript."""
def recent_steps(p: Path, limit: int = 40) -> list[str] {
    tail: list[str] = [];
    try {
        if p.exists() {
            with open(p, "rb") as f {
                tail = f.read().decode("utf-8", "replace").splitlines();
            }
        } elif Path(str(p) + ".gz").exists() {
            with gzip.open(str(p) + ".gz", "rt", errors="replace") as f {
                tail = f.read().splitlines();
            }
        }
    } except Exception {
        return [];
    }
    out: list[str] = [];
    for line in tail {
        if '"tool_use"' not in line {
            continue;
        }
        try {
            rec = json.loads(line);
        } except Exception {
            continue;
        }
        for c in (rec.get("message") or {}).get("content") or [] {
            if c.get("type") == "tool_use" {
                inp = c.get("input") or {};
                text = "";
                if inp.get("description") {
                    text = str(inp.get("description"));
                } elif inp.get("file_path") {
                    text = {"Write": "Writes ", "Edit": "Edits ", "Read": "Reads "}.get(c.get("name", ""), "") + str(inp.get("file_path")).split("/")[-1];
                } elif inp.get("skill") {
                    text = "Loads the skill " + str(inp.get("skill"));
                } elif inp.get("command") {
                    text = str(inp.get("command")).strip().splitlines()[0][:110];
                }
                text = text[:1].upper() + text[1:] if text else "";
                out.append(f"{len(out) + 1}|" + (text[:160] if text else c.get("name", "step")));
            }
        }
    }
    return out[-limit:];
}

"""The transcript behind a "running now" row. ref: agent:<id> | gate:<id> | run:<batch>:<n>:<student|judge>."""
def now_log_data(exp: str, ref: str) -> list[str] {
    parts = ref.split(":");
    if not safe_name(exp) or len(parts) < 2 or not all([safe_name(x) for x in parts[1:]]) {
        return [];
    }
    if parts[0] == "agent" {
        return recent_steps(forge_dir(exp) / "agents" / f"{parts[1]}.jsonl");
    }
    if parts[0] == "gate" {
        return recent_steps(Path(RUNS).parent / "forge-judge" / exp / parts[1] / "transcript.jsonl");
    }
    if parts[0] == "run" and len(parts) == 4 {
        live = sorted((Path(RUNS) / exp / parts[1]).glob(f"*__r{parts[2]}"));
        kept = sorted((exp_dir(exp) / "results" / parts[1]).glob(f"*__r{parts[2]}"));
        if parts[3] == "judge" {
            if len(live) > 0 and (live[0] / "judge" / "transcript.jsonl").exists() {
                return recent_steps(live[0] / "judge" / "transcript.jsonl", 200);
            }
            return recent_steps(kept[0] / "judge-transcript.jsonl", 200) if len(kept) > 0 else [];
        }
        if len(live) > 0 and (live[0] / "transcript.jsonl").exists() {
            return recent_steps(live[0] / "transcript.jsonl", 200);
        }
        return recent_steps(kept[0] / "transcript.jsonl", 200) if len(kept) > 0 else [];
    }
    return [];
}

"""Everything running right now: who, on what, for how long, and its latest step."""
def now_of(exp: str, events: list[any], pick: str) -> list[ForgeNow] {
    since = 0;
    for (i, e) in enumerate(events) {
        if e.get("kind") == "forge" and e.get("status") == "start" {
            since = i;
        }
    }
    open_ev: dict[str, any] = {};
    for e in events[since:] {
        if e.get("kind") in ["agent", "run"] {
            key = str(e.get("kind")) + ":" + str(e.get("id", ""));
            if e.get("status") == "running" {
                open_ev[key] = e;
            } else {
                open_ev.pop(key, None);
            }
        }
    }
    out: list[ForgeNow] = [];
    stamp = time.strftime("%Y-%m-%dT%H:%M:%S");
    fd = forge_dir(exp);
    for (key, e) in open_ev.items() {
        t = str(e.get("t", ""));
        d = secs(stamp) - secs(t);
        if d < 0 {
            d += 86400;
        }
        n = ForgeNow(started=t[11:16], mins=d // 60);
        rid = str(e.get("id", ""));
        area = str(e.get("area", "")).replace("forge-", "");
        if e.get("kind") == "agent" {
            n.who = {"tests": "Test writer", "tuner": "Tuner", "discover": "Discover agent"}.get(e.get("role", ""), "Agent");
            n.what = ("the hidden exam for " + area) if (e.get("role") == "tests" and area == pick and pick) else ({"tests": "the test for " + area, "tuner": "a skill for " + area}.get(e.get("role", ""), "finding areas"));
            n.ref = "agent:" + rid;
            ls = last_step(fd / "agents" / f"{rid}.jsonl");
            n.last = ls[0];
            n.quiet = ls[1];
        } elif e.get("role") == "judge" {
            jn = judge_name(rid);
            n.who = "Judge";
            n.what = jn[1].replace("Judge checks ", "checking ") + ((" (" + jn[0] + ")") if jn[0] else "");
            n.ref = "gate:" + rid;
            ls = last_step(Path(RUNS).parent / "forge-judge" / exp / rid / "transcript.jsonl");
            n.last = ls[0];
            n.quiet = ls[1];
        } else {
            batch = str(e.get("batch", ""));
            num = rid.split("-r")[-1];
            hits = sorted((Path(RUNS) / exp / batch).glob(f"*__r{num}"));
            run_dir = hits[0] if len(hits) > 0 else Path(RUNS) / exp / batch / "none";
            judging = (run_dir / "judge").is_dir();
            n.who = ("Judge " if judging else "Student ") + num;
            label = "final exam" if batch.startswith("final") else (("skill " + batch.split("-")[-1]) if batch.startswith("tune") else "today's skills");
            n.what = ("using the " + area + " app in a browser" if judging else "building the " + area + " app") + " (" + label + ")";
            n.ref = "run:" + batch + ":" + num + ":" + ("judge" if judging else "student");
            ls = last_step(run_dir / "judge" / "transcript.jsonl") if judging else last_step(run_dir / "transcript.jsonl");
            n.last = ls[0];
            n.quiet = ls[1];
        }
        out.append(n);
    }
    return out;
}

def state_done(exp: str) -> list[str] {
    return load_json(forge_dir(exp) / "state.json").get("done", []);
}

"""Score a set of runs the way lab/forge.py does: mean share of checks, apps that passed all."""
def score_runs(rows: ForgeLane) -> ForgeLane {
    done = [r for r in rows.runs if r.status == "done" or r.status == "failed"];
    if len(done) == len(rows.runs) and len(done) > 0 {
        total = 0.0;
        for r in done {
            sc = r.score.split("/");
            if len(sc) == 2 and sc[1] not in ["", "0"] {
                total += int(sc[0]) / int(sc[1]);
                if sc[0] == sc[1] {
                    rows.full += 1;
                }
            }
        }
        rows.mean = round(total / len(done), 3);
        rows.scored = True;
    }
    return rows;
}

"""Rows for the second half of a run, once the weakest area is picked: one per skill version the
tuner wrote (tuner, then students and judges on the practice test), then the final exam with
today's skills and with the best new skill."""
def fix_rows_of(exp: str, events: list[any], data: any, runs_per: int, pick: str) -> list[ForgeLane] {
    out: list[ForgeLane] = [];
    if not pick {
        return out;
    }
    since = 0;
    for (i, e) in enumerate(events) {
        if e.get("kind") == "forge" and e.get("status") == "start" {
            since = i;
        }
    }
    practice_dir = Path(LAB) / practice_rel(data, pick);
    exam_dir = Path(LAB) / area_rel(data, pick) / "heldout" / f"forge-{pick}-exam";
    base_arm = BASE_ARM;
    for e in events {
        if e.get("kind") == "forge" and e.get("status") == "start" and e.get("base_arm") {
            base_arm = e.get("base_arm");
        }
    }
    practice_checks = checks_of(practice_dir);
    exam_checks = checks_of(exam_dir);
    exam_ask = read_text(exam_dir / "prompt.md").split("Setup:")[0].strip();
    tuner_events = [e for e in events[since:] if e.get("kind") == "agent" and e.get("role") == "tuner"];
    tuner_running = len(tuner_events) > 0 and tuner_events[-1].get("status") == "running";
    tuner_cost = sum([float(e.get("cost") or 0) for e in events if e.get("kind") == "agent" and e.get("role") == "tuner" and e.get("status") != "running"]);
    batches: list[str] = [];
    for e in events {
        b = str(e.get("batch", ""));
        if b.startswith(f"tune-{pick}-v") and b not in batches {
            batches.append(b);
        }
    }
    for b in batches {
        ver = b.split("-")[-1];
        sk = skill_md(data, exp, pick, ver);
        words = len(read_text(sk).split());
        row = ForgeLane(area=f"Skill {ver}", name=f"{words} words", test_status="passed", ask=str(sk.relative_to(Path(LAB))) if sk.exists() else "", checklist=practice_checks,
                        runs=runs_of(exp, events, b, runs_per, practice_dir.name, f"forge-{exp}-{pick}-{ver}"));
        row = score_runs(row);
        vs = (((data.get("versions") or {}).get(ver) or {}).get("score") or {});
        if vs.get("area_mean") is not None {
            row.mean = float(vs.get("area_mean") or 0);  # area items, as the forge scores a version
            row.scored = True;
        }
        out.append(row);
    }
    if tuner_running {
        out.append(ForgeLane(area=f"Skill v{len(batches) + 1}", name="tuner is writing it", test_status="writing",
                             runs=[ForgeRun(id=f"pending-{i}", status="queued") for i in range(runs_per)]));
    }
    if len(out) > 0 {
        out[0].cost = round(tuner_cost, 2);
        t_all = [e for e in events if e.get("kind") == "agent" and e.get("role") == "tuner"];
        out[0].lost = max(0, len([e for e in t_all if e.get("status") == "running"]) - len([e for e in t_all if e.get("status") != "running"]) - (1 if tuner_running else 0));
    }
    exam_status = "";
    exam_note = "";
    if "exam" in state_done(exp) {
        exam_status = "passed";
        exam_note = "hidden exam, ready";
    } else {
        for e in events[since:] {
            if e.get("kind") == "agent" and e.get("role") == "tests" and e.get("area") == pick {
                exam_status = "writing" if e.get("status") == "running" else "checking";
            }
            if e.get("kind") == "run" and e.get("role") == "judge" and str(e.get("id", "")).startswith(pick + "-exam") {
                exam_status = "checking";
            }
            if e.get("kind") == "gate" and str(e.get("id", "")).startswith(pick + "-exam") and not e.get("ok") {
                exam_status = "writing";
            }
        }
        exam_note = {"writing": "test writer is writing it", "checking": "a judge is checking it"}.get(exam_status, "");
    }
    tr = test_tries(exp, events, pick, "exam");
    if exam_status {
        out.append(ForgeLane(area="Hidden exam", attempts=tr.attempts, rejected=tr.rejected, infra=tr.infra, lost=tr.lost,
                             tries_log=tr.tries_log, cost=tr.cost, writer_cost=tr.writer_cost, check_cost=tr.check_cost,
                             gate_note=tr.gate_note, name="a new test the tuner never sees", test_status=exam_status, test_note=exam_note, checklist=exam_checks, ask=exam_ask,
                             runs=[ForgeRun(id=f"exam-{i}", status="queued") for i in range(runs_per)]));
    }
    best = data.get("best", "");
    final_started = len([e for e in events if str(e.get("batch", "")).startswith("final-")]) > 0 or "exam" in state_done(exp);
    best_arm = ((data.get("versions") or {}).get(best) or {}).get("arm") or f"forge-{exp}-{pick}-{best}";
    fin = [e for e in events if e.get("kind") == "score" and e.get("batch") == "final"];
    for (b, label, arm, key) in [("final-base", "Final exam: today's skills", base_arm, "base"), ("final-best", "Final exam: new skill " + best, best_arm, "best")] {
        if final_started and best {
            row = ForgeLane(area=label, name="hidden exam", test_status="passed", checklist=exam_checks, ask=exam_ask,
                            runs=runs_of(exp, events, b, batch_size(exp, events, b, runs_per), f"forge-{pick}-exam", arm));
            row = score_runs(row);
            if len(fin) > 0 and fin[-1].get(key) is not None {
                row.mean = float(fin[-1].get(key));  # area items, as the decision rule scores them
                row.scored = True;
            }
            out.append(row);
        }
    }
    return out;
}

def test_status(area: str, state: any, events: list[any]) -> list[str] {
    practice = state.get("data", {}).get("practice", {});
    if area in practice {
        return ["passed", ""] if practice[area] else ["skipped", "failed its check twice"];
    }
    latest = None;
    attempts = 0;
    for e in events {
        if e.get("kind") == "agent" and e.get("role") == "tests" and e.get("area") == area {
            latest = e;
            if e.get("status") == "running" {
                attempts += 1;
            }
        }
        if e.get("kind") == "run" and e.get("role") == "judge" and str(e.get("id", "")).startswith(area + "-practice") {
            latest = e;
        }
    }
    if latest is None {
        return ["waiting", ""];
    }
    if latest.get("kind") == "agent" and latest.get("status") == "running" {
        return ["writing", f"try {attempts}"];
    }
    return ["checking", f"try {attempts}"];
}

def get_forge_data(exp: str) -> ForgeView {
    names = list_forge_names();
    if not exp {
        exp = names[0] if names else "";
    }
    if not exp or not safe_name(exp) or not (forge_dir(exp) / "events.jsonl").exists() {
        return ForgeView(exp=exp, names=names, status="none");
    }
    fd = forge_dir(exp);
    state = load_json(fd / "state.json");
    data = state.get("data", {});
    events = load_events(exp);

    status = "running";
    budget = 0.0;
    runs_per = 3;
    student = "";
    spent = 0.0;
    current = "";
    for e in events {
        k = e.get("kind");
        if k == "forge" {
            status = {"start": "running", "done": "done", "stopped": "stopped", "paused": "paused"}.get(e.get("status"), "running");
            if e.get("spent") is not None {
                spent = max(spent, float(e.get("spent") or 0));
            }
            if e.get("status") == "start" {
                budget = float(e.get("budget") or 0);
                runs_per = int(e.get("runs") or 3);
                student = e.get("student", "");
            }
        }
        if k == "budget" {
            spent = max(spent, float(e.get("spent") or 0));
        }
        if k == "stage" and e.get("status") == "running" {
            current = e.get("name", "");
        }
    }
    if status == "running" and (fd / "PAUSE").exists() {
        status = "paused";
    }
    done = state.get("done", []);
    # more_practice (extra practice tests for the picked area) shows as part of "Write tests".
    shown = "tests" if current == "more_practice" else current;
    finished = [s for s in done if not (s == "tests" and current == "more_practice")];
    stages = [ForgeStage(name=s, status=("done" if s in finished else ("running" if s == shown and status == "running" else "waiting"))) for s in STAGES];

    probe_scores = data.get("probe_scores", {});
    pick = data.get("pick");
    base_arm = BASE_ARM;
    for e in events {
        if e.get("kind") == "forge" and e.get("status") == "start" and e.get("base_arm") {
            base_arm = e.get("base_arm");
        }
    }
    lanes: list[ForgeLane] = [];
    for area in data.get("probe", []) {
        info = data.get("areas", {}).get(area, {});
        ts = test_status(area, state, events);
        sc = probe_scores.get(area);
        tdir = Path(LAB) / practice_rel(data, area);
        ask = read_text(tdir / "prompt.md").split("Setup:")[0].strip();
        checks = checks_of(tdir);
        tr = test_tries(exp, events, area, "practice");
        lanes.append(ForgeLane(
            attempts=tr.attempts, rejected=tr.rejected, infra=tr.infra, lost=tr.lost, tries_log=tr.tries_log,
            cost=tr.cost, writer_cost=tr.writer_cost, check_cost=tr.check_cost, ask=ask, checklist=checks,
            gate_note=tr.gate_note,
            area=area, name=info.get("name", area), test_status=ts[0], test_note=ts[1],
            runs=runs_of(exp, events, f"probe-{area}", runs_per, tdir.name, base_arm),
            scored=sc is not None, mean=float(sc.get("area_mean") if sc and sc.get("area_mean") is not None else (sc.get("mean", 0) if sc else 0)),
            full=int(sc.get("full", 0)) if sc else 0, picked=(area == pick)
        ));
    }

    fix_rows = fix_rows_of(exp, events, data, runs_per, pick or "");
    all_rows = lanes + [x for x in fix_rows if x.area != "Hidden exam"];
    c_students = sum([r.cost for x in all_rows for r in x.runs]);
    c_judges = sum([r.judge_cost for x in all_rows for r in x.runs]);
    c_tests = sum([l.cost for l in lanes]) + sum([x.cost for x in fix_rows if x.area == "Hidden exam"]);
    c_tuner = sum([float(e.get("cost") or 0) for e in events if e.get("kind") == "agent" and e.get("role") == "tuner" and e.get("status") != "running"]);
    c_other = max(0.0, spent - c_students - c_judges - c_tests - c_tuner);
    spend_parts = [f"Students building apps|{c_students:.2f}", f"Judges using the apps|{c_judges:.2f}",
                   f"Writing and checking tests|{c_tests:.2f}", f"Tuner writing the skill|{c_tuner:.2f}",
                   f"Other (finding areas, retries lost to restarts)|{c_other:.2f}"];
    versions: list[ForgeVersion] = [];
    for (key, v) in data.get("versions", {}).items() {
        s = v.get("score", {});
        versions.append(ForgeVersion(version=key, words=int(v.get("words") or 0), full=int(s.get("full") or 0),
                                     runs=int(s.get("runs") or 0), mean=float(s.get("area_mean") if s.get("area_mean") is not None else (s.get("mean") or 0)),
                                     loaded=int(s.get("loaded") or 0), best=(key == data.get("best"))));
    }

    decisions: list[ForgeDecision] = [];
    for p in sorted((fd / "decisions").glob("*.json")) {
        d = load_json(p);
        decisions.append(ForgeDecision(id=d.get("id", p.stem), title=d.get("title", ""), status=d.get("status", ""), kind=d.get("kind", "")));
    }

    feed = activity(exp, events);
    verdict = "";
    verdict_reason = "";
    final_runs = 0;
    fin = [e for e in events if e.get("kind") == "score" and e.get("batch") == "final"];
    if len(fin) > 0 {
        verdict = str(fin[-1].get("verdict") or "");
        verdict_reason = str(fin[-1].get("reason") or "");
        final_runs = int(fin[-1].get("runs") or 0);
    }
    fdec = (data.get("final") or {}).get("decision") or {};
    if fdec.get("verdict") {
        verdict = str(fdec.get("verdict"));
        verdict_reason = str(fdec.get("reason") or "");
    }

    return ForgeView(
        exp=exp, names=names, status=status, stage=current, spent=spent, budget=budget, spend_parts=spend_parts,
        student=student, runs_per=runs_per, stages=stages, lanes=lanes, pick=pick or "", fix_rows=fix_rows,
        now=now_of(exp, events, pick or "") if status == "running" else [],
        versions=versions, decisions=decisions, events=feed,
        report_md=read_text(fd / "REPORT.md"), interventions=read_text(fd / "INTERVENTIONS.md"),
        restarts=max(0, len([e for e in events if e.get("kind") == "forge" and e.get("status") == "start"]) - 1),
        rejected_total=sum([l.rejected for l in lanes]),
        areas_all=[f"{k}|{a.get('name', '')}|{', '.join(a.get('covered_by') or [])}|{'yes' if k in data.get('probe', []) else ''}|{'yes' if a.get('web_visible') else ''}" for (k, a) in data.get("areas", {}).items()],
        areas_total=len(data.get("areas", {})), started=str(events[0].get("t", ""))[11:16] if len(events) > 0 else "",
        verdict=verdict, verdict_reason=verdict_reason, final_runs=final_runs
    );
}

"""PAUSE: the forge waits before its next step. STOP: it ends after the current step. resume: clears both."""
def forge_control_data(exp: str, action: str) -> str {
    if not safe_name(exp) or not forge_dir(exp).is_dir() {
        return "unknown forge run";
    }
    fd = forge_dir(exp);
    if action == "pause" {
        (fd / "PAUSE").write_text("paused from the dashboard\n");
        return "Paused: the forge waits before its next step.";
    }
    if action == "stop" {
        (fd / "STOP").write_text("stopped from the dashboard\n");
        return "Stopping: the forge ends after the current step.";
    }
    if action == "resume" {
        for f in ["PAUSE", "STOP"] {
            if (fd / f).exists() {
                (fd / f).unlink();
            }
        }
        return "Resumed.";
    }
    return "unknown action";
}

"""Every try at writing one test, each with one result: accepted, rejected (the test was wrong),
infrastructure (the working app could not start, or the checker had a bug) or lost (the try stopped
before its check). Writer and check costs are kept apart. kind is "practice" or "exam"."""
def test_tries(exp: str, events: list[any], area: str, kind: str) -> ForgeLane {
    out = ForgeLane(area=area);
    resolved: list[str] = [];
    for p in (forge_dir(exp) / "decisions").glob("*.json") {
        d = load_json(p);
        if d.get("kind") == "tests" and d.get("status") == "superseded" {
            resolved.append(str(d.get("t", ""))[:16]);
        }
    }
    practice_done = False;
    gates = 0;
    for e in events {
        k = e.get("kind");
        # A writer works on the practice test until that test is accepted; later writers write the exam.
        in_exam = practice_done;
        if k == "gate" and e.get("ok") and str(e.get("id", "")).startswith(f"{area}-practice") {
            practice_done = True;
        }
        if k == "agent" and e.get("role") == "tests" and e.get("area") == area and in_exam == (kind == "exam") {
            if e.get("status") == "running" {
                out.attempts += 1;
            } else {
                out.writer_cost += float(e.get("cost") or 0);
            }
        }
        if k == "gate" and str(e.get("id", "")).startswith(f"{area}-{kind}") {
            gates += 1;
            hm = str(e.get("t", ""))[11:16];
            detail = [str(x) for x in (e.get("detail") or [])];
            if e.get("ok") {
                out.tries_log.append(f"{hm}|accepted|the judge passed the working app and caught every broken one");
            } elif "reference: 0/0" in detail {
                out.infra += 1;
                out.tries_log.append(f"{hm}|infrastructure|the working app could not start (disk or VM problem), so nothing could be checked");
            } elif str(e.get("t", ""))[:16] in resolved {
                out.infra += 1;
                out.tries_log.append(f"{hm}|infrastructure|a broken app could not start, so it looked uncaught; the test itself was fine");
            } else {
                out.rejected += 1;
                out.gate_note = plain_reasons(detail);
                out.tries_log.append(f"{hm}|rejected|" + plain_reasons(detail));
            }
        }
    }
    out.lost = max(0, out.attempts - gates);
    # An accepted test followed by more tries was lost and replaced (e.g. the sealed exam was wiped).
    acc = [i for (i, t) in enumerate(out.tries_log) if t.split("|")[1] == "accepted"];
    for i in acc[:-1] {
        parts = out.tries_log[i].split("|");
        out.tries_log[i] = f"{parts[0]}|replaced|accepted, then lost when the machine restarted and cleared its storage; a new test was written";
        out.test_note = "replaced";
    }
    for g in (forge_dir(exp) / "gates").glob(f"{area}-{kind}-*.json") {
        out.check_cost += float(load_json(g).get("cost_usd") or 0);
    }
    out.writer_cost = round(out.writer_cost, 2);
    out.check_cost = round(out.check_cost, 2);
    out.cost = round(out.writer_cost + out.check_cost, 2);
    return out;
}

"""The numbered checks of a test's judge checklist."""
def checks_of(tdir: Path) -> list[str] {
    return [c.strip() for c in read_text(tdir / "judge" / "checklist.md").splitlines() if re.match(r"\d+\. ", c.strip())];
}

"""A 0..1 score as a rounded percent string."""
def pct(x: any) -> str {
    return f"{int(float(x or 0) * 100 + 0.5)}%";
}

"""A decision's data as plain lines, not JSON."""
def decision_text(d: any, exp: str = "") -> str {
    data = d.get("data") or {};
    kind = d.get("kind", "");
    if kind == "tests" {
        hm = str(d.get("t", ""))[11:16];
        if d.get("status") == "superseded" {
            return (f"Area: {data.get('area', '')}\nThis is about the try at {hm}. At the time it looked like: " + plain_reasons(str(data.get("gate", "")).split("\n"))
                + "\nA person then found that broken app had not started at all (the judge's Postgres problem), so the judge could not have caught it. The try counts as infrastructure, not against the test."
                + "\nThe area was run again; its test was accepted and the area was tested.");
        }
        txt = f"Area: {data.get('area', '')}\nTry at {hm}, rejected because: " + plain_reasons(str(data.get("gate", "")).split("\n"));
        return txt + "\nWhat the engine did: skipped this area and carried on with the others.";
    }
    if kind == "budget" {
        return f"Spent so far: ${data.get('spent', 0)}\nNext step needs about: ${data.get('needed', 0)}\nBudget: ${data.get('limit', 0)}";
    }
    if kind == "skill" {
        f = data.get("final") or {};
        b = f.get("base") or {};
        n = f.get("best") or {};
        arm = read_text(Path(LAB) / "arms" / f"forge-{exp}-{data.get('area', '')}-{data.get('version', '')}.arm");
        used = "skill text preloaded, so students read it in every run" if "@preload" in arm else f"skill used in {n.get('loaded', 0)} of {n.get('runs', 0)} runs";
        bm = b.get("area_mean") if b.get("area_mean") is not None else b.get("mean");
        nm = n.get("area_mean") if n.get("area_mean") is not None else n.get("mean");
        lines = [f"Area: {data.get('area', '')}",
                 f"Skill: jac-{data.get('area', '')} {data.get('version', '')}, {data.get('words', 0)} words",
                 f"Final exam (hidden exam), today's skills: {pct(bm)} of the area's checks passed, {b.get('full', 0)} of {b.get('runs', 0)} apps fully working",
                 f"Final exam (hidden exam), with the new skill: {pct(nm)} of the area's checks passed, {n.get('full', 0)} of {n.get('runs', 0)} apps fully working ({used})"];
        if data.get("replaces") {
            lines.append(f"This is a change to {data.get('replaces')}, not a new skill. The patch is {data.get('diff', '')}.");
        }
        if data.get("practice_before") is not None {
            lines.append(f"Practice test: {pct(data.get('practice_before'))} before, {pct(data.get('practice_after'))} after");
        }
        if exp and data.get("area") {
            ex = test_tries(exp, load_events(exp), str(data.get("area")), "exam");
            if len([t for t in ex.tries_log if t.split("|")[1] == "replaced"]) > 0 {
                lines.append("Hidden exam: the first one was lost in a machine restart and replaced by a new one before the final exam. The tuner never saw either.");
            }
        }
        lines.append(f"Run cost: ${float(data.get('spent') or 0):.2f}");
        return "\n".join(lines);
    }
    return json.dumps(data, indent=1);
}

def decisions_of(exp: str) -> list[ForgeDecision] {
    out: list[ForgeDecision] = [];
    for p in sorted((forge_dir(exp) / "decisions").glob("*.json")) {
        d = load_json(p);
        dd = d.get("data") or {};
        rec = "";
        if "improved" in dd {
            rec = "approve" if dd.get("improved") else "reject";
        }
        link = "";
        if dd.get("area") and dd.get("version") {
            link = f"#/skills/jac-{dd.get('area')}/{dd.get('version')}";
        }
        st = str(d.get("status", ""));
        title = str(d.get("title", ""));
        if st == "superseded" {
            st = "resolved";
            title = f"{dd.get('area', '')} practice test: second try lost to infrastructure (resolved by a person)" if d.get("kind") == "tests" else title;
        }
        out.append(ForgeDecision(id=d.get("id", p.stem), title=title, status=st,
                                 kind=d.get("kind", ""), t=str(d.get("t", "")).replace("T", " ")[:16], exp=exp,
                                 data_text=decision_text(d, exp), note=d.get("note", ""),
                                 verdict=str(dd.get("verdict") or "").split(" Recommended:")[0], recommend=rec, skill_link=link));
    }
    return out;
}

"""Every decision of every forge run, newest run first; open ones first within a run."""
def all_decisions_data -> list[ForgeDecision] {
    out: list[ForgeDecision] = [];
    for exp in list_forge_names() {
        ds = decisions_of(exp);
        out.extend([d for d in ds if d.status == "open"]);
        out.extend([d for d in ds if d.status != "open"]);
    }
    return out;
}

"""Record a person's answer on a decision file: approved | rejected | more-runs, with an optional note."""
def decide_data(exp: str, did: str, status: str, note: str) -> str {
    if not (safe_name(exp) and safe_name(did)) or status not in ["approved", "rejected", "more-runs"] {
        return "bad request";
    }
    p = forge_dir(exp) / "decisions" / f"{did}.json";
    if not p.exists() {
        return "unknown decision";
    }
    d = load_json(p);
    d["status"] = status;
    d["note"] = note;
    d["answered"] = True;
    p.write_text(json.dumps(d, indent=1));
    return f"{did}: {status}";
}

glob TASK_SKILLS: list[str] = ["areas/intent/skills/v1/jac-build-app", "areas/jacify/skills/v2/jac-jacify"],
     PACKAGE_ARM: str = "arms/new-all-v3.arm";

def skill_node(rel: str, layer: str, status: str) -> SkillNode {
    text = read_text(Path(LAB) / rel / "SKILL.md");
    parts = rel.split("/");
    return SkillNode(id=parts[-1], name=parts[-1].replace("jac-", ""), layer=layer,
                     version=parts[-2] if len(parts) > 1 else "", words=len(text.split()),
                     path=rel, status=status, text=text);
}

"""The package as a two-layer tree: task skills, area skills (the package arm plus forge candidates),
and a link wherever a task skill names an area skill."""
def skills_data -> SkillsView {
    v = SkillsView();
    for line in read_text(Path(LAB) / PACKAGE_ARM).splitlines() {
        line = line.strip();
        if line and not line.startswith("#") {
            v.areas.append(skill_node(line, "area", "in package"));
        }
    }
    for p in sorted(Path(LAB, "areas").glob("forge-*/skills/v*/jac-*/SKILL.md")) {
        rel = str(p.parent.relative_to(Path(LAB)));
        cand = skill_node(rel, "area", "candidate");
        old = [a for a in v.areas if a.id == cand.id];
        cand.drafts = (old[0].drafts if len(old) > 0 else []) + [cand.version + "\u001f" + str(cand.words) + "\u001f" + cand.text];
        v.areas = [a for a in v.areas if a.id != cand.id];
        v.areas.append(cand);
    }
    for rel in TASK_SKILLS {
        v.tasks.append(skill_node(rel, "task", "in package"));
    }
    for t in v.tasks {
        for a in v.areas {
            if re.search(r"\b" + re.escape(a.id) + r"(?![\w-])", t.text) {
                v.links.append(t.id + ">" + a.id);
            }
        }
    }
    return v;
}
