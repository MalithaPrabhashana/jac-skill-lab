"""Reads a forge run (experiments/<exp>/forge/, written by lab/forge.py) into one view for the Forge page.

Sources: state.json (finished stages and their data), events.jsonl (everything as it happens),
decisions/*.json, REPORT.md. Nothing here writes, except the PAUSE and STOP files (forge_control).
"""

import json;
import from pathlib { Path }
import from models { ForgeRun, ForgeLane, ForgeStage, ForgeEvent, ForgeDecision, ForgeVersion, ForgeView }
import from store { exp_dir, safe_name, read_text }

glob STAGES: list[str] = ["discover", "tests", "probe", "pick", "exam", "tune", "final", "report"],
     BASE_ARM: str = "new-all-v3";

def forge_dir(exp: str) -> Path {
    return exp_dir(exp) / "forge";
}

def list_forge_names -> list[str] {
    base = Path(exp_dir("x")).parent;
    names = [p.parent.parent.name for p in base.glob("*/forge/events.jsonl")];
    return sorted(names, reverse=True);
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
        return [f"Decision: {e.get('title', '')}", "bad"];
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

def runs_of(events: list[any], batch: str, planned: int, task: str, arm: str) -> list[ForgeRun] {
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
        if e is None {
            out.append(ForgeRun(id=rid, status="queued", batch=batch, name=name));
        } else {
            st = "running" if e.get("status") == "running" else ("done" if e.get("status") == "done" else "failed");
            score = e.get("score", "") if st != "running" else "";
            out.append(ForgeRun(id=rid, status=st, score=score, turns=int(e.get("turns") or 0),
                                cost=float(e.get("cost") or 0.0), batch=batch, name=name));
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
        return ["writing", f"attempt {attempts}"];
    }
    return ["checking", f"attempt {attempts}"];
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
            if e.get("status") == "start" {
                budget = float(e.get("budget") or 0);
                runs_per = int(e.get("runs") or 3);
                student = e.get("student", "");
            }
        }
        if k == "budget" {
            spent = float(e.get("spent") or 0);
        }
        if k == "stage" and e.get("status") == "running" {
            current = e.get("name", "");
        }
    }
    if status == "running" and (fd / "PAUSE").exists() {
        status = "paused";
    }
    done = state.get("done", []);
    stages = [ForgeStage(name=s, status=("done" if s in done else ("running" if s == current and status == "running" else "waiting"))) for s in STAGES];

    probe_scores = data.get("probe_scores", {});
    pick = data.get("pick");
    lanes: list[ForgeLane] = [];
    for area in data.get("probe", []) {
        info = data.get("areas", {}).get(area, {});
        ts = test_status(area, state, events);
        sc = probe_scores.get(area);
        lanes.append(ForgeLane(
            area=area, name=info.get("name", area), test_status=ts[0], test_note=ts[1],
            runs=runs_of(events, f"probe-{area}", runs_per, f"forge-{area}-practice", BASE_ARM),
            scored=sc is not None, mean=float(sc.get("mean", 0)) if sc else 0.0,
            full=int(sc.get("full", 0)) if sc else 0, picked=(area == pick)
        ));
    }

    versions: list[ForgeVersion] = [];
    for (key, v) in data.get("versions", {}).items() {
        s = v.get("score", {});
        versions.append(ForgeVersion(version=key, words=int(v.get("words") or 0), full=int(s.get("full") or 0),
                                     runs=int(s.get("runs") or 0), mean=float(s.get("mean") or 0),
                                     loaded=int(s.get("loaded") or 0), best=(key == data.get("best"))));
    }

    decisions: list[ForgeDecision] = [];
    for p in sorted((fd / "decisions").glob("*.json")) {
        d = load_json(p);
        decisions.append(ForgeDecision(id=d.get("id", p.stem), title=d.get("title", ""), status=d.get("status", ""), kind=d.get("kind", "")));
    }

    feed: list[ForgeEvent] = [];
    for e in reversed(events) {
        if e.get("kind") == "budget" {
            continue;
        }
        txt = describe(e);
        if txt[0] {
            feed.append(ForgeEvent(t=str(e.get("t", ""))[11:16], text=txt[0], tone=txt[1]));
        }
        if len(feed) >= 40 {
            break;
        }
    }

    return ForgeView(
        exp=exp, names=names, status=status, stage=current, spent=spent, budget=budget,
        student=student, runs_per=runs_per, stages=stages, lanes=lanes, pick=pick or "",
        versions=versions, decisions=decisions, events=feed,
        report_md=read_text(fd / "REPORT.md"), interventions=read_text(fd / "INTERVENTIONS.md")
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
