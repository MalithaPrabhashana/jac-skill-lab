"""Reads the lab's files: experiments, plans, results, transcripts, areas. Never writes,
except a batch's stop file (see stop_batch in api.jac).

JSL_LAB is the lab checkout, JSL_RUNS the live runs folder (/tmp/jac-skill-lab/runs on the host).
"""

import os;
import json;
import gzip;
import re;
import time;
import from pathlib { Path }
import from models { RunRow, ArmStat, Batch, Doc, ExpSummary, ExpDetail, Step, RunDetail, TaskInfo, SkillVersion, AreaSummary, AreaDetail,
                     PkgApp, PkgSetup, PkgDiff, PkgCheck, PkgSection, PkgReport, AreaUse }

glob LAB: str = os.environ.get("JSL_LAB", "/lab"),
     RUNS: str = os.environ.get("JSL_RUNS", "/runs"),
     LIVE_SECONDS: int = 600;

glob ERR_LINE: str = r"(error\[E\d{4}\][^\n]*|Error:[^\n]*|Traceback[^\n]*|FAILED[^\n]*|\w+Error:[^\n]*)",
     DENIED: str = r"requested permissions|was blocked|Permission to use|haven't granted|requires approval|not available in this environment";

def read_text(p: Path, limit: int = 200000) -> str {
    try {
        return p.read_text(errors="replace")[:limit];
    } except Exception {
        return "";
    }
}

def level_of(task: str) -> str {
    m = re.search(r"-L(\d)-", task);
    return f"L{m.group(1)}" if m else "";
}

def exp_dir(exp: str) -> Path {
    return Path(LAB) / "experiments" / exp;
}

def safe_name(s: str) -> bool {
    return bool(re.fullmatch(r"[A-Za-z0-9_.-]+", s)) and s not in (".", "..");
}

"""Expand a plan file into run names, the way lab/run_plan.sh does."""
def plan_runs(exp: str, plan: str) -> list[str] {
    names: list[str] = [];
    text = read_text(exp_dir(exp) / "plans" / f"{plan}.plan");
    for line in text.splitlines() {
        line = line.strip();
        if not line or line.startswith("#") {
            continue;
        }
        parts = line.split();
        if len(parts) < 3 {
            continue;
        }
        pattern = parts[0];
        arm = parts[1];
        n = int(parts[2]);
        for t in sorted(Path(LAB, "areas").glob(pattern)) {
            if not (t / "prompt.md").exists() or t.name.startswith("_") {
                continue;
            }
            for r in range(1, n + 1) {
                names.append(f"{t.name}__{arm}__r{r}");
            }
        }
    }
    return names;
}

def row_from_result(exp: str, batch: str, name: str, res: dict[str, any]) -> RunRow {
    turns = res.get("turns") or res.get("tool_calls") or 0;
    j = res.get("judge") or {};
    jp = int(j.get("passed") or 0);
    jt = int(j.get("total") or 0);
    return RunRow(
        exp=exp, batch=batch, name=name,
        task=res.get("task", ""), arm=res.get("arm", ""), run=int(res.get("run") or 0),
        level=level_of(res.get("task", "")),
        status=(f"checks {jp}/{jt}" if j else ("pass" if res.get("pass") else "fail")),
        passed=(jt > 0 and jp == jt) if j else bool(res.get("pass")),
        tests_passed=jp if j else int(res.get("tests_passed") or 0),
        tests_total=jt if j else int(res.get("tests_total") or 0),
        turns=int(turns), cost=float(res.get("cost_usd") or 0.0), duration=int(res.get("duration_s") or 0),
        skills=[str(x) for x in (res.get("skills_loaded") or []) if str(x).startswith("jac")],
        failed=[f"Check {it.get('id', '')}: {it.get('evidence', '')}" for it in (j.get("items") or []) if it.get("verdict") != "pass"] if j else list(res.get("failed_tests") or []),
        sandbox=res.get("sandbox", "host"), model=str(res.get("model") or "")
    );
}

