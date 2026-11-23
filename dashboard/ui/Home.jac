"""Overview: the landing page. What Skill Forge is, where the current run stands in plain words
(every step explained, the current one marked), what happens next, and whether anything needs a person."""

import from models { ForgeView, ForgeLane, ForgeDecision, SkillsView }
import from api { get_forge, list_decisions, get_skills }
import from .parts { money }

glob STEP_NAMES: dict[str, str] = {
    "discover": "Find the areas of Jac",
    "tests": "Write a test for each area",
    "probe": "Try today's skills",
    "pick": "Pick the weakest area",
    "exam": "Write a sealed final exam",
    "tune": "Write a skill for it",
    "final": "Run the final exam",
    "report": "Report and ask you"
},
STEP_TEXT: dict[str, str] = {
    "discover": "An agent reads Jac and lists what a user might ask for.",
    "tests": "Each test is a request in a user's words plus a working app and broken apps. It counts only if a judge agent passes the working app and catches the broken ones.",
    "probe": "Three student agents build each app using the current skills. A judge agent then uses every app in a browser.",
    "pick": "The area whose apps worked least is where a skill is needed most.",
    "exam": "A second test for that area. The agent that writes the skill never sees it.",
    "tune": "A tuner agent reads what went wrong and writes a skill. Students try again, up to two rounds.",
    "final": "Current skills against the new skill, on the sealed exam.",
    "report": "A scorecard, and one question for a person: add this skill to the package?"
};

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
            <p>Finds where AI agents struggle to build with Jac, writes skills that fix it, and proves each fix on tests the skill writer never saw. Agents do the work; you approve the result.</p>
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
                        <span className="stepnum">{("ok" if s.status == "done" else str(i + 1))}</span>
                        <div>
                            <div className="stepname">{STEP_NAMES.get(s.name, s.name)}
                                {(<span className="pill pill-running" style={{"marginLeft": "8px"}}>happening now</span>) if s.status == "running" else None}
                            </div>
                            <div className="steptext">{STEP_TEXT.get(s.name, "")}</div>
                            {(<div className="stepfact">{"Found " + str(v.areas_total) + " areas; testing " + str(len(v.lanes)) + " that no current skill covers: " + ", ".join([l.area for l in v.lanes]) + "."}</div>) if s.name == "discover" and s.status == "done" else None}
                            {(<div className="stepfact">{str(testsReady) + " of " + str(len(v.lanes)) + " tests are ready."}</div>) if s.name == "tests" and s.status != "waiting" else None}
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
                    <div className="meter-track" style={{"marginTop": "10px"}}><div className={"meter-fill" + (" hot" if pct >= 80 else "")} style={{"width": str(pct) + "%"}}></div></div>
                </div>

                <div className="home-card">
                    <div className="label">Skill package today</div>
                    <dl className="facts2">
                        <div><dt>Skills</dt><dd>{nSkills}</dd></div>
                        <div><dt>Words</dt><dd>{words}</dd></div>
                    </dl>
                    <div className="actions"><button onClick={lambda { onGo("skills"); }}>See the skills</button></div>
                </div>
            </aside>
          </div>) if loaded and v.status != "none" else None}
    </div>
}
