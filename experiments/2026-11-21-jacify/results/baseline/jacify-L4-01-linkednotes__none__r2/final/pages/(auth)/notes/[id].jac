"""A single note: its links, its related notes, an insight, and deletion."""

import from "@jac/runtime" { Link, useParams, useNavigate }
import from store { NoteView, delete_note, get_note, link, list_notes, related }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    has note: NoteView | None = None,
        rel: list[str] = [],
        target: str = "",
        error: str = "",
        insight: Insight | None = None;

    params = useParams();
    nav = useNavigate();

    can with entry {
        load();
    }

    async def load {
        note = await get_note(params["id"]);
        rel = await related(params["id"], 2);
        insight = None;
        error = "";
    }

    async def onLink(e: FormEvent) {
        e.preventDefault();
        all = await list_notes();
        hit = None;
        for n in all {
            if n.title.lower() == target.strip().lower() {
                hit = n;
            }
        }
        if hit is None {
            error = "No such note";
            return;
        }
        await link(params["id"], hit.id);
        target = "";
        await load();
    }

    async def getInsight {
        insight = await note_insight(params["id"]);
    }

    async def onDelete {
        await delete_note(params["id"]);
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
        <p>Related: {", ".join(rel) if rel else "none"}</p>
        <form onSubmit={onLink}>
            <input
                placeholder="Link to"
                value={target}
                onChange={lambda (e: ChangeEvent) { target = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {<p>{error}</p> if error else None}
        <button onClick={getInsight}>Get insight</button>
        {(
            <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>
        )
            if insight is not None
            else None}
        <button onClick={onDelete}>Delete note</button>
    </div>
}
