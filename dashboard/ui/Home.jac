"""Overview: the landing page. What Skill Forge is, where the current run stands in plain words
(every step explained, the current one marked), what happens next, and whether anything needs a person."""

import from models { ForgeView, ForgeLane, ForgeDecision, SkillsView }
import from api { get_forge, list_decisions, get_skills }
import from .parts { money, Tick, STEP_NAMES, STEP_TEXT }

"""What the run is doing right now, in one sentence."""
def:pub nowText(v: ForgeView) -> str {
    if v.status == "done" { return "The run is finished. The report and a decision are waiting."; }
    if v.status == "stopped" { return "The run is stopped."; }
    if v.status == "paused" { return "The run is paused."; }
    for l in v.lanes {
        if l.test_status == "writing" { return "A test writer agent is writing the test for the " + l.area + " area."; }
        if l.test_status == "checking" { return "A judge agent is checking the test for the " + l.area + " area."; }
        n = len([r for r in l.runs if r.status == "running"]);
        if n > 0 { return str(n) + " student agent" + ("s are" if n > 1 else " is") + " building the " + l.area + " app."; }
    }
    return "Working on: " + STEP_NAMES.get(v.stage, v.stage) + ".";
}

def:pub HomePage(tick: int, onGo: any) -> JsxElement {
    has v: ForgeView = ForgeView(),
        decisions: list[ForgeDecision] = [],
        skills: SkillsView = SkillsView(),
        loaded: bool = False;

    async can with [tick] entry {
        v = await get_forge("", tick);
        decisions = await list_decisions(tick);
        skills = await get_skills(tick);
        loaded = True;
    }

    names = [s.name for s in v.stages];
    doneCount = len([s for s in v.stages if s.status == "done"]);
    stepNo = min(doneCount + 1, len(names)) if len(names) > 0 else 0;
    nextName = names[stepNo] if stepNo < len(names) else "";
    testsReady = len([l for l in v.lanes if l.test_status == "passed"]);
    scored = len([l for l in v.lanes if l.scored]);
    openDecisions = [d for d in decisions if d.status == "open"];
    nSkills = len(skills.tasks) + len(skills.areas);
    words = sum([s.words for s in skills.tasks + skills.areas]);
    pct = min(100, int(v.spent * 100 / v.budget)) if v.budget > 0 else 0;

    <div className="home">
        <div className="home-intro">
            <h1>Skill Forge</h1>
            <p>Jac is a programming language. Skill Forge finds where AI coding agents struggle to build with it, writes skills (short instruction files) that fix it, and proves each fix on tests the skill writer never saw. Agents do the work; a person on the Jac team approves the result, and this page says when that is needed.</p>
        </div>

        {(<p className="muted">Loading...</p>) if not loaded else None}
        {(<p className="muted">No run yet. Start one with python3 lab/forge.py &lt;name&gt;.</p>) if loaded and v.status == "none" else None}

        {(<div className="home-grid">
            <section className="home-main" aria-label="Current run">
                <div className="home-card">
                    <div className="home-card-head">
                        <div>
                            <div className="label">Current run</div>
                            <div className="home-big">{"Step " + str(stepNo) + " of " + str(len(names)) + ": " + STEP_NAMES.get(v.stage, v.stage)}</div>
                        </div>
                        <span className={"pill pill-" + v.status}>{v.status}</span>
                    </div>
                    <div className="nownext">
                        <div><span className="label">Now</span><p>{nowText(v)}</p></div>
                        {(<div><span className="label">Next</span><p>{STEP_NAMES.get(nextName, nextName) + ". " + STEP_TEXT.get(nextName, "")}</p></div>) if nextName and v.status != "done" else None}
                    </div>
                    <div className="actions"><button className="primary" onClick={lambda { onGo("forge"); }}>Watch it live</button></div>
                </div>

                <h2 className="home-h">How a run works, and where this one is</h2>
                <ol className="steps">
                    {[<li key={s.name} className={"stepitem step-" + s.status}>
                        <span className="stepnum">{(<Tick/>) if s.status == "done" else str(i + 1)}</span>
                        <div>
                            <div className="stepname">{STEP_NAMES.get(s.name, s.name)}
                                {(<span className="pill pill-running" style={{"marginLeft": "8px"}}>happening now</span>) if s.status == "running" else None}
                            </div>
                            <div className="steptext">{STEP_TEXT.get(s.name, "")}</div>
                            {(<div className="stepfact">{"Found " + str(v.areas_total) + " areas; testing " + str(len(v.lanes)) + " that no current skill covers: " + ", ".join([l.area for l in v.lanes]) + "."}
                                <details className="arealist"><summary>{"See all " + str(v.areas_total) + " areas and why only " + str(len(v.lanes)) + " are tested"}</summary>
                                    <p className="small muted">An area is tested in this run when no current skill covers it and its result can be seen in a web app.</p>
                                    <table><thead><tr><th>Area</th><th>What a user wants</th><th>Covered by</th><th>In this run</th></tr></thead>
                                    <tbody>{[<tr key={x}><td className="mono">{x.split("|")[0]}</td><td>{x.split("|")[1]}</td><td>{x.split("|")[2] if x.split("|")[2] else "no skill yet"}</td>
                                        <td>{"tested" if x.split("|")[3] else ("already covered" if x.split("|")[2] else ("not visible in a web app" if not x.split("|")[4] else "next run"))}</td></tr> for x in v.areas_all]}</tbody></table>
                                </details></div>) if s.name == "discover" and s.status == "done" else None}
                            {(<div className="stepfact">{str(testsReady) + " of " + str(len(v.lanes)) + " tests are ready." + ((" " + str(v.rejected_total) + " test attempts were rejected and rewritten.") if v.rejected_total > 0 else "")}</div>) if s.name == "tests" and s.status != "waiting" else None}
                            {(<div className="stepfact">{str(scored) + " of " + str(len(v.lanes)) + " areas tried."}</div>) if s.name == "probe" and s.status != "waiting" else None}
                            {(<div className="stepfact">{"Picked: " + v.pick + "."}</div>) if s.name == "pick" and v.pick else None}
                        </div>
                      </li> for (i, s) in enumerate(v.stages)]}
                </ol>
            </section>

            <aside className="home-side">
                <div className="home-card">
                    <div className="label">Needs you</div>
                    {(<p className="home-quiet">Nothing right now. The run asks here when it needs a person.</p>) if len(openDecisions) == 0 else None}
                    {[<p key={d.id}><span className="pill pill-open">open</span>{" " + d.title}</p> for d in openDecisions]}
                    {(<div className="actions"><button onClick={lambda { onGo("decisions"); }}>Open decisions</button></div>) if len(openDecisions) > 0 else None}
                </div>

                {(<div className="home-card trouble">
                    <div className="label">Trouble so far</div>
                    {[<p key={l.area}><strong>{l.area}</strong>{": " + str(l.rejected) + " of " + str(l.attempts) + " test attempts rejected, " + money(l.cost) + " spent." + ((" Latest reason: " + l.gate_note + ".") if l.gate_note and l.gate_note != "passed" else "")}</p> for l in v.lanes if l.rejected > 0]}
                    {(<p>{"The engine was restarted " + str(v.restarts) + " time" + ("s" if v.restarts != 1 else "") + " after infrastructure fixes by a person (details under Live run, Report)."}</p>) if v.restarts > 0 else None}
                  </div>) if v.rejected_total > 0 or v.restarts > 0 else None}

                <div className="home-card">
                    <div className="label">This run so far</div>
                    <dl className="facts2">
                        <div><dt>Started</dt><dd>{v.started}</dd></div>
                        <div><dt>Spent</dt><dd>{money(v.spent) + " of " + money(v.budget)}</dd></div>
                        <div><dt>Areas found</dt><dd>{v.areas_total}</dd></div>
                        <div><dt>Tests ready</dt><dd>{str(testsReady) + " of " + str(len(v.lanes))}</dd></div>
                        <div><dt>Areas tried</dt><dd>{str(scored) + " of " + str(len(v.lanes))}</dd></div>
                        <div><dt>New skills written</dt><dd>{len(v.versions)}</dd></div>
                    </dl>
                    <div className="small muted" style={{"marginTop": "10px"}}>{"Budget used: " + str(pct) + "%"}</div>
                    <div className="meter-track" style={{"marginTop": "4px"}}><div className={"meter-fill" + (" hot" if pct >= 80 else "")} style={{"width": str(pct) + "%"}}></div></div>
                </div>

                <div className="home-card">
                    <div className="label">Skill package today</div>
                    <dl className="facts2">
                        <div><dt>Skills</dt><dd>{nSkills}</dd></div>
                        <div><dt>Words in total</dt><dd>{words}</dd></div>
                    </dl>
                    <p className="small muted">A skill is a short instruction file an AI agent loads before it writes Jac. Shorter skills cost less every time they are loaded.</p>
                    <div className="actions"><button onClick={lambda { onGo("skills"); }}>See the skills</button></div>
                </div>
            </aside>
          </div>) if loaded and v.status != "none" else None}
    </div>
}