def row_from_name(exp: str, batch: str, name: str, status: str) -> RunRow {
    parts = name.split("__");
    task = parts[0] if len(parts) > 0 else name;
    arm = parts[1] if len(parts) > 1 else "";
    run = int(parts[2][1:]) if len(parts) > 2 and parts[2][1:].isdigit() else 0;
    return RunRow(exp=exp, batch=batch, name=name, task=task, arm=arm, run=run, level=level_of(task), status=status);
}

"""A run with a transcript in the live runs folder but no kept result yet."""
def live_rows(exp: str, batch: str, kept: set[str]) -> list[RunRow] {
    rows: list[RunRow] = [];
    d = Path(RUNS) / exp / batch;
    if not d.is_dir() {
        return rows;
    }
    now = time.time();
    for run_dir in sorted(d.iterdir()) {
        t = run_dir / "transcript.jsonl";
        if run_dir.name in kept or not t.exists() {
            continue;
        }
        if now - t.stat().st_mtime < LIVE_SECONDS {
            row = row_from_name(exp, batch, run_dir.name, "running");
            row.turns = count_tool_calls(t);
            row.duration = int(now - run_dir.stat().st_mtime);
            rows.append(row);
        }
    }
    return rows;
}

def count_tool_calls(t: Path) -> int {
    n = 0;
    for line in read_text(t, 5000000).splitlines() {
        if '"tool_use"' in line and '"type":"assistant"' in line {
            n += line.count('"type":"tool_use"');
        }
    }
    return n;
}

def batch_rows(exp: str, batch: str) -> list[RunRow] {
    rows: list[RunRow] = [];
    kept: set[str] = set();
    d = exp_dir(exp) / "results" / batch;
    if d.is_dir() {
        for run_dir in sorted(d.iterdir()) {
            rj = run_dir / "result.json";
            if rj.exists() {
                try {
                    res = json.loads(rj.read_text());
                } except Exception {
                    continue;
                }
                rows.append(row_from_result(exp, batch, run_dir.name, res));
                kept.add(run_dir.name);
            }
        }
    }
    return rows + live_rows(exp, batch, kept);
}

"""Arms in reading order: no skill, today's skills, new, then drafts."""
def arm_order(arm: str) -> str {
    for (i, prefix) in enumerate(["none", "today", "new"]) {
        if arm.startswith(prefix) {
            return f"{i}{arm}";
        }
    }
    return f"3{arm}";
}

def stats(rows: list[RunRow], by_level: bool) -> list[ArmStat] {
    groups: dict[str, list[RunRow]] = {};
    for r in rows {
        if r.status == "running" or r.status == "queued" {
            continue;
        }
        if by_level and not r.level {
            continue;
        }
        key = f"{r.level}|{arm_order(r.arm)}" if by_level else arm_order(r.arm);
        groups.setdefault(key, []).append(r);
    }
    out: list[ArmStat] = [];
    for key in sorted(groups.keys()) {
        g = groups[key];
        n = len(g);
        out.append(ArmStat(
            arm=g[0].arm, level=g[0].level if by_level else "", runs=n,
            passes=len([r for r in g if r.passed]),
            turns=round(sum([r.turns for r in g]) / n, 1),
            cost=round(sum([r.cost for r in g]) / n, 2),
            tests_passed=sum([r.tests_passed for r in g]),
            tests_total=sum([r.tests_total for r in g])
        ));
    }
    return out;
}

def batch_names(exp: str) -> list[str] {
    names: set[str] = set();
    for p in (exp_dir(exp) / "plans").glob("*.plan") {
        names.add(p.stem);
    }
    res = exp_dir(exp) / "results";
    if res.is_dir() {
        for d in res.iterdir() {
            if d.is_dir() and not d.name.startswith("_") {
                names.add(d.name);
            }
        }
    }
    return sorted(names);
}

glob PAUSE_NOTE: str = "stop requested from the dashboard";

