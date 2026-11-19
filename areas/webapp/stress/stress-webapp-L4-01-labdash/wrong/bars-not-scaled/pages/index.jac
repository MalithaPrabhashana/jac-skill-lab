import from "@jac/runtime" { Link }
import from lab { ExpSummary, list_experiments }
import from charts { Bars, money }

def:pub Home -> JsxPage {
    has items: list[ExpSummary] = [];

    async can with entry {
        items = await list_experiments();
    }

    runs = 0;
    spend = 0.0;
    for e in items {
        runs += e.done;
        spend += e.spend;
    }

    <div>
        <h1>Experiments</h1>
        <p>
            <span>{str(len(items)) + " experiments"}</span>{" · "}
            <span>{str(runs) + " student runs"}</span>{" · "}
            <span>{money(spend) + " spent"}</span>
        </p>
        {[
            <div key={e.name} className="card">
                <h2><Link to={"/exp/" + e.name}>{e.name}</Link></h2>
                <p>{e.summary}</p>
                <p>{str(e.done) + " / " + str(e.planned) + " runs done"}</p>
                {(<Bars title="Final exam: turns per run" arms={e.final_arms} metric="turns"/>) if len(e.final_arms) > 0 else None}
            </div>
            for e in items
        ]}
    </div>
}
