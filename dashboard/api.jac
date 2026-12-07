"""The dashboard's API: read-only views of the lab, plus one control (stop a batch).

Readers take a `tick` the client bumps when it polls: the client runtime caches reader responses
for 60 s, keyed by arguments, so a new tick forces fresh data.
"""

import from models { ExpSummary, ExpDetail, RunDetail, AreaSummary, AreaDetail, ForgeView, ForgeDecision, SkillsView }
import from forge_store { now_log_data, list_forge_names, get_forge_data, forge_control_data, all_decisions_data, decide_data, skills_data }
import from store {
    list_experiments_data, get_experiment_data, get_run_data, get_run_file_data,
    list_areas_data, get_area_data, exp_dir, safe_name, read_text
}
import from pathlib { Path }

"""Hand-run experiments only: forge runs have their own page (Live run), with judges and agents counted."""
def:pub list_experiments(tick: int = 0) -> list[ExpSummary] {
    forge = list_forge_names();
    rows = [e for e in list_experiments_data() if e.name not in forge];
    for name in forge {
        f = get_forge_data(name);
        n = sum([len(l.runs) for l in f.lanes]) + sum([len(x.runs) for x in f.fix_rows if x.area != "Hidden exam"]);
        d = n if f.status == "done" else sum([len([r for r in l.runs if r.status == "done"]) for l in f.lanes]) + sum([len([r for r in x.runs if r.status == "done"]) for x in f.fix_rows if x.area != "Hidden exam"]);
        rows.insert(0, ExpSummary(name=name, summary="Forge run: where do today's skills fall short, and can a new skill fix the weakest area?",
                                  planned=n, done=d, live=1 if f.status == "running" else 0, spend=f.spent, updated=name[:10],
                                  final_note=" vs ".join([f"{int(x.mean * 100 + 0.5)}%" for x in f.fix_rows if x.area.startswith("Final exam") and x.scored]) + " of checks (today vs new)" if len([x for x in f.fix_rows if x.area.startswith("Final exam") and x.scored]) == 2 else ""));
    }
    return rows;
}

"""experiments/NOW.md: what is running, tonight's plan and where the work stands, kept up to date
by hand and by lab/live_status.py. Shown at the top of the Overview."""
def:pub get_now(tick: int = 0) -> str {
    text = read_text(exp_dir("x").parent / "NOW.md");
    return "\n".join([l for l in text.splitlines() if l.strip() not in ["<!-- live -->", "<!-- /live -->"]]);
}

"""The newest forge run's state (running | paused | done | stopped | none), for the sidebar badge."""
def:pub forge_status(tick: int = 0) -> str {
    f = get_forge_data("");
    return f.status + "|" + f.exp;
}

def:pub get_experiment(exp: str, tick: int = 0) -> ExpDetail {
    return get_experiment_data(exp);
}

def:pub get_run(exp: str, batch: str, name: str, tick: int = 0) -> RunDetail {
    return get_run_data(exp, batch, name);
}

def:pub get_run_file(exp: str, batch: str, name: str, path: str) -> str {
    return get_run_file_data(exp, batch, name, path);
}

def:pub list_areas(tick: int = 0) -> list[AreaSummary] {
    return list_areas_data();
}

"""An area, with each forge run's result for it filled in from the forge's own state."""
def:pub get_area(area: str, tick: int = 0) -> AreaDetail {
    d = get_area_data(area);
    short = area.replace("forge-", "");
    for u in d.uses {
        if not u.forge {
            continue;
        }
        f = get_forge_data(u.exp);
        lane = [l for l in f.lanes if l.area == short and l.scored];
        finals = [x for x in f.fix_rows if x.area.startswith("Final exam") and x.scored];
        probe = ("Today's skills passed " + str(int(lane[0].mean * 100 + 0.5)) + "% of checks on the practice test. ") if len(lane) > 0 else "";
        if f.pick == short {
            u.note = probe + "Picked as the biggest gap" + ((". Final exam: " + " vs ".join([str(int(x.mean * 100 + 0.5)) + "%" for x in finals]) + " (today's skills vs the new skill), 3 apps each.") if len(finals) == 2 else ".");
        } else {
            u.note = probe + "Not picked.";
        }
    }
    return d;
}

"""Ask a batch to stop: lab/run_one.sh starts no new run while logs/<batch>.stop exists.
Runs already going finish normally. Delete the file (or call resume_batch) to allow runs again."""
def:pub stop_batch(exp: str, batch: str) -> str {
    if not (safe_name(exp) and safe_name(batch)) or not exp_dir(exp).is_dir() {
        return "unknown experiment or batch";
    }
    logs = exp_dir(exp) / "logs";
    logs.mkdir(parents=True, exist_ok=True);
    (logs / f"{batch}.stop").write_text("stop requested from the dashboard\n");
    return f"{exp}/{batch}: no new runs will start; running ones finish";
}

def:pub resume_batch(exp: str, batch: str) -> str {
    if not (safe_name(exp) and safe_name(batch)) {
        return "unknown experiment or batch";
    }
    f = exp_dir(exp) / "logs" / f"{batch}.stop";
    if f.exists() {
        f.unlink();
    }
    return f"{exp}/{batch}: stop file removed (restart the batch to run what is left)";
}

"""A forge run (lab/forge.py): stages, area lanes, tuning, decisions and the event feed. exp "" = newest."""
def:pub get_forge(exp: str = "", tick: int = 0) -> ForgeView {
    return get_forge_data(exp);
}

"""pause | stop | resume: writes or clears experiments/<exp>/forge/PAUSE and STOP."""
def:pub forge_control(exp: str, action: str) -> str {
    return forge_control_data(exp, action);
}

def:pub list_decisions(tick: int = 0) -> list[ForgeDecision] {
    return all_decisions_data();
}

def:pub decide(exp: str, did: str, status: str, note: str = "") -> str {
    return decide_data(exp, did, status, note);
}

def:pub get_skills(tick: int = 0) -> SkillsView {
    return skills_data();
}

"""Recent steps of one running agent, oldest first (see now_log_data for ref)."""
def:pub get_now_log(exp: str, ref: str, tick: int = 0) -> list[str] {
    return now_log_data(exp, ref);
}
