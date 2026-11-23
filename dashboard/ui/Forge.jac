"""Live run: one forge run at two zoom levels, in one card style.

  Level 1: the eight steps of the run as connected cards, each with its status and one number.
  Level 2: the selected step. Steps that run agents on apps show a pipeline
           (writer -> students -> judges -> result); the others show what they produced.

A student or judge card opens a drawer with what the student did and which checks failed.
"""

import from models { ForgeView, ForgeLane, ForgeRun, ForgeEvent, RunDetail, Step }
import from api { get_forge, forge_control, get_run, get_now_log }
import from .parts { Markdown, money, dur, STEP_NAMES, STEP_TEXT, TEST_WORDS }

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

def:pub appWords(r: ForgeRun) -> str {
    if judgeState(r) == "fail" { return "the app did not start"; }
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
def:pub Pipeline(first: str, wName: str, wSub: str, wVal: str, wState: str, row: ForgeLane, group: str, sel: str, filt: str, onPick: any, resSub: str, gap: bool) -> JsxElement {
    nR = len(row.runs);
    midR = (nR - 1) // 2 if nR > 0 else 0;
    <div className="pipebox">
        <div className="pipe" style={{"gridTemplateRows": "26px repeat(" + str(max(nR, 1)) + ", 62px)"}}>
            <div className="pipe-h" style={{"gridColumn": "1"}}><span>{first}</span><span className="mono">{"1/1" if wState == "done" else "0/1"}</span></div>
            <div className="pipe-h" style={{"gridColumn": "3"}}><span>Students</span><span className="mono">{str(len([r for r in row.runs if studentState(r) == "done"])) + "/" + str(nR)}</span></div>
            <div className="pipe-h" style={{"gridColumn": "5"}}><span>Judges</span><span className="mono">{str(len([r for r in row.runs if judgeState(r) == "done"])) + "/" + str(nR)}</span></div>
            <div className="pipe-h" style={{"gridColumn": "7"}}><span>Result</span><span className="mono">{"1/1" if row.scored else "0/1"}</span></div>

            <div style={{"gridColumn": "1", "gridRow": str(midR + 2)}}><Card state={wState} name={wName} sub={wSub} val={wVal}/></div>

            {[<div key={"a" + str(i)} className="fconn" style={{"gridColumn": "2", "gridRow": str(i + 2)}}>
                <span className="fv" style={{"top": "50%" if i == 0 else "0", "bottom": "50%" if i == nR - 1 else "0"}}></span>
                <span className={"fh" + (" live" if studentState(r) == "run" else "")} style={{"left": "50%", "right": "0"}}></span>
                {(<span className="fh" style={{"left": "0", "right": "50%"}}></span>) if i == midR else None}
              </div> for (i, r) in enumerate(row.runs)]}

            {[<button key={"s" + r.id} className={"pcard pbtn" + (" sel" if sel == group + "|" + str(i) else "") + (" live" if studentState(r) == "run" else "") + ("" if filt == "all" or filt == studentState(r) else " dim")}
                      style={{"gridColumn": "3", "gridRow": str(i + 2)}} onClick={lambda { onPick(group, i); }}>
                <CardIcon state={studentState(r)}/>
                <span className="pcard-main"><span className="pcard-name">{"Student " + str(i + 1)}</span>
                    <span className="pcard-sub">{money(r.cost) if r.cost else {"run": "building the app", "queue": "waiting", "fail": "failed"}.get(studentState(r), "built")}</span></span>
                <span className="pcard-val">{(str(r.turns) + " turns") if r.turns else ""}</span>
              </button> for (i, r) in enumerate(row.runs)]}

            {[<div key={"b" + str(i)} className="fconn" style={{"gridColumn": "4", "gridRow": str(i + 2)}}>
                <span className={"fh" + (" live" if judgeState(r) == "run" else "") + (" dash" if judgeState(r) == "queue" else "")} style={{"left": "0", "right": "0"}}></span>
              </div> for (i, r) in enumerate(row.runs)]}

            {[<button key={"j" + r.id} className={"pcard pbtn" + (" sel" if sel == group + "|" + str(i) else "") + (" live" if judgeState(r) == "run" else "") + ("" if filt == "all" or filt == judgeState(r) else " dim")}
                      style={{"gridColumn": "5", "gridRow": str(i + 2)}} onClick={lambda { onPick(group, i); }}>
                <CardIcon state={judgeState(r)}/>
                <span className="pcard-main"><span className="pcard-name">{"Judge " + str(i + 1)}</span>
                    <span className="pcard-sub">{money(r.judge_cost) if r.judge_cost else {"run": "using the app", "queue": "after Student " + str(i + 1), "fail": "app did not start"}.get(judgeState(r), "")}</span></span>
                <span className="pcard-val">{r.score if r.score and judgeState(r) == "done" else ("queued" if judgeState(r) == "queue" else "")}</span>
              </button> for (i, r) in enumerate(row.runs)]}

            {[<div key={"c" + str(i)} className="fconn" style={{"gridColumn": "6", "gridRow": str(i + 2)}}>
                <span className="fv" style={{"top": "50%" if i == 0 else "0", "bottom": "50%" if i == nR - 1 else "0"}}></span>
                <span className={"fh" + (" dash" if judgeState(r) == "queue" else "")} style={{"left": "0", "right": "50%"}}></span>
                {(<span className="fh" style={{"left": "50%", "right": "0"}}></span>) if i == midR else None}
              </div> for (i, r) in enumerate(row.runs)]}

            <div style={{"gridColumn": "7", "gridRow": str(midR + 2)}}>
                <Card state={"done" if row.scored else "queue"} name={(str(int(row.mean * 100)) + "% of checks") if row.scored else "Result"}
                      sub={((str(row.full) + " of " + str(nR) + " apps work") + resSub) if row.scored else "waiting"} val={"gap" if gap else ""} extra={"gapcard" if gap else ""}/>
            </div>
        </div>
    </div>
}

"""The apps of one pipeline as a table, one line each."""
def:pub AppsTable(group: str, runs: list[ForgeRun], sel: str, onPick: any) -> JsxElement {
    <div className="tablebox" style={{"marginTop": "12px"}}>
        <table>
            <thead><tr><th>App</th><th>Student</th><th>Judge</th><th>Cost</th></tr></thead>
            <tbody>
                {[<tr key={r.id} className={"clickable" + (" rowsel" if sel == group + "|" + str(i) else "")} onClick={lambda { onPick(group, i); }}>
                    <td className="mono">{i + 1}</td>
                    <td>{(str(r.turns) + " turns") if r.turns else {"run": "building", "queue": "waiting", "fail": "failed"}.get(studentState(r), "built")}</td>
                    <td>{appWords(r)}</td>
                    <td className="mono">{money(r.cost + r.judge_cost) if r.cost else "-"}</td>
                  </tr> for (i, r) in enumerate(runs)]}
            </tbody>
        </table>
    </div>
}

def:pub ForgePage(exp: str, tick: int, onRun: any, onPick: any) -> JsxElement {
    has v: ForgeView = ForgeView(),
        loaded: bool = False,
        msg: str = "",
        selStep: str = "",
        selArea: str = "",
        selView: str = "",
        sel: str = "",
        filt: str = "all",
        mode: str = "graph",
        detail: RunDetail = RunDetail(),
        detailFor: str = "",
        showHistory: bool = False,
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

    names = [s.name for s in v.stages];
    statusOf = {s.name: s.status for s in v.stages};
    step = selStep if selStep in names else (v.stage if v.stage in names else (names[0] if len(names) > 0 else ""));
    stepNo = (names.index(v.stage) + 1) if v.stage in names else len(names);

    picked = [l for l in v.lanes if l.area == v.pick];
    base: ForgeLane = picked[0] if len(picked) > 0 else ForgeLane();
    skillRows = [x for x in v.fix_rows if x.area.startswith("Skill")];
    examRows = [x for x in v.fix_rows if x.area == "Hidden exam"];
    finalRows = [x for x in v.fix_rows if x.area.startswith("Final exam")];
    bestRows = [x for x in skillRows if x.area.replace("Skill ", "") in [b.version for b in v.versions if b.best]];
    ready = len([l for l in v.lanes if l.test_status == "passed"]);
    tried = len([l for l in v.lanes if l.scored]);
    means = [int(l.mean * 100) for l in v.lanes if l.scored];
    examWords = (examRows[0].test_note if examRows[0].test_note else "ready") if len(examRows) > 0 else "";
    scoredSkills = [x for x in skillRows if x.scored];
    finalScored = [x for x in finalRows if x.scored];

    # One number per step, for its card.
    keyNo = {
        "discover": (str(v.areas_total) + " found") if v.areas_total else "",
        "tests": (str(ready) + " of " + str(len(v.lanes)) + " ready") if len(v.lanes) > 0 else "",
        "probe": ((str(min(means)) + "-" + str(max(means)) + "%") if tried == len(v.lanes) and len(means) > 0 else (str(tried) + " of " + str(len(v.lanes)) + " tried")) if len(v.lanes) > 0 and statusOf.get("probe", "") != "waiting" else "",
        "pick": v.pick,
        "exam": examWords.replace("hidden test, ", "").replace("test writer is ", "").replace("a judge is ", ""),
        "tune": ((bestRows[0].area.replace("Skill ", "") + ": " + str(int(bestRows[0].mean * 100)) + "%") if len(bestRows) > 0 and bestRows[0].scored else (str(len(skillRows)) + " version" + ("" if len(skillRows) == 1 else "s"))) if len(skillRows) > 0 else "",
        "final": (" vs ".join([str(int(x.mean * 100)) + "%" for x in finalRows if x.scored])) if len(finalScored) > 0 else "",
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
    curFinal = selView if selView in finalKeys else (finalKeys[-1] if len(finalKeys) > 0 else "");
    finalRow: ForgeLane = rowsByKey[curFinal] if curFinal in rowsByKey else ForgeLane();
    writing = [x for x in skillRows if x.test_status == "writing"];

    selParts = sel.split("|");
    selRow = rowsByKey.get(selParts[0]) if len(selParts) == 2 else None;
    sr: ForgeRun = selRow.runs[int(selParts[1])] if selRow is not None and int(selParts[1]) < len(selRow.runs) else ForgeRun();
    steps = [s for s in detail.steps if s.n > 0][-6:] if detailFor == sel else [];
    fails = [c for c in sr.checks if c.split("|")[1] != "pass"];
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
                    <h1>{"Forge: " + v.exp}</h1>{" "}
                    <span className={"pill pill-" + v.status}><span className={"dot " + ("d-run" if v.status == "running" else ("d-warn" if v.status == "paused" else "d-queue"))}></span>{v.status}</span>
                    <div className="topbar-sub">{("Step " + str(stepNo) + " of " + str(len(names)) + " · " + STEP_NAMES.get(v.stage, v.stage)) if v.stage else ""}</div>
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
                              onClick={lambda { selStep = s.name; selView = ""; sel = ""; }}>
                        <span className="scard-top"><CardIcon state={{"done": "done", "running": "run"}.get(s.status, "queue")}/><span className="scard-n mono">{i + 1}</span></span>
                        <span className="scard-name">{STEP_NAMES.get(s.name, s.name)}</span>
                        <span className="scard-key">{keyNo.get(s.name, "")}</span>
                      </button> for (i, s) in enumerate(v.stages)]}
                </div>

                <div className="stepview">
                    <div className="stepview-head">
                        <h2>{str(names.index(step) + 1 if step in names else 0) + ". " + STEP_NAMES.get(step, step)}</h2>
                        <span className="muted">{STEP_TEXT.get(step, "")}</span>
                    </div>

                    {(<div className="tablebox"><table>
                        <thead><tr><th>Area</th><th>What a user wants</th><th>Covered by a skill today</th><th>In this run</th></tr></thead>
                        <tbody>{[<tr key={x}><td className="mono">{x.split("|")[0]}</td><td>{x.split("|")[1]}</td><td>{x.split("|")[2] if x.split("|")[2] else "no"}</td>
                            <td>{(<span className="pill pill-running">tested</span>) if x.split("|")[3] else (<span className="muted">{"already covered" if x.split("|")[2] else ("not visible in a web app" if not x.split("|")[4] else "next run")}</span>)}</td></tr> for x in v.areas_all]}</tbody>
                      </table></div>) if step == "discover" else None}

                    {(<div className="pipebox"><div className="rowpipe">
                        <div className="pipe-h" style={{"gridColumn": "1"}}><span>Area</span></div><div className="pipe-h" style={{"gridColumn": "3"}}><span>Test writer</span></div><div className="pipe-h" style={{"gridColumn": "5"}}><span>Judge checks the test</span></div>
                        {[[<div key={l.area + "n"} className="rowpipe-name"><strong>{l.area}</strong></div>,
                           <div key={l.area + "x"} className="fconn"><span className="fh" style={{"left": "0", "right": "0"}}></span></div>,
                           <Card key={l.area + "w"} state={{"passed": "done", "writing": "run", "checking": "done", "skipped": "done"}.get(l.test_status, "queue")} name="Test writer"
                                 sub={money(l.cost) if l.cost else ("writing" if l.test_status == "writing" else "waiting")} val={(str(l.attempts) + (" try" if l.attempts == 1 else " tries")) if l.attempts else ""} extra={"live" if l.test_status == "writing" else ""}/>,
                           <div key={l.area + "y"} className="fconn"><span className={"fh" + (" live" if l.test_status == "checking" else (" dash" if l.test_status in ["waiting", "writing"] else ""))} style={{"left": "0", "right": "0"}}></span></div>,
                           <Card key={l.area + "g"} state={{"passed": "done", "checking": "run", "skipped": "fail"}.get(l.test_status, "queue")}
                                 name={{"passed": "Test accepted", "checking": "Checking", "skipped": "Test rejected, area skipped"}.get(l.test_status, "Waiting")}
                                 sub={"working app passes, broken apps are caught" if l.test_status == "passed" else (l.gate_note if l.gate_note and l.gate_note != "passed" else "")}
                                 val={(str(l.rejected) + " rejected") if l.rejected else ""} extra={"live" if l.test_status == "checking" else ""}/>] for l in v.lanes]}
                      </div></div>) if step == "tests" else None}

                    {(<div>
                        <div className="areatabs" role="tablist" aria-label="Areas">
                            {[<button key={l.area} role="tab" aria-selected={l.area == curArea} className={"areatab" + (" on" if l.area == curArea else "")} onClick={lambda { selArea = l.area; sel = ""; }}>
                                <span className={"dot " + ("d-run" if l.area in busy else ("d-done" if l.scored else "d-queue"))}></span>
                                <span className="areatab-name">{l.area}</span>
                                <span className="areatab-n mono">{(str(int(l.mean * 100)) + "%") if l.scored else ""}</span>
                              </button> for l in v.lanes]}
                        </div>
                        <div className="toolbar" style={{"marginTop": "12px"}}>
                            <div className="seg" role="group" aria-label="View">
                                <button className={"on" if mode == "graph" else ""} onClick={lambda { mode = "graph"; }}>Graph</button>
                                <button className={"on" if mode == "table" else ""} onClick={lambda { mode = "table"; }}>Table</button>
                            </div>
                            {[<button key={f[0]} className={"fchip" + (" on" if filt == f[0] else "")} onClick={lambda { filt = f[0]; }}>{f[1]}</button>
                              for f in [["all", "All"], ["run", "Running"], ["done", "Done"], ["queue", "Waiting"]]]}
                        </div>
                        {(<Pipeline first="Test" wName="Test" wSub={curArea} wVal={str(len(lane0.checklist)) + " checks"} wState={"done" if lane0.test_status == "passed" else "queue"}
                                    row={lane0} group={curArea} sel={sel} filt={filt} onPick={pickApp} resSub="" gap={False}/>) if mode == "graph" else (<AppsTable group={curArea} runs={lane0.runs} sel={sel} onPick={pickApp}/>)}
                        {(<details className="fold"><summary>What the user asked for</summary><p className="askbox">{lane0.ask}</p></details>) if lane0.ask else None}
                      </div>) if step == "probe" else None}

                    {(<div className="tablebox"><table>
                        <thead><tr><th>Area</th><th>Checks passed with today's skills</th><th>Apps that fully work</th><th></th></tr></thead>
                        <tbody>{[<tr key={l.area}>
                            <td><strong>{l.area}</strong></td>
                            <td><span className="scorebar"><span className="scorebar-track"><span className={"scorebar-fill" + (" warn" if l.picked else "")} style={{"width": str(int(l.mean * 100)) + "%"}}></span></span><span className="mono scorebar-n">{(str(int(l.mean * 100)) + "%") if l.scored else "-"}</span></span></td>
                            <td className="mono">{(str(l.full) + " of " + str(len(l.runs))) if l.scored else "-"}</td>
                            <td>{(<span className="pill pill-needs-you">lowest: picked</span>) if l.picked else None}</td>
                          </tr> for l in sorted_areas]}</tbody>
                      </table></div>) if step == "pick" else None}

                    {(<div className="pipebox"><div className="rowpipe">
                        <div className="pipe-h" style={{"gridColumn": "1"}}><span>Area</span></div><div className="pipe-h" style={{"gridColumn": "3"}}><span>Test writer</span></div><div className="pipe-h" style={{"gridColumn": "5"}}><span>Judge checks the test</span></div>
                        <div className="rowpipe-name"><strong>{v.pick if v.pick else "-"}</strong></div>
                        <div className="fconn"><span className="fh" style={{"left": "0", "right": "0"}}></span></div>
                        <Card state={"run" if "writing" in examWords else ("queue" if not examWords else "done")} name="Test writer" sub="a second, hidden test" val="" extra={"live" if "writing" in examWords else ""}/>
                        <div className="fconn"><span className={"fh" + (" live" if "checking" in examWords else "")} style={{"left": "0", "right": "0"}}></span></div>
                        <Card state={"run" if "checking" in examWords else ("done" if "ready" in examWords else "queue")} name={"Exam accepted" if "ready" in examWords else ("Checking" if "checking" in examWords else "Waiting")}
                              sub={"hidden from the tuner" if "ready" in examWords else ""} val="" extra={"live" if "checking" in examWords else ""}/>
                      </div></div>) if step == "exam" else None}

                    {(<div>
                        {(<p className="muted">Starts once the lowest area is picked.</p>) if len(skillRows) == 0 else None}
                        {(<div className="seg viewtabs" role="tablist">
                            {[<button key={k} className={"on" if k == curTune else ""} onClick={lambda { selView = k; sel = ""; }}>{k + ((": " + str(int(rowsByKey[k].mean * 100)) + "%") if rowsByKey[k].scored else "")}</button> for k in tuneKeys]}
                          </div>) if len(tuneKeys) > 0 else None}
                        {(<p className="small" style={{"color": "var(--run-ink)"}}>{"The tuner is writing " + writing[0].area + "."}</p>) if len(writing) > 0 else None}
                        {(<Pipeline first="Skill" wName="Tuner" wSub={curTune} wVal={tuneRow.name} wState="done" row={tuneRow} group={curTune} sel={sel} filt="all" onPick={pickApp}
                                    resSub={(" · was " + str(int(base.mean * 100)) + "%") if base.scored else ""} gap={False}/>) if curTune else None}
                        {(<p className="small muted"><a href="#/skills">Read the skill</a>{" · same request and checklist as step 3"}</p>) if curTune else None}
                      </div>) if step == "tune" else None}

                    {(<div>
                        {(<p className="muted">Starts when the hidden exam is ready.</p>) if len(finalRows) == 0 else None}
                        {(<div className="seg viewtabs" role="tablist">
                            {[<button key={k} className={"on" if k == curFinal else ""} onClick={lambda { selView = k; sel = ""; }}>{k.replace("Final exam: ", "").replace("today's skills", "Today's skills").replace("new skill", "New skill") + ((": " + str(int(rowsByKey[k].mean * 100)) + "%") if rowsByKey[k].scored else "")}</button> for k in finalKeys]}
                          </div>) if len(finalKeys) > 0 else None}
                        {(<Pipeline first="Exam" wName="Hidden exam" wSub={v.pick} wVal="" wState="done" row={finalRow} group={curFinal} sel={sel} filt="all" onPick={pickApp} resSub="" gap={False}/>) if curFinal else None}
                      </div>) if step == "final" else None}

                    {(<div>
                        {(<div className="notice"><span className="pill pill-open">Needs you</span><span>One decision is waiting: add the new skill to the package?</span><a className="btnlink" href="#/decisions">Open the decision</a></div>) if statusOf.get("report", "") == "done" else None}
                        {(<div className="card" style={{"marginTop": "12px"}}><Markdown text={v.report_md}/></div>) if v.report_md else (<p className="muted">The report is written when the final exam finishes.</p>)}
                        {(<details className="doc"><summary>Technical notes</summary><Markdown text={v.interventions}/></details>) if v.interventions else None}
                      </div>) if step == "report" else None}
                </div>

                <section className="history">
                    <button onClick={lambda { showHistory = not showHistory; }}>{"Hide history" if showHistory else "Show history"}</button>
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
                      </div>) if showHistory else None}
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
