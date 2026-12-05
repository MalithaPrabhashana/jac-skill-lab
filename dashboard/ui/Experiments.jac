"""Experiment list and one experiment: the result first, then batches, the run table and the docs."""

import from models { ExpSummary, ExpDetail, Batch, ArmStat, RunRow, Doc as DocData }
import from api { list_experiments, get_experiment, stop_batch, resume_batch }
import from .parts { StatusPill, Progress, Doc, Markdown, money, modelName, niceDate, Hero, Tiles, Sec, Fold }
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
        <Hero kicker="Lab notebook" title="Past experiments" verdict="" sub={str(len(items)) + " experiments · " + str(runs) + " student runs · " + money(spend) + " spent in all. Open one for its verdict, scores and details."}/>
        {(<p className="muted">Loading...</p>) if not loaded else None}
        <div className="tablebox">
            <table className="explist">
                <thead><tr>
                    <th>Experiment</th><th>What it found or tested</th><th>Status</th><th className="hide-narrow">Runs</th><th title="Forge runs include judges and agents; hand-run experiments count students only">Spend</th>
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
                <th>Setup</th><th>Runs</th><th>Pass</th><th>Checks</th><th>Turns/run</th><th>Cost/run</th>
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

"""Sections 1 to 3 of a hand-run experiment's page, in the same order as a package test's."""
def:pub ResultBox(exp: str, data: ExpDetail, onRun: any, onChanged: any) -> JsxElement {
    has batchFilter: str = "",
        showCut: bool = False;

    inBatch = [r for r in data.runs if batchFilter == "" or r.batch == batchFilter];
    cutCount = len([r for r in inBatch if r.status == "cut"]);
    shown = [r for r in inBatch if showCut or r.status != "cut"];

    <div className="pk">
        <Sec n={1} title="Scores" tag="lower is better" hint={("Final exam (" + ", ".join(data.final_batches) + "): how many turns and how much money a student needed per task. Hover a bar for runs and passes.") if len(data.final_arms) > 0 else ""}/>
        {(<div className="card">
            <Legend arms={[a.arm for a in data.final_arms]}/>
            <div className="chart-grid">
                <ArmBars title="Turns per run" stats={data.final_arms} metric="turns"/>
                <ArmBars title="Cost per run" stats={data.final_arms} metric="cost"/>
            </div>
            {(<LevelBars stats={data.final_levels}/>) if len(set([a.level for a in data.final_levels])) > 1 else None}
            <details><summary className="small">As a table</summary>
                <ArmTable rows={data.final_arms} showLevel={False}/>
                <ArmTable rows={data.final_levels} showLevel={True}/>
            </details>
          </div>) if len(data.final_arms) > 0 else (<p className="muted">This experiment has no final exam batch, so there is no score chart. See what we learned below.</p>)}

        <Sec n={2} title="What we learned"/>
        {(<div className="card"><Markdown text={data.result_md}/></div>) if data.result_md else (<p className="muted">The write-up has no Result section; open the full write-up under Details.</p>)}

        <Sec n={3} title="Details" hint="How it was run, each phase, and every run."/>
        {(<Fold title="How it was run"><Markdown text={data.setup_md}/></Fold>) if data.setup_md else None}
        {(<Fold title={"Full write-up"} count={data.main_doc.name}><Markdown text={data.main_doc.text}/></Fold>) if data.main_doc.name else None}
        <Fold title="Phases" count={str(len(data.batches)) + " batches"}>
            <p className="small muted">A phase is one batch of runs started together.</p>
            <div className="cards cards-wide">
                {[<BatchCard key={b.name} exp={exp} b={b} onChanged={onChanged}/> for b in data.batches]}
            </div>
        </Fold>
        <Fold title="Every run" count={str(data.done) + " runs"}>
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
                    <tr><th>Phase</th><th>Task</th><th>Setup</th><th>Run</th><th>Status</th><th>Checks</th><th>Turns</th><th>Cost</th><th>Skills opened</th></tr>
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
        </Fold>
        {[<Fold key={d.name} title={d.name}><Markdown text={d.text}/></Fold> for d in data.docs]}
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

"""One experiment. Every kind uses the same page: header and verdict, key numbers, then
Scores, What we learned and Details."""
def:pub ExperimentView(exp: str, tick: int, onRun: any, onChanged: any) -> JsxElement {
    has data: ExpDetail = ExpDetail(),
        loaded: bool = False;

    async can with [exp, tick] entry {
        data = await get_experiment(exp, tick);
        loaded = True;
    }

    pkg = data.pkg.present;
    q = data.question.replace("Question: ", "").replace("Question:", "").replace("`", "").strip();
    q = q[:1].upper() + q[1:];
    setups = len(data.pkg.setups) if pkg else len(data.final_arms);
    spend = data.pkg.total_cost if pkg else data.spend;
    missing = loaded and len(data.batches) == 0 and not data.intro;

    <div className="xp">
        {(<p className="muted">Loading...</p>) if not loaded else None}
        {(<p><a href={"#/forge/" + exp}>This is a forge run: open it under Latest run.</a></p>) if missing and "forge" in exp else None}
        {(<div className="notfound"><p className="muted">{"There is no experiment named " + exp + "."}</p><p><a href="#/experiments">See all experiments</a></p></div>) if missing and "forge" not in exp else None}
        {(<div>
            <Hero kicker={("Package test" if pkg else "Experiment") + " · " + niceDate(data.date) + " · " + exp}
                title={data.title}
                verdict={data.verdict if data.verdict else q}
                verdictLabel={"Verdict" if data.verdict else "What it tested"}
                sub={(data.pkg.lead if pkg else q) if data.verdict else ""}/>
            <Tiles items={[
                [str(data.done), "apps built" if pkg else "student runs", "each one judged" if pkg else ""],
                [str(setups) if setups > 0 else "-", "setups compared", "on the final exam" if not pkg and setups > 0 else ""],
                [", ".join([modelName(m) for m in data.models]) if len(data.models) > 0 else "-", "student model", ""],
                [money(spend), "spent", "students and judges" if pkg else "students only"]
            ]}/>
            {(<PackageReport exp={exp} r={data.pkg}/>) if pkg else (<ResultBox exp={exp} data={data} onRun={onRun} onChanged={onChanged}/>)}
          </div>) if loaded and not missing else None}
    </div>
}
