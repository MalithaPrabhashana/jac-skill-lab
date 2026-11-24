import os;
import re;
import json;

type Res = dict[str, any];
type ResultEntry = tuple[Res, str];
type RunKey = tuple[str, str, int];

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

def lab_dir -> str {
    return os.environ.get("LAB_DIR", "labdata");
}

def valid_name(name: str) -> bool {
    if not name {
        return False;
    }
    for ch in name {
        if not (ch.isalnum() or ch in ".-_") {
            return False;
        }
    }
    return True;
}

def arm_sort_key(arm: str) -> tuple[int, str] {
    if arm == "none" {
        return (0, arm);
    } elif arm.startswith("today") {
        return (1, arm);
    } elif arm.startswith("new") {
        return (2, arm);
    } else {
        return (3, arm);
    }
}

def level_of(task: str) -> str {
    m = re.search(r"-L(\d+)-", task);
    if m is None {
        return "";
    }
    return f"L{m.group(1)}";
}

def parse_plan(path: str) -> tuple[str, list[RunKey]] {
    about_lines: list[str] = [];
    runs: list[RunKey] = [];
    if not os.path.isfile(path) {
        return ("", runs);
    }
    with open(path, "r", encoding="utf-8") as f {
        lines = f.readlines();
    }
    for raw in lines {
        line = raw.strip();
        if not line {
            continue;
        }
        if line.startswith("#") {
            about_lines.append(line[1:].strip());
            continue;
        }
        parts = line.split();
        if len(parts) != 3 {
            continue;
        }
        task = parts[0];
        arm = parts[1];
        n = int(parts[2]);
        for i in range(1, n + 1) {
            runs.append((task, arm, i));
        }
    }
    about = " ".join([a for a in about_lines if a]);
    return (about, runs);
}

def read_result(path: str) -> (Res | None) {
    if not os.path.isfile(path) {
        return None;
    }
    with open(path, "r", encoding="utf-8") as f {
        return json.load(f);
    }
}

def stop_info(exp_dir: str, batch: str) -> (str | None) {
    path = os.path.join(exp_dir, "logs", f"{batch}.stop");
    if not os.path.isfile(path) {
        return None;
    }
    with open(path, "r", encoding="utf-8") as f {
        return f.read().strip();
    }
}

def make_arm_stats(entries: list[ResultEntry], with_level: bool) -> list[ArmStat] {
    groups: dict[tuple[str, str], list[Res]] = {};
    for pair in entries {
        res = pair[0];
        lvl = pair[1] if with_level else "";
        key = (lvl, res["arm"]);
        if key not in groups {
            groups[key] = [];
        }
        groups[key].append(res);
    }
    stats: list[ArmStat] = [];
    for (key, items) in groups.items() {
        lvl = key[0];
        arm = key[1];
        n = len(items);
        passes = len([r for r in items if r["pass"]]);
        turns = round(sum([r["turns"] for r in items]) / n, 1);
        cost = round(sum([r["cost_usd"] for r in items]) / n, 2);
        stats.append(ArmStat(arm=arm, level=lvl, runs=n, passes=passes, turns=turns, cost=cost));
    }
    if with_level {
        stats.sort(key=lambda (s) { (s.level, arm_sort_key(s.arm)); });
    } else {
        stats.sort(key=lambda (s) { arm_sort_key(s.arm); });
    }
    return stats;
}

def batch_names(exp_dir: str) -> list[str] {
    names: set[str] = set();
    plans_dir = os.path.join(exp_dir, "plans");
    if os.path.isdir(plans_dir) {
        for fn in os.listdir(plans_dir) {
            if fn.endswith(".plan") {
                names.add(fn[: -len(".plan")]);
            }
        }
    }
    results_dir = os.path.join(exp_dir, "results");
    if os.path.isdir(results_dir) {
        for fn in os.listdir(results_dir) {
            if os.path.isdir(os.path.join(results_dir, fn)) {
                names.add(fn);
            }
        }
    }
    return sorted(names);
}