"""What a batch is for: its plan's comment, else a default by its name."""
def batch_about(plan_text: str, name: str) -> str {
    notes = [l.lstrip("# ").strip() for l in plan_text.splitlines() if l.startswith("#")];
    if notes {
        return " ".join(notes);
    }
    if name.startswith("explore") {
        return "Students with no skill and with today's skills on explore jobs, to see what they get wrong.";
    } elif name.startswith("baseline") {
        return "Practice tasks with no skill and with today's skills: the score a new skill must beat.";
    } elif name.startswith("final") {
        return "Final exam: tasks no skill writer saw, comparing the skills.";
    } elif name.startswith("tune") or re.fullmatch(r"v\d+", name) {
        return "Draft skill versions on the practice tasks; the best one becomes new.";
    }
    return "";
}

def build_batch(exp: str, name: str) -> tuple[Batch, list[RunRow]] {
    rows = batch_rows(exp, name);
    planned = plan_runs(exp, name);
    seen = set([r.name for r in rows]);
    done = len([r for r in rows if r.status in ("pass", "fail") or r.status.startswith("checks ")]);
    live = len([r for r in rows if r.status == "running"]);
    stop_file = exp_dir(exp) / "logs" / f"{name}.stop";
    stop_text = read_text(stop_file).strip() if stop_file.exists() else "";
    # A stop file with a reason is a cut decision; the dashboard's own note is a pause.
    cut = stop_file.exists() and stop_text != "" and not stop_text.startswith(PAUSE_NOTE);
    queued = [row_from_name(exp, name, n, "cut" if cut else "queued") for n in planned if n not in seen];
    if live > 0 {
        status = "running";
    } elif stop_file.exists() and queued {
        status = "stopped";
    } elif queued and done > 0 {
        status = "partial";
    } elif queued {
        status = "not started";
    } else {
        status = "done";
    }
    b = Batch(
        name=name, planned=max(len(planned), done + live), done=done, live=live, status=status,
        spend=round(sum([r.cost for r in rows]), 2),
        arms=stats(rows, False), levels=stats(rows, True),
        plan_text=read_text(exp_dir(exp) / "plans" / f"{name}.plan"),
        cut_reason=stop_text if cut else "",
        can_resume=status == "stopped" and not cut
    );
    b.about = batch_about(b.plan_text, name);
    return (b, rows + queued);
}

"""The main write-up: SWEEP.md (a release sweep), else REPORT.md, else README.md."""
def main_doc(exp: str) -> Doc {
    for f in ["SWEEP.md", "REPORT.md", "README.md"] {
        p = exp_dir(exp) / f;
        if p.exists() {
            return Doc(name=f, text=read_text(p));
        }
    }
    return Doc();
}

"""The text before the first section, plus a section named Result if there is one."""
def intro_of(text: str) -> str {
    parts = re.split(r"(?m)^## ", text);
    head = "\n".join([l for l in parts[0].splitlines() if not l.startswith("# ")]).strip();
    for sec in parts[1:] {
        if sec.lower().startswith("result") {
            return head + "\n\n## " + sec.strip();
        }
    }
    return head;
}

