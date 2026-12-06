import from "@jac/runtime" { Link, useParams }
import from store { FeedbackDetail, get_entry }

def:pub EntryPage -> JsxPage {
    has fb: FeedbackDetail | None = None;

    params = useParams();
    entry_id: str = params["id"];

    can with [entry_id] entry {
        load();
    }

    async def load {
        fb = await get_entry(entry_id);
    }

    <div>
        <Link to="/entries">All feedback</Link>
        <h1>{fb.subject if fb else "Not found"}</h1>
        <p>Mood: {fb.mood if fb else ""}</p>
        <ul>
            {[<li key={f"p{i}"}>{fb.points[i]}</li> for i in range(len(fb.points))] if fb else []}
        </ul>
        <p>{fb.message if fb else ""}</p>
    </div>
}