def build_batch(
    exp_dir: str, name: str
) -> tuple[Batch, list[RunRow], list[ResultEntry], bool, int, int] {
    (about, planned_runs) = parse_plan(os.path.join(exp_dir, "plans", f"{name}.plan"));
    planned_set: set[RunKey] = set();
    for (task, arm, run) in planned_runs {
        planned_set.add((task, arm, run));
    }
    results_dir = os.path.join(exp_dir, "results", name);
    results_by_key: dict[RunKey, Res] = {};
    if os.path.isdir(results_dir) {
        for run_name in os.listdir(results_dir) {
            res = read_result(os.path.join(results_dir, run_name, "result.json"));
            if res is not None {
                key: RunKey = (res["task"], res["arm"], res["run"]);
                results_by_key[key] = res;
            }
        }
    }
    extra_keys: list[RunKey] = [k for k in results_by_key.keys() if k not in planned_set];
    stop_text = stop_info(exp_dir, name);
    is_cut = stop_text is not None and stop_text != "stop requested from the dashboard";
    is_paused = stop_text == "stop requested from the dashboard";

    all_planned: list[RunKey] = list(planned_runs) + extra_keys;
    done_count = 0;
    rows: list[RunRow] = [];
    result_entries: list[ResultEntry] = [];
    for (task, arm, run) in all_planned {
        key: RunKey = (task, arm, run);
        res = results_by_key.get(key, None);
        run_name = f"{task}__{arm}__r{run}";
        run_status = "";
        turns = 0;
        cost = 0.0;
        if res is not None {
            done_count += 1;
            run_status = "pass" if res["pass"] else "fail";
            turns = res["turns"];
            cost = res["cost_usd"];
            result_entries.append((res, level_of(task)));
        } else {
            run_status = "cut" if is_cut else "queued";
        }
        rows.append(RunRow(
            batch=name, name=run_name, task=task, arm=arm, run=run,
            status=run_status, turns=turns, cost=cost
        ));
    }
    planned_count = len(all_planned);
    spend = round(sum([pair[0]["cost_usd"] for pair in result_entries]), 2);
    batch_status = "";
    if planned_count > 0 and done_count == planned_count {
        batch_status = "done";
    } elif is_cut {
        batch_status = "cut";
    } elif is_paused {
        batch_status = "paused";
    } elif done_count > 0 {
        batch_status = "partial";
    } else {
        batch_status = "not started";
    }
    reason = "";
    if stop_text is not None and stop_text != "stop requested from the dashboard" {
        reason = stop_text;
    }
    arms = make_arm_stats(result_entries, False);
    batch = Batch(
        name=name, about=about, status=batch_status, reason=reason,
        planned=planned_count, done=done_count, spend=spend, arms=arms
    );
    return (batch, rows, result_entries, is_cut, done_count, planned_count);
}

def find_writeup(exp_dir: str) -> (str | None) {
    for fn in ["REPORT.md", "README.md"] {
        path = os.path.join(exp_dir, fn);
        if os.path.isfile(path) {
            with open(path, "r", encoding="utf-8") as f {
                return f.read();
            }
        }
    }
    return None;
}

def build_intro(writeup: str) -> str {
    lines = writeup.split("\n");
    intro_lines: list[str] = [];
    i = 0;
    while i < len(lines) {
        line = lines[i];
        if line.startswith("## ") {
            break;
        }
        if line.startswith("# ") {
            i += 1;
            continue;
        }
        intro_lines.append(line);
        i += 1;
    }
    intro = "\n".join(intro_lines).strip();
    result_section: list[str] = [];
    while i < len(lines) {
        line = lines[i];
        if line.startswith("## ") and line[3:].strip().startswith("Result") {
            result_section.append(line);
            i += 1;
            while i < len(lines) and not lines[i].startswith("## ") {
                result_section.append(lines[i]);
                i += 1;
            }
            break;
        }
        i += 1;
    }
    if result_section {
        section_text = "\n".join(result_section).strip();
        intro = intro + "\n\n" + section_text;
    }
    return intro;
}

def:pub list_experiments -> list[ExpSummary] {
    base = lab_dir();
    exp_root = os.path.join(base, "experiments");
    summaries: list[ExpSummary] = [];
    if not os.path.isdir(exp_root) {
        return summaries;
    }
    names = [
        n for n in os.listdir(exp_root)
        if not n.startswith("_") and os.path.isdir(os.path.join(exp_root, n))
    ];
    names.sort(reverse=True);
    for name in names {
        exp_dir = os.path.join(exp_root, name);
        total_planned = 0;
        total_done = 0;
        total_spend = 0.0;
        final_entries: list[ResultEntry] = [];
        for bname in batch_names(exp_dir) {
            (batch, rows, result_entries, is_cut, done_count, planned_count) = build_batch(exp_dir, bname);
            if is_cut {
                total_planned += done_count;
            } else {
                total_planned += planned_count;
            }
            total_done += done_count;
            for pair in result_entries {
                total_spend += pair[0]["cost_usd"];
            }
            if bname.startswith("final") {
                final_entries.extend(result_entries);
            }
        }
        writeup = find_writeup(exp_dir);
        summary_text = "";
        if writeup is not None {
            intro = build_intro(writeup);
            paragraphs = [p for p in intro.split("\n\n") if p.strip()];
            first = paragraphs[0] if paragraphs else "";
            summary_text = re.sub(r"\s+", " ", first).strip();
        }
        final_arms = make_arm_stats(final_entries, False);
        summaries.append(ExpSummary(
            name=name, summary=summary_text, planned=total_planned, done=total_done,
            spend=round(total_spend, 2), final_arms=final_arms
        ));
    }
    return summaries;
}

