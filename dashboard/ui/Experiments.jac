"""Experiment list and one experiment: batches with live progress, the run table, the docs."""

import from models { ExpSummary, ExpDetail, Batch, ArmStat, RunRow, Doc as DocData }
import from api { list_experiments, get_experiment, stop_batch, resume_batch }
import from .parts { StatusPill, Progress, Doc }

def:pub ExperimentList(tick: int, onOpen: any) -> JsxElement {
    has items: list[ExpSummary] = [],
        loaded: bool = False;

    async can with [tick] entry {
        items = await list_experiments(tick);
        loaded = True;
    }

    <div>
        <h2>Experiments</h2>
        {(<p className="muted">Loading...</p>) if not loaded else None}
        <div className="cards">
            {[
                <div key={e.name} className="card clickable" onClick={lambda { onOpen(e.name); }}>
                    <div className="card-head">
                        <strong>{e.name}</strong>
                        {(<StatusPill status="running"/>) if e.live > 0 else None}
                    </div>
                    <p className="muted small">{e.summary}</p>
                    <Progress done={e.done} live={e.live} planned={e.planned}/>
                    <p className="small">
                        {str(e.done) + " / " + str(e.planned) + " runs done"}
                        {(" · " + str(e.live) + " running") if e.live > 0 else ""}
                        {" · $" + str(e.spend) + " · " + str(e.batches) + " batches · updated " + e.updated}
                    </p>
                </div>
                for e in items
            ]}
        </div>
    </div>
}

def:pub ArmTable(rows: list[ArmStat], showLevel: bool) -> JsxElement {
    <table>
        <thead>
            <tr>
                {(<th>Level</th>) if showLevel else None}
                <th>Arm</th><th>Runs</th><th>Pass</th><th>Tests</th><th>Turns/run</th><th>Cost/run</th>
            </tr>
        </thead>
        <tbody>
            {[
                <tr key={a.level + a.arm}>
                    {(<td>{a.level}</td>) if showLevel else None}
                    <td>{a.arm}</td>
                    <td>{a.runs}</td>
                    <td>{str(a.passes) + "/" + str(a.runs)}</td>
                    <td>{str(a.tests_passed) + "/" + str(a.tests_total)}</td>
                    <td><strong>{a.turns}</strong></td>
                    <td>{"$" + str(a.cost)}</td>
                </tr>
                for a in rows
            ]}
        </tbody>
    </table>
}

def:pub BatchCard(exp: str, b: Batch, onChanged: any) -> JsxElement {
    has message: str = "";

    async def stop -> None {
        message = await stop_batch(exp, b.name);
        onChanged();
    }

    async def resume -> None {
        message = await resume_batch(exp, b.name);
        onChanged();
    }

    <div className="card">
        <div className="card-head">
            <strong>{b.name}</strong>
            <StatusPill status={b.status}/>
        </div>
        <Progress done={b.done} live={b.live} planned={b.planned}/>
        <p className="small">
            {str(b.done) + " / " + str(b.planned) + " done"}
            {(" · " + str(b.live) + " running") if b.live > 0 else ""}
            {" · $" + str(b.spend)}
        </p>
        {(<ArmTable rows={b.arms} showLevel={False}/>) if len(b.arms) > 0 else None}
        {(<details><summary>Per level</summary><ArmTable rows={b.levels} showLevel={True}/></details>) if len(b.levels) > 0 else None}
        <details><summary>Plan</summary><pre>{b.plan_text}</pre></details>
        <div className="actions">
            {(<button onClick={stop}>Stop new runs</button>) if b.status == "running" or b.status == "partial" or b.status == "not started" else None}
            {(<button onClick={resume}>Allow runs again</button>) if b.status == "stopped" else None}
            {(<span className="muted small">{message}</span>) if message else None}
        </div>
    </div>
}

def:pub ExperimentView(exp: str, tick: int, onRun: any, onChanged: any) -> JsxElement {
    has data: ExpDetail = ExpDetail(),
        batchFilter: str = "",
        loaded: bool = False;

    async can with [exp, tick] entry {
        data = await get_experiment(exp, tick);
        loaded = True;
    }

    shown = [r for r in data.runs if batchFilter == "" or r.batch == batchFilter];

    <div>
        <h2>{exp}</h2>
        {(<p className="muted">Loading...</p>) if not loaded else None}
        <p className="small">{"Student spend so far: $" + str(data.spend)}</p>
        <div className="cards">
            {[<BatchCard key={b.name} exp={exp} b={b} onChanged={onChanged}/> for b in data.batches]}
        </div>
        <h3>Runs</h3>
        <div className="filters">
            <button className={"tab" + (" active" if batchFilter == "" else "")} onClick={lambda { batchFilter = ""; }}>all</button>
            {[
                <button key={b.name} className={"tab" + (" active" if batchFilter == b.name else "")} onClick={lambda { batchFilter = b.name; }}>{b.name}</button>
                for b in data.batches
            ]}
        </div>
        <table>
            <thead>
                <tr><th>Batch</th><th>Task</th><th>Arm</th><th>Run</th><th>Status</th><th>Tests</th><th>Turns</th><th>Cost</th><th>Skills loaded</th></tr>
            </thead>
            <tbody>
                {[
                    <tr key={r.batch + r.name} className={"clickable" if r.status != "queued" else ""} onClick={lambda { if r.status != "queued" { onRun(r.batch, r.name); } }}>
                        <td>{r.batch}</td>
                        <td>{r.task}</td>
                        <td>{r.arm}</td>
                        <td>{r.run}</td>
                        <td><StatusPill status={r.status}/></td>
                        <td>{(str(r.tests_passed) + "/" + str(r.tests_total)) if r.tests_total > 0 else ""}</td>
                        <td>{r.turns if r.turns > 0 else ""}</td>
                        <td>{("$" + str(r.cost)) if r.cost > 0 else ""}</td>
                        <td className="small">{", ".join(r.skills)}</td>
                    </tr>
                    for r in shown
                ]}
            </tbody>
        </table>
        <h3>Notes and reports</h3>
        {[<Doc key={d.name} name={d.name} text={d.text}/> for d in data.docs]}
    </div>
}
