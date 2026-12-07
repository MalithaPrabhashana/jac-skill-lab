"""Overview: the landing page. What Skill Forge is, where the current run stands in plain words
(every step explained, the current one marked), what happens next, and whether anything needs a person."""

import from models { ForgeView, ForgeLane, ForgeDecision, SkillsView }
import from api { get_forge, list_decisions, get_skills, get_now }
import from .parts { money, dur, fmtInt, startsNum, Tick, STEP_NAMES, STEP_TEXT, Markdown }

"""What the run is doing right now, in one sentence."""
def:pub nowText(v: ForgeView) -> str {
    if v.status == "done" { return "Finished. A decision is waiting."; }
    if v.status == "stopped" { return "The run is stopped."; }
    if v.status == "paused" { return "The run is paused."; }
    for l in v.lanes {
        if l.test_status == "writing" { return "Writing the " + l.area + " test"; }
        if l.test_status == "checking" { return "Checking the " + l.area + " test"; }
        n = len([r for r in l.runs if r.status == "running"]);
        if n > 0 { return str(n) + " student" + ("s" if n > 1 else "") + " building the " + l.area + " app"; }
    }
    return "Working on: " + STEP_NAMES.get(v.stage, v.stage) + ".";
}

def:pub HomePage(tick: int, onGo: any) -> JsxElement {
    has v: ForgeView = ForgeView(),
        decisions: list[ForgeDecision] = [],
        skills: SkillsView = SkillsView(),
        now: str = "",
        loaded: bool = False;

    async can with [tick] entry {
        v = await get_forge("", tick);
        decisions = await list_decisions(tick);
        skills = await get_skills(tick);
        now = await get_now(tick);
        loaded = True;
    }

    names = [s.name for s in v.stages];
    doneCount = len([s for s in v.stages if s.status == "done"]);
    stepNo = (names.index(v.stage) + 1) if v.stage in names else (min(doneCount + 1, len(names)) if len(names) > 0 else 0);
    nextName = names[stepNo] if stepNo < len(names) else "";
    testsReady = len([l for l in v.lanes if l.test_status == "passed"]);
    scored = len([l for l in v.lanes if l.scored]);
    openDecisions = [d for d in decisions if d.status == "open"];
    pkg = [x for x in skills.tasks + skills.areas if x.status != "candidate"];
    cands = [x for x in skills.areas if x.status == "candidate"];
    nSkills = len(pkg);
    words = sum([x.words for x in pkg]);
    best = [x for x in v.versions if x.best];
    finals = [x for x in v.fix_rows if x.area.startswith("Final exam") and x.scored];
    examReady = len([x for x in v.fix_rows if x.area == "Hidden exam" and x.test_status == "passed"]) > 0;
    verdicts = [d.verdict for d in openDecisions if d.verdict];
    isDone = v.status == "done";
    nHelp = len([l for l in v.interventions.splitlines() if startsNum(l)]);
    pct = min(100, int(v.spent * 100 / v.budget + 0.5)) if v.budget > 0 else 0;

    <div className="home">
        <div className="home-intro">
            <h1>Skill Forge</h1>
            <p>Finds where AI agents struggle with Jac, writes skills to fix it, and tests the fix. You approve the result.</p>
        </div>

        {(<p className="muted">Loading...</p>) if not loaded else None}
        {(<div className="card now-board">{Markdown(now)}</div>) if now else None}
        {(<p className="muted">No run yet. Start one with python3 lab/forge.py &lt;name&gt;.</p>) if loaded and v.status == "none" else None}

        {(<div className="home-grid">
            <section className="home-main" aria-label="Current run">
                <div className="home-card">
                    <div className="home-card-head">
                        <div>
                            <div className="label">{("Last run · " if isDone else "Current run · ") + v.exp}</div>
                            <div className="home-big">{("Finished all " + str(len(names)) + " steps") if isDone else ("Step " + str(stepNo) + " of " + str(len(names)) + ": " + STEP_NAMES.get(v.stage, v.stage))}</div>
                        </div>
                        <span className={"pill pill-" + v.status}><span className={"dot " + ("d-run" if v.status == "running" else ("d-warn" if v.status == "paused" else "d-done"))}></span>{v.status}</span>
                    </div>
                    {(<p className="home-verdict">{verdicts[0]}</p>) if isDone and len(verdicts) > 0 else None}
                    <div className="nownext">
                        {(<div><span className="label">Now</span>
                            {(<p>{nowText(v)}</p>) if len(v.now) == 0 else None}
                            {[<p key={str(i)}>{n.who + ": " + n.what}<span className="now-mins">{dur(n.mins)}</span>
                                {(<span className="now-quiet">{"quiet for " + dur(n.quiet)}</span>) if n.quiet >= 10 else None}</p> for (i, n) in enumerate(v.now)]}
                        </div>) if not isDone else None}
                        {(<div><span className="label">Next</span><p>{STEP_NAMES.get(nextName, nextName)}</p></div>) if nextName and v.status != "done" else None}
                    </div>
                    {(<div className="notice needs"><span className="pill pill-open">Needs you</span><span>{openDecisions[0].title}</span>{(<span className="pill pill-partial">{"Recommended: " + openDecisions[0].recommend}</span>) if openDecisions[0].recommend else None}</div>) if len(openDecisions) > 0 else None}
                    <div className="actions">
                        {(<button className="primary" onClick={lambda { onGo("decisions"); }}>Review the decision</button>) if len(openDecisions) > 0 else None}
                        <button className={"" if len(openDecisions) > 0 else "primary"} onClick={lambda { onGo("forge"); }}>{"See the run" if isDone else "Watch it live"}</button>
                    </div>
                </div>

                <h2 className="home-h">Steps</h2>
                <ol className="steps">
                    {[<li key={s.name} className={"stepitem step-" + ("partial" if s.name == "final" and s.status == "done" and len(finals) == 2 and abs(finals[1].mean - finals[0].mean) <= 0.005 else s.status) + (" clickable" if s.status != "waiting" else "")} title={STEP_TEXT.get(s.name, "")}
                          role={"link" if s.status != "waiting" else "listitem"} tabIndex={0 if s.status != "waiting" else -1}
                          onKeyDown={lambda (e: KeyboardEvent) { if e.key == "Enter" and s.status != "waiting" { window.location.hash = "#/forge/step-" + s.name; } }}
                          onClick={lambda { if s.status != "waiting" { window.location.hash = "#/forge/step-" + s.name; } }}>
                        <span className="stepnum">{"=" if s.name == "final" and s.status == "done" and len(finals) == 2 and abs(finals[1].mean - finals[0].mean) <= 0.005 else ((<Tick/>) if s.status == "done" else str(i + 1))}</span>
                        <div>
                            <div className="stepname">{STEP_NAMES.get(s.name, s.name)}
                                {(<span className="pill pill-running" style={{"marginLeft": "8px"}}>happening now</span>) if s.status == "running" else None}
                            </div>
                            <div className="steptext">{STEP_TEXT.get(s.name, "")}</div>
                            {(<div className="stepfact">{str(v.areas_total) + " found, " + str(len(v.lanes)) + " tested"}
                                <details className="arealist" onClick={lambda (e: MouseEvent) { e.stopPropagation(); }}><summary>See all areas</summary>
                                    <table><thead><tr><th>Area</th><th>What a user wants</th><th>Covered by a skill</th><th>In this run</th></tr></thead>
                                    <tbody>{[<tr key={x}><td className="mono nowrap">{x.split("|")[0]}</td><td>{x.split("|")[1]}</td><td>{x.split("|")[2] if x.split("|")[2] else ("candidate: jac-" + x.split("|")[0] if x.split("|")[0] == v.pick and len(v.versions) > 0 else "not yet")}</td>
                                        <td className="nowrap">{(<span className="pill pill-running">tested</span>) if x.split("|")[3] else (<span className="muted" title={"No web page a judge could check" if not x.split("|")[4] and not x.split("|")[2] else ""}>{"already covered" if x.split("|")[2] else ("out of scope" if not x.split("|")[4] else "next run")}</span>)}</td></tr> for x in v.areas_all]}</tbody></table>
                                </details></div>) if s.name == "discover" and s.status == "done" else None}
                            {(<div className="stepfact">{str(testsReady) + " of " + str(len(v.lanes)) + " ready" + ((", " + str(v.rejected_total) + (" try" if v.rejected_total == 1 else " tries") + " rejected") if v.rejected_total > 0 else "")}</div>) if s.name == "tests" and s.status != "waiting" else None}
                            {(<div className="stepfact">{str(scored) + " of " + str(len(v.lanes)) + " areas tried"}</div>) if s.name == "probe" and s.status != "waiting" else None}
                            {(<div className="stepfact">{"Picked: " + v.pick + " (lowest score)"}</div>) if s.name == "pick" and v.pick else None}
                            {(<div className="stepfact">{"Hidden exam ready" if examReady or s.status == "done" else "Being written"}</div>) if s.name == "exam" and s.status != "waiting" else None}
                            {(<div className="stepfact">{(best[0].version + ": " + str(int(best[0].mean * 100 + 0.5)) + "% on the practice test, was " + str(int(([l.mean for l in v.lanes if l.area == v.pick] + [0.0])[0] * 100 + 0.5)) + "%") if len(best) > 0 else (str(len(v.versions)) + " draft(s) so far")}</div>) if s.name == "tune" and s.status != "waiting" else None}
                            {(<div className="stepfact">{("Today's skills " + str(int(finals[0].mean * 100 + 0.5)) + "%, new skill " + str(int(finals[1].mean * 100 + 0.5)) + "%") if len(finals) == 2 else "Running"}</div>) if s.name == "final" and s.status != "waiting" else None}
                            {(<div className="stepfact">A decision is waiting for you</div>) if s.name == "report" and s.status == "done" else None}
                        </div>
                      </li> for (i, s) in enumerate(v.stages)]}
                </ol>
            </section>

            <aside className="home-side">
                {(<div className="home-card">
                    <div className="label">Needs you</div>
                    <p className="home-quiet">Nothing right now.</p>
                  </div>) if len(openDecisions) == 0 else None}

                {(<div className={"home-card" + ("" if isDone else " trouble")}>
                    <div className="label">{"What went wrong" if isDone else "Trouble"}</div>
                    <dl className="facts2">
                        {[<div key={l.area} title={l.gate_note}><dt><a href={"#/forge/step-tests/open-" + l.area + "~test~gate"}>{l.area + " test rejected"}</a></dt><dd>{str(l.rejected) + " of " + str(l.attempts) + " tries"}</dd></div> for l in v.lanes if l.rejected > 0]}
                        {[<div key={"i" + l.area} title="Tries lost to disk, VM or checker problems; they say nothing about the test"><dt><a href={"#/forge/step-tests/open-" + l.area + "~test~gate"}>{l.area + " tries lost to infrastructure"}</a></dt><dd>{l.infra + l.lost}</dd></div> for l in v.lanes if l.infra + l.lost > 0]}
                        {[<div key={"ix"} title="Tries lost to disk, VM or checker problems; they say nothing about the exam"><dt><a href="#/forge/step-exam/open-exam~test~gate">exam tries lost to infrastructure</a></dt><dd>{x.infra + x.lost}</dd></div> for x in v.fix_rows if x.area == "Hidden exam" and x.infra + x.lost > 0]}
                        {(<div title="Infrastructure problems a person fixed by hand; results were kept"><dt><a href="#/forge/step-report/open-notes">A person stepped in</a></dt><dd>{str(nHelp) + " times"}</dd></div>) if nHelp > 0 else None}
                    </dl>
                  </div>) if v.rejected_total > 0 or nHelp > 0 else None}

                <div className="home-card">
                    <div className="label">This run</div>
                    <dl className="facts2">
                        <div><dt>Started</dt><dd>{(v.exp[:10] + " " if len(v.exp) >= 10 else "") + v.started}</dd></div>
                        <div><dt>Spent</dt><dd>{money(v.spent) + " / " + money(v.budget)}</dd></div>
                        <div><dt>Areas found</dt><dd>{v.areas_total}</dd></div>
                        <div><dt>Tests ready</dt><dd>{str(testsReady) + " of " + str(len(v.lanes))}</dd></div>
                        <div><dt>Areas tried</dt><dd>{str(scored) + " of " + str(len(v.lanes))}</dd></div>
                        <div><dt>New skill</dt><dd>{("jac-" + v.pick) if len(v.versions) > 0 else "none yet"}</dd></div>
                        {(<div><dt>Drafts</dt><dd>{len(v.versions)}</dd></div>) if len(v.versions) > 0 else None}
                    </dl>
                    <div className="small muted" style={{"marginTop": "10px"}}>{"Budget used: " + str(pct) + "%"}</div>
                    <div className="meter-track" style={{"marginTop": "4px"}}><div className={"meter-fill" + (" hot" if pct >= 80 else "")} style={{"width": str(pct) + "%"}}></div></div>
                </div>

                <div className="home-card">
                    <div className="label">Skill package</div>
                    <dl className="facts2">
                        <div><dt>Skills in the package</dt><dd>{nSkills}</dd></div>
                        <div><dt>Words</dt><dd>{fmtInt(words)}</dd></div>
                        {(<div><dt>Waiting for approval</dt><dd>{", ".join([c.id for c in cands])}</dd></div>) if len(cands) > 0 else None}
                    </dl>
                    <div className="actions"><button onClick={lambda { onGo("skills"); }}>See the skills</button></div>
                </div>
            </aside>
          </div>) if loaded and v.status != "none" else None}
    </div>
}
