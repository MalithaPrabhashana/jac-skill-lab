import from "@jac/runtime" { useParams }
import from lab { ExpDetail, Batch, ArmStat, get_experiment, stop_batch, resume_batch }
import from charts { Bars, money }

def:pub BatchCard(exp: str, b: Batch, onChange: any) -> JsxElement {
    async def stop {
        await stop_batch(exp, b.name);
        onChange();
    }

    async def resume {
        await resume_batch(exp, b.name);
        onChange();
    }

    <div className="batch">
        <h3>{b.name}</h3>
        <p>{b.status}</p>
        <p>{str(b.done) + " / " + str(b.planned) + " done"}</p>
        {(<p>{b.about}</p>) if b.about else None}
        {(<p>{b.reason}</p>) if b.reason else None}
        {(<button onClick={stop}>Stop new runs</button>) if b.status == "partial" or b.status == "not started" else None}
        {(<button onClick={resume}>Allow runs again</button>) if b.status == "paused" else None}
    </div>
}

def:pub ExperimentPage -> JsxPage {
    has data: ExpDetail | None = None,
        loaded: bool = False,
        showCut: bool = False;

    params = useParams();
    name: str = params["name"];

    async def load {
        data = await get_experiment(name);
        loaded = True;
    }

    can with entry {
        load();
    }

    levels: list[str] = [];
    if data {
        for a in data.final_levels {
            if a.level not in levels {
                levels.append(a.level);
            }
        }
    }

    if loaded and not data {
        return <p>No such experiment</p>;
    }
    if not data {
        return <p>Loading</p>;
    }

    <div>
        <h1>{data.name}</h1>
        <section>
            <h2>Result</h2>
            <pre>{data.intro}</pre>
            {(<div>
                <Bars title="Turns per run" arms={data.final_arms} metric="turns"/>
                <Bars title="Cost per run" arms={data.final_arms} metric="cost"/>
                {[<Bars key={lv} title={lv + " turns per run"} arms={[a for a in data.final_levels if a.level == lv]} metric="turns"/> for lv in levels]}
              </div>) if len(data.final_arms) > 0 else None}
        </section>
        <h2>Batches</h2>
        {[<BatchCard key={b.name} exp={name} b={b} onChange={load}/> for b in data.batches]}
        <h2>Runs</h2>
        <label>
            <input type="checkbox" checked={showCut} onChange={lambda (e: ChangeEvent) { showCut = e.target.checked; }}/>
            Show cut runs
        </label>
        <table>
            <thead><tr><th>Batch</th><th>Task</th><th>Arm</th><th>Run</th><th>Status</th><th>Turns</th><th>Cost</th></tr></thead>
            <tbody>
                {[
                    <tr key={r.batch + r.name}>
                        <td>{r.batch}</td><td>{r.task}</td><td>{r.arm}</td><td>{r.run}</td>
                        <td>{r.status}</td><td>{r.turns}</td><td>{money(r.cost)}</td>
                    </tr>
                    for r in data.runs if showCut or r.status != "cut"
                ]}
            </tbody>
        </table>
    </div>
}
