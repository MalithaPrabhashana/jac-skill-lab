import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteSummary, NoteView, delete_note, get_note, link, list_notes, related }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    has note: NoteView | None = None,
        rel: list[str] = [],
        target: str = "",
        error: str = "",
        insight: Insight | None = None;

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        rel = await related(noteId, 2);
        insight = None;
        error = "";
    }

    async def onLink(e: FormEvent) {
        e.preventDefault();
        all = await list_notes();
        hit: NoteSummary | None = None;
        for n in all {
            if n.title.lower() == target.strip().lower() {
                hit = n;
            }
        }
        if hit is None {
            error = "No such note";
            return;
        }
        await link(noteId, hit.id);
        target = "";
        await load();
    }

    async def onGetInsight {
        insight = await note_insight(noteId);
    }

    async def onDelete {
        await delete_note(noteId);
        nav("/notes");
    }

    <p>Loading...</p> if note is None else <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title if note else ""}</h1>
        <p>{note.body if note else ""}</p>
        <h2>Links to</h2>
        <ul>
            {[
                <li key={n.id}>
                    <Link to={"/notes/" + n.id}>{n.title}</Link>
                </li>
                for n in (note.links_out if note else [])
            ]}
        </ul>
        <h2>Linked from</h2>
        <ul>
            {[
                <li key={n.id}>
                    <Link to={"/notes/" + n.id}>{n.title}</Link>
                </li>
                for n in (note.backlinks if note else [])
            ]}
        </ul>
        <p>Related: {", ".join(rel) if rel else "none"}</p>
        <form onSubmit={onLink}>
            <input placeholder="Link to" value={target}
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}/>
            <button type="submit">Add link</button>
        </form>
        {error and <p>{error}</p>}
        <button onClick={lambda { onGetInsight(); }}>Get insight</button>
        {insight and <div>
            <p>{insight.summary if insight else ""}</p>
            <p>Tags: {", ".join(insight.tags) if insight else ""}</p>
        </div>}
        <button onClick={lambda { onDelete(); }}>Delete note</button>
    </div>
}
