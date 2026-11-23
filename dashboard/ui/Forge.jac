"""Watch: one forge run as it happens. Header with controls, stages, totals, one lane per area
(test, students, judges, result) that opens into agent cards, and a side panel for the selected agent."""

import from models { ForgeView, ForgeLane, ForgeRun, ForgeEvent, RunDetail, Step }
import from api { get_forge, forge_control, get_run, get_now_log }
import from .parts { Markdown, money, dur, STEP_NAMES, STEP_TEXT, TEST_WORDS }

"""Status of a student and of its judge, as dot classes and labels."""
def:pub studentState(r: ForgeRun) -> str {
    if r.status == "queued" { return "queue"; }
    if r.status == "running" and r.phase != "judging" { return "run"; }
    if r.status == "failed" { return "fail"; }
    return "done";
}

def:pub judgeState(r: ForgeRun) -> str {
    if r.status == "running" and r.phase == "judging" { return "run"; }
    if r.status == "done" or r.status == "failed" {
        if len(r.checks) > 0 and r.checks[0].startswith("0|") { return "fail"; }
        return "done";
    }
    return "queue";
}

"""Checks passed as a percentage, from a score like "5/9"."""
def:pub pctOf(score: str) -> int {
    parts = score.split("/");
    if len(parts) != 2 or not parts[1] or int(parts[1]) == 0 {
        return 0;
    }
    return int(int(parts[0]) * 100 / int(parts[1]));
}

"""One app's state for its score bar: queue, build, judge, fail, part or full."""
def:pub appState(r: ForgeRun) -> str {
    if r.status == "queued" { return "queue"; }
    if r.status == "running" { return "judge" if r.phase == "judging" else "build"; }
    if r.status == "failed" or (len(r.checks) > 0 and r.checks[0].startswith("0|")) { return "fail"; }
    return "full" if pctOf(r.score) == 100 else "part";
}

def:pub costOf(text: str) -> float {
    t = text.replace("$", "");
    return float(t) if t else 0.0;
}

def:pub testState(lane: ForgeLane) -> str {
    if lane.test_status == "passed" { return "done"; }
    if lane.test_status == "writing" or lane.test_status == "checking" { return "run"; }
    if lane.test_status == "skipped" { return "fail"; }
    return "queue";
}

