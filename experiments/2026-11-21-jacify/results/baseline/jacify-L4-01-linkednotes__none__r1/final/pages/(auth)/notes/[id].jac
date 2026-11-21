import from store { NoteView, list_notes, get_note, delete_note, link, related }
import from ai { Insight, note_insight }
import from jaclang.client.client_runtime { Link, navigate, useParams }

def:pub page -> JsxPage {
    has note: NoteView | None = None,
        rel: list[str] = [],
        target: str = "",
        error: str = "",
        insight: Insight | None = None;

    params = useParams();
    note_id = str(params["id"]);

    can with entry {
        load();
    }

    async def load -> None {
        note = await get_note(note_id);
        rel = await related(note_id, 2);
        insight = None;
        error = "";
    }

    async def onLink(e: FormEvent) -> None {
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
        await link(note_id, hit.id);
        target = "";
        await load();
    }

    async def onDelete -> None {
        await delete_note(note_id);
        navigate("/notes");
    }

    async def onInsight -> None {
        insight = await note_insight(note_id);
    }

    (<p>Loading...</p>) if note is None else (
        <div>
            <Link to="/notes">All notes</Link>
            <h1>{note.title}</h1>
            <p>{note.body}</p>
            <h2>Links to</h2>
            <ul>
                {[
                    <li key={n.id}>
                        <Link to={f"/notes/{n.id}"}>{n.title}</Link>
                    </li>
                    for n in note.links_out
                ]}
            </ul>
            <h2>Linked from</h2>
            <ul>
                {[
                    <li key={n.id}>
                        <Link to={f"/notes/{n.id}"}>{n.title}</Link>
                    </li>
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
            {(<p>{error}</p>) if error else None}
            <button onClick={onInsight}>Get insight</button>
            {(
                <div>
                    <p>{insight.summary}</p>
                    <p>Tags: {", ".join(insight.tags)}</p>
                </div>
            ) if insight else None}
            <button onClick={onDelete}>Delete note</button>
        </div>
    )
}
