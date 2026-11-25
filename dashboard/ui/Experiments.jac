"""Experiment list and one experiment: the result first, then batches, the run table and the docs."""

import from models { ExpSummary, ExpDetail, Batch, ArmStat, RunRow, Doc as DocData }
import from api { list_experiments, get_experiment, stop_batch, resume_batch }
import from .parts { StatusPill, Progress, Doc, Markdown, money }
import from .charts { ArmBars, LevelBars, Legend }
import from .Report { PackageReport }

"""One line of an experiment's question: drop the "Question:" label, keep the first sentence."""
def:pub firstLine(text: str) -> str {
    t = text.replace("Forge run: ", "").replace("Question: ", "").replace("Operator note: ", "").strip();
    q = t.find("?");
    if q > 0 and q < 220 {
        t = t[:q + 1];
    } else {
        cut = t.find(". ");
        if cut > 0 and cut < 160 {
            t = t[:cut + 1];
        }
    }
    t = t[:157] + "..." if len(t) > 160 else t;
    return t[:1].upper() + t[1:];
}

"""The final exam as plain numbers: fewest turns first, at most three arms."""
def:pub headline(arms: list[ArmStat]) -> str {
    if len(arms) == 0 {
        return "";
    }
    xs: list[ArmStat] = [];
    for a in arms {
        i = 0;
        while i < len(xs) and xs[i].turns <= a.turns {
            i += 1;
        }
        xs.insert(i, a);
    }
    return "|".join([a.arm + "=" + str(int(a.turns + 0.5)) for a in xs[:3]]);
}

def:pub ExperimentList(tick: int, onOpen: any) -> JsxElement {
    has items: list[ExpSummary] = [],
        loaded: bool = False;

    async can with [tick] entry {
        items = await list_experiments(tick);
        loaded = True;
    }

    runs = 0;
    spend = 0.0;
    for e in items {
        runs += e.done;
        spend += e.spend;
    }

    <div>
        <div className="topbar" style={{"padding": "0 0 12px", "minHeight": "0"}}>
            <div className="topbar-title">
                <h1>Past experiments</h1>
                <div className="topbar-sub">{str(len(items)) + " experiments · " + str(runs) + " student runs · " + money(spend) + " in all (forge runs include judges)"}</div>
            </div>
        </div>
        {(<p className="muted">Loading...</p>) if not loaded else None}
        <div className="tablebox">
            <table className="explist">
                <thead><tr>
                    <th>Experiment</th><th>What it tested</th><th>Status</th><th className="hide-narrow">Runs</th><th title="Forge runs include judges and agents; hand-run experiments count students only">Spend</th>
                    <th className="hide-narrow" title="Hand-run experiments: turns per run, lower wins. Forge runs: checks passed, higher wins.">Final exam result</th>
                </tr></thead>
                <tbody>
                    {[<tr key={e.name} className="clickable" onClick={lambda { if e.summary.startswith("Forge run") { window.location.hash = "#/forge/" + e.name; } else { onOpen(e.name); } }}>
                        <td className="mono" style={{"whiteSpace": "nowrap"}}><a className="rowlink" href={("#/forge/" if e.summary.startswith("Forge run") else "#/exp/") + e.name} onClick={lambda (ev: MouseEvent) { ev.stopPropagation(); }}>{e.name}</a></td>
                        <td className="q" title={e.summary}><span className="clamp2">{firstLine(e.summary) if e.summary else "See Runs"}</span></td>
                        <td>{(<span className="pill pill-running">running</span>) if e.live > 0 else
                             ((<span className="pill pill-done">done</span>) if e.planned > 0 and e.done >= e.planned else
                              ((<span className="pill">no runs</span>) if e.planned == 0 else (<span className="pill pill-partial">partial</span>)))}</td>
                        <td className="mono hide-narrow">{str(e.done) + "/" + str(e.planned)}</td>
                        <td className="mono">{money(e.spend)}{(<span className="small muted" style={{"display": "block"}}>with judges</span>) if e.summary.startswith("Forge run") else None}</td>
                        <td className="small hide-narrow">{(<div className="armlist">{[<div key={x} className="armrow"><span>{x.split("=")[0]}</span><span className="mono">{x.split("=")[1] + " turns"}</span></div> for (i, x) in enumerate(headline(e.final_arms).split("|"))]}</div>) if len(e.final_arms) > 0 else ((<span>{e.final_note}</span>) if e.final_note else (<span className="muted">-</span>))}</td>
                      </tr> for e in items]}
                </tbody>
            </table>
        </div>
        <p className="small muted" style={{"marginTop": "8px"}}>Final exam result: forge runs show checks passed, today's skills vs the new skill (higher is better). Other experiments show turns per run for each skill set (fewer is better).</p>
    </div>
}