def:pub get_experiment(name: str) -> (ExpDetail | None) {
    if not valid_name(name) {
        return None;
    }
    base = lab_dir();
    exp_dir = os.path.join(base, "experiments", name);
    if not os.path.isdir(exp_dir) or name.startswith("_") {
        return None;
    }
    total_spend = 0.0;
    batches: list[Batch] = [];
    all_rows: list[RunRow] = [];
    final_entries: list[ResultEntry] = [];
    level_entries: list[ResultEntry] = [];
    for bname in batch_names(exp_dir) {
        (batch, rows, result_entries, is_cut, done_count, planned_count) = build_batch(exp_dir, bname);
        batches.append(batch);
        all_rows.extend(rows);
        for pair in result_entries {
            total_spend += pair[0]["cost_usd"];
        }
        if bname.startswith("final") {
            final_entries.extend(result_entries);
            for pair in result_entries {
                if pair[1] {
                    level_entries.append(pair);
                }
            }
        }
    }
    all_rows.sort(key=lambda (r) { (r.batch, r.name); });
    writeup = find_writeup(exp_dir);
    intro_text = build_intro(writeup) if writeup is not None else "";
    final_arms = make_arm_stats(final_entries, False);
    final_levels = make_arm_stats(level_entries, True);
    return ExpDetail(
        name=name, intro=intro_text, writeup=writeup if writeup is not None else "",
        spend=round(total_spend, 2), batches=batches, runs=all_rows,
        final_arms=final_arms, final_levels=final_levels
    );
}

def:pub list_areas -> list[str] {
    base = lab_dir();
    areas_root = os.path.join(base, "areas");
    if not os.path.isdir(areas_root) {
        return [];
    }
    return sorted([
        n for n in os.listdir(areas_root)
        if os.path.isdir(os.path.join(areas_root, n))
    ]);
}

def:pub list_skills(area: str) -> list[SkillInfo] {
    base = lab_dir();
    skills_root = os.path.join(base, "areas", area, "skills");
    if not os.path.isdir(skills_root) {
        return [];
    }
    entries: list[tuple[str, str, str]] = [];
    for version in sorted(os.listdir(skills_root)) {
        version_dir = os.path.join(skills_root, version);
        if not os.path.isdir(version_dir) {
            continue;
        }
        for skill_name in sorted(os.listdir(version_dir)) {
            skill_path = os.path.join(version_dir, skill_name, "SKILL.md");
            if os.path.isfile(skill_path) {
                entries.append((version, skill_name, skill_path));
            }
        }
    }
    seen_texts: list[tuple[str, str]] = [];
    result: list[SkillInfo] = [];
    for (version, skill_name, skill_path) in entries {
        with open(skill_path, "r", encoding="utf-8") as f {
            text = f.read();
        }
        words = len(text.split());
        same_as = "";
        for (prev_text, prev_label) in seen_texts {
            if prev_text == text {
                same_as = prev_label;
                break;
            }
        }
        label = f"{version}/{skill_name}";
        seen_texts.append((text, label));
        result.append(SkillInfo(version=version, name=skill_name, words=words, text=text, same_as=same_as));
    }
    return result;
}

def:pub stop_batch(exp: str, batch: str) -> bool {
    base = lab_dir();
    exp_dir = os.path.join(base, "experiments", exp);
    plan_path = os.path.join(exp_dir, "plans", f"{batch}.plan");
    results_dir = os.path.join(exp_dir, "results", batch);
    if not os.path.isfile(plan_path) and not os.path.isdir(results_dir) {
        return False;
    }
    logs_dir = os.path.join(exp_dir, "logs");
    os.makedirs(logs_dir, exist_ok=True);
    with open(os.path.join(logs_dir, f"{batch}.stop"), "w", encoding="utf-8") as f {
        f.write("stop requested from the dashboard");
    }
    return True;
}

def:pub resume_batch(exp: str, batch: str) -> bool {
    base = lab_dir();
    exp_dir = os.path.join(base, "experiments", exp);
    stop_path = os.path.join(exp_dir, "logs", f"{batch}.stop");
    text = stop_info(exp_dir, batch);
    if text != "stop requested from the dashboard" {
        return False;
    }
    os.remove(stop_path);
    return True;
}
