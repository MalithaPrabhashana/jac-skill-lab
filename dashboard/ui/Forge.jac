"""The Forge page: one forge run (lab/forge.py) as it happens. Stages on top, one row per area with
its test, students and result, then tuning, decisions and the event feed. Runs open the run page."""

import from models { ForgeView, ForgeLane, ForgeRun, ForgeStage, ForgeEvent, ForgeDecision, ForgeVersion }
import from api { get_forge, forge_control }
import from .parts { StatusPill, Markdown, Doc, money }

def:pub RunDot(r: ForgeRun, onRun: any) -> JsxElement {
    label = r.score if r.score else r.status;
    done = r.status == "done";
    <span className={"rundot rundot-" + r.status + (" clickable" if done else "")}
          title={r.id + ": " + r.status + ((", " + str(r.turns) + " turns, " + money(r.cost)) if done else "")}
          onClick={lambda { if done { onRun(r.batch, r.name); } }}>
        <span className="dot"></span>{label}
    </span>
}

def:pub LaneRow(lane: ForgeLane, onRun: any) -> JsxElement {
    <tr className={"lane" + (" lane-picked" if lane.picked else "")}>
        <td>
            <strong>{lane.area}</strong>
            {(<span className="pill pill-picked">biggest gap</span>) if lane.picked else None}
            <div className="small muted">{lane.name}</div>
        </td>
        <td>
            <StatusPill status={lane.test_status}/>
            {(<span className="small muted">{" " + lane.test_note}</span>) if lane.test_note else None}
        </td>
        <td><div className="rundots">{[<RunDot key={r.id} r={r} onRun={onRun}/> for r in lane.runs]}</div></td>
        <td>
            {(<span><strong>{str(lane.full) + "/" + str(len(lane.runs))}</strong><span className="small muted">{" fully working, mean " + str(int(lane.mean * 100)) + "%"}</span></span>) if lane.scored else (<span className="small muted">-</span>)}
        </td>
    </tr>
}

def:pub ForgePage(exp: str, tick: int, onRun: any, onPick: any) -> JsxElement {
    has v: ForgeView = ForgeView(),
        loaded: bool = False,
        msg: str = "";

    async can with [tick, exp] entry {
        v = await get_forge(exp, tick);
        loaded = True;
    }

    async def control(action: str) -> None {
        msg = await forge_control(v.exp, action);
        v = await get_forge(v.exp, int(Date.now()));
    }

    pct = str(min(100, int(v.spent * 100 / v.budget))) + "%" if v.budget > 0 else "0%";

    <div>
        {(<p className="muted">Loading...</p>) if not loaded else None}
        {(<p className="muted">No forge runs yet. Start one with: python3 lab/forge.py &lt;name&gt;</p>) if loaded and v.status == "none" else None}
        {(<div>
            <div className="forge-head">
                <div className="forge-title">
                    <h2>{"Forge: " + v.exp}</h2>
                    <StatusPill status={v.status}/>
                    <span className="small muted">{(v.student + " students, " + str(v.runs_per) + " runs per area") if v.student else ""}</span>
                </div>
                <div className="budget">
                    <div className="small muted">{"Budget " + money(v.spent) + " of " + money(v.budget) + " (students, judges, agents)"}</div>
                    <div className="progress"><div className="progress-done" style={{"width": pct}}></div></div>
                </div>
                <div className="actions">
                    {(<button onClick={lambda { control("pause"); }}>Pause</button>) if v.status == "running" else None}
                    {(<button onClick={lambda { control("resume"); }}>Resume</button>) if v.status == "paused" else None}
                    {(<button className="danger" onClick={lambda { control("stop"); }}>Stop</button>) if v.status == "running" or v.status == "paused" else None}
                    {(<select value={v.exp} onChange={lambda (e: ChangeEvent) { onPick(e.target.value); }}>
                        {[<option key={n} value={n}>{n}</option> for n in v.names]}
                      </select>) if len(v.names) > 1 else None}
                </div>
            </div>
            {(<p className="small">{msg}</p>) if msg else None}

            <ol className="stages">
                {[<li key={s.name} className={"stage stage-" + s.status}><span className="dot"></span>{s.name}</li> for s in v.stages]}
            </ol>

            <h3>Areas</h3>
            <table className="lanes">
                <thead><tr><th>Area</th><th>Test</th><th>Students (click a finished one)</th><th>Result</th></tr></thead>
                <tbody>{[<LaneRow key={l.area} lane={l} onRun={lambda (b: str, n: str) { onRun(v.exp, b, n); }}/> for l in v.lanes]}</tbody>
            </table>

            {(<div>
                <h3>{"Tuning: " + v.pick}</h3>
                <table>
                    <thead><tr><th>Version</th><th>Words</th><th>Fully working</th><th>Mean</th><th>Skill loaded</th></tr></thead>
                    <tbody>
                        {[<tr key={x.version}>
                            <td>{x.version}{(<span className="pill pill-pass">{" best"}</span>) if x.best else None}</td>
                            <td>{x.words}</td>
                            <td>{str(x.full) + "/" + str(x.runs)}</td>
                            <td>{str(int(x.mean * 100)) + "%"}</td>
                            <td>{str(x.loaded) + "/" + str(x.runs)}</td>
                          </tr> for x in v.versions]}
                    </tbody>
                </table>
              </div>) if len(v.versions) > 0 else None}

            <div className="split">
                <div>
                    <h3>What just happened</h3>
                    <div className="feed">
                        {[<div key={str(i)} className={"feed-row tone-" + e.tone}><span className="feed-t">{e.t}</span><span className="dot"></span><span>{e.text}</span></div> for (i, e) in enumerate(v.events)]}
                    </div>
                </div>
                <div>
                    <h3>Decisions</h3>
                    {(<p className="small muted">None yet. The forge asks here when it needs a person.</p>) if len(v.decisions) == 0 else None}
                    {[<div key={d.id} className="card decision">
                        <div className="card-head"><strong>{d.title}</strong><StatusPill status={d.status}/></div>
                        <span className="small muted">{d.kind}</span>
                      </div> for d in v.decisions]}
                    {(<Doc name="Human interventions" text={v.interventions}/>) if v.interventions else None}
                </div>
            </div>

            {(<div><h3>Report</h3><div className="card"><Markdown text={v.report_md}/></div></div>) if v.report_md else None}
          </div>) if loaded and v.status != "none" else None}
    </div>
}
