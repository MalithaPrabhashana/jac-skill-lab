"""Live run: one forge run at two zoom levels, in one card style.

  Level 1: the eight steps of the run as connected cards, each with its status and one number.
  Level 2: the selected step. Steps that run agents on apps show a pipeline
           (writer -> students -> judges -> result); the others show what they produced.

A student or judge card opens a drawer with what the student did and which checks failed.
"""

import from models { ForgeView, ForgeLane, ForgeRun, ForgeEvent, RunDetail, Step }
import from "react" { useEffect }
import from api { get_forge, forge_control, get_run, get_now_log }
import from .parts { Markdown, money, dur, startsNum, STEP_NAMES, STEP_TEXT, TEST_WORDS }

"""Checks passed as a percentage, from a score like "5/9"."""
def:pub pctOf(score: str) -> int {
    parts = score.split("/");
    if len(parts) != 2 or not parts[1] or int(parts[1]) == 0 {
        return 0;
    }
    return int(int(parts[0]) * 100 / int(parts[1]));
}

"""Student and judge of one app as card states: done, run, fail or queue."""
def:pub studentState(r: ForgeRun) -> str {
    if r.status == "queued" { return "queue"; }
    if r.status == "running" and r.phase != "judging" { return "run"; }
    if r.status == "failed" { return "fail"; }
    return "done";
}

def:pub judgeState(r: ForgeRun) -> str {
    if r.status == "running" and r.phase == "judging" { return "run"; }
    if r.status == "done" or r.status == "failed" {
        return "fail" if (len(r.checks) > 0 and r.checks[0].startswith("0|")) else "done";
    }
    return "queue";
}

"""Icons say how things went, not only that they finished: a student that finished is a gray tick;
a judge's verdict is green (every check passed), amber (some) or red (the app did not start)."""
def:pub studentIcon(r: ForgeRun) -> str {
    st = studentState(r);
    if st == "done" and judgeState(r) == "fail" { return "fail"; }
    return "fin" if st == "done" else st;
}

def:pub judgeIcon(r: ForgeRun) -> str {
    st = judgeState(r);
    if st != "done" { return st; }
    return "done" if pctOf(r.score) == 100 else ("fail" if pctOf(r.score) < 50 else "part");
}

"""A result: green when every app works, red when nothing works or it is worse than before, amber otherwise."""
def:pub resultIcon(row: ForgeLane, before: float) -> str {
    if not row.scored { return "queue"; }
    if row.full == len(row.runs) and len(row.runs) > 0 { return "done"; }
    if row.mean < 0.1 or (before >= 0 and row.mean < before) { return "fail"; }
    return "part";
}

def:pub appWords(r: ForgeRun) -> str {
    if judgeState(r) == "fail" { return "the app did not start, so no check could run"; }
    if judgeState(r) == "done" { return "passed " + r.score.replace("/", " of ") + " checks"; }
    if judgeState(r) == "run" { return "a judge is using it"; }
    if studentState(r) == "run" { return "a student is building it"; }
    return "not started";
}

def:pub costOf(text: str) -> float {
    t = text.replace("$", "");
    return float(t) if t else 0.0;
}

