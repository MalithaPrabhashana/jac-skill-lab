"""Server API: reads the lab folder (LAB_DIR, else ./labdata) at call time."""

import os;
import json;
import re;
import from pathlib { Path }

glob PAUSE: str = "stop requested from the dashboard";

obj ArmStat {
    has arm: str = "",
        level: str = "",
        runs: int = 0,
        passes: int = 0,
        turns: float = 0.0,
        cost: float = 0.0;
}

obj Batch {
    has name: str = "",
        about: str = "",
        status: str = "",
        reason: str = "",
        planned: int = 0,
        done: int = 0,
        spend: float = 0.0,
        arms: list[ArmStat] = [];
}

obj RunRow {
    has batch: str = "",
        name: str = "",
        task: str = "",
        arm: str = "",
        run: int = 0,
        status: str = "",
        turns: int = 0,
        cost: float = 0.0;
}

obj ExpSummary {
    has name: str = "",
        summary: str = "",
        planned: int = 0,
        done: int = 0,
        spend: float = 0.0,
        final_arms: list[ArmStat] = [];
}

obj ExpDetail {
    has name: str = "",
        intro: str = "",
        writeup: str = "",
        spend: float = 0.0,
        batches: list[Batch] = [],
        runs: list[RunRow] = [],
        final_arms: list[ArmStat] = [],
        final_levels: list[ArmStat] = [];
}

obj SkillInfo {
    has version: str = "",
        name: str = "",
        words: int = 0,
        text: str = "",
        same_as: str = "";
}

def lab_root -> Path {
    return Path(os.environ.get("LAB_DIR") or "labdata");
}

def exp_dir(exp: str) -> Path {
    return lab_root() / "experiments" / exp;
}

def safe(s: str) -> bool {
    return bool(re.fullmatch(r"[A-Za-z0-9_.-]+", s)) and s not in (".", "..");
}

def read(p: Path) -> str {
    try {
        return p.read_text(errors="replace");
    } except Exception {
        return "";
    }
}

def level_of(task: str) -> str {
    m = re.search(r"-L(\d)-", task);
    return f"L{m.group(1)}" if m else "";
}

def arm_key(arm: str) -> str {
    return arm;
    if arm == "none" {
        return "0" + arm;
    } elif arm.startswith("today") {
        return "1" + arm;
    } elif arm.startswith("new") {
        return "2" + arm;
    }
    return "3" + arm;
}

def stats(rows: list[RunRow], by_level: bool) -> list[ArmStat] {
    groups: dict[str, list[RunRow]] = {};
    for r in rows {
        if r.status not in ("pass", "fail") {
            continue;
        }
        lv = level_of(r.task);
        if by_level and not lv {
            continue;
        }
        key = (lv + "|" if by_level else "") + arm_key(r.arm);
        groups.setdefault(key, []).append(r);
    }
    out: list[ArmStat] = [];
    for key in sorted(groups.keys()) {
        g = groups[key];
        n = len(g);
        out.append(ArmStat(
            arm=g[0].arm, level=level_of(g[0].task) if by_level else "", runs=n,
            passes=len([r for r in g if r.status == "pass"]),
            turns=round(sum([r.turns for r in g]) / n, 1),
            cost=round(sum([r.cost for r in g]) / n, 2)
        ));
    }
    return out;
}

def plan_lines(text: str) -> tuple[str, list[str]] {
    notes: list[str] = [];
    names: list[str] = [];
    for line in text.splitlines() {
        s = line.strip();
        if not s {
            continue;
        }
        if s.startswith("#") {
            notes.append(s.lstrip("#").strip());
            continue;
        }
        parts = s.split();
        if len(parts) < 3 or not parts[2].isdigit() {
            continue;
        }
        for k in range(1, int(parts[2]) + 1) {
            names.append(f"{parts[0]}__{parts[1]}__r{k}");
        }
    }
    return (" ".join([n for n in notes if n]), names);
}

def row_from_name(batch: str, name: str, status: str) -> RunRow {
    parts = name.split("__");
    run = int(parts[2][1:]) if len(parts) > 2 and parts[2][1:].isdigit() else 0;
    return RunRow(batch=batch, name=name, task=parts[0], arm=parts[1] if len(parts) > 1 else "", run=run, status=status);
}

def batch_names(exp: str) -> list[str] {
    names: set[str] = set();
    for p in (exp_dir(exp) / "plans").glob("*.plan") {
        names.add(p.stem);
    }
    res = exp_dir(exp) / "results";
    if res.is_dir() {
        for d in res.iterdir() {
            if d.is_dir() {
                names.add(d.name);
            }
        }
    }
    return sorted(names);
}

