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

                <section className={"chapter ch-" + ch1}>
                    <div className="ch-head">
                        <span className="ch-num">1</span>
                        <div><h2>Where do today's skills fall short?</h2>
                            <p>{"For each area, 3 student agents build an app from a user's request using today's skills. A judge agent then uses each app and ticks a checklist."}</p></div>
                        <span className={"pill pill-ch-" + ch1}>{chWords[ch1]}</span>
                    </div>
                    <div className="rows">
                        <div className="rgrid rhead"><span>Area</span><span>Its test</span><span>Apps built</span><span>Checks passed</span><span></span></div>
                        {[<div key={l.area} className={"rowbox" + (" open" if openRow == l.area else "") + (" gaprow2" if l.picked else "")}>
                            <button className="rgrid rline" aria-expanded={openRow == l.area} onClick={lambda { toggleRow(l.area); }}>
                                <span><strong>{l.area}</strong>{(<span className="pill pill-needs-you" style={{"marginLeft": "8px"}}>lowest: gets a new skill</span>) if l.picked else None}</span>
                                <span className="small"><span className={testDot(l)}></span>{" " + TEST_WORDS.get(l.test_status, l.test_status)}</span>
                                <span className="sqs">{[<span key={r.id} className={sqClass(r)} title={appWords(r)}></span> for r in l.runs]}</span>
                                <ScoreBar lane={l} warn={l.picked}/>
                                <span className="chev" aria-hidden="true">{"−" if openRow == l.area else "+"}</span>
                            </button>
                            {(<div className="rbody">
                                {(<div className="ask"><span className="label">What the user asked for</span><p>{l.ask}</p></div>) if l.ask else None}
                                <AppsTable group={l.area} runs={l.runs} checklist={l.checklist} sel={sel} onPick={pickApp}/>
                                <p className="small muted">{"Test written in " + str(l.attempts) + (" try" if l.attempts == 1 else " tries") + ", " + money(l.cost) + " · judge's checklist has " + str(len(l.checklist)) + " checks"}</p>
                              </div>) if openRow == l.area else None}
                          </div> for l in areas]}
                    </div>
                    <div className="legend2" style={{"marginLeft": "0", "marginTop": "8px"}}>
                        <span><span className="sq sq-full"></span>app works</span>
                        <span><span className="sq sq-part"></span>partly works</span>
                        <span><span className="sq sq-fail"></span>failed</span>
                        <span><span className="sq sq-run"></span>in progress</span>
                        <span><span className="sq sq-queue"></span>not started</span>
                    </div>
                </section>

                <div className="ch-link" aria-hidden="true">{("the lowest area, " + v.pick + ", goes on") if v.pick else "the lowest area goes on"}</div>

                <section className={"chapter ch-" + ch2}>
                    <div className="ch-head">
                        <span className="ch-num">2</span>
                        <div><h2>{"Can a new skill fix " + (v.pick if v.pick else "the weakest area") + "?"}</h2>
                            <p>A tuner agent reads what went wrong and writes a skill. Three new students build the same app with it. Up to two versions.</p></div>
                        <span className={"pill pill-ch-" + ch2}>{chWords[ch2]}</span>
                    </div>
                    {(<p className="ch-empty">Starts once every area is tried and the lowest one is picked.</p>) if len(skillRows) == 0 else None}
                    {(<div className="rows">
                        <div className="rgrid rhead"><span>Skills used</span><span></span><span>Apps built</span><span>Checks passed</span><span></span></div>
                        <div className="rowbox">
                            <div className="rgrid rline static">
                                <span><strong>Today's skills</strong></span><span className="small muted">from question 1</span>
                                <span className="sqs">{[<span key={r.id} className={sqClass(r)} title={appWords(r)}></span> for r in base.runs]}</span>
                                <ScoreBar lane={base} warn={False}/><span></span>
                            </div>
                        </div>
                        {[<div key={x.area} className={"rowbox" + (" open" if openRow == x.area else "")}>
                            <button className="rgrid rline" aria-expanded={openRow == x.area} onClick={lambda { toggleRow(x.area); }}>
                                <span><strong>{"+ new skill " + x.area.replace("Skill ", "")}</strong>{(<span className="pill pill-done" style={{"marginLeft": "8px"}}>best</span>) if x.area.replace("Skill ", "") in bestV else None}</span>
                                <span className="small muted">{x.name if x.test_status != "writing" else "tuner is writing it"}</span>
                                <span className="sqs">{[<span key={r.id} className={sqClass(r)} title={appWords(r)}></span> for r in x.runs]}</span>
                                <ScoreBar lane={x} warn={x.scored and base.scored and x.mean < base.mean}/>
                                <span className="chev" aria-hidden="true">{"−" if openRow == x.area else "+"}</span>
                            </button>
                            {(<div className="rbody">
                                <AppsTable group={x.area} runs={x.runs} checklist={base.checklist} sel={sel} onPick={pickApp}/>
                                <p className="small muted"><a href="#/skills">Read the skill</a>{" · same request and checklist as question 1"}</p>
                              </div>) if openRow == x.area else None}
                          </div> for x in skillRows]}
                      </div>) if len(skillRows) > 0 else None}
                </section>

                <div className="ch-link" aria-hidden="true">the best version goes on</div>

                <section className={"chapter ch-" + ch3}>
                    <div className="ch-head">
                        <span className="ch-num">3</span>
                        <div><h2>Does it hold on a test it never saw?</h2>
                            <p>A second test for the same area, hidden from the tuner. Today's skills and the best new skill each get 3 students.</p></div>
                        <span className={"pill pill-ch-" + ch3}>{chWords[ch3]}</span>
                    </div>
                    {(<p className="ch-empty">{("Hidden exam: " + (examRow[0].test_note if examRow[0].test_note else "ready") + ".") if len(examRow) > 0 else "Starts after the skill is written."}</p>) if len(finalRows) == 0 else None}
                    {(<div className="rows">
                        <div className="rgrid rhead"><span>Skills used</span><span></span><span>Apps built</span><span>Checks passed</span><span></span></div>
                        {[<div key={x.area} className={"rowbox" + (" open" if openRow == x.area else "")}>
                            <button className="rgrid rline" aria-expanded={openRow == x.area} onClick={lambda { toggleRow(x.area); }}>
                                <span><strong>{x.area.replace("Final exam: ", "").replace("today's skills", "Today's skills").replace("new skill", "+ new skill")}</strong></span>
                                <span className="small muted">hidden exam</span>
                                <span className="sqs">{[<span key={r.id} className={sqClass(r)} title={appWords(r)}></span> for r in x.runs]}</span>
                                <ScoreBar lane={x} warn={False}/>
                                <span className="chev" aria-hidden="true">{"−" if openRow == x.area else "+"}</span>
                            </button>
                            {(<div className="rbody"><AppsTable group={x.area} runs={x.runs} checklist={[]} sel={sel} onPick={pickApp}/></div>) if openRow == x.area else None}
                          </div> for x in finalRows]}
                      </div>) if len(finalRows) > 0 else None}
                    {(<div className="notice" style={{"marginTop": "12px"}}><span className="pill pill-open">Needs you</span><span>The run is finished. One decision is waiting: add the new skill to the package?</span><a className="btnlink" href="#/decisions">Open the decision</a></div>) if "report" in done else None}
                </section>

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
