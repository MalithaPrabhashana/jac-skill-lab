import from "@jac/runtime" { Link, useParams }
import from store { SummaryView, get_summary }

def:pub SummaryPage -> JsxPage {
    has summary: SummaryView | None = None;

    params = useParams();
    summary_id: str = params["id"];

    can with [summary_id] entry {
        load();
    }

    async def load {
        summary = await get_summary(summary_id);
    }

    <div>
        <Link to="/summaries">All summaries</Link>
        <h1>{summary.title if summary else "Not found"}</h1>
        <p>Tone: {summary.tone if summary else ""}</p>
        <ul>
            {[<li key={f"b{i}"}>{summary.bullets[i]}</li> for i in range(len(summary.bullets))] if summary else []}
        </ul>
        <p>{summary.source if summary else ""}</p>
    </div>
}
