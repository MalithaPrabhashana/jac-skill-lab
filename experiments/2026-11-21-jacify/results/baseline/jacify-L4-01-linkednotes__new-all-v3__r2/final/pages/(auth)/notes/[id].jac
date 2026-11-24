import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteSummary, NoteView, get_note, delete_note, link, list_notes, related }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        rel: list[str] = [],
        target: str = "",
        error: str = "",
        insight: Insight | None = None;

    params = useParams();
    noteId: str = params["id"];
    nav = useNavigate();

    can with [noteId] entry { load(); }

    async def load {
        note = await get_note(noteId);
        rel = await related(noteId, 2);
        insight = None;
        error = "";
    }

    async def onLink(e: FormEvent) {
        e.preventDefault();
        all: list[NoteSummary] = [];
        all = await list_notes();
        hit: NoteSummary | None = None;
        wanted = target.strip().lower();
        for n in all {
            if n.title.lower() == wanted {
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

    async def onDelete {
        await delete_note(noteId);
        nav("/notes");
    }

    async def onInsight {
        insight = await note_insight(noteId);
    }

    if note is None {
        return <p>Loading...</p>;
    }
    return <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title}</h1>
        <p>{note.body}</p>
        <h2>Links to</h2>
        <ul>
            {[
                <li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li>
                for n in note.links_out
            ]}
        </ul>
        <h2>Linked from</h2>
        <ul>
            {[
                <li key={n.id}><Link to={"/notes/" + n.id}>{n.title}</Link></li>
                for n in note.backlinks
            ]}
        </ul>
        <p>Related: {", ".join(rel) if len(rel) > 0 else "none"}</p>
        <form onSubmit={onLink}>
            <input placeholder="Link to" value={target}
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}/>
            <button type="submit">Add link</button>
        </form>
        {error and <p>{error}</p>}
        <button onClick={lambda { onInsight(); }}>Get insight</button>
        {insight and <div>
            <p>{insight.summary}</p>
            <p>Tags: {", ".join(insight.tags)}</p>
        </div>}
        <button onClick={lambda { onDelete(); }}>Delete note</button>
    </div>;
}
