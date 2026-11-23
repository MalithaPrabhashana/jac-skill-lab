"""Live run: one forge run told as the three questions it answers.

  1. Where do today's skills fall short?   one row per area: its test, the apps students built, checks passed
  2. Can a new skill fix the weakest area? today's skills against each skill version the tuner wrote
  3. Does it hold on a test it never saw?  the hidden exam, today's skills against the best version, the decision

Details open where you click: a row opens its apps directly underneath; an app opens a drawer on the
right with what the student did and which checks failed. History sits collapsed at the bottom.
"""

import from models { ForgeView, ForgeLane, ForgeRun, ForgeEvent, RunDetail, Step }
import from api { get_forge, forge_control, get_run, get_now_log }
import from .parts { Markdown, money, dur, STEP_NAMES, TEST_WORDS }

"""Checks passed as a percentage, from a score like "5/9"."""
def:pub pctOf(score: str) -> int {
    parts = score.split("/");
    if len(parts) != 2 or not parts[1] or int(parts[1]) == 0 {
        return 0;
    }
    return int(int(parts[0]) * 100 / int(parts[1]));
}

"""One app's state: queue, build, judge, fail, part or full."""
def:pub appState(r: ForgeRun) -> str {
    if r.status == "queued" { return "queue"; }
    if r.status == "running" { return "judge" if r.phase == "judging" else "build"; }
    if r.status == "failed" or (len(r.checks) > 0 and r.checks[0].startswith("0|")) { return "fail"; }
    return "full" if pctOf(r.score) == 100 else "part";
}

"""The square for one app, and the words for its state."""
def:pub sqClass(r: ForgeRun) -> str {
    return "sq sq-" + {"full": "full", "part": "part", "fail": "fail", "build": "run", "judge": "run"}.get(appState(r), "queue");
}