"""A package test's report.json (lab/package_report.py) and FINDINGS.md; present=False when none."""
def pkg_report(exp: str) -> PkgReport {
    rep = PkgReport();
    p = exp_dir(exp) / "report.json";
    if not p.exists() {
        return rep;
    }
    try {
        d = json.loads(p.read_text());
    } except Exception {
        return rep;
    }
    rep.present = True;
    rep.task = str(d.get("task", ""));
    parts = rep.task.strip("/").split("/");
    rep.task_area = parts[1] if len(parts) > 1 else "";
    rep.task_name = str(d.get("task_name", ""));
    rep.models = [str(m) for m in (d.get("models") or [])];
    rep.total_cost = float(d.get("total_cost") or 0);
    for s in (d.get("setups") or []) {
        apps = [PkgApp(run=int(x.get("run") or 0), dir=str(x.get("dir", "")), passed=int(x.get("passed") or 0),
                       total=int(x.get("total") or 0), served=bool(x.get("served")), items=[bool(i) for i in (x.get("items") or [])],
                       evidence=[str(e) for e in (x.get("evidence") or [])], opened=[str(o) for o in (x.get("opened") or [])],
                       cost=float(x.get("cost") or 0)) for x in (s.get("apps") or [])];
        rep.setups.append(PkgSetup(name=str(s.get("name", "")), arm=str(s.get("arm", "")), skills=[str(k) for k in (s.get("skills") or [])],
                                   preload=bool(s.get("preload")), added=[str(k) for k in (s.get("added") or [])],
                                   removed=[str(k) for k in (s.get("removed") or [])], runs=int(s.get("runs") or 0),
                                   mean=float(s.get("mean") or 0), sd=float(s.get("sd") or 0), full=int(s.get("full") or 0),
                                   served=int(s.get("served") or 0), cost=float(s.get("cost") or 0), apps=apps));
    }
    for x in (d.get("diffs") or []) {
        rep.diffs.append(PkgDiff(a=str(x.get("a", "")), b=str(x.get("b", "")), points=int(x.get("points") or 0), p=float(x.get("p") if x.get("p") is not None else 1)));
    }
    for x in (d.get("checks") or []) {
        rep.checks.append(PkgCheck(id=int(x.get("id") or 0), text=str(x.get("text", "")), passed=[int(v) for v in (x.get("passed") or [])],
                                   possible=[len(s.apps) for s in rep.setups]));
    }
    for x in (d.get("groups") or []) {
        rep.groups.append(PkgCheck(text=str(x.get("label", "")), ids=[int(v) for v in (x.get("ids") or [])],
                                   passed=[int(v) for v in (x.get("passed") or [])], possible=[int(v) for v in (x.get("possible") or [])]));
    }
    # FINDINGS.md: the first paragraph is the headline, the next (if not a table) the setup line;
    # "## N. title" sections are findings, other sections are notes.
    text = read_text(exp_dir(exp) / "FINDINGS.md");
    secs = re.split(r"(?m)^## ", text);
    paras = [x.strip() for x in re.split(r"\n\s*\n", secs[0]) if x.strip() and not x.strip().startswith("# ") and not x.strip().startswith("|")];
    rep.headline = paras[0] if paras else "";
    rep.lead = paras[1] if len(paras) > 1 else "";
    for sec in secs[1:] {
        cut = sec.find("\n");
        title = sec[:cut] if cut >= 0 else sec;
        body = sec[cut + 1:] if cut >= 0 else "";
        m = re.match(r"(\d+)\.\s*(.*)", title.strip());
        if m {
            rep.findings.append(PkgSection(title=m.group(2), body=body.strip()));
        } else {
            rep.notes.append(PkgSection(title=title.strip(), body=body.strip()));
        }
    }
    return rep;
}

"""2026-11-19-webapp-stress as "Webapp stress"."""
def pretty_title(exp: str) -> str {
    t = re.sub(r"^\d{4}-\d{2}-\d{2}-", "", exp).replace("-", " ");
    return t[:1].upper() + t[1:];
}

"""The final exam in one sentence, from its numbers: the setup with the fewest turns against the
skills we had (today's skills, else the package, else no skill)."""
def auto_verdict(arms: list[ArmStat]) -> str {
    if len(arms) < 2 {
        return "";
    }
    best = arms[0];
    for a in arms {
        if a.turns < best.turns {
            best = a;
        }
    }
    base: ArmStat | None = None;
    for prefix in ["today", "new-all", "none"] {
        for a in arms {
            if base is None and a.arm.startswith(prefix) and a.arm != best.arm {
                base = a;
            }
        }
    }
    if base is None {
        return "";
    }
    if best.arm.startswith("today") or best.arm.startswith("none") {
        return f"No new skill beat {best.arm} on the final exam: it needed the fewest turns, {best.turns:g} per run.";
    }
    return f"{best.arm} needed the fewest turns on the final exam: {best.turns:g} per run, against {base.turns:g} for {base.arm}.";
}

def is_final(batch: str) -> bool {
    return batch.startswith("final");
}

