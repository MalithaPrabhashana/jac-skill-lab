import from "@jac/runtime" { Link }
import from ..lab { ExpSummary, list_experiments }
import from ..charts { BarChart }

def:pub HomePage -> JsxPage {
    has exps: list[ExpSummary] = [];

    can with entry { load(); }

    async def load {
        exps = await list_experiments();
    }

    totalRuns = sum([e.done for e in exps]);
    totalSpend = round(sum([e.spend for e in exps]), 2);

    <div>
        <h1>Experiments</h1>
        <p>{len(exps)} experiments</p>
        <p>{totalRuns} student runs</p>
        <p>{f"${totalSpend:.2f}"} spent</p>
        <div class="cards">
            {[
                <div class="card" key={e.name}>
                    <Link to={f"/exp/{e.name}"}>{e.name}</Link>
                    <p>{e.summary}</p>
                    <p>{e.done} / {e.planned} runs done</p>
                    {len(e.final_arms) > 0
                        and <BarChart
                            title="Turns"
                            bars={[(a.arm, a.turns, str(a.turns)) for a in e.final_arms]}
                        />}
                </div>
                for e in exps
            ]}
        </div>
    </div>
}