def:pub appWords(r: ForgeRun) -> str {
    st = appState(r);
    if st == "full" { return "works: passed all " + r.score.split("/")[1] + " checks"; }
    if st == "part" { return "partly works: passed " + r.score.replace("/", " of ") + " checks"; }
    if st == "fail" { return "failed: the app did not start"; }
    if st == "build" { return "a student is building it"; }
    if st == "judge" { return "a judge is using it"; }
    return "not started";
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

"""The round status icon on a pipeline card."""
def:pub CardIcon(state: str) -> JsxElement {
    <span className={"cicon ci-" + state}>
        {(<svg aria-hidden="true" width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="#0F1114" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round"><path d="M5 12l5 5 9-10"></path></svg>) if state == "done" else None}
        {(<svg aria-hidden="true" width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="#0F1114" strokeWidth="4" strokeLinecap="round"><path d="M6 6l12 12M18 6L6 18"></path></svg>) if state == "fail" else None}
        {(<span className="cicon-dot"></span>) if state == "run" else None}
    </span>
}

def:pub costOf(text: str) -> float {
    t = text.replace("$", "");
    return float(t) if t else 0.0;
}

def:pub testDot(lane: ForgeLane) -> str {
    return "dot d-" + {"passed": "done", "writing": "run", "checking": "run", "skipped": "fail"}.get(lane.test_status, "queue");
}

"""The apps of one row (an area, a skill version or an exam run), one line each. Opens in place."""
def:pub AppsTable(group: str, runs: list[ForgeRun], checklist: list[str], sel: str, onPick: any) -> JsxElement {
    checkText: dict[str, str] = {"0": "the app did not start"};
    for c in checklist {
        bits = c.split(". ", 1);
        if len(bits) == 2 {
            checkText[bits[0]] = bits[1];
        }
    }
    <table className="apps-table">
        <thead><tr><th>App</th><th>How it did</th><th>First check it failed</th><th>Student</th><th>Cost</th><th></th></tr></thead>
        <tbody>
            {[<tr key={r.id} className={"clickable" + (" rowsel" if sel == group + "|" + str(i) else "")} onClick={lambda { onPick(group, i); }}>
                <td className="mono">{i + 1}</td>
                <td><span className={sqClass(r)}></span>{" " + appWords(r)}</td>
                <td className="small muted"><span className="failtext">{(checkText.get([c.split("|")[0] for c in r.checks if c.split("|")[1] != "pass"][0], "item " + [c.split("|")[0] for c in r.checks if c.split("|")[1] != "pass"][0]) + ((" (+" + str(len([c for c in r.checks if c.split("|")[1] != "pass"]) - 1) + " more)") if len([c for c in r.checks if c.split("|")[1] != "pass"]) > 1 else "")) if len([c for c in r.checks if c.split("|")[1] != "pass"]) > 0 else ""}</span></td>
                <td className="mono small">{(str(r.turns) + " turns") if r.turns else ""}</td>
                <td className="mono small">{money(r.cost + r.judge_cost) if r.cost else ""}</td>
                <td className="small" style={{"color": "var(--run-ink)", "textAlign": "right"}}>{"details" if r.status != "queued" else ""}</td>
              </tr> for (i, r) in enumerate(runs)]}
        </tbody>
    </table>
}

"""A result as a bar with its percentage; empty until the row is scored."""
def:pub ScoreBar(lane: ForgeLane, warn: bool) -> JsxElement {
    <span className="scorebar">
        {(<span className="scorebar-track"><span className={"scorebar-fill" + (" warn" if warn else "")} style={{"width": str(int(lane.mean * 100)) + "%"}}></span></span>) if lane.scored else (<span className="scorebar-track empty"></span>)}
        <span className="mono scorebar-n">{(str(int(lane.mean * 100)) + "%") if lane.scored else ""}</span>
    </span>
}

def:pub ForgePage(exp: str, tick: int, onRun: any, onPick: any) -> JsxElement {
    has v: ForgeView = ForgeView(),
        loaded: bool = False,
        msg: str = "",
        openRow: str = "",
        selArea: str = "",
        selView: str = "",
        filt: str = "all",
        mode: str = "graph",
        sel: str = "",
        detail: RunDetail = RunDetail(),
        detailFor: str = "",
        tab: str = "",
        openGroups: list[str] = [],
        logRef: str = "",
        logTitle: str = "",
        logSteps: list[str] = [];

    async can with [tick, exp] entry {
        v = await get_forge(exp, tick);
        loaded = True;
        if logRef {
            logSteps = await get_now_log(v.exp, logRef, tick);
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

    # Every row that holds apps, by its key: areas, then skill versions and exam runs.
    rowsByKey: dict[str, ForgeLane] = {};
    for l in v.lanes {
        rowsByKey[l.area] = l;
    }
    for x in v.fix_rows {
        rowsByKey[x.area] = x;
    }

    async def pickApp(group: str, i: int) {
        key = group + "|" + str(i);
        sel = key;
        row = rowsByKey.get(group);
        if row is not None and i < len(row.runs) and row.runs[i].batch {
            detail = await get_run(v.exp, row.runs[i].batch, row.runs[i].name, int(Date.now()));
            detailFor = key;
        }
    }

    def toggleRow(key: str) {
        openRow = "" if openRow == key else key;
    }

    stepNo = len(v.stages);
    for (i, x) in enumerate(v.stages) {
        if x.name == v.stage {
            stepNo = i + 1;
        }
    }
    done = [x.name for x in v.stages if x.status == "done"];
    ch1 = "done" if "pick" in done else ("now" if v.stage in ["discover", "tests", "probe", "pick"] else "later");
    ch2 = "done" if "tune" in done else ("now" if v.stage == "tune" else "later");
    ch3 = "done" if "report" in done else ("now" if v.stage in ["final", "report"] or (v.stage == "exam" and "tune" in done) else ("prep" if v.stage == "exam" else "later"));
    chWords = {"done": "done", "now": "happening now", "later": "not started", "prep": "exam being prepared"};

    allScored = len(v.lanes) > 0 and all([l.scored or l.test_status == "skipped" for l in v.lanes]);
    areas: list[ForgeLane] = [];
    for l in v.lanes {
        i = 0;
        while allScored and i < len(areas) and areas[i].mean <= l.mean {
            i += 1;
        }
        areas.insert(i if allScored else len(areas), l);
    }
    picked = [l for l in v.lanes if l.area == v.pick];
    base: ForgeLane = picked[0] if len(picked) > 0 else ForgeLane();
    skillRows = [x for x in v.fix_rows if x.area.startswith("Skill")];
    examRow = [x for x in v.fix_rows if x.area == "Hidden exam"];
    finalRows = [x for x in v.fix_rows if x.area.startswith("Final exam")];
    bestV = [x.version for x in v.versions if x.best];

    # The pipeline shown: one area, and for the area being fixed, one of its batches.
    busy = [l.area for l in v.lanes if any([r.status == "running" for r in l.runs]) or l.test_status in ["writing", "checking"]];
    curArea = selArea if selArea in [l.area for l in v.lanes] else (v.pick if v.pick else (busy[0] if len(busy) > 0 else (v.lanes[0].area if len(v.lanes) > 0 else "")));
    laneNow = [l for l in v.lanes if l.area == curArea];
    lane0: ForgeLane = laneNow[0] if len(laneNow) > 0 else ForgeLane();
    extra = [x for x in v.fix_rows if x.area != "Hidden exam" and x.test_status != "writing"] if curArea == v.pick else [];
    viewKeys = ["today"] + [x.area for x in extra];
    curView = selView if selView in viewKeys else (viewKeys[-1] if curArea == v.pick and not selArea else "today");
    curRows = [x for x in extra if x.area == curView];
    cur: ForgeLane = curRows[0] if len(curRows) > 0 else lane0;
    isToday = len(curRows) == 0;
    group = curArea if isToday else cur.area;
    nR = len(cur.runs);
    midR = (nR - 1) // 2 if nR > 0 else 0;
    wState = ({"passed": "done", "writing": "run", "checking": "run", "skipped": "fail"}.get(lane0.test_status, "queue")) if isToday else "done";
    nRun = len([r for r in cur.runs if studentState(r) == "run"]) + len([r for r in cur.runs if judgeState(r) == "run"]);
    nDoneA = len([r for r in cur.runs if studentState(r) == "done"]) + len([r for r in cur.runs if judgeState(r) == "done"]);
    nWait = len([r for r in cur.runs if studentState(r) == "queue"]) + len([r for r in cur.runs if judgeState(r) == "queue"]);

    selParts = sel.split("|");
    selRow = rowsByKey.get(selParts[0]) if len(selParts) == 2 else None;
    sr: ForgeRun = selRow.runs[int(selParts[1])] if selRow is not None and int(selParts[1]) < len(selRow.runs) else ForgeRun();
    steps = [s for s in detail.steps if s.n > 0][-6:] if detailFor == sel else [];
    fails = [c for c in sr.checks if c.split("|")[1] != "pass"];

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
                    <h1>{"Forge: " + v.exp}</h1>{" "}
                    <span className={"pill pill-" + v.status}><span className={"dot " + ("d-run" if v.status == "running" else ("d-warn" if v.status == "paused" else "d-queue"))}></span>{v.status}</span>
                    <div className="topbar-sub">{("Step " + str(stepNo) + " of " + str(len(v.stages)) + " · " + STEP_NAMES.get(v.stage, v.stage)) if v.stage else ""}</div>
                    <div className="segs" aria-hidden="true">{[<span key={s.name} className={"seg-" + s.status} title={STEP_NAMES.get(s.name, s.name)}></span> for s in v.stages]}</div>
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
                <div className="areatabs" role="tablist" aria-label="Areas">
                    {[<button key={l.area} role="tab" aria-selected={l.area == curArea} className={"areatab" + (" on" if l.area == curArea else "")} onClick={lambda { selArea = l.area; selView = ""; sel = ""; }}>
                        <span className={testDot(l) if not l.scored else ("dot d-warn" if l.picked else "dot d-done")}></span>
                        <span className="areatab-name">{l.area}</span>
                        <span className="areatab-n mono">{(str(int(l.mean * 100)) + "%") if l.scored else TEST_WORDS.get(l.test_status, "")}</span>
                        {(<span className="pill pill-needs-you">gap</span>) if l.picked else None}
                      </button> for l in v.lanes]}
                </div>

                {(<div className="seg viewtabs" role="tablist" aria-label="Which skills">
                    {[<button key={k} className={"on" if k == curView else ""} onClick={lambda { selArea = curArea; selView = k; sel = ""; }}>{"Today's skills" if k == "today" else k.replace("Final exam: today's skills", "Final exam, today's skills").replace("Final exam: new skill", "Final exam, skill")}</button> for k in viewKeys]}
                  </div>) if len(viewKeys) > 1 else None}

                <div className="toolbar" style={{"marginTop": "12px"}}>
                    <div className="seg" role="group" aria-label="View">
                        <button className={"on" if mode == "graph" else ""} onClick={lambda { mode = "graph"; }}>Graph</button>
                        <button className={"on" if mode == "table" else ""} onClick={lambda { mode = "table"; }}>Table</button>
                    </div>
                    {[<button key={f[0]} className={"fchip" + (" on" if filt == f[0] else "")} onClick={lambda { filt = f[0]; }}>{f[1]}<span className="mono fchip-n">{f[2]}</span></button>
                      for f in [["all", "All", str(nR * 2)], ["run", "Running", str(nRun)], ["done", "Done", str(nDoneA)], ["queue", "Waiting", str(nWait)]]]}
                </div>

                {(<div className="pipebox">
                    <div className="pipe" style={{"gridTemplateRows": "26px repeat(" + str(max(nR, 1)) + ", 62px)"}}>
                        <div className="pipe-h" style={{"gridColumn": "1"}}><span>{"Tests" if isToday or curView.startswith("Final") else "Skill"}</span><span className="mono">1/1</span></div>
                        <div className="pipe-h" style={{"gridColumn": "3"}}><span>Students</span><span className="mono">{str(len([r for r in cur.runs if studentState(r) == "done"])) + "/" + str(nR)}</span></div>
                        <div className="pipe-h" style={{"gridColumn": "5"}}><span>Judges</span><span className="mono">{str(len([r for r in cur.runs if judgeState(r) == "done"])) + "/" + str(nR)}</span></div>
                        <div className="pipe-h" style={{"gridColumn": "7"}}><span>Result</span><span className="mono">{"1/1" if cur.scored else "0/1"}</span></div>

                        <div className="pcard" style={{"gridColumn": "1", "gridRow": str(midR + 2)}}>
                            <CardIcon state={wState}/>
                            <span className="pcard-main"><span className="pcard-name">{"Test writer" if isToday or curView.startswith("Final") else "Tuner"}</span>
                                <span className="pcard-sub">{curArea if isToday else ("hidden exam" if curView.startswith("Final") else cur.area)}</span></span>
                            <span className="pcard-val">{(str(len(lane0.checklist)) + " checks") if isToday else ("" if curView.startswith("Final") else cur.name)}</span>
                        </div>

                        {[<div key={"a" + str(i)} className="fconn" style={{"gridColumn": "2", "gridRow": str(i + 2)}}>
                            <span className="fv" style={{"top": "50%" if i == 0 else "0", "bottom": "50%" if i == nR - 1 else "0"}}></span>
                            <span className={"fh" + (" live" if studentState(r) == "run" else "")} style={{"left": "50%", "right": "0"}}></span>
                            {(<span className="fh" style={{"left": "0", "right": "50%"}}></span>) if i == midR else None}
                          </div> for (i, r) in enumerate(cur.runs)]}

                        {[<button key={"s" + r.id} className={"pcard pbtn" + (" sel" if sel == group + "|" + str(i) else "") + (" live" if studentState(r) == "run" else "") + ("" if filt == "all" or filt == studentState(r) else " dim")}
                                  style={{"gridColumn": "3", "gridRow": str(i + 2)}} onClick={lambda { pickApp(group, i); }}>
                            <CardIcon state={studentState(r)}/>
                            <span className="pcard-main"><span className="pcard-name">{"Student " + str(i + 1)}</span>
                                <span className="pcard-sub">{money(r.cost) if r.cost else {"run": "building the app", "queue": "waiting", "fail": "failed"}.get(studentState(r), "built")}</span></span>
                            <span className="pcard-val">{(str(r.turns) + " turns") if r.turns else ""}</span>
                          </button> for (i, r) in enumerate(cur.runs)]}

                        {[<div key={"b" + str(i)} className="fconn" style={{"gridColumn": "4", "gridRow": str(i + 2)}}>
                            <span className={"fh" + (" live" if judgeState(r) == "run" else "") + (" dash" if judgeState(r) == "queue" else "")} style={{"left": "0", "right": "0"}}></span>
                          </div> for (i, r) in enumerate(cur.runs)]}

                        {[<button key={"j" + r.id} className={"pcard pbtn" + (" sel" if sel == group + "|" + str(i) else "") + (" live" if judgeState(r) == "run" else "") + ("" if filt == "all" or filt == judgeState(r) else " dim")}
                                  style={{"gridColumn": "5", "gridRow": str(i + 2)}} onClick={lambda { pickApp(group, i); }}>
                            <CardIcon state={judgeState(r)}/>
                            <span className="pcard-main"><span className="pcard-name">{"Judge " + str(i + 1)}</span>
                                <span className="pcard-sub">{money(r.judge_cost) if r.judge_cost else {"run": "using the app", "queue": "after Student " + str(i + 1), "fail": "app did not start"}.get(judgeState(r), "")}</span></span>
                            <span className="pcard-val">{r.score if r.score and judgeState(r) == "done" else ("queued" if judgeState(r) == "queue" else "")}</span>
                          </button> for (i, r) in enumerate(cur.runs)]}

                        {[<div key={"c" + str(i)} className="fconn" style={{"gridColumn": "6", "gridRow": str(i + 2)}}>
                            <span className="fv" style={{"top": "50%" if i == 0 else "0", "bottom": "50%" if i == nR - 1 else "0"}}></span>
                            <span className={"fh" + (" dash" if judgeState(r) == "queue" else "")} style={{"left": "0", "right": "50%"}}></span>
                            {(<span className="fh" style={{"left": "50%", "right": "0"}}></span>) if i == midR else None}
                          </div> for (i, r) in enumerate(cur.runs)]}

                        <div className={"pcard" + (" gapcard" if isToday and lane0.picked else "")} style={{"gridColumn": "7", "gridRow": str(midR + 2)}}>
                            <CardIcon state={"done" if cur.scored else "queue"}/>
                            <span className="pcard-main"><span className="pcard-name">{(str(int(cur.mean * 100)) + "% of checks") if cur.scored else "Result"}</span>
                                <span className="pcard-sub">{((str(cur.full) + " of " + str(nR) + " apps work") + ((" · was " + str(int(lane0.mean * 100)) + "%") if not isToday and curView.startswith("Skill") and lane0.scored else "")) if cur.scored else "waiting"}</span></span>
                            <span className="pcard-val">{"gap" if isToday and lane0.picked else ""}</span>
                        </div>
                    </div>
                  </div>) if mode == "graph" else None}

                {(<div className="tablebox" style={{"marginTop": "12px"}}><AppsTable group={group} runs={cur.runs} checklist={lane0.checklist} sel={sel} onPick={pickApp}/></div>) if mode == "table" else None}

                {(<details className="fold"><summary>What the user asked for</summary><p className="askbox">{lane0.ask}</p></details>) if lane0.ask else None}

                <section className="history">
                    <div className="tabs" role="tablist">
                        <button className={"on" if tab == "activity" else ""} onClick={lambda { tab = "" if tab == "activity" else "activity"; }}>History</button>
                        <button className={"on" if tab == "report" else ""} onClick={lambda { tab = "" if tab == "report" else "report"; }}>Report</button>
                    </div>
                    {(<div className="groups">
                        {[<div key={g} className={"grp" + (" open" if g in openGroups else "")}>
                            <button className="grp-head" aria-expanded={g in openGroups} onClick={lambda { openGroups = [x for x in openGroups if x != g] if g in openGroups else openGroups + [g]; }}>
                                <span className="grp-name">{g}</span>
                                <span className="grp-last"><span className={"res res-" + groups[g][0].tone}>{groups[g][0].text + ((": " + groups[g][0].result) if groups[g][0].result else "")}</span></span>
                                <span className="mono grp-n">{str(len([e for e in groups[g] if e.kind != "divider"])) + " steps"}</span>
                                <span className="mono grp-n">{money(sum([costOf(e.cost) for e in groups[g]]))}</span>
                                <span className="mono grp-t">{groups[g][0].t}</span>
                                <span className="chev" aria-hidden="true">{"−" if g in openGroups else "+"}</span>
                            </button>
                            {(<table className="activity"><tbody>
                                {[<tr key={str(i)}><td className="mono">{e.t}</td><td>{e.text}</td><td><span className={"res res-" + e.tone}>{e.result}</span></td><td className="mono">{e.took}</td><td className="mono">{e.cost}</td></tr> for (i, e) in enumerate(groups[g])]}
                              </tbody></table>) if g in openGroups else None}
                          </div> for g in groupNames]}
                      </div>) if tab == "activity" else None}
                    {(<div style={{"paddingTop": "10px"}}>
                        {(<Markdown text={v.report_md}/>) if v.report_md else (<p className="muted">Not finished yet.</p>)}
                        {(<details className="doc"><summary>Technical notes</summary><Markdown text={v.interventions}/></details>) if v.interventions else None}
                      </div>) if tab == "report" else None}
                </section>
            </div>

            {(<aside className="drawer" aria-label="App details">
                <div className="drawer-head">
                    <div><div className="sp-name">{"App " + str(int(selParts[1]) + 1) + " · " + selParts[0]}</div><div className="sp-role">{appWords(sr)}</div></div>
                    <button onClick={lambda { sel = ""; }}>Close</button>
                </div>
                <dl className="stats">
                    <div className="stat"><dt>Student turns</dt><dd>{str(sr.turns) if sr.turns else str(len(steps))}</dd></div>
                    <div className="stat"><dt>Cost</dt><dd>{money(sr.cost + sr.judge_cost) if sr.cost else "-"}</dd></div>
                    <div className="stat"><dt>Checks passed</dt><dd>{sr.score if sr.score else "-"}</dd></div>
                </dl>
                {(<div><div className="label" style={{"marginTop": "16px"}}>{"Checks the judge failed (" + str(len(fails)) + ")"}</div>
                    <ul className="list">{[<li key={str(i)}><div>{"Check " + c.split("|")[0]}</div><div className="ev">{c.split("|", 2)[2]}</div></li> for (i, c) in enumerate(fails)]}</ul>
                  </div>) if len(fails) > 0 else None}
                {(<p className="small muted" style={{"marginTop": "14px"}}>The judge passed every check.</p>) if len(sr.checks) > 0 and len(fails) == 0 else None}
                <div className="label" style={{"marginTop": "16px"}}>What the student did last</div>
                {(<ol className="list">{[<li key={str(s.n)} className="steprow"><span className="n">{s.n}</span><span className="t">{s.text}</span></li> for s in steps]}</ol>)
                    if len(steps) > 0 else (<p className="small muted">{"Not started yet." if sr.status == "queued" else "Loading..."}</p>)}
                <div className="sp-actions">
                    {(<button className="primary" onClick={lambda { onRun(v.exp, sr.batch, sr.name); }}>Open the full log and files</button>) if sr.status != "queued" and sr.batch else None}
                </div>
              </aside>) if selRow is not None else None}

            {(<div className="modal-back" onClick={lambda { logRef = ""; }}>
                <div className="modal" role="dialog" aria-label="Recent steps" onClick={lambda (e: MouseEvent) { e.stopPropagation(); }}>
                    <div className="modal-head"><strong>{logTitle}</strong><button onClick={lambda { logRef = ""; }}>Close</button></div>
                    <div className="small muted" style={{"padding": "0 16px 8px"}}>{"Latest " + str(len(logSteps)) + " steps, newest first. Updates every 8 s."}</div>
                    <ol className="modal-list">
                        {[<li key={str(i)} className={"steprow" + (" newest" if i == 0 else "")}><span className="n">{len(logSteps) - i}</span><span className="t2">{t}</span></li> for (i, t) in enumerate(reversed(logSteps))]}
                    </ol>
                    {(<p className="small muted" style={{"padding": "0 16px 12px"}}>No steps recorded yet.</p>) if len(logSteps) == 0 else None}
                </div>
              </div>) if logRef else None}
          </div>) if loaded and v.status != "none" else None}
    </div>
}