"""The round status icon on a card: done, run, fail or queue."""
def:pub CardIcon(state: str) -> JsxElement {
    <span className={"cicon ci-" + state}>
        {(<svg aria-hidden="true" width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="#0F1114" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round"><path d="M5 12l5 5 9-10"></path></svg>) if state == "done" else None}
        {(<svg aria-hidden="true" width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="#0F1114" strokeWidth="4" strokeLinecap="round"><path d="M6 6l12 12M18 6L6 18"></path></svg>) if state == "fail" else None}
        {(<span className="cicon-dot"></span>) if state == "run" else None}
        {(<svg aria-hidden="true" width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="#0F1114" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round"><path d="M5 12l5 5 9-10"></path></svg>) if state == "fin" else None}
        {(<span className="cicon-bar"></span>) if state == "part" else None}
    </span>
}

"""One static card: icon, name, a line under it, a value on the right."""
def:pub Card(state: str, name: str, sub: str, val: str, extra: str = "") -> JsxElement {
    <div className={"pcard " + extra}>
        <CardIcon state={state}/>
        <span className="pcard-main"><span className="pcard-name">{name}</span><span className="pcard-sub">{sub}</span></span>
        <span className="pcard-val">{val}</span>
    </div>
}

"""Writer -> students -> judges -> result, one row per app."""
def:pub Pipeline(first: str, wName: str, wSub: str, wVal: str, wState: str, row: ForgeLane, group: str, sel: str, filt: str, onPick: any, resSub: str, gap: bool, before: float = -1.0, onWriter: any = None) -> JsxElement {
    nR = len(row.runs);
    midR = (nR - 1) // 2 if nR > 0 else 0;
    <div className="pipebox">
        <div className="pipe" style={{"gridTemplateRows": "26px repeat(" + str(max(nR, 1)) + ", 62px)"}}>
            <div className="pipe-h" style={{"gridColumn": "1"}}><span>{first}</span></div>
            <div className="pipe-h" style={{"gridColumn": "3"}} title="Students finished, of all"><span>Students</span><span className="mono">{str(len([r for r in row.runs if studentState(r) == "done"])) + "/" + str(nR)}</span></div>
            <div className="pipe-h" style={{"gridColumn": "5"}} title="Judges finished, of all"><span>Judges</span><span className="mono">{str(len([r for r in row.runs if judgeState(r) in ["done", "fail"]])) + "/" + str(nR)}</span></div>
            <div className="pipe-h" style={{"gridColumn": "7"}}><span>Result</span></div>

            <button className={"pcard pbtn" + (" sel" if sel == group + "|writer" else "")} style={{"gridColumn": "1", "gridRow": str(midR + 2)}} onClick={lambda { if onWriter { onWriter(); } }}>
                <CardIcon state={wState}/>
                <span className="pcard-main"><span className="pcard-name">{wName}</span><span className="pcard-sub">{wSub}</span></span>
                <span className="pcard-val">{wVal}</span>
            </button>

            {[<div key={"a" + str(i)} className="fconn" style={{"gridColumn": "2", "gridRow": str(i + 2)}}>
                <span className="fv" style={{"top": "50%" if i == 0 else "0", "bottom": "50%" if i == nR - 1 else "0"}}></span>
                <span className={"fh" + (" live" if studentState(r) == "run" else "")} style={{"left": "50%", "right": "0"}}></span>
                {(<span className="fh" style={{"left": "0", "right": "50%"}}></span>) if i == midR else None}
              </div> for (i, r) in enumerate(row.runs)]}

            {[<button key={"s" + r.id} className={"pcard pbtn" + (" sel" if sel == group + "|" + str(i) + "|student" else "") + (" live" if studentState(r) == "run" else "") + ("" if filt == "all" or filt == studentState(r) else " dim")}
                      style={{"gridColumn": "3", "gridRow": str(i + 2)}} onClick={lambda { onPick(group, i, "student"); }}>
                <CardIcon state={studentIcon(r)}/>
                <span className="pcard-main"><span className="pcard-name">{"Student " + str(i + 1)}</span>
                    <span className="pcard-sub">{money(r.cost) if r.cost else {"run": "building the app", "queue": "waiting", "fail": "failed"}.get(studentState(r), "built")}</span></span>
                <span className="pcard-val">{(str(r.turns) + " turns") if r.turns else ""}</span>
              </button> for (i, r) in enumerate(row.runs)]}

            {[<div key={"b" + str(i)} className="fconn" style={{"gridColumn": "4", "gridRow": str(i + 2)}}>
                <span className={"fh" + (" live" if judgeState(r) == "run" else "") + (" dash" if judgeState(r) == "queue" else "")} style={{"left": "0", "right": "0"}}></span>
              </div> for (i, r) in enumerate(row.runs)]}

            {[<button key={"j" + r.id} className={"pcard pbtn" + (" sel" if sel == group + "|" + str(i) + "|judge" else "") + (" live" if judgeState(r) == "run" else "") + ("" if filt == "all" or filt == judgeState(r) else " dim")}
                      style={{"gridColumn": "5", "gridRow": str(i + 2)}} onClick={lambda { onPick(group, i, "judge"); }}>
                <CardIcon state={judgeIcon(r)}/>
                <span className="pcard-main"><span className="pcard-name">{"Judge " + str(i + 1)}</span>
                    <span className="pcard-sub">{money(r.judge_cost) if r.judge_cost else {"run": "using the app", "queue": "after Student " + str(i + 1), "fail": "app did not start"}.get(judgeState(r), "")}</span></span>
                <span className={"pcard-val v-" + judgeIcon(r)}>{(r.score + " checks") if r.score and judgeState(r) == "done" else ("queued" if judgeState(r) == "queue" else ("no app" if judgeState(r) == "fail" else ""))}</span>
              </button> for (i, r) in enumerate(row.runs)]}

            {[<div key={"c" + str(i)} className="fconn" style={{"gridColumn": "6", "gridRow": str(i + 2)}}>
                <span className="fv" style={{"top": "50%" if i == 0 else "0", "bottom": "50%" if i == nR - 1 else "0"}}></span>
                <span className={"fh" + (" dash" if judgeState(r) == "queue" else "")} style={{"left": "0", "right": "50%"}}></span>
                {(<span className="fh" style={{"left": "50%", "right": "0"}}></span>) if i == midR else None}
              </div> for (i, r) in enumerate(row.runs)]}

            <div style={{"gridColumn": "7", "gridRow": str(midR + 2)}}>
                <Card state={resultIcon(row, before)} name={(str(int(row.mean * 100 + 0.5)) + "% of checks") if row.scored else "Result"}
                      sub={((str(row.full) + " of " + str(nR) + " apps work") + resSub) if row.scored else "waiting"} val={"gap" if gap else ""} extra={"gapcard" if gap else ""}/>
            </div>
        </div>
    </div>
}

"""The apps of one pipeline as a table, one line each."""
def:pub AppsTable(group: str, runs: list[ForgeRun], sel: str, onPick: any, filt: str = "all", row: ForgeLane = ForgeLane()) -> JsxElement {
    shown = [i for (i, r) in enumerate(runs) if filt == "all" or studentState(r) == filt or judgeState(r) == filt];
    <div className="tablebox" style={{"marginTop": "12px"}}>
        <table>
            <thead><tr><th>App</th><th>Student</th><th>Judge</th><th className="hide-narrow">Cost (student + judge)</th></tr></thead>
            <tbody>
                {(<tr><td colSpan={4} className="muted">Nothing matches this filter.</td></tr>) if len(shown) == 0 else None}
                {[<tr key={r.id} className={"rowsel" if sel.startswith(group + "|" + str(i) + "|") else ""}>
                    <td className="mono">{i + 1}</td>
                    <td><button className="linkbtn" onClick={lambda { onPick(group, i, "student"); }}>{"Student " + str(i + 1) + ": " + ((str(r.turns) + " turns") if r.turns else {"run": "building", "queue": "waiting", "fail": "failed"}.get(studentState(r), "built"))}</button></td>
                    <td><button className="linkbtn" onClick={lambda { onPick(group, i, "judge"); }}>{"Judge " + str(i + 1) + ": " + appWords(r)}</button></td>
                    <td className="mono hide-narrow">{money(r.cost + r.judge_cost) if r.cost else "-"}</td>
                  </tr> for (i, r) in enumerate(runs) if i in shown]}
                {(<tr className="totalrow"><td colSpan={3} className="wrap">{"Result: " + str(int(row.mean * 100 + 0.5)) + "% of checks, " + str(row.full) + " of " + str(len(runs)) + " apps fully working"}</td><td className="mono hide-narrow">{money(sum([r.cost + r.judge_cost for r in runs]))}</td></tr>) if row.scored else None}
            </tbody>
        </table>
    </div>
}

def:pub ForgePage(exp: str, tick: int, onRun: any, onPick: any, initStep: str = "", initOpen: str = "", initArea: str = "") -> JsxElement {
    has v: ForgeView = ForgeView(),
        loaded: bool = False,
        msg: str = "",
        selStep: str = "",
        selArea: str = "",
        selView: str = "",
        sel: str = "",
        filt: str = "all",
        mode: str = "",
        detail: RunDetail = RunDetail(),
        detailFor: str = "",
        showHistory: bool = False,
        openGroups: list[str] = [],
        logRef: str = "",
        logTitle: str = "",
        logSteps: list[str] = [],
        judgeSteps: list[str] = [],
        notesOpen: bool = False;

    can with [initArea] entry {
        if initArea {
            selArea = initArea;
        }
    }

    can with [initStep, initOpen] entry {
        selStep = initStep;
        selView = "";
        sel = initOpen if initOpen != "notes" else "";
        notesOpen = initOpen == "notes";
        if notesOpen {
            setTimeout(lambda { el: any = document.querySelector(".technotes"); if el { el.scrollIntoView({"block": "start"}); } }, 600);
        }
    }

    def goStep(name: str) {
        selStep = name;
        selView = "";
        sel = "";
        window.location.hash = "#/forge/" + ((exp + "/") if exp else "") + "step-" + name;
    }

    useEffect(lambda {
        onKey = lambda (e: KeyboardEvent) { if e.key == "Escape" { logRef = ""; sel = ""; } };
        onPop = lambda { if "/open-" not in window.location.hash { sel = ""; } };
        window.addEventListener("keydown", onKey);
        window.addEventListener("popstate", onPop);
        return lambda { window.removeEventListener("keydown", onKey); window.removeEventListener("popstate", onPop); };
    }, []);

    async can with [tick, exp] entry {
        v = await get_forge(exp, tick);
        loaded = True;
        if logRef {
            logSteps = await get_now_log(v.exp, logRef, tick);
        }
        sp = sel.split("|");
        if len(sp) == 3 and sp[2] in ["student", "judge"] and detailFor != sel and startsNum(sp[1]) {
            pickApp(sp[0], int(sp[1]), sp[2]);
        }
    }

    async def openLog(ref: str, title: str) {
        logRef = ref;
        logTitle = title;
        logSteps = await get_now_log(v.exp, ref, int(Date.now()));
    }

    async def control(action: str) {
        msg = await forge_control(v.exp, action);
        v = await get_forge(v.exp, int(Date.now()));
    }

    rowsByKey: dict[str, ForgeLane] = {};
    for l in v.lanes {
        rowsByKey[l.area] = l;
    }
    for x in v.fix_rows {
        rowsByKey[x.area] = x;
    }

    async def pickApp(group: str, i: int, kind: str) {
        key = group + "|" + str(i) + "|" + kind;
        sel = key;
        row = rowsByKey.get(group);
        if row is not None and i < len(row.runs) and row.runs[i].batch {
            if kind == "judge" {
                judgeSteps = await get_now_log(v.exp, "run:" + row.runs[i].batch + ":" + str(i + 1) + ":judge", int(Date.now()));
            } else {
                detail = await get_run(v.exp, row.runs[i].batch, row.runs[i].name, int(Date.now()));
            }
            detailFor = key;
        }
    }

    def pickTest(area: str) {
        sel = area + "|test|writer";
    }

    viewMode = mode if mode else ("table" if window.innerWidth < 1000 else "graph");
    names = [s.name for s in v.stages];
    statusOf = {s.name: s.status for s in v.stages};
    step = selStep if selStep in names else (v.stage if v.stage in names else (names[0] if len(names) > 0 else ""));
    stepNo = (names.index(v.stage) + 1) if v.stage in names else len(names);

    useEffect(lambda {
        if step {
            kind = sel.split("|")[2] if len(sel.split("|")) == 3 else "";
            want = "#/forge/" + ((exp + "/") if exp else "") + "step-" + step + (("/area-" + encodeURIComponent(selArea)) if step == "probe" and selArea else "") + (("/open-" + encodeURIComponent(sel.replace("|", "~"))) if kind in ["gate", "writer", "tuner", "exam", "student", "judge"] else "");
            if window.location.hash != want {
                if "/open-" in want and "/open-" not in window.location.hash {
                    window.history.pushState(None, "", want);
                } else {
                    window.history.replaceState(None, "", want);
                }
            }
        }
    }, [sel, step, selArea]);

    picked = [l for l in v.lanes if l.area == v.pick];
    base: ForgeLane = picked[0] if len(picked) > 0 else ForgeLane();
    skillRows = [x for x in v.fix_rows if x.area.startswith("Skill")];
    examRows = [x for x in v.fix_rows if x.area == "Hidden exam"];
    finalRows = [x for x in v.fix_rows if x.area.startswith("Final exam")];
    bestRows = [x for x in skillRows if x.area.replace("Skill ", "") in [b.version for b in v.versions if b.best]];
    ready = len([l for l in v.lanes if l.test_status == "passed"]);
    tried = len([l for l in v.lanes if l.scored]);
    means = [int(l.mean * 100 + 0.5) for l in v.lanes if l.scored];
    examWords = (examRows[0].test_note if examRows[0].test_note else "ready") if len(examRows) > 0 else "";
    scoredSkills = [x for x in skillRows if x.scored];
    finalScored = [x for x in finalRows if x.scored];

    # One number per step, for its card.
    keyNo = {
        "discover": (str(v.areas_total) + " found") if v.areas_total else "",
        "tests": (str(ready) + " of " + str(len(v.lanes)) + " ready") if len(v.lanes) > 0 else "",
        "probe": ((str(min(means)) + "-" + str(max(means)) + "%") if tried == len(v.lanes) and len(means) > 0 else (str(tried) + " of " + str(len(v.lanes)) + " tried")) if len(v.lanes) > 0 and statusOf.get("probe", "") != "waiting" else "",
        "pick": v.pick,
        "exam": examWords.replace("hidden exam, ", "").replace("test writer is ", "").replace("a judge is ", ""),
        "tune": ((bestRows[0].area.replace("Skill ", "") + ": " + str(int(bestRows[0].mean * 100 + 0.5)) + "% practice") if len(bestRows) > 0 and bestRows[0].scored else (str(len(skillRows)) + " version" + ("" if len(skillRows) == 1 else "s"))) if len(skillRows) > 0 else "",
        "final": ({"accept": "accept", "reject": "reject", "inconclusive": "inconclusive", "not opened": "not opened"}.get(v.verdict, v.verdict) + ((", " + str(v.final_runs) + " runs each") if v.final_runs else "")) if v.verdict else (("no gain: " + str(int(finalRows[1].mean * 100 + 0.5)) + "%") if abs(finalRows[1].mean - finalRows[0].mean) <= 0.005 else (str(int(finalRows[0].mean * 100 + 0.5)) + "% vs " + str(int(finalRows[1].mean * 100 + 0.5)) + "%")) if len(finalRows) == 2 and finalRows[0].scored and finalRows[1].scored else ("running" if statusOf.get("final", "") == "running" else ""),
        "report": "decision waiting" if statusOf.get("report", "") == "done" else ""
    };

    # Step 3: which area; steps 6 and 7: which batch.
    busy = [l.area for l in v.lanes if any([r.status == "running" for r in l.runs])];
    curArea = selArea if selArea in [l.area for l in v.lanes] else (busy[0] if len(busy) > 0 else (v.pick if v.pick else (v.lanes[0].area if len(v.lanes) > 0 else "")));
    laneNow = [l for l in v.lanes if l.area == curArea];
    lane0: ForgeLane = laneNow[0] if len(laneNow) > 0 else ForgeLane();
    tuneKeys = [x.area for x in skillRows if x.test_status != "writing"];
    curTune = selView if selView in tuneKeys else (tuneKeys[-1] if len(tuneKeys) > 0 else "");
    tuneRow: ForgeLane = rowsByKey[curTune] if curTune in rowsByKey else ForgeLane();
    finalKeys = [x.area for x in finalRows];
    curFinal = selView if selView in finalKeys else (finalKeys[0] if len(finalKeys) > 0 else "");
    finalRow: ForgeLane = rowsByKey[curFinal] if curFinal in rowsByKey else ForgeLane();
    writing = [x for x in skillRows if x.test_status == "writing"];

    selParts = sel.split("|");
    selKind = selParts[2] if len(selParts) == 3 else "";
    selRow = rowsByKey.get(selParts[0]) if len(selParts) == 3 and selKind in ["student", "judge"] else None;
    sr: ForgeRun = selRow.runs[int(selParts[1])] if selRow is not None and int(selParts[1]) < len(selRow.runs) else ForgeRun();
    testLanes = ([examRows[0]] if len(examRows) > 0 else []) if selParts[0] == "exam" and selKind in ["writer", "gate"] else ([l for l in v.lanes if l.area == selParts[0]] if selKind in ["writer", "gate"] else []);
    tl: ForgeLane = testLanes[0] if len(testLanes) > 0 else ForgeLane();
    steps = [s for s in detail.steps if s.n > 0][-8:] if detailFor == sel and selKind == "student" else [];
    noApp = len(sr.checks) > 0 and sr.checks[0].startswith("0|");
    allChecks = [] if noApp else [c for c in sr.checks if c.split("|")[1] != "pass"] + [c for c in sr.checks if c.split("|")[1] == "pass"];
    nFail = len([c for c in sr.checks if c.split("|")[1] != "pass"]);
    selChecks: list[str] = selRow.checklist if selRow is not None else [];
    examLane: ForgeLane = examRows[0] if len(examRows) > 0 else ForgeLane();
    tunerCost = skillRows[0].cost if len(skillRows) > 0 else 0.0;
    gl: ForgeLane = examLane if selParts[0] == "exam" else tl;
    replaced = [t for t in examLane.tries_log if t.split("|")[1] == "replaced"];
    examAcc = [t for t in examLane.tries_log if t.split("|")[1] == "accepted"];
    sorted_areas: list[ForgeLane] = [];
    for l in v.lanes {
        i = 0;
        while i < len(sorted_areas) and sorted_areas[i].mean <= l.mean {
            i += 1;
        }
        sorted_areas.insert(i, l);
    }

    groups: dict[str, list[ForgeEvent]] = {};
    groupNames: list[str] = [];
    for e in v.events {
        g = e.area if e.area else "engine";
        if g not in groups {
            groups[g] = [];
            groupNames.append(g);
        }
        groups[g].append(e);
    }

    <div>
        {(<p className="page muted">Loading...</p>) if not loaded else None}
        {(<p className="page muted">No forge runs yet. Start one with python3 lab/forge.py &lt;name&gt;.</p>) if loaded and v.status == "none" else None}
        {(<div>
            <div className="topbar">
                <div className="topbar-title">
                    <h1>{"Run " + v.exp}</h1>{" "}
                    <span className={"pill pill-" + v.status}><span className={"dot " + ("d-run" if v.status == "running" else ("d-warn" if v.status == "paused" else ("d-done" if v.status == "done" else "d-queue")))}></span>{v.status}</span>
                    <div className="topbar-sub">{("Finished all " + str(len(names)) + " steps") if v.status == "done" else (("Step " + str(stepNo) + " of " + str(len(names)) + " · " + STEP_NAMES.get(v.stage, v.stage)) if v.stage else "")}</div>
                </div>
                <div className="meter">
                    <div className="meter-top"><span>Budget</span><b>{money(v.spent) + " / " + money(v.budget)}</b></div>
                    <div className="meter-track"><div className={"meter-fill" + (" hot" if v.budget > 0 and v.spent / v.budget >= 0.8 else "")} style={{"width": str(min(100, int(v.spent * 100 / v.budget)) if v.budget > 0 else 0) + "%"}}></div></div>
                </div>
                {(<button onClick={lambda { control("pause"); }}>Pause</button>) if v.status == "running" else None}
                {(<button onClick={lambda { control("resume"); }}>Resume</button>) if v.status == "paused" else None}
                {(<button className="danger" onClick={lambda { control("stop"); }}>Stop</button>) if v.status == "running" or v.status == "paused" else None}
                {(<select value={v.exp} onChange={lambda (e: ChangeEvent) { onPick(e.target.value); }}>
                    {[<option key={n} value={n}>{n}</option> for n in v.names]}
                  </select>) if len(v.names) > 1 else None}
            </div>
            {(<p className="small muted" style={{"padding": "6px 20px", "margin": "0"}}>{msg}</p>) if msg else None}

            {(<section className="nowstrip" aria-label="Running now">
                <div className="label">Running now</div>
                {[<button key={str(i)} className={"nowrow" + (" quiet" if n.quiet >= 10 else "")} title="Show its recent steps" onClick={lambda { openLog(n.ref, n.who + ": " + n.what); }}>
                    <span className={"dot " + ("d-warn" if n.quiet >= 10 else "d-run")}></span>
                    <span className="now-who">{n.who}</span>
                    <span className="now-what">{n.what}</span>
                    <span className="now-time mono">{dur(n.mins)}</span>
                    <span className="now-last">{((("quiet for " + dur(n.quiet)) if n.quiet >= 10 else ("last step " + ("just now" if n.quiet == 0 else dur(n.quiet) + " ago"))) + ((": " + n.last) if n.last else "")) if n.quiet >= 0 else "starting"}</span>
                    <span className="now-open">steps</span>
                  </button> for (i, n) in enumerate(v.now)]}
              </section>) if len(v.now) > 0 else None}

            <div className="story">
                <div className="label">The run, step by step</div>
                <div className="stepline" role="tablist" aria-label="Steps of the run">
                    {[<button key={s.name} role="tab" aria-selected={s.name == step} title={STEP_TEXT.get(s.name, "")}
                              className={"scard" + (" on" if s.name == step else "") + (" live" if s.status == "running" else "") + (" later" if s.status == "waiting" else "")}
                              onClick={lambda { goStep(s.name); }}>
                        <span className="scard-top"><CardIcon state={"part" if s.name == "final" and s.status == "done" and len(finalRows) == 2 and abs(finalRows[1].mean - finalRows[0].mean) <= 0.005 else {"done": "done", "running": "run"}.get(s.status, "queue")}/><span className="scard-n mono">{i + 1}</span></span>
                        <span className="scard-name">{STEP_NAMES.get(s.name, s.name)}</span>
                        <span className="scard-key">{keyNo.get(s.name, "")}</span>
                      </button> for (i, s) in enumerate(v.stages)]}
                </div>

                <div className="stepview">
                    <div className="stepview-head">
                        <h2>{str(names.index(step) + 1 if step in names else 0) + ". " + STEP_NAMES.get(step, step)}</h2>
                        <span className="muted">{STEP_TEXT.get(step, "")}</span>
                    </div>

                    {(<div className="tablebox"><table className="areatable">
                        <thead><tr><th>Area</th><th>What a user wants</th><th>Covered by a skill</th><th>In this run</th></tr></thead>
                        <tbody>{[<tr key={x} className={"clickable" if x.split("|")[3] else ""} onClick={lambda { if x.split("|")[3] { window.location.hash = "#/area/forge-" + x.split("|")[0]; } }}><td className="mono">{x.split("|")[0]}</td><td>{x.split("|")[1]}</td><td>{x.split("|")[2] if x.split("|")[2] else ("candidate: jac-" + x.split("|")[0] if x.split("|")[0] == v.pick and len(v.versions) > 0 else "not yet")}</td>
                            <td>{(<span className="pill pill-running">tested</span>) if x.split("|")[3] else (<span className="muted">{"already covered" if x.split("|")[2] else ("out of scope" if not x.split("|")[4] else "next run")}</span>)}</td></tr> for x in v.areas_all]}</tbody>
                      </table></div>) if step == "discover" else None}

                    {(<div className="pipebox"><div className="rowpipe rowpipe-head">
                        <div className="pipe-h" style={{"gridColumn": "1"}}><span>Area</span></div><div className="pipe-h" style={{"gridColumn": "3"}}><span>Test writer</span></div><div className="pipe-h" style={{"gridColumn": "5"}}><span>Judge checks the test</span></div>
                      </div><div className="rowpipe">
                        {[[<div key={l.area + "n"} className="rowpipe-name"><strong>{l.area}</strong></div>,
                           <div key={l.area + "x"} className="fconn"><span className="fh" style={{"left": "0", "right": "0"}}></span></div>,
                           <button key={l.area + "w"} className={"pcard pbtn" + (" live" if l.test_status == "writing" else "") + (" sel" if sel == l.area + "|test|writer" else "")} onClick={lambda { pickTest(l.area); }}>
                               <CardIcon state={{"passed": "fin", "writing": "run", "checking": "fin", "skipped": "fin"}.get(l.test_status, "queue")}/>
                               <span className="pcard-main"><span className="pcard-name">Test writer</span><span className="pcard-sub">{(money(l.writer_cost) + " writing") if l.writer_cost else ("writing" if l.test_status == "writing" else "waiting")}</span></span>
                               <span className="pcard-val">{(str(l.attempts) + (" try" if l.attempts == 1 else " tries")) if l.attempts else ""}</span>
                           </button>,
                           <div key={l.area + "y"} className="fconn"><span className={"fh" + (" live" if l.test_status == "checking" else (" dash" if l.test_status in ["waiting", "writing"] else ""))} style={{"left": "0", "right": "0"}}></span></div>,
                           <button key={l.area + "g"} className={"pcard pbtn" + (" live" if l.test_status == "checking" else "") + (" sel" if sel == l.area + "|test|gate" else "")} onClick={lambda { sel = l.area + "|test|gate"; }}>
                               <CardIcon state={{"passed": "done", "checking": "run", "skipped": "fail"}.get(l.test_status, "queue")}/>
                               <span className="pcard-main"><span className="pcard-name">{{"passed": "Test accepted", "checking": "Checking the test", "skipped": "Test rejected, area skipped"}.get(l.test_status, "Waiting")}</span>
                                   <span className="pcard-sub">{(money(l.check_cost) + " checking") if l.check_cost else ""}</span></span>
                               <span className="pcard-val stack" title={str(l.rejected) + " rejected, " + str(l.infra + l.lost) + " lost to infrastructure"}>{(<span>{str(l.rejected) + " rejected"}</span>) if l.rejected else None}{(<span>{str(l.infra + l.lost) + " infra"}</span>) if l.infra + l.lost > 0 else None}</span>
                           </button>] for l in v.lanes]}
                      </div></div>) if step == "tests" else None}

                    {(<div>
                        <div className="areatabs" role="tablist" aria-label="Areas">
                            {[<button key={l.area} role="tab" aria-selected={l.area == curArea} className={"areatab" + (" on" if l.area == curArea else "")} onClick={lambda { selArea = l.area; sel = ""; }}>
                                <span className={"dot " + ("d-run" if l.area in busy else (("d-done" if l.mean >= 0.95 else ("d-fail" if l.mean < 0.5 else "d-warn")) if l.scored else "d-queue"))}></span>
                                <span className="areatab-name">{l.area}</span>
                                <span className="areatab-n mono">{(str(int(l.mean * 100 + 0.5)) + "%") if l.scored else ""}</span>
                              </button> for l in v.lanes]}
                        </div>
                        <div className="toolbar" style={{"marginTop": "12px"}}>
                            <div className="seg" role="group" aria-label="View">
                                <button className={"on" if viewMode == "graph" else ""} onClick={lambda { mode = "graph"; }}>Graph</button>
                                <button className={"on" if viewMode == "table" else ""} onClick={lambda { mode = "table"; }}>Table</button>
                            </div>
                            {[<button key={f[0]} className={"fchip" + (" on" if filt == f[0] else "")} onClick={lambda { filt = f[0]; }}>{f[1]}</button>
                              for f in [["all", "All"], ["run", "Running"], ["done", "Done"], ["queue", "Waiting"]]] if any([r.status != "done" for r in lane0.runs]) else None}
                        </div>
                        {(<Pipeline first="Test" wName="Test writer" wSub={curArea} wVal={str(len(lane0.checklist)) + " checks"} wState={"fin" if lane0.test_status == "passed" else "queue"}
                                    row={lane0} group={curArea} sel={sel} filt={filt} onPick={pickApp} resSub="" gap={False} onWriter={lambda { pickTest(curArea); }}/>) if viewMode == "graph" else (<AppsTable group={curArea} runs={lane0.runs} sel={sel} onPick={pickApp} filt={filt} row={lane0}/>)}
                        {(<details className="fold"><summary>What the user asked for</summary><p className="askbox">{lane0.ask.replace("\n", " ")}</p></details>) if lane0.ask else None}
                      </div>) if step == "probe" else None}

                    {(<div className="tablebox"><table>
                        <thead><tr><th>Area</th><th>Checks passed with today's skills</th><th>Apps that fully work</th></tr></thead>
                        <tbody>{[<tr key={l.area}>
                            <td><strong>{l.area}</strong>{(<span className="pill pill-needs-you" style={{"marginLeft": "8px"}}>lowest: picked</span>) if l.picked else None}</td>
                            <td><span className="scorebar"><span className="scorebar-track"><span className={"scorebar-fill" + (" warn" if l.picked else "")} style={{"width": str(int(l.mean * 100 + 0.5)) + "%"}}></span></span><span className="mono scorebar-n">{(str(int(l.mean * 100 + 0.5)) + "%") if l.scored else "-"}</span></span></td>
                            <td className="mono">{(str(l.full) + " of " + str(len(l.runs))) if l.scored else "-"}</td>
                          </tr> for l in sorted_areas]}</tbody>
                      </table></div>) if step == "pick" else None}

                    {(<div className="notice quiet" style={{"marginBottom": "12px"}}><span>{"The first exam was accepted at " + replaced[0].split("|")[0] + ", then lost when the machine restarted and cleared its storage. A new exam was written" + ((" and accepted at " + examAcc[0].split("|")[0]) if len(examAcc) > 0 else "") + ". The tuner never saw either one."}</span><button onClick={lambda { sel = "exam|test|gate"; }}>See every try</button></div>) if step == "exam" and len(replaced) > 0 else None}
                    {(<div className="pipebox"><div className="rowpipe rowpipe-head">
                        <div className="pipe-h" style={{"gridColumn": "1"}}><span>Area</span></div><div className="pipe-h" style={{"gridColumn": "3"}}><span>Test writer</span></div><div className="pipe-h" style={{"gridColumn": "5"}}><span>Judge checks the test</span></div>
                      </div><div className="rowpipe">
                        <div className="rowpipe-name"><strong>{v.pick if v.pick else "-"}</strong></div>
                        <div className="fconn"><span className="fh" style={{"left": "0", "right": "0"}}></span></div>
                        <button className={"pcard pbtn" + (" live" if "writing" in examWords else "") + (" sel" if sel == "exam|test|writer" else "")} onClick={lambda { sel = "exam|test|writer"; }}>
                            <CardIcon state={"run" if "writing" in examWords else ("queue" if not examWords else "fin")}/>
                            <span className="pcard-main"><span className="pcard-name">Test writer</span><span className="pcard-sub">{(money(examLane.writer_cost) + " writing") if examLane.writer_cost else "writes the hidden exam"}</span></span>
                            <span className="pcard-val">{(str(examLane.attempts) + (" try" if examLane.attempts == 1 else " tries")) if examLane.attempts else ""}</span>
                        </button>
                        <div className="fconn"><span className={"fh" + (" live" if "checking" in examWords else "")} style={{"left": "0", "right": "0"}}></span></div>
                        <button className={"pcard pbtn" + (" live" if "checking" in examWords else "") + (" sel" if sel == "exam|test|gate" else "")} onClick={lambda { sel = "exam|test|gate"; }}>
                            <CardIcon state={"run" if "checking" in examWords else ("done" if "ready" in examWords else "queue")}/>
                            <span className="pcard-main"><span className="pcard-name">{"Exam accepted" if "ready" in examWords else ("Checking the exam" if "checking" in examWords else "Waiting")}</span><span className="pcard-sub">{(money(examLane.check_cost) + " checking") if examLane.check_cost else ("hidden from the tuner" if "ready" in examWords else "")}</span></span>
                            <span className="pcard-val stack">{(<span>{str(examLane.rejected) + " rejected"}</span>) if examLane.rejected else None}{(<span>{str(examLane.infra + examLane.lost) + " infra"}</span>) if examLane.infra + examLane.lost > 0 else None}{(<span>{str(len([t for t in examLane.tries_log if t.split("|")[1] == "replaced"])) + " replaced"}</span>) if len([t for t in examLane.tries_log if t.split("|")[1] == "replaced"]) > 0 else None}</span>
                        </button>
                      </div></div>) if step == "exam" else None}

                    {(<div>
                        {(<p className="muted">Starts once the lowest area is picked.</p>) if len(skillRows) == 0 else None}
                        {(<div className="tabrow"><div className="seg viewtabs" role="tablist">
                            {[<button key={k} className={"on" if k == curTune else ""} onClick={lambda { selView = k; sel = ""; }}>{k + ((": " + str(int(rowsByKey[k].mean * 100 + 0.5)) + "%") if rowsByKey[k].scored else "")}</button> for k in tuneKeys]}
                          </div><div className="seg seg-sm" role="group" aria-label="View"><button className={"on" if viewMode == "graph" else ""} onClick={lambda { mode = "graph"; }}>Graph</button><button className={"on" if viewMode == "table" else ""} onClick={lambda { mode = "table"; }}>Table</button></div></div>) if len(tuneKeys) > 0 else None}
                        {(<p className="small" style={{"color": "var(--run-ink)"}}>{"The tuner is writing " + writing[0].area + "."}</p>) if len(writing) > 0 else None}
                        {(<p className="small muted">{curTune + " scored below today's skills (" + str(int(tuneRow.mean * 100 + 0.5)) + "% vs " + str(int(base.mean * 100 + 0.5)) + "%), so the tuner rewrote it as the next version."}</p>) if curTune and tuneRow.scored and base.scored and tuneRow.mean < base.mean and curTune != tuneKeys[-1] else None}
                        {(<AppsTable group={curTune} runs={tuneRow.runs} sel={sel} onPick={pickApp} row={tuneRow}/>) if curTune and viewMode == "table" else None}
                        {(<Pipeline first="Skill" wName="Tuner" wSub={curTune} wVal={tuneRow.name} wState="fin" row={tuneRow} group={curTune} sel={sel} filt="all" onPick={pickApp}
                                    resSub={(" · was " + str(int(base.mean * 100 + 0.5)) + "%") if base.scored else ""} gap={False} before={base.mean if base.scored else -1.0}
                                    onWriter={lambda { sel = curTune + "|x|tuner"; }}/>) if curTune and viewMode == "graph" else None}
                        {(<p className="small muted"><button className="linkbtn" style={{"padding": "0", "marginRight": "12px"}} onClick={lambda { sel = curTune + "|x|tuner"; }}>About the tuner</button><a href={"#/skills/jac-" + v.pick + "/" + curTune.replace("Skill ", "")}>{"Read jac-" + v.pick + " " + curTune.replace("Skill ", "")}</a>{" · same request and checklist as step 3"}</p>) if curTune else None}
                      </div>) if step == "tune" else None}

                    {(<div>
                        {(<p className="muted">Starts when the hidden exam is ready.</p>) if len(finalRows) == 0 else None}
                        {(<div className="compare">
                            {[<div key={x.area} className="cmp">
                                <div className="label">{x.area.replace("Final exam: ", "").replace("today's skills", "Today's skills").replace("new skill", "New skill")}</div>
                                <div className="cmp-n">{(str(int(x.mean * 100 + 0.5)) + "%") if x.scored else "-"}</div>
                                <div className="small muted">{(str(x.full) + " of " + str(len(x.runs)) + " apps fully working") if x.scored else "running"}</div>
                              </div> for x in finalRows]}
                            {(<div className="cmp cmp-verdict">
                                <div className="label">Result</div>
                                <div className={"cmp-n " + ({"accept": "good", "reject": "bad"}.get(v.verdict, "") if v.verdict else ("good" if finalRows[1].mean > finalRows[0].mean + 0.005 else "bad"))}>{"No change" if abs(finalRows[1].mean - finalRows[0].mean) <= 0.005 else (("+" if finalRows[1].mean >= finalRows[0].mean else "") + str(int((finalRows[1].mean - finalRows[0].mean) * 100 + (0.5 if finalRows[1].mean >= finalRows[0].mean else -0.5))) + " points")}</div>
                                <div className="small muted">{"on the area checks; the decision rule below says whether it counts" if v.verdict else "the new skill helped on the hidden exam" if finalRows[1].mean > finalRows[0].mean + 0.005 else ("same score on the hidden exam" if abs(finalRows[1].mean - finalRows[0].mean) <= 0.005 else "the new skill made it worse")}</div>
                              </div>) if len(finalRows) == 2 and finalRows[0].scored and finalRows[1].scored else None}
                          </div>) if len(finalRows) > 0 else None}
                        {(<div className={"verdict " + {"accept": "v-good", "reject": "v-bad"}.get(v.verdict, "")} style={{"marginTop": "12px"}}>
                            <div className="label">{"Decision rule (lab/decide.py), area checks only" + ((", " + str(v.final_runs) + " runs each") if v.final_runs else "")}</div>
                            <div className="cmp-n">{{"accept": "Accept", "reject": "Reject", "inconclusive": "Inconclusive", "not opened": "Not opened"}.get(v.verdict, v.verdict)}</div>
                            <p className="small">{v.verdict_reason}</p>
                          </div>) if v.verdict else None}
                        {(<div className="tabrow"><div className="seg viewtabs" role="tablist">
                            {[<button key={k} className={"on" if k == curFinal else ""} onClick={lambda { selView = k; sel = ""; }}>{k.replace("Final exam: ", "").replace("today's skills", "Today's skills").replace("new skill", "New skill") + ((": " + str(int(rowsByKey[k].mean * 100 + 0.5)) + "%") if rowsByKey[k].scored else "")}</button> for k in finalKeys]}
                          </div><div className="seg seg-sm" role="group" aria-label="View"><button className={"on" if viewMode == "graph" else ""} onClick={lambda { mode = "graph"; }}>Graph</button><button className={"on" if viewMode == "table" else ""} onClick={lambda { mode = "table"; }}>Table</button></div></div>) if len(finalKeys) > 0 else None}
                        {(<AppsTable group={curFinal} runs={finalRow.runs} sel={sel} onPick={pickApp} row={finalRow}/>) if curFinal and viewMode == "table" else None}
                        {(<Pipeline first="Exam" wName="Hidden exam" wSub={v.pick} wVal={str(len(finalRow.checklist)) + " checks"} wState="fin" row={finalRow} group={curFinal} sel={sel} filt="all" onPick={pickApp} resSub="" gap={False}
                                    onWriter={lambda { sel = "exam|x|exam"; }}/>) if curFinal and viewMode == "graph" else None}
                      </div>) if step == "final" else None}

                    {(<div>
                        {(<div className="notice"><span className="pill pill-open">Needs you</span><span>One decision is waiting: add the new skill to the package?</span><a className="btnlink" href="#/decisions">Open the decision</a></div>) if statusOf.get("report", "") == "done" else None}
                        <div className="label" style={{"marginTop": "14px"}}>{"Where the " + money(v.spent) + " went"}</div>
                        <div className="tablebox" style={{"marginTop": "6px"}}><table><tbody>
                            {[<tr key={p}><td>{p.split("|")[0]}</td><td className="mono" style={{"textAlign": "right"}}>{"$" + p.split("|")[1]}</td></tr> for p in v.spend_parts]}
                        </tbody></table></div>
                        {(<div className="card" style={{"marginTop": "12px"}}><Markdown text={v.report_md}/></div>) if v.report_md else (<p className="muted">The report is written when the final exam finishes.</p>)}
                        {(<details className="doc technotes" open={notesOpen}><summary>{"For maintainers: " + str(len([l for l in v.interventions.splitlines() if startsNum(l)])) + " times a person had to step in (infrastructure, power or engine problems, never a judgment call); results were kept"}</summary><div className="technotes-body"><Markdown text={v.interventions.replace("# Human interventions", "")}/></div></details>) if v.interventions else None}
                      </div>) if step == "report" else None}
                </div>

                <section className="history">
                    <button onClick={lambda { showHistory = not showHistory; }}>{"Hide the full run history (all steps)" if showHistory else "Show the full run history (all steps)"}</button>
                    {(<p className="small muted" style={{"margin": "8px 0 0"}}>{"These rows add up to " + money(sum([costOf(e.cost) for e in v.events])) + " of the " + money(v.spent) + " spent. Student rows include their judge. The rest is judges checking new tests (on each test check panel). The Report step has the full breakdown."}</p>) if showHistory else None}
                    {(<div className="groups">
                        {[<div key={g} className={"grp" + (" open" if g in openGroups else "")}>
                            <button className="grp-head" aria-expanded={g in openGroups} onClick={lambda { openGroups = [x for x in openGroups if x != g] if g in openGroups else openGroups + [g]; }}>
                                <span className="grp-name">{g}</span>
                                <span className="grp-last"><span className={"res res-" + groups[g][0].tone}>{groups[g][0].text + ((": " + groups[g][0].result) if groups[g][0].result else "")}</span></span>
                                <span className="mono grp-n">{str(len([e for e in groups[g] if e.kind != "divider"])) + (" event" if len([e for e in groups[g] if e.kind != "divider"]) == 1 else " events")}</span>
                                <span className="mono grp-n">{money(sum([costOf(e.cost) for e in groups[g]]))}</span>
                                <span className="mono grp-t">{groups[g][0].t}</span>
                                <span className="chev" aria-hidden="true">{"−" if g in openGroups else "+"}</span>
                            </button>
                            {(<table className="activity"><tbody>
                                {[<tr key={str(i)}><td className="mono">{e.t}</td><td>{e.text}</td><td><span className={"res res-" + e.tone}>{e.result}</span></td><td className="mono">{e.took}</td><td className="mono">{e.cost}</td></tr> for (i, e) in enumerate(groups[g])]}
                              </tbody></table>) if g in openGroups else None}
                          </div> for g in groupNames]}
                      </div>) if showHistory else None}
                </section>
            </div>

            {(<div className="drawer-back" onClick={lambda { sel = ""; }}></div>) if selKind else None}

            {(<aside className="drawer" role="dialog" aria-label="Details">
                <div className="drawer-head">
                    <div><div className="sp-name">{"Student " + str(int(selParts[1]) + 1) + " · " + selParts[0].replace("Final exam: ", "final exam, ")}</div><div className="sp-role">builds the app from the user's request</div></div>
                    <button onClick={lambda { sel = ""; }}>Close</button>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Status</dt><dd>{{"done": "finished", "run": "building", "queue": "waiting", "fail": "failed"}.get(studentState(sr), "")}</dd></div>
                    <div className="stat"><dt>Turns (model replies)</dt><dd>{str(sr.turns) if sr.turns else "-"}</dd></div>
                    <div className="stat"><dt>Student cost</dt><dd>{money(sr.cost) if sr.cost else "-"}</dd></div>
                </dl>
                <div className="notice quiet" style={{"marginTop": "14px"}}><span>{"Judge's verdict on this app: " + appWords(sr) + "."}</span><button onClick={lambda { pickApp(selParts[0], int(selParts[1]), "judge"); }}>Open judge</button></div>
                <div className="label" style={{"marginTop": "16px"}}>{"Last tool calls (" + str(len([x for x in detail.steps if x.n > 0])) + " in all; one turn can make several)"}</div>
                {(<ol className="list">{[<li key={str(s.n)} className="steprow"><span className="n">{s.n}</span><span className="t">{s.text}</span></li> for s in steps]}</ol>)
                    if len(steps) > 0 else (<p className="small muted">{"Not started yet." if sr.status == "queued" else "Loading..."}</p>)}
                <div className="sp-actions">
                    {(<button className="primary" onClick={lambda { onRun(v.exp, sr.batch, sr.name); }}>Open the full log and files</button>) if sr.status != "queued" and sr.batch else None}
                </div>
              </aside>) if selRow is not None and selKind == "student" else None}

            {(<aside className="drawer" role="dialog" aria-label="Details">
                <div className="drawer-head">
                    <div><div className="sp-name">{"Judge " + str(int(selParts[1]) + 1) + " · " + selParts[0].replace("Final exam: ", "final exam, ")}</div><div className="sp-role">tests the app in a browser</div></div>
                    <button onClick={lambda { sel = ""; }}>Close</button>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Verdict</dt><dd>{(sr.score + " checks") if sr.score and not noApp else ("no app" if noApp else "-")}</dd></div>
                    <div className="stat"><dt>Failed</dt><dd>{str(nFail) if sr.score and not noApp else "-"}</dd></div>
                    <div className="stat"><dt>Judge cost</dt><dd>{money(sr.judge_cost) if sr.judge_cost else "-"}</dd></div>
                </dl>
                {(<div className="notice" style={{"marginTop": "14px"}}><span>The app did not start, so the judge could not run any check.</span></div>) if noApp else None}
                {(<div><div className="label" style={{"marginTop": "16px"}}>{"Checklist: " + str(nFail) + " failed, " + str(len(allChecks) - nFail) + " passed"}</div>
                    <ul className="list">{[<li key={str(i)}>
                        <div className="check">
                            <span className={"pill " + ("pill-pass" if c.split("|")[1] == "pass" else "pill-fail")} style={{"minWidth": "40px", "justifyContent": "center"}}>{"Pass" if c.split("|")[1] == "pass" else "Fail"}</span>
                            <div><div>{c.split("|")[0] + ". " + selChecks[int(c.split("|")[0]) - 1].split(". ", 1)[-1] if startsNum(c.split("|")[0]) and 0 < int(c.split("|")[0]) <= len(selChecks) else ("Check " + c.split("|")[0])}</div>{(<div className="ev">{"Judge: " + c.split("|", 2)[2]}</div>) if c.split("|")[1] != "pass" and len(c.split("|")) > 2 and c.split("|", 2)[2] else None}</div>
                        </div>
                      </li> for (i, c) in enumerate(allChecks)]}</ul></div>) if len(allChecks) > 0 else None}
                {(<p className="small muted" style={{"marginTop": "14px"}}>{"The judge starts after the student finishes." if judgeState(sr) == "queue" else "The judge is using the app now."}</p>) if len(sr.checks) == 0 else None}
                <div className="label" style={{"marginTop": "16px"}}>{"What the judge did (last " + str(min(12, len(judgeSteps))) + " of " + str(len(judgeSteps)) + " actions)"}</div>
                {(<ol className="list">{[<li key={t.split("|")[0]} className="steprow"><span className="n">{t.split("|")[0]}</span><span className="t">{t.split("|", 1)[1] if "|" in t else t}</span></li> for t in judgeSteps[-12:]]}</ol>)
                    if len(judgeSteps) > 0 and detailFor == sel else (<p className="small muted">{"Not started yet." if judgeState(sr) == "queue" else "Loading..."}</p>)}
                <div className="sp-actions"><button onClick={lambda { pickApp(selParts[0], int(selParts[1]), "student"); }}>Open the student</button></div>
              </aside>) if selRow is not None and selKind == "judge" else None}

            {(<aside className="drawer" role="dialog" aria-label="Details">
                <div className="drawer-head">
                    <div><div className="sp-name">{("Test writer · hidden exam, " + v.pick) if selParts[0] == "exam" else ("Test writer · " + tl.area)}</div><div className="sp-role">writes the request and the checklist</div></div>
                    <button onClick={lambda { sel = ""; }}>Close</button>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Status</dt><dd>{TEST_WORDS.get(tl.test_status, tl.test_status)}</dd></div>
                    <div className="stat"><dt>Tries</dt><dd>{str(tl.attempts)}</dd></div>
                    <div className="stat"><dt>Rejected / infra</dt><dd>{str(tl.rejected) + " / " + str(tl.infra + tl.lost)}</dd></div>
                    <div className="stat"><dt>Writer cost</dt><dd>{money(tl.writer_cost) if tl.writer_cost else "-"}</dd></div>
                </dl>
                {(<div className="notice" style={{"marginTop": "14px"}}><span>{"Last rejection: " + tl.gate_note + "."}</span></div>) if tl.rejected and tl.gate_note and tl.gate_note != "passed" else None}
                {(<div><div className="label" style={{"marginTop": "16px"}}>What the user asks for</div><p className="askbox">{tl.ask.replace("\n", " ")}</p></div>) if tl.ask else None}
                {(<div><div className="label" style={{"marginTop": "16px"}}>{"What the judge checks (" + str(len(tl.checklist)) + ")"}</div>
                    <ol className="list">{[<li key={str(i)} className="small">{c.split(". ", 1)[-1]}</li> for (i, c) in enumerate(tl.checklist)]}</ol></div>) if len(tl.checklist) > 0 else None}
                <div className="sp-actions"><a className="btnlink" title="The same request and checklist, in the Test library" href={("#/area/forge-" + v.pick + "/forge-" + v.pick + "-exam") if selParts[0] == "exam" else ("#/area/forge-" + tl.area + "/forge-" + tl.area + "-practice")}>Open in the Test library</a></div>
              </aside>) if selKind == "writer" and len(testLanes) > 0 else None}

            {(<aside className="drawer" role="dialog" aria-label="Details">
                <div className="drawer-head">
                    <div><div className="sp-name">{("Hidden exam check · " + v.pick) if selParts[0] == "exam" else ("Test check · " + gl.area)}</div><div className="sp-role">a judge tries the working app and each broken app</div></div>
                    <button onClick={lambda { sel = ""; }}>Close</button>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Tries</dt><dd>{str(gl.attempts)}</dd></div>
                    <div className="stat"><dt>Rejected</dt><dd>{str(gl.rejected)}</dd></div>
                    <div className="stat"><dt>Infrastructure</dt><dd>{str(gl.infra + gl.lost)}</dd></div>
                </dl>
                <p className="small muted" style={{"marginTop": "14px"}}>A test is accepted only when the judge passes the working app on every check and fails each broken app on the check it was built to break. Infrastructure tries say nothing about the test.</p>
                <div className="label" style={{"marginTop": "16px"}}>Every try</div>
                <ol className="list trylog">
                    {[<li key={"lost" + str(i)}><span className="pill">infrastructure</span><span className="mono small muted"></span><span className="small">the try stopped before its check (engine restart; time not recorded)</span></li> for i in range(gl.lost)]}
                    {[<li key={str(i)}><span className={"pill " + {"accepted": "pill-pass", "rejected": "pill-fail", "replaced": "pill-partial"}.get(t.split("|")[1], "pill")}>{t.split("|")[1]}</span><span className="mono small muted">{t.split("|")[0]}</span><span className="small">{t.split("|", 2)[2]}</span></li> for (i, t) in enumerate(gl.tries_log)]}

                </ol>
                <p className="small muted">{"Cost: writer " + money(gl.writer_cost) + " + checks " + money(gl.check_cost) + " = " + money(gl.cost)}</p>
                <div className="sp-actions"><button onClick={lambda { sel = ("exam|test|writer" if selParts[0] == "exam" else gl.area + "|test|writer"); }}>Open the test writer</button></div>
              </aside>) if selKind == "gate" and (len(testLanes) > 0 or selParts[0] == "exam") else None}

            {(<aside className="drawer" role="dialog" aria-label="Details">
                <div className="drawer-head">
                    <div><div className="sp-name">{"Tuner · " + selParts[0].replace("Skill ", "")}</div><div className="sp-role">writes the skill from the practice test results</div></div>
                    <button onClick={lambda { sel = ""; }}>Close</button>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Length</dt><dd>{rowsByKey[selParts[0]].name if selParts[0] in rowsByKey else "-"}</dd></div>
                    <div className="stat"><dt>Practice test</dt><dd>{(str(int(rowsByKey[selParts[0]].mean * 100 + 0.5)) + "%") if selParts[0] in rowsByKey and rowsByKey[selParts[0]].scored else "-"}</dd></div>
                    <div className="stat"><dt>Before</dt><dd>{(str(int(base.mean * 100 + 0.5)) + "%") if base.scored else "-"}</dd></div>
                </dl>
                <p className="small muted" style={{"marginTop": "14px"}}>{"The tuner reads how students failed the practice test and writes or edits the skill. Students then build the same app again with it. Tuner cost for all versions: " + money(tunerCost) + "." + ((" " + str(skillRows[0].lost) + " tuner try was cut off by a restart and run again; it is not counted.") if len(skillRows) > 0 and skillRows[0].lost > 0 else "")}</p>
                <div className="sp-actions"><a className="btnlink" href={"#/skills/jac-" + v.pick + "/" + selParts[0].replace("Skill ", "")}>Read the skill</a></div>
              </aside>) if selKind == "tuner" else None}

            {(<aside className="drawer" role="dialog" aria-label="Details">
                <div className="drawer-head">
                    <div><div className="sp-name">{"Hidden exam · " + v.pick}</div><div className="sp-role">the same area, a request the tuner never sees</div></div>
                    <button onClick={lambda { sel = ""; }}>Close</button>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Status</dt><dd>{"ready" if "ready" in examWords else (examWords if examWords else "waiting")}</dd></div>
                    <div className="stat"><dt>Tries</dt><dd>{str(examLane.attempts) if examLane.attempts else "-"}</dd></div>
                    <div className="stat"><dt>Writer + checks</dt><dd>{(money(examLane.writer_cost) + " + " + money(examLane.check_cost)) if examLane.cost else "-"}</dd></div>
                </dl>
                <div className="sp-actions" style={{"marginTop": "10px"}}><button onClick={lambda { sel = "exam|test|gate"; }}>See every try</button></div>
                <p className="small muted" style={{"marginTop": "14px"}}>The tuner never sees this test. A skill that only learned the practice test will not score better here.</p>
                {(<div><div className="label" style={{"marginTop": "16px"}}>What the user asks for</div><p className="askbox">{examLane.ask.replace("\n", " ")}</p></div>) if examLane.ask else None}
                {(<div><div className="label" style={{"marginTop": "16px"}}>{"What the judge checks (" + str(len(examLane.checklist)) + ")"}</div>
                    <ol className="list">{[<li key={str(i)} className="small">{c.split(". ", 1)[-1]}</li> for (i, c) in enumerate(examLane.checklist)]}</ol></div>) if len(examLane.checklist) > 0 else None}
              </aside>) if selKind == "exam" else None}

            {(<div className="modal-back" onClick={lambda { logRef = ""; }}>
                <div className="modal" role="dialog" aria-label="Recent steps" onClick={lambda (e: MouseEvent) { e.stopPropagation(); }}>
                    <div className="modal-head"><strong>{logTitle}</strong><button onClick={lambda { logRef = ""; }}>Close</button></div>
                    <div className="small muted" style={{"padding": "0 16px 8px"}}>{"Latest steps, newest first. Updates every 8 seconds. Press Escape to close."}</div>
                    <ol className="modal-list">
                        {[<li key={t.split("|")[0]} className={"steprow" + (" newest" if i == 0 else "")}><span className="n">{t.split("|")[0]}</span><span className="t2">{t.split("|", 1)[1] if "|" in t else t}</span></li> for (i, t) in enumerate(reversed(logSteps))]}
                    </ol>
                    {(<p className="small muted" style={{"padding": "0 16px 12px"}}>No steps recorded yet.</p>) if len(logSteps) == 0 else None}
                </div>
              </div>) if logRef else None}
          </div>) if loaded and v.status != "none" else None}
    </div>
}
