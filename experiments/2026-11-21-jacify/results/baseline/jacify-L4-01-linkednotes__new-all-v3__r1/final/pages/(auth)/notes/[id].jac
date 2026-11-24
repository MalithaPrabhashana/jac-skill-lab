import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteSummary, NoteView, delete_note, get_note, link, list_notes, related }
import from ai { Insight, note_insight }

def:pub NoteDetailPage -> JsxPage {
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

    async def getInsight {
        insight = await note_insight(noteId);
    }

    async def onDelete {
        await delete_note(noteId);
        nav("/notes");
    }

    if note is None {
        return <p>Loading...</p>;
    }

    <div>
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
        <p>Related: {", ".join(rel) if rel else "none"}</p>
        <form onSubmit={onLink}>
            <input placeholder="Link to" value={target}
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}/>
            <button type="submit">Add link</button>
        </form>
        {error and <p>{error}</p>}
        <button onClick={lambda { getInsight(); }}>Get insight</button>
        {insight and <div>
            <p>{insight.summary}</p>
            <p>Tags: {", ".join(insight.tags)}</p>
        </div>}
        <button onClick={lambda { onDelete(); }}>Delete note</button>
    </div>
}