def list_experiments_data -> list[ExpSummary] {
    out: list[ExpSummary] = [];
    root_dir = Path(LAB) / "experiments";
    if not root_dir.is_dir() {
        return out;
    }
    for d in sorted(root_dir.iterdir(), reverse=True) {
        if not d.is_dir() or d.name.startswith("_") {
            continue;
        }
        s = ExpSummary(name=d.name);
        newest = d.stat().st_mtime;
        finals: list[RunRow] = [];
        for b in batch_names(d.name) {
            (batch, rows) = build_batch(d.name, b);
            if is_final(b) {
                finals.extend(rows);
            }
            s.batches += 1;
            # A stopped batch was cut on purpose: only the runs it finished count.
            s.planned += (batch.done + batch.live) if batch.status == "stopped" else batch.planned;
            s.done += batch.done;
            s.live += batch.live;
            s.spend += batch.spend;
        }
        for f in [d / "notebook.md", d / "REPORT.md", d / "README.md"] {
            if f.exists() {
                newest = max(newest, f.stat().st_mtime);
            }
        }
        s.spend = round(s.spend, 2);
        s.updated = time.strftime("%Y-%m-%d %H:%M", time.localtime(newest));
        s.final_arms = stats(finals, False);
        first = intro_of(main_doc(d.name).text).split("\n\n")[0];
        # Plain text on the card: drop quote markers and code ticks.
        s.summary = one_line(re.sub(r"(?m)^>\s?", "", first).replace("`", ""), 260);
        pkg = pkg_report(d.name);
        if pkg.present {
            # Package tests: say what was compared, and the score per setup (students and judges).
            s.summary = one_line(pkg.headline, 260) if pkg.headline else s.summary;
            s.final_note = " · ".join([f"{x.name} {int(x.mean * 100 + 0.5)}%" for x in pkg.setups]) + " of checks";
            s.spend = pkg.total_cost;
        }
        out.append(s);
    }
    return out;
}

def get_experiment_data(exp: str) -> ExpDetail {
    detail = ExpDetail(name=exp);
    if not safe_name(exp) or not exp_dir(exp).is_dir() {
        return detail;
    }
    finals: list[RunRow] = [];
    for b in batch_names(exp) {
        (batch, rows) = build_batch(exp, b);
        if is_final(b) {
            finals.extend(rows);
            detail.final_batches.append(b);
        }
        detail.batches.append(batch);
        detail.runs.extend(rows);
        detail.spend += batch.spend;
    }
    detail.spend = round(detail.spend, 2);
    detail.final_arms = stats(finals, False);
    detail.final_levels = stats(finals, True);
    detail.main_doc = main_doc(exp);
    detail.intro = intro_of(detail.main_doc.text);
    # The same text split for reading: the question (first paragraph), how it was run (the rest
    # of the head), and the Result section when the write-up has one.
    parts = re.split(r"(?m)^## ", detail.main_doc.text);
    head = "\n".join([l for l in parts[0].splitlines() if not l.startswith("# ")]).strip();
    paras = re.split(r"\n\s*\n", head);
    detail.question = paras[0].strip() if paras else "";
    detail.setup_md = "\n\n".join(paras[1:]).strip();
    # The section that states the outcome: Result, else a summary, else the final exam.
    for want in ["result", "one-page summary", "summary", "final exam"] {
        for sec in parts[1:] {
            if not detail.result_md and sec.lower().startswith(want) {
                cut = sec.find("\n");
                detail.result_md = sec[cut + 1:].strip() if cut >= 0 else "";
            }
        }
    }
    detail.pkg = pkg_report(exp);
    detail.title = pretty_title(exp);
    detail.date = exp[:10] if re.match(r"\d{4}-\d{2}-\d{2}", exp) else "";
    detail.done = len([r for r in detail.runs if r.status in ("pass", "fail") or r.status.startswith("checks ")]);
    detail.models = sorted(set([r.model for r in detail.runs if r.model]));
    detail.verdict = detail.pkg.headline if detail.pkg.present and detail.pkg.headline else auto_verdict(detail.final_arms);
    for f in ["OPERATOR.md", "REPORT.md", "notebook.md", "plan.md", "README.md", "heldout-writer-notes.md"] {
        p = exp_dir(exp) / f;
        if p.exists() and f != detail.main_doc.name {
            detail.docs.append(Doc(name=f, text=read_text(p)));
        }
    }
    return detail;
}

def one_line(s: str, n: int) -> str {
    s = " ".join(s.split());
    return s if len(s) <= n else s[:n - 3] + "...";
}

