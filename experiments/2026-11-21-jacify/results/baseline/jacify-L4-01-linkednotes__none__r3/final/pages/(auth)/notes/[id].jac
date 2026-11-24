"""A single note: its links, related notes, insight and deletion."""

import from "@jac/runtime" { Link, useRouter, navigate }
import from ...components.api { get_note, delete_note, link_notes, list_notes, related, note_insight }

def:pub NoteDetailPage -> JsxPage {
    has note: any = None,
        rel: list[str] = [],
        target: str = "",
        error: str = "",
        insight: any = None;

    router = useRouter();
    id: str = router["params"]["id"] or "";

    can with [id] entry {
        load(id);
    }

    async def load(note_id: str) -> None;
    async def onLink(note_id: str, e: any) -> None;
    async def onDelete(note_id: str) -> None;
    async def onInsight(note_id: str) -> None;

    if note is None {
        return <p>Loading...</p>;
    }

    return
        <div>
        <Link to="/notes">All notes</Link>
        <h1>{note.title}</h1>
        <p>{note.body}</p>
        <h2>Links to</h2>
        <ul>
            {[
                <li key={n.id}>
                    <Link to={f"/notes/{n.id}"}>{n.title}</Link>
                </li> for n in note.links_out
            ]}
        </ul>
        <h2>Linked from</h2>
        <ul>
            {[
                <li key={n.id}>
                    <Link to={f"/notes/{n.id}"}>{n.title}</Link>
                </li> for n in note.backlinks
            ]}
        </ul>
        <p>Related: {", ".join(rel) if rel else "none"}</p>
        <form onSubmit={lambda (e: any) { onLink(id, e); }}>
            <input
                placeholder="Link to"
                value={target}
                onChange={lambda (e: any) { target = e.target.value; }}
            />
            <button type="submit">Add link</button>
        </form>
        {(<p>{error}</p>) if error else None}
        <button onClick={lambda { onInsight(id); }}>Get insight</button>
        {(
            <div>
                <p>{insight.summary}</p>
                <p>Tags: {", ".join(insight.tags)}</p>
            </div>
        ) if insight is not None else None}
        <button onClick={lambda { onDelete(id); }}>Delete note</button>
    </div>;
}