def:pub ArmTable(rows: list[ArmStat], showLevel: bool) -> JsxElement {
    <table>
        <thead>
            <tr>
                {(<th>Level</th>) if showLevel else None}
                <th>Arm</th><th>Runs</th><th>Pass</th><th>Checks</th><th>Turns/run</th><th>Cost/run</th>
            </tr>
        </thead>
        <tbody>
            {[
                <tr key={a.level + a.arm}>
                    {(<td>{a.level}</td>) if showLevel else None}
                    <td>{a.arm}</td>
                    <td>{a.runs}</td>
                    <td>{str(a.passes) + "/" + str(a.runs)}</td>
                    <td>{(str(a.tests_passed) + "/" + str(a.tests_total)) if a.tests_total > 0 else "not graded"}</td>
                    <td><strong>{a.turns}</strong></td>
                    <td>{money(a.cost)}</td>
                </tr>
                for a in rows
            ]}
        </tbody>
    </table>
}

def:pub ResultBox(data: ExpDetail) -> JsxElement {
    q = data.question.replace("Question: ", "").replace("Question:", "").strip();
    <div className="card result">
        {(<div><div className="label">What it tested</div><div className="exp-question"><Markdown text={q[:1].upper() + q[1:]}/></div></div>) if q else None}
        {(<div>
            <div className="label" style={{"marginTop": "14px"}}>Final exam</div>
            <p className="small muted">{"Batches: " + ", ".join(data.final_batches) + ". Fewer turns and lower cost are better; hover a bar for runs and passes."}</p>
            <Legend arms={[a.arm for a in data.final_arms]}/>
            <div className="chart-grid">
                <ArmBars title="Turns per run" stats={data.final_arms} metric="turns"/>
                <ArmBars title="Cost per run" stats={data.final_arms} metric="cost"/>
            </div>
            {(<LevelBars stats={data.final_levels}/>) if len(set([a.level for a in data.final_levels])) > 1 else None}
            <details><summary>As a table</summary>
                <ArmTable rows={data.final_arms} showLevel={False}/>
                <ArmTable rows={data.final_levels} showLevel={True}/>
            </details>
          </div>) if len(data.final_arms) > 0 else None}
        {(<div><div className="label" style={{"marginTop": "14px"}}>Result</div><Markdown text={data.result_md}/></div>) if data.result_md else None}
        {(<Doc name="How it was run" text={data.setup_md}/>) if data.setup_md else None}
        {(<Doc name={"Read the full write-up (" + data.main_doc.name + ")"} text={data.main_doc.text}/>) if data.main_doc.name else None}
    </div>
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
            <StatusPill status={b.status if not b.cut_reason else "cut"}/>
        </div>
        {(<p className="small muted">{b.about}</p>) if b.about else None}
        {(<p className="small cut">{b.cut_reason}</p>) if b.cut_reason else None}
        <Progress done={b.done} live={b.live} planned={b.planned}/>
        <p className="small">
            {str(b.done) + " / " + str(b.planned) + " done"}
            {(" · " + str(b.live) + " running") if b.live > 0 else ""}
            {" · " + money(b.spend)}
        </p>
        {(<div className="tablebox"><ArmTable rows={b.arms} showLevel={False}/></div>) if len(b.arms) > 0 else None}
        {(<details><summary>Per level</summary><div className="tablebox"><ArmTable rows={b.levels} showLevel={True}/></div></details>) if len(b.levels) > 0 else None}
        <details><summary>Plan</summary><pre>{b.plan_text}</pre></details>
        <div className="actions">
            {(<button onClick={stop}>Stop new runs</button>) if b.status == "running" or b.status == "partial" or b.status == "not started" else None}
            {(<button onClick={resume}>Allow runs again</button>) if b.can_resume else None}
            {(<span className="muted small">{message}</span>) if message else None}
        </div>
    </div>
}