def:pub ForgePage(exp: str, tick: int, onRun: any, onPick: any) -> JsxElement {
    has v: ForgeView = ForgeView(),
        loaded: bool = False,
        msg: str = "",
        openLanes: list[str] = [],
        sel: str = "",
        view: str = "lanes",
        tab: str = "events",
        detail: RunDetail = RunDetail(),
        detailFor: str = "",
        openGroups: list[str] = [],
        focus: str = "",
        logRef: str = "",
        logTitle: str = "",
        logSteps: list[str] = [];

    async can with [tick, exp] entry {
        v = await get_forge(exp, tick);
        loaded = True;
        if len(openLanes) == 0 and len(v.lanes) > 0 {
            running = [l.area for l in v.lanes if any([r.status == "running" for r in l.runs]) or l.test_status in ["writing", "checking"]];
            openLanes = running[:1] if len(running) > 0 else [v.lanes[0].area];
        }
    }

    async def openLog(ref: str, title: str) {
        logRef = ref;
        logTitle = title;
        logSteps = await get_now_log(v.exp, ref, int(Date.now()));
    }

    async can with [tick] entry {
        if logRef {
            logSteps = await get_now_log(v.exp, logRef, tick);
        }
    }

    async def control(action: str) {
        msg = await forge_control(v.exp, action);
        v = await get_forge(v.exp, int(Date.now()));
    }

    async def pick(key: str, batch: str, name: str) {
        sel = key;
        if batch and name {
            detail = await get_run(v.exp, batch, name, int(Date.now()));
            detailFor = key;
        }
    }

    def toggle(area: str) {
        if area in openLanes {
            openLanes = [a for a in openLanes if a != area];
        } else {
            openLanes = openLanes + [area];
        }
    }

    # Totals over every agent in the lanes (test writer, students, judges).
    states: list[str] = [];
    for l in v.lanes {
        states.append(testState(l));
        for r in l.runs {
            states.append(studentState(r));
            states.append(judgeState(r));
        }
    }
    nDone = len([s for s in states if s == "done"]);
    nRun = len([s for s in states if s == "run"]);
    nFail = len([s for s in states if s == "fail"]);
    nQueue = len([s for s in states if s == "queue"]);
    pct = min(100, int(v.spent * 100 / v.budget)) if v.budget > 0 else 0;

    # The selected agent: "<area>|<kind>|<i>"
    parts = sel.split("|");
    selLane = None;
    for l in v.lanes {
        if len(parts) == 3 and l.area == parts[0] {
            selLane = l;
        }
    }
    selKind = parts[1] if len(parts) == 3 else "";
    selRun = None;
    if selLane is not None and selKind != "tests" {
        idx = int(parts[2]);
        if idx < len(selLane.runs) {
            selRun = selLane.runs[idx];
        }
    }
    steps = [s for s in detail.steps if s.n > 0][-6:] if detailFor == sel else [];
    sl: ForgeLane = selLane if selLane is not None else ForgeLane();
    sr: ForgeRun = selRun if selRun is not None else ForgeRun();

    # Activity grouped by area (newest first inside each group); run-level events go under "engine".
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
    stepNo = len(v.stages);
    for (i, x) in enumerate(v.stages) {
        if x.name == v.stage {
            stepNo = i + 1;
        }
    }
    nL = len(v.lanes);
    mid = (nL - 1) // 2 if nL > 0 else 0;
    flx = [l for l in v.lanes if l.area == focus];
    fl: ForgeLane = flx[0] if len(flx) > 0 else ForgeLane();
    checkText: dict[str, str] = {"0": "the app did not start"};
    for c in fl.checklist {
        bits = c.split(". ", 1);
        if len(bits) == 2 {
            checkText[bits[0]] = bits[1];
        }
    }
    baseScore = [l.mean for l in v.lanes if l.area == v.pick and l.scored];
    ranked = [l for l in v.lanes if l.scored];
    order: list[ForgeLane] = [];
    for l in ranked {
        i = 0;
        while i < len(order) and order[i].mean <= l.mean {
            i += 1;
        }
        order.insert(i, l);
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
                    <div className="meter-track"><div className={"meter-fill" + (" hot" if pct >= 80 else "")} style={{"width": str(pct) + "%"}}></div></div>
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

            {(<div className="modal-back" onClick={lambda { logRef = ""; }}>
                <div className="modal" role="dialog" aria-label="Recent steps" onClick={lambda (e: MouseEvent) { e.stopPropagation(); }}>
                    <div className="modal-head">
                        <strong>{logTitle}</strong>
                        <button onClick={lambda { logRef = ""; }}>Close</button>
                    </div>
                    <div className="small muted" style={{"padding": "0 16px 8px"}}>{"Latest " + str(len(logSteps)) + " steps, newest first. Updates every 8 s."}</div>
                    <ol className="modal-list">
                        {[<li key={str(i)} className={"steprow" + (" newest" if i == 0 else "")}><span className="n">{len(logSteps) - i}</span><span className="t2">{t}</span></li> for (i, t) in enumerate(reversed(logSteps))]}
                    </ol>
                    {(<p className="small muted" style={{"padding": "0 16px 12px"}}>No steps recorded yet.</p>) if len(logSteps) == 0 else None}
                </div>
              </div>) if logRef else None}


            <div className="watch">
                <section className="watch-main" aria-label="Areas">
                    <div className="toolbar">
                        <div className="seg" role="group" aria-label="View">
                            <button className={"on" if view == "lanes" else ""} onClick={lambda { view = "lanes"; }}>Flow</button>
                            <button className={"on" if view == "table" else ""} onClick={lambda { view = "table"; sel = ""; }}>All agents</button>
                        </div>
<span className="legend2">
                            <span><span className="sq sq-full"></span>works</span>
                            <span><span className="sq sq-part"></span>partly</span>
                            <span><span className="sq sq-fail"></span>failed</span>
                            <span><span className="sq sq-run"></span>in progress</span>
                        </span>
                    </div>

                    {(<div>
                      <div className="flowbox">
                        <div className="flow3" style={{"gridTemplateRows": "repeat(" + str(nL) + ", minmax(50px, auto))"}}>
                            <div className="fnode" style={{"gridColumn": "1", "gridRow": str(mid + 1)}}>
                                <span className="fnode-top">{str(nL) + " areas"}</span>
                            </div>
                            {[<div key={"a" + str(i)} className="fconn" style={{"gridColumn": "2", "gridRow": str(i + 1)}}>
                                <span className="fv" style={{"top": "50%" if i == 0 else "0", "bottom": "50%" if i == nL - 1 else "0"}}></span>
                                <span className="fh" style={{"left": "50%", "right": "0"}}></span>
                                {(<span className="fh" style={{"left": "0", "right": "50%"}}></span>) if i == mid else None}
                              </div> for (i, l) in enumerate(v.lanes)]}
                            {[<button key={"t" + l.area} className={"fnode fbtn" + (" sel" if focus == l.area else "")} style={{"gridColumn": "3", "gridRow": str(i + 1)}} title={l.name}
                                      onClick={lambda { focus = l.area; pick(l.area + "|tests|0", "", ""); }}>
                                <span className="fnode-top"><span className={"dot d-" + testState(l)}></span>{l.area}</span>
                                {(<span className="fnode-sub">{"test " + TEST_WORDS.get(l.test_status, l.test_status)}</span>) if l.test_status != "passed" else None}
                              </button> for (i, l) in enumerate(v.lanes)]}
                            {[<div key={"b" + str(i)} className="fconn" style={{"gridColumn": "4", "gridRow": str(i + 1)}}>
                                <span className={"fh" + (" live" if any([r.status == "running" for r in l.runs]) else "")} style={{"left": "0", "right": "0"}}></span>
                              </div> for (i, l) in enumerate(v.lanes)]}
                            {[<button key={"s" + l.area} className={"fnode fbtn" + (" sel" if focus == l.area else "")} style={{"gridColumn": "5", "gridRow": str(i + 1)}} onClick={lambda { focus = l.area; sel = ""; }}
                                      title={", ".join([(r.score if r.score else r.status) for r in l.runs])}>
                                <span className="sqs">{[<span key={r.id} className={"sq sq-" + {"full": "full", "part": "part", "fail": "fail", "build": "run", "judge": "run"}.get(appState(r), "queue")}></span> for r in l.runs]}</span>
                                {(<span className="fnode-sub">{str(len([r for r in l.runs if r.status == "running"])) + " in progress"}</span>) if any([r.status == "running" for r in l.runs]) else None}
                              </button> for (i, l) in enumerate(v.lanes)]}
                            {[<div key={"d" + str(i)} className="fconn" style={{"gridColumn": "6", "gridRow": str(i + 1)}}><span className="fh" style={{"left": "0", "right": "0"}}></span></div> for (i, l) in enumerate(v.lanes)]}
                            {[<button key={"r" + l.area} className={"fnode fbtn" + (" sel" if focus == l.area else "") + (" gap" if l.picked else "")} style={{"gridColumn": "7", "gridRow": str(i + 1)}} onClick={lambda { focus = l.area; sel = ""; }}
                                      title={(str(int(l.mean * 100)) + "% of the judge's checks passed; " + str(l.full) + " of " + str(len(l.runs)) + " apps passed all of them") if l.scored else ""}>
                                {(<span className="fnode-top">{str(int(l.mean * 100)) + "%"}{(<span className="pill pill-needs-you">gap</span>) if l.picked else None}</span>) if l.scored else (<span className="fnode-top muted">{"skipped" if l.test_status == "skipped" else "-"}</span>)}
                              </button> for (i, l) in enumerate(v.lanes)]}
                        </div>
                      </div>

                      {(<div className="fixbox">
                          <div className="fix-title">{"Fixing the gap: " + v.pick}</div>
                          <div className="fix3">
                              {[[<div key={x.area + "a"} className="fnode">
                                    <span className="fnode-top"><span className={"dot " + ("d-run" if x.test_status in ["writing", "checking"] else "d-done")}></span>{x.area}</span>
                                    {(<span className="fnode-sub">{x.test_note if x.test_note else x.name}</span>) if x.test_status in ["writing", "checking"] else None}
                                  </div>,
                                  <div key={x.area + "c"} className="fnode" title={", ".join([(r.score if r.score else r.status) for r in x.runs])}>
                                    <span className="sqs">{[<span key={r.id} className={"sq sq-" + {"full": "full", "part": "part", "fail": "fail", "build": "run", "judge": "run"}.get(appState(r), "queue")}></span> for r in x.runs]}</span>
                                    {(<span className="fnode-sub">{str(len([r for r in x.runs if r.status == "running"])) + " in progress"}</span>) if any([r.status == "running" for r in x.runs]) else None}
                                  </div>,
                                  <div key={x.area + "e"} className="fnode">
                                    {(<span className="fnode-top">{str(int(x.mean * 100)) + "%"}{(<span className="fnode-sub" style={{"fontWeight": "400"}}>{"was " + str(int(baseScore[0] * 100)) + "%"}</span>) if len(baseScore) > 0 and x.area.startswith("Skill") else None}</span>) if x.scored else (<span className="fnode-top muted">-</span>)}
                                  </div>] for x in v.fix_rows]}
                          </div>
                        </div>) if v.pick and len(v.fix_rows) > 0 else None}

                      {(<div className="areadetail">
                          <div className="areadetail-head">
                              <strong>{fl.area}</strong>
                              <span className="muted">{fl.name}</span>
                              <span className="muted" style={{"marginLeft": "auto"}}>{"test: " + str(fl.attempts) + " tries, " + money(fl.cost)}</span>
                          </div>
                          <div className="tablebox">
                              <table>
                                  <thead><tr><th>App</th><th>Student (builds)</th><th>Judge (scores)</th><th>What failed</th><th>Cost</th></tr></thead>
                                  <tbody>
                                      {[<tr key={r.id} className={"clickable" + (" rowsel" if sel == fl.area + "|student|" + str(i) else "")} onClick={lambda { pick(fl.area + "|student|" + str(i), r.batch, r.name); }}>
                                          <td className="mono">{i + 1}</td>
                                          <td><span className={"sq sq-" + {"done": "built", "run": "run", "fail": "fail", "queue": "queue"}.get(studentState(r), "queue")}></span>{" " + ((str(r.turns) + " turns") if studentState(r) == "done" else {"run": "building", "fail": "failed", "queue": "waiting"}.get(studentState(r), ""))}</td>
                                          <td><span className={"sq sq-" + {"full": "full", "part": "part", "fail": "fail", "judge": "run"}.get(appState(r), "queue")}></span>{" " + ((r.score + " checks") if r.score and appState(r) != "fail" else {"judge": "judging", "fail": "app did not start", "build": "waiting", "queue": "waiting"}.get(appState(r), ""))}</td>
                                          <td className="small muted">{(<span className="failtext" title={"; ".join([checkText.get(c.split("|")[0], "item " + c.split("|")[0]) for c in r.checks if c.split("|")[1] != "pass"])}>
                                              {(checkText.get([c.split("|")[0] for c in r.checks if c.split("|")[1] != "pass"][0], "") + ((" (+" + str(len([c for c in r.checks if c.split("|")[1] != "pass"]) - 1) + " more)") if len([c for c in r.checks if c.split("|")[1] != "pass"]) > 1 else ""))}
                                            </span>) if r.status == "done" and len([c for c in r.checks if c.split("|")[1] != "pass"]) > 0 else ("nothing" if r.status == "done" and len(r.checks) > 0 else "")}</td>
                                          <td className="mono">{money(r.cost + r.judge_cost) if r.cost else "-"}</td>
                                        </tr> for (i, r) in enumerate(fl.runs)]}
                                  </tbody>
                              </table>
                          </div>
                        </div>) if focus else None}
                    </div>) if view == "lanes" else None}

                    {(<div className="tablebox" style={{"marginTop": "12px"}}>
                        <table>
                            <thead><tr><th>Area</th><th>Agent</th><th>Status</th><th>Result</th><th>Cost</th></tr></thead>
                            <tbody>
                                {[[<tr key={l.area + "t"}>
                                    <td>{l.area}</td><td>Test writer</td>
                                    <td><span className={"pill pill-" + l.test_status}>{TEST_WORDS.get(l.test_status, l.test_status)}</span></td>
                                    <td>{(str(l.attempts) + " tries, " + str(l.rejected) + " rejected") if l.attempts > 0 else "-"}</td>
                                    <td className="mono">{money(l.cost) if l.cost else "-"}</td>
                                  </tr>] + [<tr key={r.id} className={"clickable" if r.status == "done" else ""} onClick={lambda { if r.status == "done" { onRun(v.exp, r.batch, r.name); } }}>
                                    <td>{l.area}</td><td>{"Student " + str(i + 1)}</td>
                                    <td><span className={"pill pill-" + r.status}>{r.phase if r.status == "running" else ("not started" if r.status == "queued" else r.status)}</span></td>
                                    <td>{(str(r.turns) + " turns") if r.turns else "-"}</td>
                                    <td className="mono">{money(r.cost) if r.cost else "-"}</td>
                                  </tr> for (i, r) in enumerate(l.runs)] + [<tr key={r.id + "j"}>
                                    <td>{l.area}</td><td>{"Judge " + str(i + 1)}</td>
                                    <td><span className={"pill pill-" + {"done": "done", "run": "running", "fail": "failed", "queue": "queued"}.get(judgeState(r), "queued")}>{{"done": "done", "run": "using the app", "fail": "app did not start", "queue": "not started"}.get(judgeState(r), "")}</span></td>
                                    <td>{(r.score + " checks passed") if r.score else "-"}</td>
                                    <td className="mono">{money(r.judge_cost) if r.judge_cost else "-"}</td>
                                  </tr> for (i, r) in enumerate(l.runs)] for l in v.lanes]}
                            </tbody>
                        </table>
                      </div>) if view == "table" else None}

                    <div className="tabs" role="tablist">
                        <button className={"on" if tab == "events" else ""} onClick={lambda { tab = "events"; }}>Activity</button>
                        <button className={"on" if tab == "tuning" else ""} onClick={lambda { tab = "tuning"; }}>{"New skill" + ((": " + v.pick) if v.pick else "")}</button>
                        <button className={"on" if tab == "report" else ""} onClick={lambda { tab = "report"; }}>Report</button>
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
                            {(<table className="activity">
                                <tbody>
                                    {[<tr key={str(i)}>
                                        <td className="mono">{e.t}</td>
                                        <td>{e.text}</td>
                                        <td><span className={"res res-" + e.tone}>{e.result}</span></td>
                                        <td className="mono">{e.took}</td>
                                        <td className="mono">{e.cost}</td>
                                      </tr> for (i, e) in enumerate(groups[g])]}
                                </tbody>
                              </table>) if g in openGroups else None}
                          </div> for g in groupNames]}
                      </div>) if tab == "events" else None}
                    {(<div style={{"paddingTop": "10px"}}>
                        {(<p className="muted">No skill written yet.</p>) if len(v.versions) == 0 else None}
                        {(<div className="tablebox"><table>
                            <thead><tr><th>Version</th><th>Words</th><th>Fully working</th><th>Mean</th><th>Skill loaded</th></tr></thead>
                            <tbody>{[<tr key={x.version}><td>{x.version}{(<span className="pill pill-done" style={{"marginLeft": "6px"}}>best</span>) if x.best else None}</td>
                                <td className="mono">{x.words}</td><td className="mono">{str(x.full) + "/" + str(x.runs)}</td>
                                <td className="mono">{str(int(x.mean * 100)) + "%"}</td><td className="mono">{str(x.loaded) + "/" + str(x.runs)}</td></tr> for x in v.versions]}</tbody>
                          </table></div>) if len(v.versions) > 0 else None}
                      </div>) if tab == "tuning" else None}
                    {(<div style={{"paddingTop": "10px"}}>
                        {(<Markdown text={v.report_md}/>) if v.report_md else (<p className="muted">Not finished yet.</p>)}
                        {(<details className="doc"><summary>Technical notes</summary><Markdown text={v.interventions}/></details>) if v.interventions else None}
                      </div>) if tab == "report" else None}
                </section>

                {(<aside className="watch-side" aria-label="Selected agent">
                    <div style={{"textAlign": "right"}}><button onClick={lambda { sel = ""; }}>Close</button></div>


                    {(<div>
                        <div className="sp-head">
                            <span className={"dot d-" + testState(sl)} style={{"width": "14px", "height": "14px"}}></span>
                            <div style={{"flex": "1"}}><div className="sp-name">Test writer</div><div className="sp-role">{sl.area}</div></div>
                            <span className={"pill pill-" + sl.test_status}>{TEST_WORDS.get(sl.test_status, sl.test_status)}</span>
                        </div>
                        <dl className="stats">
                            <div className="stat"><dt>Tries</dt><dd>{sl.attempts}</dd></div>
                            <div className="stat"><dt>Rejected</dt><dd>{sl.rejected}</dd></div>
                            <div className="stat"><dt>Cost</dt><dd>{money(sl.cost) if sl.cost else "-"}</dd></div>
                        </dl>
                        {(<div className="notice" style={{"marginTop": "8px"}}><span>{sl.gate_note}</span></div>) if sl.gate_note and sl.gate_note != "passed" and sl.test_status != "passed" else None}
                        {(<details className="fold"><summary>The request</summary><p className="askbox">{sl.ask}</p></details>) if sl.ask else None}
                        {(<details className="fold"><summary>{"Checklist (" + str(len(sl.checklist)) + ")"}</summary>
                            <ol className="list">{[<li key={str(i)} className="small">{c}</li> for (i, c) in enumerate(sl.checklist)]}</ol></details>) if len(sl.checklist) > 0 else None}
                        <div className="sp-actions"><a className="btnlink" href={"#/area/forge-" + sl.area}>Test files</a></div>
                      </div>) if selLane is not None and selKind == "tests" else None}

                    {(<div>
                        <div className="sp-head">
                            <span className={"dot d-" + studentState(sr)} style={{"width": "14px", "height": "14px"}}></span>
                            <div style={{"flex": "1"}}><div className="sp-name">{"App " + str(int(parts[2]) + 1)}</div><div className="sp-role">{sl.area + " · built by a student, scored by a judge"}</div></div>
                            <span className={"pill pill-" + sr.status}>{sr.phase if sr.status == "running" else sr.status}</span>
                        </div>
                        <dl className="stats">
                            <div className="stat"><dt>Turns</dt><dd>{str(sr.turns) if sr.turns else str(len(steps))}</dd></div>
                            <div className="stat"><dt>Cost</dt><dd>{money(sr.cost) if sr.cost else "-"}</dd></div>
                            <div className="stat"><dt>Judge</dt><dd>{sr.score if sr.score else "-"}</dd></div>
                        </dl>
                        <div className="label" style={{"marginTop": "14px"}}>Latest steps</div>
                        {(<ol className="list">{[<li key={str(s.n)} className="steprow"><span className="n">{s.n}</span><span className="t">{s.text}</span></li> for s in steps]}</ol>)
                            if len(steps) > 0 else (<p className="small muted">{"Not started yet." if sr.status == "queued" else "Loading..."}</p>)}
                        {(<div><div className="label" style={{"marginTop": "14px"}}>{"Judge: " + sr.score + " checks"}</div>
                            <ul className="list">{[<li key={str(i)}>
                                <div className="check">
                                    <span className={"pill " + ("pill-pass" if c.split("|")[1] == "pass" else "pill-fail")} style={{"minWidth": "40px", "justifyContent": "center"}}>{"Pass" if c.split("|")[1] == "pass" else "Fail"}</span>
                                    <div><div>{"Item " + c.split("|")[0]}</div>{(<div className="ev">{c.split("|", 2)[2]}</div>) if c.split("|")[1] != "pass" else None}</div>
                                </div>
                              </li> for (i, c) in enumerate(sr.checks) if c.split("|")[1] != "pass"]}</ul>
                            {(<p className="small muted">Every check passed.</p>) if len([c for c in sr.checks if c.split("|")[1] != "pass"]) == 0 else None}
                          </div>) if len(sr.checks) > 0 else None}
                        <div className="sp-actions">
                            {(<button className="primary" onClick={lambda { onRun(v.exp, sr.batch, sr.name); }}>Open full log</button>) if sr.status != "queued" else None}
                        </div>
                      </div>) if selRun is not None and selKind == "student" else None}

                    {(<div>
                        <div className="sp-head">
                            <span className={"dot d-" + judgeState(sr)} style={{"width": "14px", "height": "14px"}}></span>
                            <div style={{"flex": "1"}}><div className="sp-name">{"Judge " + str(int(parts[2]) + 1)}</div><div className="sp-role">{sl.area + " · uses the app"}</div></div>
                            <span className="pill">{sr.score if sr.score else judgeState(sr)}</span>
                        </div>
                        <dl className="stats">
                            <div className="stat"><dt>Checks</dt><dd>{sr.score if sr.score else "-"}</dd></div>
                            <div className="stat"><dt>Cost</dt><dd>{money(sr.judge_cost) if sr.judge_cost else "-"}</dd></div>
                            <div className="stat"><dt>Build</dt><dd>{sr.build_ok if sr.build_ok else "-"}</dd></div>
                        </dl>
                        <div className="label" style={{"marginTop": "14px"}}>Checklist</div>
                        {(<ul className="list">{[<li key={str(i)}>
                            <div className="check">
                                <span className={"pill " + ("pill-pass" if c.split("|")[1] == "pass" else "pill-fail")} style={{"minWidth": "40px", "justifyContent": "center"}}>{"Pass" if c.split("|")[1] == "pass" else "Fail"}</span>
                                <div><div>{"Item " + c.split("|")[0]}</div>{(<div className="ev">{c.split("|", 2)[2]}</div>) if c.split("|")[1] != "pass" else None}</div>
                            </div>
                          </li> for (i, c) in enumerate(sr.checks)]}</ul>) if len(sr.checks) > 0 else (<p className="small muted">The judge runs after the student finishes.</p>)}
                      </div>) if selRun is not None and selKind == "judge" else None}
                </aside>) if selLane is not None else None}
            </div>
          </div>) if loaded and v.status != "none" else None}
    </div>
}
