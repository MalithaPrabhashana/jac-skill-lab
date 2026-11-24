"""A single note: its links, related notes, insight, and delete control."""

import from "@jac/runtime" { Link, useNavigate, useParams }
import from store { NoteView, NoteSummary, get_note, delete_note, link, list_notes, related }
import from ai { Insight, note_insight }

def:pub NotePage -> JsxPage {
    params = useParams();
    id = params["id"];
    nav = useNavigate();

    has note: NoteView | None = None,
        rel: list[str] = [],
        target: str = "",
        error: str = "",
        insight: Insight | None = None;

    async def load {
        note = await get_note(id);
        rel = await related(id, 2);
        insight = None;
        error = "";
    }

    can with [id] entry { load(); }

    async def onLink(e: FormEvent) -> None {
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

    async def onGetInsight {
        insight = await note_insight(id);
    }

    async def onDelete {
        await delete_note(id);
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
        {error and <p>{error}</p>}
        <button onClick={onGetInsight}>Get insight</button>
        {(
            <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>
        ) if insight else None}
        <button onClick={onDelete}>Delete note</button>
    </div>
}
