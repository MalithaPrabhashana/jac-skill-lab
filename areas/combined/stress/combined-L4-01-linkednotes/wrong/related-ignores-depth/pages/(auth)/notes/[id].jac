import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteSummary, NoteView, get_note, list_notes, link, related, delete_note }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        near: list[str] = [],
        target: str = "",
        error: str = "",
        insight: Insight | None = None;

    params = useParams();
    nav = useNavigate();
    note_id: str = params["id"];

    # Re-runs when the id changes: going from one note's page to another reuses this component.
    can with [note_id] entry {
        insight = None;
        error = "";
        load();
    }

    async def load {
        note = await get_note(note_id);
        near = await related(note_id, 2);
    }

    async def add_link(e: FormEvent) {
        e.preventDefault();
        all: list[NoteSummary] = [];
        all = await list_notes();
        hits = [n for n in all if n.title.lower() == target.strip().lower()];
        if not hits {
            error = "No such note";
            return;
        }
        await link(note_id, hits[0].id);
        error = "";
        target = "";
        await load();
    }

    async def get_insight {
        insight = await note_insight(note_id);
    }

    async def remove {
        await delete_note(note_id);
        nav("/notes");
    }

    <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title if note else ""}</h1>
        <p>{note.body if note else ""}</p>
        <h2>Links to</h2>
        <ul>
            {[<li key={s.id}><Link to={f"/notes/{s.id}"}>{s.title}</Link></li> for s in (note.links_out if note else [])]}
        </ul>
        <h2>Linked from</h2>
        <ul>
            {[<li key={s.id}><Link to={f"/notes/{s.id}"}>{s.title}</Link></li> for s in (note.backlinks if note else [])]}
        </ul>
        <p>{"Related: " + (", ".join(near) if near else "none")}</p>
        <form onSubmit={add_link}>
            <input
                value={target}
                placeholder="Link to"
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {<p>{error}</p> if error else None}
        <button onClick={lambda { get_insight(); }}>Get insight</button>
        {<div><p>{insight.summary}</p><p>{"Tags: " + ", ".join(insight.tags)}</p></div> if insight else None}
        <button onClick={lambda { remove(); }}>Delete note</button>
    </div>
}