def text_of(content: any) -> str {
    if isinstance(content, str) {
        return content;
    }
    out: list[str] = [];
    if isinstance(content, list) {
        for c in content {
            if isinstance(c, dict) {
                out.append(str(c.get("text", "")));
            }
        }
    }
    return "\n".join(out);
}

"""A JSON field as a string ("" when missing)."""
def sv(d: dict[str, any], key: str) -> str {
    v = d.get(key);
    return "" if v is None else str(v);
}

"""One numbered step per tool call, like lab/timeline.py."""
def timeline(lines: list[str]) -> list[Step] {
    uses: list[dict[str, any]] = [];
    kinds: list[str] = [];
    results: dict[str, str] = {};
    for line in lines {
        ev: dict[str, any] = {};
        try {
            ev = json.loads(line);
        } except Exception {
            continue;
        }
        if not isinstance(ev, dict) {
            continue;
        }
        m: any = ev.get("message");
        msg: dict[str, any] = m if isinstance(m, dict) else {};
        raw: any = msg.get("content");
        content: list[dict[str, any]] = [];
        if isinstance(raw, list) {
            content = [c for c in raw if isinstance(c, dict)];
        }
        etype = sv(ev, "type");
        for c in content {
            ctype = sv(c, "type");
            if etype == "assistant" and ctype == "tool_use" {
                uses.append(c);
                kinds.append("use");
            } elif etype == "assistant" and ctype == "text" and sv(c, "text").strip() {
                uses.append(c);
                kinds.append("say");
            } elif etype == "user" and ctype == "tool_result" {
                results[sv(c, "tool_use_id")] = text_of(c.get("content"));
            }
        }
    }
    steps: list[Step] = [];
    n = 0;
    for i in range(len(uses)) {
        c = uses[i];
        if kinds[i] == "say" {
            steps.append(Step(n=0, kind="say", text=one_line(sv(c, "text"), 400)));
            continue;
        }
        n += 1;
        name = sv(c, "name");
        inp: dict[str, any] = c.get("input") or {};
        res = results.get(sv(c, "id"), "");
        s = Step(n=n, kind=name);
        path = sv(inp, "file_path").split("/work/")[-1];
        if name == "Bash" {
            cmd = sv(inp, "command");
            # Every student command starts with cd into its own work folder: noise.
            s.text = one_line(re.sub(r'^\s*cd\s+("[^"]*"|\S+)\s*&&\s*', "", cmd), 300);
            if re.search(r"(^|\s|;|&)jac\s", cmd) {
                errs: list[str] = [];
                for e in re.findall(ERR_LINE, res) {
                    e = str(e).strip();
                    if e not in errs {
                        errs.append(e);
                    }
                }
                if errs {
                    s.ok = False;
                    s.outcome = " | ".join([one_line(e, 200) for e in errs[:3]]);
                } elif re.search(r"\b[1-9]\d* failed|FAILED", res) {
                    s.ok = False;
                    s.outcome = "tests failed";
                } else {
                    s.outcome = "ok";
                }
            } else {
                s.outcome = one_line(res, 160);
            }
        } elif name == "Write" {
            body = sv(inp, "content");
            s.text = "write " + path + " (" + str(body.count(chr(10)) + 1) + " lines)";
        } elif name == "Edit" or name == "MultiEdit" {
            s.text = "edit " + path + ": " + one_line(sv(inp, "old_string"), 60) + " => " + one_line(sv(inp, "new_string"), 60);
        } elif name == "Read" {
            s.text = "read " + sv(inp, "file_path");
        } elif name == "Skill" {
            s.text = "load skill " + sv(inp, "skill");
        } else {
            s.text = one_line(json.dumps(inp), 200);
        }
        if re.search(DENIED, res) {
            s.denied = True;
        }
        steps.append(s);
    }
    return steps;
}