def build_batch(exp: str, name: str) -> tuple[Batch, list[RunRow]] {
    (about, planned) = plan_lines(read(exp_dir(exp) / "plans" / f"{name}.plan"));
    rows: list[RunRow] = [];
    d = exp_dir(exp) / "results" / name;
    if d.is_dir() {
        for run_dir in sorted(d.iterdir()) {
            rj = run_dir / "result.json";
            if not rj.exists() {
                continue;
            }
            try {
                r = json.loads(rj.read_text());
            } except Exception {
                continue;
            }
            rows.append(RunRow(
                batch=name, name=run_dir.name, task=str(r.get("task", "")), arm=str(r.get("arm", "")),
                run=int(r.get("run") or 0), status="pass" if r.get("pass") else "fail",
                turns=int(r.get("turns") or 0), cost=float(r.get("cost_usd") or 0.0)
            ));
        }
    }
    seen = set([r.name for r in rows]);
    stop = exp_dir(exp) / "logs" / f"{name}.stop";
    stop_text = read(stop).strip() if stop.exists() else "";
    cut = stop.exists() and stop_text != PAUSE;
    paused = stop.exists() and stop_text == PAUSE;
    left = [row_from_name(name, n, "cut" if cut else "queued") for n in planned if n not in seen];
    extra = len([r for r in rows if r.name not in planned]);
    b = Batch(
        name=name, about=about, planned=len(planned) + extra, done=len(rows),
        spend=round(sum([r.cost for r in rows]), 2), arms=stats(rows, False),
        reason=stop_text if cut and left else ""
    );
    if not left {
        b.status = "done";
    } elif cut {
        b.status = "cut";
    } elif paused {
        b.status = "paused";
    } elif rows {
        b.status = "partial";
    } else {
        b.status = "not started";
    }
    return (b, rows + left);
}

def writeup_of(exp: str) -> str {
    for f in ["REPORT.md", "README.md"] {
        p = exp_dir(exp) / f;
        if p.exists() {
            return read(p);
        }
    }
    return "";
}

def intro_of(text: str) -> str {
    parts = re.split(r"(?m)^## ", text);
    head = "\n".join([l for l in parts[0].splitlines() if not l.startswith("# ")]).strip();
    for sec in parts[1:] {
        if sec.startswith("Result") {
            return head + "\n\n## " + sec.strip();
        }
    }
    return head;
}

def summary_of(intro: str) -> str {
    first = intro.split("\n\n")[0] if intro else "";
    return " ".join(first.split());
}

def experiments -> list[str] {
    d = lab_root() / "experiments";
    if not d.is_dir() {
        return [];
    }
    return sorted([e.name for e in d.iterdir() if e.is_dir() and not e.name.startswith("_")], reverse=True);
}

def:pub list_experiments -> list[ExpSummary] {
    out: list[ExpSummary] = [];
    for exp in experiments() {
        s = ExpSummary(name=exp, summary=summary_of(intro_of(writeup_of(exp))));
        finals: list[RunRow] = [];
        spend = 0.0;
        for name in batch_names(exp) {
            (b, rows) = build_batch(exp, name);
            s.planned += b.done if b.status == "cut" else b.planned;
            s.done += b.done;
            spend += sum([r.cost for r in rows]);
            if name.startswith("final") {
                finals.extend(rows);
            }
        }
        s.spend = round(spend, 2);
        s.final_arms = stats(finals, False);
        out.append(s);
    }
    return out;
}

def run_key(r: RunRow) -> tuple[str, str] {
    return (r.batch, r.name);
}

def:pub get_experiment(name: str) -> ExpDetail | None {
    if not safe(name) or name.startswith("_") or not exp_dir(name).is_dir() {
        return None;
    }
    text = writeup_of(name);
    d = ExpDetail(name=name, writeup=text, intro=intro_of(text));
    finals: list[RunRow] = [];
    spend = 0.0;
    for bname in batch_names(name) {
        (b, rows) = build_batch(name, bname);
        d.batches.append(b);
        d.runs.extend(rows);
        spend += sum([r.cost for r in rows]);
        if bname.startswith("final") {
            finals.extend(rows);
        }
    }
    d.runs = sorted(d.runs, key=run_key);
    d.spend = round(spend, 2);
    d.final_arms = stats(finals, False);
    d.final_levels = stats(finals, True);
    return d;
}

def:pub list_areas -> list[str] {
    d = lab_root() / "areas";
    if not d.is_dir() {
        return [];
    }
    return sorted([a.name for a in d.iterdir() if a.is_dir()]);
}

def:pub list_skills(area: str) -> list[SkillInfo] {
    out: list[SkillInfo] = [];
    d = lab_root() / "areas" / area / "skills";
    if not safe(area) or not d.is_dir() {
        return out;
    }
    seen: dict[str, str] = {};
    for version in sorted([p.name for p in d.iterdir() if p.is_dir()]) {
        for skill in sorted([p.parent.name for p in (d / version).glob("*/SKILL.md")]) {
            text = read(d / version / skill / "SKILL.md");
            key = f"{version}/{skill}";
            out.append(SkillInfo(version=version, name=skill, words=len(text.split()), text=text, same_as=seen.get(text, "")));
            seen.setdefault(text, key);
        }
    }
    return out;
}

def has_batch(exp: str, batch: str) -> bool {
    return safe(exp) and safe(batch) and exp_dir(exp).is_dir() and batch in batch_names(exp);
}

def:pub stop_batch(exp: str, batch: str) -> bool {
    if not has_batch(exp, batch) {
        return False;
    }
    logs = exp_dir(exp) / "logs";
    logs.mkdir(parents=True, exist_ok=True);
    (logs / f"{batch}.stop").write_text(PAUSE + "\n");
    return True;
}

def:pub resume_batch(exp: str, batch: str) -> bool {
    if not has_batch(exp, batch) {
        return False;
    }
    f = exp_dir(exp) / "logs" / f"{batch}.stop";
    if f.exists() and read(f).strip() == PAUSE {
        f.unlink();
        return True;
    }
    return False;
}
