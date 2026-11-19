import from "@jac/runtime" { useParams }
import from ...lab { ExpDetail, get_experiment, stop_batch, resume_batch }
import from ...charts { BarChart }

def:pub ExpPage -> JsxPage {
    has detail: (ExpDetail | None) = None,
        loaded: bool = False,
        showCut: bool = False;

    params = useParams();
    name = params["name"];

    can with entry { load(); }

    async def load {
        detail = await get_experiment(name);
        loaded = True;
    }

    async def doStop(batchName: str) {
        await stop_batch(name, batchName);
        await load();
    }

    async def doResume(batchName: str) {
        await resume_batch(name, batchName);
        await load();
    }

    if not loaded {
        return <p>Loading...</p>;
    }
    if detail is None {
        return <p>No such experiment</p>;
    }

    levels: list[str] = [];
    for a in detail.final_levels {
        if a.level not in levels {
            levels.append(a.level);
        }
    }

    visibleRuns = [r for r in detail.runs if showCut or r.status != "cut"];

    <div>
        <h1>{detail.name}</h1>
        <section>
            <h2>Result</h2>
            <p class="intro">{detail.intro}</p>
            {len(detail.final_arms) > 0
                and <BarChart
                    title="Turns per run"
                    bars={[(a.arm, a.turns, str(a.turns)) for a in detail.final_arms]}
                />}
            {len(detail.final_arms) > 0
                and <BarChart
                    title="Cost per run"
                    bars={[(a.arm, a.cost, f"${a.cost:.2f}") for a in detail.final_arms]}
                />}
            {[
                <BarChart
                    key={lvl}
                    title={f"Turns per run — {lvl}"}
                    bars={[
                        (a.arm, a.turns, str(a.turns))
                        for a in detail.final_levels
                        if a.level == lvl
                    ]}
                />
                for lvl in levels
            ]}
        </section>
        <section>
            {[
                <div class="batch" key={b.name}>
                    <h3>{b.name}</h3>
                    <p>{b.status}</p>
                    <p>{b.done} / {b.planned} done</p>
                    <p>{b.about}</p>
                    {b.status == "cut" and <p class="reason">{b.reason}</p>}
                    {(b.status == "partial" or b.status == "not started")
                        and <button onClick={lambda { doStop(b.name); }}>
                            Stop new runs
                        </button>}
                    {b.status == "paused"
                        and <button onClick={lambda { doResume(b.name); }}>
                            Allow runs again
                        </button>}
                </div>
                for b in detail.batches
            ]}
        </section>
        <label>
            <input
                type="checkbox"
                checked={showCut}
                onChange={lambda (e: ChangeEvent) { showCut = e.target.checked; }}
            />
            Show cut runs
        </label>
        <table>
            <thead>
                <tr>
                    <th>Batch</th>
                    <th>Task</th>
                    <th>Arm</th>
                    <th>Run</th>
                    <th>Status</th>
                    <th>Turns</th>
                    <th>Cost</th>
                </tr>
            </thead>
            <tbody>
                {[
                    <tr key={f"{r.batch}/{r.name}"}>
                        <td>{r.batch}</td>
                        <td>{r.task}</td>
                        <td>{r.arm}</td>
                        <td>{r.run}</td>
                        <td>{r.status}</td>
                        <td>{r.turns}</td>
                        <td>{f"${r.cost:.2f}"}</td>
                    </tr>
                    for r in visibleRuns
                ]}
            </tbody>
        </table>
    </div>
}