def get_run_data(exp: str, batch: str, name: str) -> RunDetail {
    detail = RunDetail(row=RunRow(exp=exp, batch=batch, name=name));
    if not (safe_name(exp) and safe_name(batch) and safe_name(name)) {
        return detail;
    }
    kept = exp_dir(exp) / "results" / batch / name;
    live = Path(RUNS) / exp / batch / name;
    lines: list[str] = [];
    files_root = kept / "final";
    if (kept / "result.json").exists() {
        try {
            detail.row = row_from_result(exp, batch, name, json.loads((kept / "result.json").read_text()));
        } except Exception {
            detail.row.status = "unreadable";
        }
        gz = kept / "transcript.jsonl.gz";
        if gz.exists() {
            with gzip.open(gz, "rt", errors="replace") as f {
                lines = f.read().splitlines();
            }
        }
    } elif (live / "transcript.jsonl").exists() {
        detail.row = row_from_name(exp, batch, name, "running");
        lines = read_text(live / "transcript.jsonl", 20000000).splitlines();
        files_root = live / "work";
    }
    detail.steps = timeline(lines);
    if detail.row.status == "running" {
        detail.row.turns = len([s for s in detail.steps if s.n > 0]);
    }
    if files_root.is_dir() {
        for p in sorted(files_root.rglob("*")) {
            rel = str(p.relative_to(files_root));
            if p.is_file() and not rel.startswith(".jac") and not rel.startswith(".claude") and "/.jac/" not in rel {
                detail.files.append(rel);
            }
        }
    }
    task_path = Path(LAB) / "areas";
    task = detail.row.task;
    for prompt in task_path.glob(f"*/*/{task}/prompt.md") {
        detail.prompt = read_text(prompt);
        break;
    }
    return detail;
}

def get_run_file_data(exp: str, batch: str, name: str, rel: str) -> str {
    if not (safe_name(exp) and safe_name(batch) and safe_name(name)) or ".." in rel {
        return "";
    }
    kept = exp_dir(exp) / "results" / batch / name / "final" / rel;
    f = kept if kept.exists() else Path(RUNS) / exp / batch / name / "work" / rel;
    try {
        head = f.read_bytes()[:4096];
        if b"\x00" in head or f.suffix in [".jab", ".png", ".jpg", ".gif", ".zip", ".gz", ".ico", ".woff", ".woff2"] {
            return f"Binary file ({int(f.stat().st_size / 1024)} KB), not shown.";
        }
    } except Exception {
        return "";
    }
    return read_text(f);
}

"""What an area covers: the first paragraph of its AREA.md, without the title or the forge's note."""
def area_about(d: Path) -> str {
    text = read_text(d / "AREA.md");
    for para in re.split(r"\n\s*\n", text) {
        p = para.strip();
        if p and not p.startswith("#") and not p.startswith("Written by the forge") {
            return one_line(p.replace("`", ""), 400);
        }
    }
    # No AREA.md: the newest skill's own description (its front matter).
    skills = sorted([str(p) for p in d.glob("skills/*/*/SKILL.md")]);
    if skills {
        m = re.search(r"(?m)^description:\s*(.+)$", read_text(Path(skills[-1]), 4000));
        if m {
            return one_line(m.group(1).replace("`", ""), 400);
        }
    }
    return "";
}

"""Runs per area per experiment, from every kept result.json: {area: {exp: runs}}."""
def area_runs -> dict[str, dict[str, int]] {
    out: dict[str, dict[str, int]] = {};
    for rj in (Path(LAB) / "experiments").glob("*/results/*/*/result.json") {
        exp = rj.parts[-5];
        try {
            area = str(json.loads(rj.read_text()).get("area") or "");
        } except Exception {
            continue;
        }
        if area {
            per = out.setdefault(area, {});
            per[exp] = per.get(exp, 0) + 1;
        }
    }
    return out;
}

"""The skill folder of this area that the package (new-all-v3) uses, e.g. "v3"."""
def package_version(area: str) -> str {
    for line in read_text(Path(LAB) / "arms" / "new-all-v3.arm").splitlines() {
        parts = line.strip().split("/");
        if len(parts) >= 4 and parts[0] == "areas" and parts[1] == area {
            return parts[3];
        }
    }
    return "";
}

