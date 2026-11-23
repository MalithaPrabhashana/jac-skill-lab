"""Watch: one forge run as it happens. Header with controls, stages, totals, one lane per area
(test, students, judges, result) that opens into agent cards, and a side panel for the selected agent."""

import from models { ForgeView, ForgeLane, ForgeRun, ForgeEvent, RunDetail, Step }
import from api { get_forge, forge_control, get_run }
import from .parts { Markdown, money, STEP_NAMES, STEP_TEXT, TEST_WORDS }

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
        detailFor: str = "";

    async can with [tick, exp] entry {
        v = await get_forge(exp, tick);
        loaded = True;
        if len(openLanes) == 0 and len(v.lanes) > 0 {
            running = [l.area for l in v.lanes if any([r.status == "running" for r in l.runs]) or l.test_status in ["writing", "checking"]];
            openLanes = running[:1] if len(running) > 0 else [v.lanes[0].area];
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

    <div>
        {(<p className="page muted">Loading...</p>) if not loaded else None}
        {(<p className="page muted">No forge runs yet. Start one with python3 lab/forge.py &lt;name&gt;.</p>) if loaded and v.status == "none" else None}
        {(<div>
            <div className="topbar">
                <div className="topbar-title">
                    <h1>{"Forge: " + v.exp}</h1>{" "}
                    <span className={"pill pill-" + v.status}><span className={"dot " + ("d-run" if v.status == "running" else ("d-warn" if v.status == "paused" else "d-queue"))}></span>{v.status}</span>
                    <div className="topbar-sub">{((STEP_NAMES.get(v.stage, v.stage) + " · ") if v.stage else "") + str(v.runs_per) + " " + v.student + " student agents per area"}</div>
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

            <ol className="stages" aria-label="Stages">
                {[<li key={s.name} className={"stage stage-" + s.status} title={STEP_TEXT.get(s.name, "")}>
                    <span className={"dot " + ("d-done" if s.status == "done" else ("d-run" if s.status == "running" else "d-queue"))}></span>{str(i + 1) + ". " + STEP_NAMES.get(s.name, s.name)}
                  </li> for (i, s) in enumerate(v.stages)]}
            </ol>

            <section className="totals" aria-label="Agent totals">
                <div className="totals-row">
                    <strong>{"Planned work: " + str(len(states)) + " agent jobs"}</strong>
                    <span><span className="dot d-done"></span>Finished <b>{nDone}</b></span>
                    <span><span className="dot d-run"></span>Running now <b>{nRun}</b></span>
                    <span><span className="dot d-fail"></span>Gave up <b>{nFail}</b></span>
                    <span><span className="dot d-queue"></span>Not started <b>{nQueue}</b></span>
                    {(<span className="warnchip">{str(v.rejected_total) + " test attempt" + ("s" if v.rejected_total != 1 else "") + " rejected and redone"}</span>) if v.rejected_total > 0 else None}
                    {(<span className="warnchip">{str(v.restarts) + " engine restart" + ("s" if v.restarts != 1 else "")}</span>) if v.restarts > 0 else None}
                </div>
                <div className="stackbar" aria-hidden="true">
                    <span style={{"flex": str(nDone) + " 1 0", "background": "var(--good)"}}></span>
                    <span style={{"flex": str(nRun) + " 1 0", "background": "var(--run)"}}></span>
                    <span style={{"flex": str(nFail) + " 1 0", "background": "var(--bad)"}}></span>
                    <span style={{"flex": str(nQueue) + " 1 0", "background": "var(--line2)"}}></span>
                </div>
            </section>

            <div className="watch">
                <section className="watch-main" aria-label="Areas">
                    <div className="toolbar">
                        <div className="seg" role="group" aria-label="View">
                            <button className={"on" if view == "lanes" else ""} onClick={lambda { view = "lanes"; }}>By area</button>
                            <button className={"on" if view == "table" else ""} onClick={lambda { view = "table"; sel = ""; }}>All agents</button>
                        </div>
                        {(<button onClick={lambda { openLanes = [l.area for l in v.lanes] if len(openLanes) < len(v.lanes) else []; }}>
                            {"Collapse all" if len(openLanes) == len(v.lanes) and len(v.lanes) > 0 else "Expand all"}
                        </button>) if view == "lanes" else None}
                        <span className="small muted">Each area gets a test, then 3 student agents build the app and 3 judge agents use it.</span>
                    </div>

                    {(<div className="lanes">
                        <div className="lane-grid lane-head"><span>Area</span><span>Its test</span><span>Students (build the app)</span><span>Judges (use the app)</span><span>How the apps did</span><span></span></div>
                        {[<div key={l.area} className={"lane" + (" open" if l.area in openLanes else "")}>
                            <div className="lane-grid lane-row" role="button" tabIndex={0} aria-expanded={l.area in openLanes} onClick={lambda { toggle(l.area); }}>
                                <span style={{"minWidth": "0"}}>
                                    <span className="lane-name">{l.area}</span>
                                    {(<span className="pill pill-needs-you picked-tag">biggest gap</span>) if l.picked else None}
                                    <span className="lane-sub" style={{"display": "block"}}>{l.name}</span>
                                </span>
                                <span style={{"display": "flex", "alignItems": "center", "gap": "6px"}}>
                                    <span className={"dot d-" + testState(l)}></span>
                                    <span className="small muted">{TEST_WORDS.get(l.test_status, l.test_status)}</span>
                                </span>
                                <span className="dots">
                                    {[<span key={r.id} className={"dot d-" + studentState(r)}></span> for r in l.runs]}
                                    <span className="dots-sum">{str(len([r for r in l.runs if studentState(r) == "done"])) + "/" + str(len(l.runs))}</span>
                                </span>
                                <span className="dots">
                                    {[<span key={r.id + "j"} className={"dot d-" + judgeState(r)}></span> for r in l.runs]}
                                    <span className="dots-sum">{str(len([r for r in l.runs if judgeState(r) == "done"])) + "/" + str(len(l.runs))}</span>
                                </span>
                                <span>
                                    {(<span className={"pill " + ("pill-new" if l.picked else ("pill-done" if l.mean >= 0.95 else "pill-open"))}>
                                        {str(l.full) + "/" + str(len(l.runs)) + " full, " + str(int(l.mean * 100)) + "%"}
                                      </span>) if l.scored else (<span className="small muted">{"not tried yet" if l.test_status != "skipped" else "skipped"}</span>)}
                                </span>
                                <span className="chev" aria-hidden="true">{"hide" if l.area in openLanes else "show"}</span>
                            </div>
                            {(<div className="cards7">
                                <button className={"acard" + (" sel" if sel == l.area + "|tests|0" else "") + (" fail" if testState(l) == "fail" else "")}
                                        onClick={lambda { pick(l.area + "|tests|0", "", ""); }}>
                                    <span className="acard-top">Test writer<span className={"dot d-" + testState(l)}></span></span>
                                    <span className="acard-val">{TEST_WORDS.get(l.test_status, l.test_status)}</span>
                                </button>
                                {[<button key={r.id} className={"acard" + (" sel" if sel == l.area + "|student|" + str(i) else "") + (" fail" if studentState(r) == "fail" else "")}
                                          onClick={lambda { pick(l.area + "|student|" + str(i), r.batch, r.name); }}>
                                    <span className="acard-top">{"Student " + str(i + 1)}<span className={"dot d-" + studentState(r)}></span></span>
                                    <span className="acard-val">{(str(r.turns) + " turns") if r.status == "done" else (r.phase if r.status == "running" else r.status)}</span>
                                  </button> for (i, r) in enumerate(l.runs)]}
                                {[<button key={r.id + "j"} className={"acard" + (" sel" if sel == l.area + "|judge|" + str(i) else "") + (" fail" if judgeState(r) == "fail" else "")}
                                          onClick={lambda { pick(l.area + "|judge|" + str(i), "", ""); }}>
                                    <span className="acard-top">{"Judge " + str(i + 1)}<span className={"dot d-" + judgeState(r)}></span></span>
                                    <span className="acard-val">{r.score if r.score else ("checking" if judgeState(r) == "run" else "queued")}</span>
                                  </button> for (i, r) in enumerate(l.runs)]}
                              </div>) if l.area in openLanes else None}
                          </div> for l in v.lanes]}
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
                    {(<div className="tablebox" style={{"marginTop": "10px"}}>
                        <table className="activity">
                            <thead><tr><th>Time</th><th>Area</th><th>Step</th><th>Result</th><th>Took</th><th>Cost</th></tr></thead>
                            <tbody>
                                {[(<tr key={str(i)} className="divider"><td className="mono">{e.t}</td><td colSpan={5}>{e.text}</td></tr>) if e.kind == "divider" else
                                  (<tr key={str(i)}>
                                    <td className="mono">{e.t}</td>
                                    <td>{e.area if e.area else "-"}</td>
                                    <td>{e.text}</td>
                                    <td><span className={"res res-" + e.tone}>{e.result}</span></td>
                                    <td className="mono">{e.took}</td>
                                    <td className="mono">{e.cost}</td>
                                  </tr>)
                                  for (i, e) in enumerate(v.events)]}
                            </tbody>
                        </table>
                      </div>) if tab == "events" else None}
                    {(<div style={{"paddingTop": "10px"}}>
                        {(<p className="muted">After today's skills are tried on every area, the weakest area is picked and a skill is written for it. Each version of that skill appears here with its score.</p>) if len(v.versions) == 0 else None}
                        {(<div className="tablebox"><table>
                            <thead><tr><th>Version</th><th>Words</th><th>Fully working</th><th>Mean</th><th>Skill loaded</th></tr></thead>
                            <tbody>{[<tr key={x.version}><td>{x.version}{(<span className="pill pill-done" style={{"marginLeft": "6px"}}>best</span>) if x.best else None}</td>
                                <td className="mono">{x.words}</td><td className="mono">{str(x.full) + "/" + str(x.runs)}</td>
                                <td className="mono">{str(int(x.mean * 100)) + "%"}</td><td className="mono">{str(x.loaded) + "/" + str(x.runs)}</td></tr> for x in v.versions]}</tbody>
                          </table></div>) if len(v.versions) > 0 else None}
                      </div>) if tab == "tuning" else None}
                    {(<div style={{"paddingTop": "10px"}}>
                        {(<Markdown text={v.report_md}/>) if v.report_md else (<p className="muted">The report appears when the run finishes.</p>)}
                        {(<details className="doc"><summary>Technical notes: infrastructure fixes made by a person during this run</summary><Markdown text={v.interventions}/></details>) if v.interventions else None}
                      </div>) if tab == "report" else None}
                </section>

                <aside className="watch-side" aria-label="Selected agent">
                    {(<div className="empty"><p>Click "show" on an area, then click an agent, to see what it did.</p>
                        <p className="small">Test writer: writes the request, a working app and broken apps. Student: an AI agent that builds the app from the request using the current skills. Judge: an AI agent that uses the finished app in a browser and ticks a checklist.</p></div>) if selLane is None else None}

                    {(<div>
                        <div className="sp-head">
                            <span className={"dot d-" + testState(sl)} style={{"width": "14px", "height": "14px"}}></span>
                            <div style={{"flex": "1"}}><div className="sp-name">Test writer</div><div className="sp-role">{sl.area + ": writes the user prompt, a working app, a checklist and broken apps"}</div></div>
                            <span className={"pill pill-" + sl.test_status}>{TEST_WORDS.get(sl.test_status, sl.test_status)}</span>
                        </div>
                        <dl className="stats">
                            <div className="stat"><dt>Tries</dt><dd>{sl.attempts}</dd></div>
                            <div className="stat"><dt>Rejected</dt><dd>{sl.rejected}</dd></div>
                            <div className="stat"><dt>Cost</dt><dd>{money(sl.cost) if sl.cost else "-"}</dd></div>
                        </dl>
                        <p className="small muted" style={{"marginTop": "12px"}}>A test is used only after a judge agent passes its working app and catches every deliberately broken app.</p>
                        {(<div className="notice" style={{"marginTop": "8px"}}><span>{"Latest check: " + sl.gate_note + "."}</span></div>) if sl.gate_note and sl.gate_note != "passed" and sl.test_status != "passed" else None}
                        {(<div><div className="label" style={{"marginTop": "14px"}}>What the user asks for</div><p className="askbox">{sl.ask}</p></div>) if sl.ask else None}
                        {(<div><div className="label" style={{"marginTop": "14px"}}>{"What the judge checks (" + str(len(sl.checklist)) + ")"}</div>
                            <ol className="list">{[<li key={str(i)} className="small">{c}</li> for (i, c) in enumerate(sl.checklist)]}</ol></div>) if len(sl.checklist) > 0 else None}
                        <div className="sp-actions"><a className="btnlink" href={"#/area/forge-" + sl.area}>Open the test files</a></div>
                      </div>) if selLane is not None and selKind == "tests" else None}

                    {(<div>
                        <div className="sp-head">
                            <span className={"dot d-" + studentState(sr)} style={{"width": "14px", "height": "14px"}}></span>
                            <div style={{"flex": "1"}}><div className="sp-name">{"Student " + str(int(parts[2]) + 1)}</div><div className="sp-role">{sl.area + ": builds the app from the user prompt"}</div></div>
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
                        <div className="sp-actions">
                            {(<button className="primary" onClick={lambda { onRun(v.exp, sr.batch, sr.name); }}>Open full log</button>) if sr.status != "queued" else None}
                        </div>
                      </div>) if selRun is not None and selKind == "student" else None}

                    {(<div>
                        <div className="sp-head">
                            <span className={"dot d-" + judgeState(sr)} style={{"width": "14px", "height": "14px"}}></span>
                            <div style={{"flex": "1"}}><div className="sp-name">{"Judge " + str(int(parts[2]) + 1)}</div><div className="sp-role">{sl.area + ": uses the app in a browser"}</div></div>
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
                </aside>
            </div>
          </div>) if loaded and v.status != "none" else None}
    </div>
}