def:pub ExperimentView(exp: str, tick: int, onRun: any, onChanged: any) -> JsxElement {
    has data: ExpDetail = ExpDetail(),
        batchFilter: str = "",
        showCut: bool = False,
        loaded: bool = False;

    async can with [exp, tick] entry {
        data = await get_experiment(exp, tick);
        loaded = True;
    }

    inBatch = [r for r in data.runs if batchFilter == "" or r.batch == batchFilter];
    cutCount = len([r for r in inBatch if r.status == "cut"]);
    shown = [r for r in inBatch if showCut or r.status != "cut"];

    <div>
        <h2>{exp}</h2>
        {(<p className="muted">Loading...</p>) if not loaded else None}
        {(<p><a href={"#/forge/" + exp}>This is a forge run: open it under Latest run.</a></p>) if loaded and len(data.batches) == 0 and "forge" in exp else None}
        {(<div className="notfound"><p className="muted">{"There is no experiment named " + exp + "."}</p><p><a href="#/experiments">See all experiments</a></p></div>) if loaded and len(data.batches) == 0 and not data.intro and "forge" not in exp else None}
        {(<PackageReport exp={exp} r={data.pkg}/>) if loaded and data.pkg.present else None}
        {(<ResultBox data={data}/>) if loaded and not data.pkg.present and (len(data.batches) > 0 or data.intro) else None}
        {(<div>
            <h3>Batches</h3>
            <p className="small muted">{"A batch is one group of runs started together. Student spend (judges not included): " + money(data.spend)}</p>
            <div className="cards cards-wide">
                {[<BatchCard key={b.name} exp={exp} b={b} onChanged={onChanged}/> for b in data.batches]}
            </div>
          </div>) if not data.pkg.present else None}
        {(<div>
        <h3>Runs</h3>
        <div className="filters">
            <button className={"tab" + (" active" if batchFilter == "" else "")} onClick={lambda { batchFilter = ""; }}>all</button>
            {[
                <button key={b.name} className={"tab" + (" active" if batchFilter == b.name else "")} onClick={lambda { batchFilter = b.name; }}>{b.name}</button>
                for b in data.batches
            ]}
            {(<label className="small cut-toggle">
                <input type="checkbox" checked={showCut} onChange={lambda (e: ChangeEvent) { showCut = e.target.checked; }}/>
                {" show " + str(cutCount) + " cut runs (planned, never run)"}
              </label>) if cutCount > 0 else None}
        </div>
        <div className="tablebox"><table>
            <thead>
                <tr><th>Batch</th><th>Task</th><th>Arm</th><th>Run</th><th>Status</th><th>Checks</th><th>Turns</th><th>Cost</th><th>Skills loaded</th></tr>
            </thead>
            <tbody>
                {[
                    <tr key={r.batch + r.name} className={"clickable" if r.status != "queued" and r.status != "cut" else ""}
                        onClick={lambda { if r.status != "queued" and r.status != "cut" { onRun(r.batch, r.name); } }}>
                        <td>{(<a className="rowlink" href={"#/run/" + exp + "/" + r.batch + "/" + r.name} onClick={lambda (ev: MouseEvent) { ev.stopPropagation(); }}>{r.batch}</a>) if r.status != "queued" and r.status != "cut" else r.batch}</td>
                        <td>{r.task}</td>
                        <td>{r.arm}</td>
                        <td>{r.run}</td>
                        <td><StatusPill status={r.status}/></td>
                        <td>{(str(r.tests_passed) + "/" + str(r.tests_total)) if r.tests_total > 0 else ""}</td>
                        <td>{r.turns if r.turns > 0 else ""}</td>
                        <td>{money(r.cost) if r.cost > 0 else ""}</td>
                        <td className="small">{", ".join(r.skills)}</td>
                    </tr>
                    for r in shown
                ]}
            </tbody>
        </table></div>
          </div>) if not data.pkg.present else None}
        {(<h3>Notes</h3>) if len(data.docs) > 0 else None}
        {[<Doc key={d.name} name={d.name} text={d.text}/> for d in data.docs]}
    </div>
}
