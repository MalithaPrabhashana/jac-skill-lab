import from "react" { useEffect }
import from "@jac/runtime" { Link, useNavigate, useParams }
import from store { NoteSummary, NoteView, delete_note, get_note, link, list_notes, related }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        rel: list[str] = [],
        target: str = "",
        error: str = "",
        insight: Insight | None = None;

    params = useParams();
    id = params["id"] or "";
    nav = useNavigate();

    async def load {
        note = await get_note(id);
        rel = await related(id, 2);
        insight = None;
        error = "";
    }

    def start_load {
        load();
    }

    useEffect(start_load, [id]);

    async def on_link(e: any) {
        e.preventDefault();
        all_notes = await list_notes();
        hit: NoteSummary | None = None;
        for n in all_notes {
            if n.title.lower() == target.strip().lower() {
                hit = n;
            }
        }
        if hit is None {
            error = "No such note";
            return;
        }
        await link(id, hit.id);
        target = "";
        await load();
    }

    async def on_insight {
        insight = await note_insight(id);
    }

    async def on_delete {
        await delete_note(id);
        nav("/notes");
    }

    if note is None {
        return <p>Loading...</p>;
    }

    related_text = ", ".join(rel) if rel else "none";

    <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title}</h1>
        <p>{note.body}</p>
        <h2>Links to</h2>
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in note.links_out
            ]}
        </ul>
        <h2>Linked from</h2>
        <ul>
            {[
                <li key={n.id}><Link to={f"/notes/{n.id}"}>{n.title}</Link></li>
                for n in note.backlinks
            ]}
        </ul>
        <p>Related: {related_text}</p>
        <form onSubmit={on_link}>
            <input
                placeholder="Link to"
                value={target}
                onChange={lambda (e: any) { target = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {(<p>{error}</p>) if error else None}
        <button onClick={on_insight}>Get insight</button>
        {(
            <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>
        ) if insight else None}
        <button onClick={on_delete}>Delete note</button>
    </div>
}