def area_uses(area: str, per: dict[str, int]) -> list[AreaUse] {
    out: list[AreaUse] = [];
    for exp in sorted(per.keys(), reverse=True) {
        u = AreaUse(exp=exp, runs=per[exp], forge=(exp_dir(exp) / "forge").is_dir());
        pkg = pkg_report(exp);
        if pkg.present and pkg.task_area == area {
            u.note = " · ".join([f"{x.name} {int(x.mean * 100 + 0.5)}%" for x in pkg.setups]) + " of checks. " + one_line(pkg.headline, 160);
        } else {
            first = intro_of(main_doc(exp).text).split("\n\n")[0];
            t = re.sub(r"(?m)^>\s?", "", first).replace("`", "").replace("Forge run: ", "").replace("Question: ", "").strip();
            u.note = one_line(t[:1].upper() + t[1:], 200);
        }
        out.append(u);
    }
    return out;
}

def list_areas_data -> list[AreaSummary] {
    out: list[AreaSummary] = [];
    runs = area_runs();
    for d in sorted(Path(LAB, "areas").iterdir()) {
        if not d.is_dir() {
            continue;
        }
        a = AreaSummary(name=d.name, about=area_about(d), in_package=package_version(d.name), uses=len(runs.get(d.name, {})));
        for kind in ["explore", "tuning", "heldout"] {
            k = d / kind;
            count = len([t for t in k.iterdir() if t.is_dir() and not t.name.startswith("_")]) if k.is_dir() else 0;
            if kind == "explore" {
                a.explore = count;
            } elif kind == "tuning" {
                a.tuning = count;
            } else {
                a.heldout = count;
            }
        }
        sk = d / "skills";
        if sk.is_dir() {
            a.versions = sorted([v.name for v in sk.iterdir() if v.is_dir()]);
        }
        out.append(a);
    }
    return out;
}

def get_area_data(area: str) -> AreaDetail {
    detail = AreaDetail(name=area);
    d = Path(LAB) / "areas" / area;
    if not safe_name(area) or not d.is_dir() {
        return detail;
    }
    detail.about = area_about(d);
    detail.uses = area_uses(area, area_runs().get(area, {}));
    for f in ["AREA.md", "findings.md", "skills/HISTORY.md"] {
        if (d / f).exists() {
            detail.docs.append(Doc(name=f, text=read_text(d / f)));
        }
    }
    for kind in ["explore", "tuning", "heldout", "stress"] {
        k = d / kind;
        if not k.is_dir() {
            continue;
        }
        for t in sorted(k.iterdir()) {
            if not t.is_dir() or t.name.startswith("_") {
                continue;
            }
            grader = "";
            if (t / "grader").is_dir() {
                for g in sorted((t / "grader").glob("*")) {
                    grader += f"# {g.name}\n" + read_text(g) + "\n";
                }
            }
            kb = t / "judge" / "known-bad";
            detail.tasks.append(TaskInfo(kind=kind, name=t.name, prompt=read_text(t / "prompt.md"), grader=grader,
                                         checklist=read_text(t / "judge" / "checklist.md"),
                                         broken=sorted([b.name for b in kb.iterdir() if b.is_dir()]) if kb.is_dir() else []));
        }
    }
    sk = d / "skills";
    if sk.is_dir() {
        package = read_text(Path(LAB) / "arms" / "new-all-v3.arm");
        found: list[SkillVersion] = [];
        for v in sk.iterdir() {
            if not v.is_dir() {
                continue;
            }
            for md in sorted(v.glob("*/SKILL.md")) {
                text = read_text(md);
                rel = str(md.parent.relative_to(Path(LAB)));
                found.append(SkillVersion(name=f"{v.name}/{md.parent.name}", words=len(text.split()), text=text, live=rel in package));
            }
        }
        def order(x: SkillVersion) -> int {
            ver = x.name.split("/")[0];
            return -1 if ver == "new" else (int(ver[1:]) if ver[1:].isdigit() else 0);
        }
        found.sort(key=order, reverse=True);
        seen: dict[str, str] = {};
        for f in found {
            f.same_as = seen.get(f.text, "");
            seen.setdefault(f.text, f.name);
            detail.skills.append(f);
        }
    }
    return detail;
}
